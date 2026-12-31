import 'dart:math';

import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:xml/xml.dart';

late EncounterTables encounters;

typedef EncounterPlan = ({
  Map<String, int> weights,
  int min,
  int max,
  bool ccsBase,
});

/// Conditions use the world at the time of the encounter, not at mod load.
class _Context {
  _Context(this.site, this.security);
  final SiteType site;
  final bool security;
  bool get public => mode == GameMode.site && !currentTile.restricted;
  bool get lcs => activeSite?.controller == SiteController.lcs;
  bool get ccsControlled => activeSite?.controller == SiteController.ccs;
  bool get ccsBase =>
      ccsControlled && (site != SiteType.barAndGrill || security);
  late final bool localCCS =
      ccsState.index < CCSStrength.defeated.index &&
      ccsState.index > CCSStrength.inHiding.index &&
      activeSite?.city.sites.any((s) => s.controller == SiteController.ccs) ==
          true;
}

typedef _Test = bool Function(_Context);

final _conditions = <String, _Test>{
  'public': (c) => c.public,
  'restricted': (c) => currentTile.restricted,
  'security': (c) => c.security,
  'alarm': (c) => siteAlarm,
  'guarded': (c) => c.security || siteAlarm,
  'lcs': (c) => c.lcs,
  'ccsControlled': (c) => c.ccsControlled,
  'ccs': (c) => c.ccsControlled && ccsActive,
  'ccsActive': (c) => ccsActive,
  'localCCS': (c) => c.localCCS,
  'outsideBase': (c) => !c.lcs || c.site == SiteType.homelessEncampment,
  'mutantsPossible': (c) => mutantsPossible,
  'mutantsCommon': (c) => mutantsCommon,
  'unionWorkers': (c) => unionWorkers,
  'nonUnionWorkers': (c) => nonUnionWorkers,
  'nineteenEightyFour': (c) => nineteenEightyFour,
  'deathSquadsActive': (c) => deathSquadsActive,
  'gangUnitsActive': (c) => gangUnitsActive,
  'fire': (c) => siteOnFire,
  for (final law in Law.values)
    for (final level in DeepAlignment.values)
      '${law.name}.${level.name}': (c) => laws[law] == level,
};

class _Spawn {
  _Spawn(this.id, this.weight, this.highSecurity, this.add, this.tests);
  factory _Spawn.read(XmlElement row, Set<String> creatures) {
    if (row.localName != 'spawn' ||
        row.childElements.isNotEmpty ||
        row.innerText.trim().isNotEmpty) {
      throw const FormatException('Expected an empty <spawn> in a pool.');
    }
    checkAttributes(row, const {
      'type',
      'weight',
      'securityWeight',
      'when',
      'add',
    });
    final id = row.getAttribute('type');
    if (id == null || !creatures.contains(id)) {
      throw FormatException('Unknown encounter creature "$id".');
    }
    final weight = xmlInt(row, 'weight', 0, 1000000);
    final high = xmlInt(row, 'securityWeight', 0, 1000000, or: weight);
    final add = xmlBool(row, 'add', or: false);
    final tests = <_Test>[];
    final where = row.getAttribute('when')?.trim() ?? '';
    if (where.isNotEmpty) {
      for (final token in where.split(RegExp(r'\s+'))) {
        final negative = token.startsWith('!');
        final test = _conditions[negative ? token.substring(1) : token];
        if (test == null) {
          throw FormatException('Unknown condition "$token" for $id.');
        }
        tests.add(negative ? (c) => !test(c) : test);
      }
    }
    return _Spawn(id, weight, high, add, tests);
  }
  final String id;
  final int weight;
  final int highSecurity;
  final bool add;
  final List<_Test> tests;
}

class _Pool {
  _Pool(this.base, this.rows, this.min, this.max, this.publicMax);
  final _Pool? base;
  final List<_Spawn> rows;
  final int min;
  final int? max, publicMax;

  void apply(Map<String, int> weights, _Context context) {
    base?.apply(weights, context);
    for (final row in rows) {
      if (!row.tests.every((test) => test(context))) continue;
      final n = context.security ? row.highSecurity : row.weight;
      final next = n + (row.add ? (weights[row.id] ?? 0) : 0);
      if (next == 0) {
        weights.remove(row.id);
      } else {
        weights[row.id] = next;
      }
    }
  }
}

class EncounterTables {
  EncounterTables._(this._pools);
  factory EncounterTables.read(
    Map<String, XmlElement> tables,
    Set<String> creatures,
  ) {
    final pools = <String, _Pool>{};
    final stack = <String>{};
    final supported = {
      'default',
      'alarm.default',
      'fireResponse',
      'ccsBase',
      for (final site in SiteType.values) ...[
        site.xmlId,
        'alarm.${site.xmlId}',
      ],
    };
    _Pool resolve(String id) {
      final known = pools[id];
      if (known != null) return known;
      final row = tables[id];
      if (row == null || !supported.contains(id)) {
        throw FormatException('Unknown encounter pool "$id".');
      }
      if (!stack.add(id)) {
        throw FormatException('Circular encounter pool reference to $id.');
      }
      checkAttributes(row, const {'idname', 'base', 'min', 'max', 'publicMax'});
      checkContainer(row);
      final parent = row.getAttribute('base');
      final base = parent == null ? null : resolve(parent);
      final low = xmlInt(row, 'min', 1, ENCMAX, or: base?.min ?? 1);
      int? bound(String key, int? fallback) => row.getAttribute(key) == null
          ? fallback
          : xmlInt(row, key, low, ENCMAX);
      final high = bound('max', base?.max);
      final publicMax = bound('publicMax', base?.publicMax);
      if ((high ?? ENCMAX) < low || (publicMax ?? ENCMAX) < low) {
        throw FormatException('Invalid group size in $id.');
      }
      final list = row.childElements
          .map((x) => _Spawn.read(x, creatures))
          .toList();
      stack.remove(id);
      return pools[id] = _Pool(base, list, low, high, publicMax);
    }

    for (final key in {
      ...tables.keys,
      'default',
      'alarm.default',
      'fireResponse',
      'ccsBase',
    }) {
      resolve(key);
    }
    return EncounterTables._(pools);
  }

  final Map<String, _Pool> _pools;

  EncounterPlan plan(SiteType site, bool security, {int? num}) {
    final ctx = _Context(site, security);
    final weights = <String, int>{};
    if (postAlarmTimer > 80) {
      (_pools['alarm.${site.xmlId}'] ?? _pools['alarm.default']!).apply(
        weights,
        ctx,
      );
      if (siteOnFire && !noProfanity) {
        _pools['fireResponse']!.apply(weights, ctx);
      }
    }
    final pool = ctx.ccsBase
        ? _pools['ccsBase']!
        : (_pools[site.xmlId] ?? _pools['default']!);
    pool.apply(weights, ctx);
    final limit =
        (pool.publicMax != null && ctx.public ? pool.publicMax : pool.max) ??
        max(pool.min, (num ?? 6) - 1);
    return (weights: weights, min: pool.min, max: limit, ccsBase: ctx.ccsBase);
  }
}
