import 'dart:math';

import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:xml/xml.dart';

late PursuitTable pursuits;

typedef _Fleet = List<(int, int)>;

/// A chase has one vehicle model and one type of pursuer, chosen when it starts.
class Pursuit {
  Pursuit._(
    this._type,
    this._gangUnits,
    this._deathSquads,
    this._vehicles,
    this.surrender,
    this.riders,
    this._min,
    this._max,
    this._divisor,
    this._limit,
    this._fleet,
  );

  final String _type;
  final String? _gangUnits, _deathSquads;
  final List<String> _vehicles;
  final bool surrender;
  final int riders, _min, _max, _divisor, _limit;
  final _Fleet _fleet;

  String get type {
    if (deathSquadsActive && _deathSquads != null) return _deathSquads;
    if (gangUnitsActive && _gangUnits != null) return _gangUnits;
    return _type;
  }

  String rollVehicle() =>
      _vehicles.length == 1 ? _vehicles.single : _vehicles.random;

  int rollCount(int severity) {
    final n = min(_max, _min + lcsRandom(severity ~/ _divisor + 1));
    return gameState.rules.scale(Rule.pursuerScale, n).clamp(1, _limit);
  }

  int rollFleet(int count) {
    final (low, high) = _fleet[min(count, _fleet.length) - 1];
    return low == high ? low : low + lcsRandom(high - low + 1);
  }
}

class PursuitTable {
  PursuitTable._(this._groups);

  final Map<String, Pursuit> _groups;
  Pursuit forSite(SiteType? site, {required bool ccs}) =>
      _groups[ccs ? 'ccs' : site?.xmlId] ?? _groups['default']!;

  static _Fleet _readFleet(XmlElement e) {
    final slots = xmlLabel(e, 'fleet', 128).split(RegExp(r'\s+'));
    if (slots.length > 12) {
      throw const FormatException('Too many pursuit fleet slots.');
    }
    final fleet = <(int, int)>[];
    for (final (i, slot) in slots.indexed) {
      final pair = slot.split('-');
      final low = int.tryParse(pair.first, radix: 10);
      final high = int.tryParse(pair.last, radix: 10);
      if (pair.length > 2 ||
          low == null ||
          high == null ||
          low < 1 ||
          high < low ||
          high > min(4, i + 1)) {
        throw FormatException(
          'Invalid fleet "$slot" for ${i + 1} pursuers. Each car needs a driver, with at most four cars.',
        );
      }
      fleet.add((low, high));
    }
    return fleet;
  }

  static PursuitTable read(
    Map<String, XmlElement> rows,
    Set<String> creatures,
    Set<String> vehicles,
  ) {
    final standard = rows['default'];
    if (standard == null || !rows.containsKey('ccs')) {
      throw const FormatException('Pursuits need default and ccs entries.');
    }
    final defaults = _readFleet(standard);
    final groups = <String, Pursuit>{};
    for (final entry in rows.entries) {
      final id = entry.key;
      final row = entry.value;
      if (id != 'default' &&
          id != 'ccs' &&
          !SiteType.values.asNameMap().containsKey(id)) {
        throw FormatException('Unknown pursuit site "$id".');
      }
      checkAttributes(row, const {
        'idname',
        'type',
        'gangUnits',
        'deathSquads',
        'vehicles',
        'surrender',
        'riders',
        'min',
        'max',
        'divisor',
        'fleet',
      });
      checkContainer(row);
      if (row.childElements.isNotEmpty) {
        throw FormatException('Unexpected element in pursuit "$id".');
      }
      String actor(String attr) {
        final type = xmlLabel(row, attr, 96);
        if (!creatures.contains(type)) {
          throw FormatException('Unknown pursuer "$type" in $id.');
        }
        return type;
      }

      final cars = xmlLabel(row, 'vehicles', 1024).split(RegExp(r'\s+'));
      for (final car in cars) {
        if (!vehicles.contains(car)) {
          throw FormatException('Unknown pursuit vehicle "$car" in $id.');
        }
      }
      // CCS interceptions historically allow a group of twelve. Ordinary
      // site and activity responses share the standard encounter limit.
      final limit = id == 'ccs' ? 12 : ENCMAX;
      final low = xmlInt(row, 'min', 1, limit, or: 1);
      groups[id] = Pursuit._(
        actor('type'),
        row.getAttribute('gangUnits') == null ? null : actor('gangUnits'),
        row.getAttribute('deathSquads') == null ? null : actor('deathSquads'),
        cars,
        xmlBool(row, 'surrender', or: false),
        xmlInt(row, 'riders', 1, 12, or: 4),
        low,
        xmlInt(row, 'max', low, limit, or: limit),
        xmlInt(row, 'divisor', 1, 10000, or: 5),
        limit,
        row.getAttribute('fleet') == null ? defaults : _readFleet(row),
      );
    }
    return PursuitTable._(groups);
  }
}
