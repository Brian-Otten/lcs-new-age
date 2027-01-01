import 'dart:math';

import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

late CriminalCode criminalCode;

class _Penalty {
  const _Penalty({
    this.heat = 0,
    this.capital = false,
    this.months = 0,
    this.roll = 0,
    this.life = 0,
    this.lifeRoll = 0,
    this.timeOneIn = 0,
    this.stackOnly = false,
  });
  final int heat, months, roll, life, lifeRoll, timeOneIn;
  final bool capital, stackOnly;

  static _Penalty read(XmlElement e, [_Penalty? base]) {
    checkAttributes(e, {
      'idname',
      'heat',
      'capital',
      'months',
      'roll',
      'life',
      'lifeRoll',
      'timeOneIn',
      'stackOnly',
      if (base == null) ...['wanted', 'charge', 'token'],
    });
    checkContainer(e);
    final p = _Penalty(
      heat: xmlInt(e, 'heat', 0, 10000, or: base?.heat),
      months: xmlInt(e, 'months', 0, 12000, or: base?.months),
      capital: xmlBool(e, 'capital', or: base?.capital ?? false),
      roll: xmlInt(e, 'roll', 0, 12000, or: base?.roll ?? 0),
      life: xmlInt(e, 'life', 0, 100, or: base?.life ?? 0),
      lifeRoll: xmlInt(e, 'lifeRoll', 0, 1000, or: base?.lifeRoll ?? 0),
      timeOneIn: xmlInt(e, 'timeOneIn', 0, 1000, or: base?.timeOneIn ?? 0),
      stackOnly: xmlBool(e, 'stackOnly', or: base?.stackOnly ?? false),
    );
    final conditions = [
      p.lifeRoll != 0,
      p.timeOneIn != 0,
      p.stackOnly,
    ].where((v) => v).length;
    if (conditions > 1 || (conditions != 0 && p.life == 0)) {
      throw const FormatException(
        'Choose one life condition and set a positive life term.',
      );
    }
    return p;
  }

  /// Keep the original order of random draws, even on uncharged offenses.
  /// Negative sentences count life terms. Positive sentences count months.
  int add(int sentence, int count) {
    final finite = switch (this) {
      _ when life == 0 || stackOnly => true,
      _ when lifeRoll > 0 => lcsRandom(lifeRoll) > count,
      _ when timeOneIn > 0 => oneIn(timeOneIn),
      _ => false,
    };
    final duration = months + lcsRandom(roll);
    if (count < 1) return sentence;
    if (finite && sentence >= 0) return sentence + duration * count;
    if (life == 0) return sentence;
    final terms = life * count;
    return min(sentence - terms, -terms);
  }
}

class Charge {
  Charge._(
    this.wantedFor,
    this.chargedWith,
    this._base,
    this._law,
    this._levels,
  );
  final String wantedFor, chargedWith;
  final _Penalty _base;
  final Law? _law;
  final Map<DeepAlignment, _Penalty> _levels;

  _Penalty get _current => _law == null ? _base : _levels[laws[_law]] ?? _base;
  int get heat => _current.heat;
  bool get capital => _current.capital;
}

class CriminalCode {
  CriminalCode._(this._charges, this.fallback);
  final Map<Crime, Charge> _charges;
  final List<Crime> fallback;

  Charge operator [](Crime crime) => _charges[crime]!;

  static CriminalCode read(Map<String, XmlElement> rows) {
    final charges = <Crime, Charge>{};
    final tokens = <int, Crime>{};
    for (final entry in rows.entries) {
      final id = entry.key;
      final row = entry.value;
      final crime = Crime.values.asNameMap()[id];
      if (crime == null) throw FormatException('Unknown offense "$id".');
      final base = _Penalty.read(row);
      final order = xmlInt(row, 'token', 0, 100, or: 0);
      if (order > 0) {
        if (tokens.containsKey(order)) {
          throw FormatException('Duplicate token charge priority $order.');
        }
        tokens[order] = crime;
      }
      final levels = <DeepAlignment, _Penalty>{};
      Law? law;
      for (final at in row.childElements) {
        final key = xmlLabel(at, 'idname', 80).split('.');
        final condition = Law.values.asNameMap()[key.first];
        final level = DeepAlignment.values.asNameMap()[key.last];
        if (at.localName != 'at' ||
            at.childElements.isNotEmpty ||
            key.length != 2 ||
            condition == null ||
            level == null ||
            levels.containsKey(level) ||
            (law != null && law != condition)) {
          throw FormatException(
            'Expected unique <at idname="law.level"> entries for one law on $id.',
          );
        }
        law = condition;
        levels[level] = _Penalty.read(at, base);
      }
      charges[crime] = Charge._(
        xmlLabel(row, 'wanted', 28),
        xmlLabel(row, 'charge', 64),
        base,
        law,
        levels,
      );
    }
    if (charges.length != Crime.values.length || tokens.isEmpty) {
      throw const FormatException(
        'Define every crime and at least one token charge.',
      );
    }
    final order = tokens.keys.toList()..sort();
    return CriminalCode._(
      charges,
      List.unmodifiable(order.map((i) => tokens[i]!)),
    );
  }

  /// Resolve the new charges only. Existing sentences and commutations are
  /// handled by the court and prison screens as before.
  ({int sentence, bool death}) sentence(
    Map<Crime, int> counts, {
    required bool lenient,
  }) {
    final rules = gameState.rules;
    final deathLaw = laws[Law.deathPenalty];
    final eligible =
        deathLaw == DeepAlignment.archConservative ||
        counts.entries.any((e) => e.value > 0 && this[e.key].capital);
    final death =
        rules[Rule.capitalAllowed] != 0 &&
        !lenient &&
        eligible &&
        switch (deathLaw) {
          DeepAlignment.archConservative => true,
          DeepAlignment.conservative => !oneIn(3),
          DeepAlignment.moderate => oneIn(2),
          DeepAlignment.liberal => oneIn(5),
          _ => false,
        };
    if (death) return (sentence: rules[Rule.deathWait], death: true);

    int total = 0;
    for (final e in _charges.entries) {
      final count = min(counts[e.key] ?? 0, rules[Rule.countCap]);
      total = e.value._current.add(total, count);
    }
    if (total > 0) total = rules.scale(Rule.sentencePercent, total);
    if (lenient) {
      if (total != -1) total = total * rules[Rule.lenientPercent] ~/ 100;
      if (total == -1) {
        total =
            rules[Rule.lenientLifeMonths] +
            lcsRandom(rules[Rule.lenientLifeBonus] + 1);
      }
    }
    return (sentence: total, death: false);
  }
}
