import 'dart:convert';

import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_rules.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/world_layout.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/title_screen/origins.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StartingMaps {
  normal('No extra maps'),
  district('Home district'),
  city('Home city'),
  world('All cities');

  const StartingMaps(this.label);
  final String label;
}

/// Used while validating XML before the candidate's registries go live.
typedef PresetDefinitions = ({
  Set<String> supplies,
  Set<String> vehicles,
  Map<String, OriginQuestion> questions,
  Map<String, Set<SiteType>> homes,
});

/// A scenario is a frozen starting point. Each selection gets a fresh draft.
class CampaignScenario {
  const CampaignScenario(this.name, this.description, this.source);
  final String name, description, source;

  CampaignPreset create() => CampaignPreset.decode(source);
}

Map<String, CampaignScenario> campaignScenarios = const {};
String campaignModList = '';

/// The starting overrides are applied once, then the world itself and its
/// ongoing GameRules are persisted in the normal campaign save.
class CampaignPreset {
  CampaignPreset();

  factory CampaignPreset.decode(String source) =>
      CampaignPreset.fromData(jsonDecode(source));

  factory CampaignPreset.fromData(
    Object? data, {
    PresetDefinitions? definitions,
  }) {
    if (data is! Map<String, dynamic> ||
        data['format'] != 1 ||
        data['rules'] is! Map<String, dynamic>) {
      throw const FormatException('Expected a version 1 gameplay preset.');
    }
    const fields = {
      'format',
      'rules',
      'laws',
      'opinion',
      'skills',
      'supplies',
      'answers',
      'city',
      'base',
      'maps',
      'vehicle',
      'upgrades',
    };
    for (final key in data.keys) {
      if (!fields.contains(key)) throw FormatException('Unknown field $key.');
    }

    final preset = CampaignPreset();
    void read<T>(
      String field,
      Map<String, T> keys,
      void Function(T, Object?) apply,
    ) {
      if (!data.containsKey(field)) return;
      final entries = data[field];
      if (entries is! Map<String, dynamic>) {
        throw FormatException('Expected an object for $field.');
      }
      for (final entry in entries.entries) {
        if (field == 'rules' && retiredJuiceRules.contains(entry.key)) continue;
        final key = keys[entry.key];
        if (key == null) {
          throw FormatException('Unknown $field key ${entry.key}.');
        }
        apply(key, entry.value);
      }
    }

    int number(String key, Object? value, int min, int max) {
      if (value is int && value >= min && value <= max) return value;
      throw FormatException('$key must be a whole number from $min to $max.');
    }

    read('rules', Rule.values.asNameMap(), (rule, value) {
      preset.rules[rule] = number(rule.name, value, rule.min, rule.max);
    });
    read('laws', Law.values.asNameMap(), (law, value) {
      final level = DeepAlignment.values.asNameMap()[value];
      if (level == null) {
        throw FormatException('Unknown law level for ${law.name}.');
      }
      preset.laws[law] = level;
    });
    read('opinion', View.issues.asNameMap(), (issue, value) {
      preset.opinion[issue] = number(issue.name, value, 0, 100);
    });
    read('skills', Skill.values.asNameMap(), (skill, value) {
      preset.skills[skill] = number(skill.name, value, 0, maxSkill);
    });
    final supplies =
        definitions?.supplies ?? supplyTypes.map((i) => i.idName).toSet();
    read('supplies', {for (final id in supplies) id: id}, (id, value) {
      preset.supplies[id] = number(id, value, 1, maxStack);
    });
    read('answers', definitions?.questions ?? originQuestions, (question, id) {
      if (id is! String || !question.answers.any((a) => a.id == id)) {
        throw FormatException('Unknown answer for ${question.id}.');
      }
      preset.answers[question.id] = id;
    });
    if (data.containsKey('city')) {
      final id = data['city'];
      if (id is! String ||
          !(definitions?.homes.containsKey(id) ??
              worldCities.containsKey(id))) {
        throw const FormatException('Unknown starting city.');
      }
      preset.city = id;
    }
    if (data.containsKey('base')) {
      final base = SiteType.values.asNameMap()[data['base']];
      final homes = definitions?.homes;
      final choices = homes == null
          ? preset.availableBases
          : (homes[preset.city] ?? homes.values.first);
      if (base == null || !choices.contains(base)) {
        throw const FormatException('Starting base unavailable in this city.');
      }
      preset.base = base;
    }
    if (data.containsKey('maps')) {
      preset.maps =
          StartingMaps.values.asNameMap()[data['maps']] ??
          (throw const FormatException('Unknown starting maps.'));
    }
    if (data.containsKey('vehicle')) {
      final id = data['vehicle'];
      if (id is! String ||
          !(definitions?.vehicles.contains(id) ??
              vehicleTypes.containsKey(id))) {
        throw const FormatException('Unknown starting vehicle.');
      }
      preset.vehicle = id;
    }
    if (data.containsKey('upgrades')) {
      final keys = data['upgrades'];
      if (keys is! List) {
        throw const FormatException('Expected an upgrade list.');
      }
      for (final key in keys) {
        final upgrade = CompoundUpgrade.values.asNameMap()[key];
        if (upgrade == null || !preset.upgrades.add(upgrade)) {
          throw FormatException('Unknown or duplicate upgrade $key.');
        }
      }
      if (preset.upgrades.containsAll([
        CompoundUpgrade.solarPanels,
        CompoundUpgrade.aaGun,
      ])) {
        throw const FormatException('Only one rooftop upgrade fits.');
      }
    }
    return preset;
  }

  static const maxSkill = 20;
  static const maxStack = 99;
  static const _standardKey = 'newGamePreset';
  static String get _preferenceKey => campaignModList.isEmpty
      ? _standardKey
      : '$_standardKey.mods.$campaignModList';

  static bool canSupply(ItemType item) =>
      !item.isMoney && !item.idName.endsWith('_NONE');
  static Iterable<ItemType> get supplyTypes =>
      itemTypes.values.where(canSupply);

  final rules = GameRules();
  final laws = <Law, DeepAlignment>{};
  final opinion = <View, int>{};
  final skills = <Skill, int>{};
  final supplies = <String, int>{};
  final answers = <String, String>{};
  String? city;
  SiteType? base;
  String? vehicle;
  StartingMaps maps = StartingMaps.normal;
  final upgrades = <CompoundUpgrade>{};

  CityPlan get cityPlan => worldCities[city] ?? worldCities.values.first;

  Set<SiteType> get availableBases => cityPlan.districts
      .expand((d) => d.sites)
      .where((type) => type.profile.startingBase)
      .toSet();

  int get locationChanges =>
      [city, base, vehicle].whereType<Object>().length +
      (maps == StartingMaps.normal ? 0 : 1) +
      upgrades.length;

  String encode({GameRules? effectiveRules}) =>
      const JsonEncoder.withIndent('  ').convert({
        'format': 1,
        'rules': (effectiveRules ?? rules).toJson(),
        'laws': {for (final e in laws.entries) e.key.name: e.value.name},
        'opinion': {for (final e in opinion.entries) e.key.name: e.value},
        'skills': {for (final e in skills.entries) e.key.name: e.value},
        'supplies': supplies,
        if (answers.isNotEmpty) 'answers': answers,
        if (city != null) 'city': city,
        if (base != null) 'base': base!.xmlId,
        if (maps != StartingMaps.normal) 'maps': maps.name,
        if (vehicle != null) 'vehicle': vehicle,
        if (upgrades.isNotEmpty) 'upgrades': [for (final u in upgrades) u.name],
      });

  static Future<CampaignPreset> loadDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    final personal = prefs.get(_preferenceKey);
    if (personal is String) return CampaignPreset.decode(personal);
    final active = campaignScenarios['default'];
    if (active != null && active.source != CampaignPreset().encode()) {
      return active.create();
    }
    // A content-only mod can reuse ordinary preferences. Edits are saved
    // under the mod list so custom item IDs never break unmodded starts.
    final standard = prefs.get(_standardKey);
    return standard is String
        ? CampaignPreset.decode(standard)
        : CampaignPreset();
  }

  Future<bool> saveDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_preferenceKey, encode());
  }
}
