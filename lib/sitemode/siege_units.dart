import 'dart:math';

import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_variants.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

late SiegeUnits siegeUnits;

typedef _Context = (SiegeEscalation, bool, bool, bool);

class _Unit {
  _Unit(
    this.low,
    this.high,
    this.choices,
    this.first,
    this.firstOneIn,
    this.firstCount,
    this.modify,
  );
  final int low, high;
  final Map<_Context, Map<String, int>> choices;
  final String? first;
  final int firstOneIn, firstCount;
  final CreatureEffect? modify;

  int count(int slots, int scale, {int limit = ENCMAX}) {
    final minimum = (low * scale / 100).round().clamp(1, limit);
    final maximum = (high * scale / 100).round().clamp(minimum, limit);
    if (slots < minimum) return 0;
    return min(
      slots,
      minimum + (maximum == minimum ? 0 : lcsRandom(maximum - minimum + 1)),
    );
  }

  Creature spawn(_Context state) {
    final pool = choices[state]!;
    // A guaranteed type must not consume a random draw. Several stock
    // encounters roll a lead vehicle only at the start of the entire fight.
    final lead =
        first != null &&
        encounter.length < firstCount &&
        (firstOneIn == 1 || oneIn(firstOneIn));
    final id = lead
        ? first!
        : pool.length == 1
        ? pool.keys.first
        : lcsRandomWeighted(pool);
    final person = Creature.fromId(id);
    modify?.call(person);
    return person;
  }
}

/// Resolve and validate every escalation, law and controller combination
/// before publishing. There is no fall-through to an empty draw in a siege.
class SiegeUnits {
  SiegeUnits._(this._units);
  final Map<String, _Unit> _units;

  static SiegeUnits read(
    Map<String, XmlElement> rows,
    Set<String> creatures,
    Map<String, CreatureEffect> variants,
  ) {
    final required = {
      'default',
      'heavy',
      'sortie.sweep',
      for (final level in SiegeEscalation.values) 'sortie.${level.name}',
      for (final type in SiegeType.values)
        if (type != SiegeType.none) 'siege.${type.name}',
    };
    final allowed = {
      ...required,
      for (final site in SiteType.values) 'site.${site.xmlId}',
    };
    if (!rows.keys.toSet().containsAll(required)) {
      throw const FormatException('Missing required siege unit.');
    }
    final defaults = rows['default']!;
    final low = xmlInt(defaults, 'min', 1, ENCMAX);
    final high = xmlInt(defaults, 'max', low, ENCMAX);
    final states = [
      for (final level in SiegeEscalation.values)
        for (final death in [true, false])
          for (final ccs in [true, false])
            for (final gang in [true, false]) (level, death, ccs, gang),
    ];
    final known = {
      'ccs',
      'deathSquads',
      'gangUnits',
      for (final e in SiegeEscalation.values) e.name,
    };
    final result = <String, _Unit>{};
    for (final item in rows.entries) {
      final id = item.key;
      final row = item.value;
      if (!allowed.contains(id)) {
        throw FormatException('Unknown siege group $id.');
      }
      checkAttributes(row, const {
        'idname',
        'min',
        'max',
        'variant',
        'first',
        'firstOneIn',
        'firstCount',
      });
      checkContainer(row);
      final cap = id == 'sortie.tanks' || id == 'sortie.bombers'
          ? ENCMAX + 1
          : ENCMAX;
      final minCount = xmlInt(row, 'min', 1, cap, or: low);
      final maxCount = xmlInt(row, 'max', 1, cap, or: high);
      if (maxCount < minCount) {
        throw FormatException('Reversed group size for $id.');
      }
      final variant = row.getAttribute('variant');
      if (variant != null && !variants.containsKey(variant)) {
        throw FormatException('Unknown variant $variant in siege group $id.');
      }
      final first = row.getAttribute('first');
      if ((first != null && !creatures.contains(first)) ||
          (first == null &&
              (row.getAttribute('firstOneIn') != null ||
                  row.getAttribute('firstCount') != null))) {
        throw FormatException('Invalid first creature for $id.');
      }
      final choices = {for (final state in states) state: <String, int>{}};
      if (row.childElements.length > 256) {
        throw FormatException('Too many spawns in $id.');
      }
      for (final spawn in row.childElements) {
        if (spawn.localName != 'spawn' || spawn.childElements.isNotEmpty) {
          throw FormatException('Expected a spawn in siege group $id.');
        }
        checkAttributes(spawn, const {'type', 'weight', 'when'});
        checkContainer(spawn);
        final type = xmlLabel(spawn, 'type', 96);
        if (!creatures.contains(type)) {
          throw FormatException('Unknown creature $type in siege group $id.');
        }
        final weight = xmlInt(spawn, 'weight', 1, 1000000, or: 1);
        final when = (spawn.getAttribute('when') ?? '').trim();
        final conditions = when.isEmpty
            ? <String>[]
            : when.split(RegExp(r'\s+'));
        if (conditions.length > known.length ||
            conditions.any(
              (c) => !known.contains(c.startsWith('!') ? c.substring(1) : c),
            )) {
          throw FormatException('Invalid siege condition in $id: $when.');
        }
        bool used = false;
        for (final state in states) {
          final flags = {
            state.$1.name,
            if (state.$2) 'deathSquads',
            if (state.$3) 'ccs',
            if (state.$4) 'gangUnits',
          };
          if (!conditions.every(
            (c) => c.startsWith('!')
                ? !flags.contains(c.substring(1))
                : flags.contains(c),
          )) {
            continue;
          }
          used = true;
          final pool = choices[state]!;
          pool[type] = (pool[type] ?? 0) + weight;
        }
        if (!used) {
          throw FormatException('Contradictory siege conditions in $id.');
        }
      }
      if (choices.values.any((pool) => pool.isEmpty)) {
        throw FormatException(
          'Missing a siege spawn for some conditions in $id.',
        );
      }
      result[id] = _Unit(
        minCount,
        maxCount,
        choices,
        first,
        xmlInt(row, 'firstOneIn', 1, 10000, or: 1),
        xmlInt(row, 'firstCount', 1, maxCount, or: 1),
        variants[variant],
      );
    }
    return SiegeUnits._(result);
  }

  _Context get _state => (
    activeSite?.siege.escalationState ?? SiegeEscalation.police,
    deathSquadsActive,
    activeSite?.controller == SiteController.ccs,
    gangUnitsActive,
  );

  void addSortie({required bool sweep}) {
    final state = _state;
    final id = sweep ? 'sortie.sweep' : 'sortie.${state.$1.name}';
    final unit = _units[id]!;
    final count = unit.count(ENCMAX + 1, 100, limit: ENCMAX + 1);
    for (int i = 0; i < count; i++) {
      encounter.add(unit.spawn(state));
    }
  }

  bool add({required bool heavy, required bool damaged}) {
    final site = activeSite;
    final id = heavy
        ? 'heavy'
        : activeSiteUnderSiege
        ? 'siege.${site!.siege.activeSiegeType.name}'
        : 'site.${siteType.xmlId}';
    final unit = _units[id] ?? _units['default']!;
    final rules = gameState.rules;
    final count = unit.count(
      ENCMAX - encounter.length,
      heavy ? rules[Rule.heavySize] : rules[Rule.siegeGroupSize],
    );
    if (count == 0) return false;
    final state = _state;
    for (int i = 0; i < count; i++) {
      final e = unit.spawn(state);
      encounter.add(e);
      if (damaged) {
        final blood = rules[Rule.siegeWounds];
        if (blood > 0) e.blood -= lcsRandom(blood) + 1;
        final bleeding = rules[Rule.siegeBleeding];
        if (bleeding > 0) e.body.parts.random.bleeding = bleeding;
      }
    }
    return true;
  }
}
