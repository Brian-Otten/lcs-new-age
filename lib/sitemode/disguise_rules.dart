import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:xml/xml.dart';

late DisguiseTable disguises;

enum DisguiseQuality {
  inconspicuous,
  unusual,
  disturbing,
  authorityFigure,
  trespassing,
  alarming,
  hidden;

  bool get lowQuality => switch (this) {
    unusual || disturbing || trespassing || alarming => true,
    _ => false,
  };

  int get penalty => switch (this) {
    hidden || inconspicuous => 0,
    authorityFigure => -gameState.rules[Rule.authorityPenalty],
    unusual => -gameState.rules[Rule.unusualPenalty],
    disturbing => -gameState.rules[Rule.disturbingPenalty],
    trespassing => -gameState.rules[Rule.trespassPenalty],
    alarming => -gameState.rules[Rule.alarmingPenalty],
  };
}

DisguiseQuality disguiseQuality(Creature cr) => disguises.quality(cr);
bool disguisesite(SiteType type) => disguises.isPrivate(type);

enum _Condition {
  restricted,
  security,
  fire,
  lcs,
  ccs,
  police,
  nineteenEightyFourRule,
  deathSquads,
  indecent,
  unequipped;

  bool check(Creature cr) => switch (this) {
    restricted => currentTile.restricted,
    security => activeSite?.hasHighSecurity ?? false,
    fire => siteOnFire,
    lcs => activeSite?.controller == SiteController.lcs,
    ccs => activeSite?.controller == SiteController.ccs,
    police => activeSite?.siege.escalationState == SiegeEscalation.police,
    nineteenEightyFourRule => nineteenEightyFour,
    deathSquads => deathSquadsActive,
    indecent => cr.indecent,
    unequipped => cr.equippedClothing == null,
  };
}

class _Match {
  _Match(
    this.clothes,
    this.except,
    this.cultures,
    this.conditions, {
    this.quality,
    this.tag,
  });
  final Set<String> clothes, except, cultures;
  final Map<_Condition, bool> conditions;
  final DisguiseQuality? quality;
  final String? tag;

  bool accepts(Creature cr, ClothingType type, Iterable<String> labels) {
    if (except.contains(type.idName)) return false;
    if ((clothes.isNotEmpty || cultures.isNotEmpty) &&
        !clothes.contains(type.idName) &&
        !labels.any(cultures.contains)) {
      return false;
    }
    for (final entry in conditions.entries) {
      if (entry.key.check(cr) != entry.value) return false;
    }
    return true;
  }

  static _Match read(
    XmlElement e,
    Map<String, ClothingType> clothes,
    bool trait,
  ) {
    final expected = trait ? 'tag' : 'match';
    if (e.localName != expected || e.childElements.isNotEmpty) {
      throw FormatException('Expected a single <$expected> in the dress code.');
    }
    checkAttributes(e, {
      'when',
      'clothes',
      'cultures',
      'except',
      if (trait) 'add' else 'quality',
    });
    checkContainer(e);
    Set<String> ids(String key) {
      if (e.getAttribute(key) == null) return {};
      final tokens = xmlLabel(e, key, 4096).split(RegExp(r'\s+')).toSet();
      for (final id in tokens) {
        if (!clothes.containsKey(id)) {
          throw FormatException('Unknown clothing "$id" in a dress code.');
        }
      }
      return tokens;
    }

    final when = <_Condition, bool>{};
    if (e.getAttribute('when') != null) {
      for (var token in xmlLabel(e, 'when', 256).split(RegExp(r'\s+'))) {
        final positive = !token.startsWith('!');
        if (!positive) token = token.substring(1);
        final condition = token == 'nineteenEightyFour'
            ? _Condition.nineteenEightyFourRule
            : _Condition.values.asNameMap()[token];
        if (condition == null || when.containsKey(condition)) {
          throw FormatException(
            'Unknown or repeated dress condition "$token".',
          );
        }
        when[condition] = positive;
      }
    }
    final labels = e.getAttribute('cultures') != null
        ? xmlLabel(e, 'cultures', 1024).split('|').map((s) => s.trim()).toSet()
        : <String>{};
    if (labels.contains('')) {
      throw const FormatException('Empty culture in dress code.');
    }
    final quality = DisguiseQuality.values
        .asNameMap()[e.getAttribute('quality')];
    if (!trait && (quality == null || quality == DisguiseQuality.hidden)) {
      throw const FormatException(
        'Expected a visible disguise quality in <match>.',
      );
    }
    return _Match(
      ids('clothes'),
      ids('except'),
      labels,
      when,
      quality: quality,
      tag: trait ? xmlLabel(e, 'add', 64) : null,
    );
  }
}

typedef _Code = ({bool private, bool alarm, List<_Match> rules, int depth});

/// Code tables are compiled as one unit. None of the live registries or
/// equipment are modified by validation or by a temporary culture tag.
class DisguiseTable {
  DisguiseTable._(this._codes);
  final Map<String, _Code> _codes;

  static DisguiseTable read(
    Map<String, XmlElement> rows,
    Map<String, ClothingType> clothes,
  ) {
    final codes = <String, _Code>{};
    final active = <String>{};
    final ids = {
      'traits',
      'default',
      'exceptions',
      'overrides',
      for (final type in SiteType.values) type.xmlId,
      for (final type in SiegeType.values)
        if (type != SiegeType.none) 'siege.${type.name}',
    };
    _Code build(String id) {
      if (codes[id] case final code?) return code;
      if (!active.add(id) || active.length > 8) {
        throw FormatException('Cyclic or too deeply nested dress code "$id".');
      }
      final row = rows[id];
      if (row == null || (!ids.contains(id) && !id.startsWith('template.'))) {
        throw FormatException('Missing or unknown dress code "$id".');
      }
      final trait = id == 'traits';
      checkContainer(row);
      checkAttributes(
        row,
        trait ? const {'idname'} : const {'idname', 'base', 'private', 'alarm'},
      );
      final baseId = row.getAttribute('base');
      if (baseId == 'traits') {
        throw const FormatException('Cannot inherit traits as a dress code.');
      }
      final base = baseId == null ? null : build(baseId);
      final depth = (base?.depth ?? 0) + 1;
      final rules = <_Match>[...?base?.rules];
      for (final match in row.childElements) {
        rules.add(_Match.read(match, clothes, trait));
        if (rules.length > 128) {
          throw FormatException('Too many rules in dress code "$id".');
        }
      }
      if (depth > 8) {
        throw FormatException('Too many bases in dress code "$id".');
      }
      active.remove(id);
      return codes[id] = (
        private: xmlBool(row, 'private', or: base?.private ?? false),
        alarm: xmlBool(row, 'alarm', or: base?.alarm ?? false),
        rules: rules,
        depth: depth,
      );
    }

    for (final id in {...ids, ...rows.keys}) {
      build(id);
    }
    return DisguiseTable._(codes);
  }

  bool isPrivate(SiteType site) => _codes[site.xmlId]!.private;
  bool immediateAlarm(SiteType site) => _codes[site.xmlId]!.alarm;

  DisguiseQuality quality(Creature cr) {
    final outfit = cr.clothing;
    final type = outfit.type;
    if (!type.allowVisibleArmor &&
        outfit.armor?.visible == true &&
        outfit.armor?.idName != type.intrinsicArmorId) {
      return DisguiseQuality.alarming;
    }
    Iterable<String> labels = type.culture;
    for (final trait in _codes['traits']!.rules) {
      if (trait.accepts(cr, type, labels)) labels = {...labels, trait.tag!};
    }
    var result = DisguiseQuality.trespassing;
    void apply(String id) {
      for (final rule in _codes[id]!.rules) {
        if (rule.accepts(cr, type, labels)) result = rule.quality!;
      }
    }

    if (activeSiteUnderSiege) {
      apply('siege.${activeSite!.siege.activeSiegeType.name}');
    } else {
      apply('default');
      apply((activeSite?.type ?? SiteType.downtown).xmlId);
    }
    apply('overrides');
    if (result == DisguiseQuality.trespassing) apply('exceptions');

    final wear = outfit.quality + (outfit.damaged ? 1 : 0);
    final ordinary =
        result == DisguiseQuality.inconspicuous ||
        result == DisguiseQuality.authorityFigure;
    if (wear > type.qualityLevels) {
      if (ordinary || result == DisguiseQuality.unusual) {
        return DisguiseQuality.disturbing;
      }
    } else if (ordinary &&
        (wear - 1) * 100 >
            type.qualityLevels * gameState.rules[Rule.poorWearPercent]) {
      return DisguiseQuality.unusual;
    }
    return result;
  }
}
