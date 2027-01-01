import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/creature_type_xml.dart';
import 'package:lcs_new_age/creature/creature_variants.dart';
import 'package:lcs_new_age/creature/encounter_background.dart';
import 'package:lcs_new_age/creature/juice_ranks.dart';
import 'package:lcs_new_age/daily/activities/courses.dart';
import 'package:lcs_new_age/daily/activities/fundraising_rules.dart';
import 'package:lcs_new_age/daily/activities/recruiting.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/items/ammo_type.dart';
import 'package:lcs_new_age/items/ammo_type_xml.dart';
import 'package:lcs_new_age/items/armor_upgrade.dart';
import 'package:lcs_new_age/items/armor_upgrade_xml.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/items/clothing_type_xml.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/items/flag_type_xml.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/loot_type_xml.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/items/weapon_type_xml.dart';
import 'package:lcs_new_age/justice/criminal_code.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site_profile.dart';
import 'package:lcs_new_age/location/world_layout.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/modding/xml_validation.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/newspaper/news_weights.dart';
import 'package:lcs_new_age/newspaper/site_news.dart';
import 'package:lcs_new_age/politics/world_conditions.dart';
import 'package:lcs_new_age/sitemode/disguise_rules.dart';
import 'package:lcs_new_age/sitemode/encounter_tables.dart';
import 'package:lcs_new_age/sitemode/patient_visits.dart';
import 'package:lcs_new_age/sitemode/pursuit_table.dart';
import 'package:lcs_new_age/sitemode/security_posts.dart';
import 'package:lcs_new_age/sitemode/shop.dart';
import 'package:lcs_new_age/sitemode/shop_xml.dart';
import 'package:lcs_new_age/sitemode/siege_units.dart';
import 'package:lcs_new_age/sitemode/site_loot.dart';
import 'package:lcs_new_age/sitemode/site_rewards.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_tabscript.dart';
import 'package:lcs_new_age/sitemode/xml_maps.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:lcs_new_age/title_screen/campaign_scenarios.dart';
import 'package:lcs_new_age/title_screen/origins.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';
import 'package:lcs_new_age/vehicles/vehicle_type_xml.dart';
import 'package:xml/xml.dart';

void loadingFeedback(String fileName) {
  erase();
  mvaddstr(8, 2, "Loading Liberal Crime Squad...");
  mvaddstr(10, 2, "File: $fileName");
  refresh();
}

const _content = [
  'clothing',
  'armor_upgrades',
  'loot',
  'flags',
  'creatures',
  'weapons',
  'ammo',
  'vehicles',
  'oubliette',
  'deptstore',
  'armsdealer',
  'pawnshop',
  'encounters',
  'site_loot',
  'origins',
  'sites',
  'world',
  'variants',
  'backgrounds',
  'world_conditions',
  'gameplay',
  'scenarios',
  'courses',
  'residents',
  'patient_visits',
  'security_posts',
  'site_rewards',
  'pursuits',
  'crimes',
  'disguises',
  'siege_units',
  'fundraising',
];
const _rules = {
  'economy': 'economy',
  'juice_ranks': 'juiceRanks',
  'site_news': 'siteNews',
  'news_weights': 'newsWeights',
};

/// The authoring kit and startup must always cover the same stock tables.
List<String> get xmlSourceFiles => [
  for (final name in [..._content, ..._rules.keys]) 'assets/xml/$name.xml',
];

Future<XmlCatalog> _readRules(Future<String> Function(String) read) async {
  final records = <XmlKey, XmlElement>{};
  for (final entry in _rules.entries) {
    final path = 'assets/xml/${entry.key}.xml';
    loadingFeedback('${entry.key}.xml');
    try {
      final root = XmlDocument.parse(
        await read(path),
      ).childElements.singleOrNull;
      if (root == null || root.localName != entry.value) {
        throw FormatException('Expected <${entry.value}>');
      }
      final rows = <XmlKey, XmlElement>{};
      readTable(rows, root);
      records.addAll(rows);
    } on FormatException catch (error) {
      debugPrint('Ignoring invalid $path: $error');
    } on FlutterError catch (error) {
      debugPrint('Could not load $path: $error');
    }
  }
  return XmlCatalog(records);
}

class _RuleTables {
  _RuleTables(XmlCatalog catalog, Set<String> strict) {
    T parse<T>(
      String table,
      T Function(String, void Function(String)) read,
      T fallback,
    ) {
      void warn(String message) {
        if (strict.contains(table)) throw FormatException(message);
        debugPrint(message);
      }

      if (catalog.rows(table).isEmpty) return fallback;
      try {
        return read(catalog.serialize(table), warn);
      } on FormatException catch (error) {
        if (strict.contains(table)) rethrow;
        debugPrint('Ignoring invalid $table: $error');
        return fallback;
      }
    }

    prices = parse(
      'economy',
      (s, w) => Economy.fromXml(s, warn: w),
      const Economy(),
    );
    ranks = parse(
      'juiceRanks',
      (s, w) => JuiceRanks.fromXml(s),
      JuiceRanks.standard,
    );
    coverage = parse(
      'siteNews',
      (s, w) => parseSiteNews(s, warn: w),
      standardSiteNews,
    );
    weights = parse(
      'newsWeights',
      (s, w) => parseNewsWeights(s, warn: w),
      const <Drama, NewsWeight>{},
    );
  }

  late final Economy prices;
  late final JuiceRanks ranks;
  late final Map<SiteType, SiteNews> coverage;
  late final Map<Drama, NewsWeight> weights;

  void publish() {
    economy = prices;
    juiceRanks = ranks;
    siteNews = coverage;
    newsWeights = weights;
  }
}

Future<void> loadRuleTables(Future<String> Function(String) read) async {
  _RuleTables(await _readRules(read), const {}).publish();
}

late XmlCatalog bundledXml;
late Set<String> bundledFlagAssets;
late Set<String> bundledMaps;

/// The catalog is parsed once per launch. No file reads, live mutations or
/// input prompts are needed to try an alternative combination of mods.
Future<void> loadXmlData() async {
  loadingFeedback("sitemaps.txt");
  oldMapMode = !(await readConfigFile("assets/maps/sitemaps.txt"));
  final catalog = await _readRules(rootBundle.loadString);
  for (final file in _content) {
    loadingFeedback('$file.xml');
    final source = await rootBundle.loadString('assets/xml/$file.xml');
    readTable(catalog.records, XmlDocument.parse(source).rootElement);
  }
  final assets = (await AssetManifest.loadFromAssetBundle(
    rootBundle,
  )).listAssets().toSet();
  bundledFlagAssets = assets
      .where((p) => p.startsWith('assets/flags/'))
      .toSet();
  bundledMaps = mapAssetNames(assets);
  bundledXml = catalog;
  PreparedGameData.fromMods(const []).publish();
}

/// Parse against fresh registries. The active maps are untouched until the
/// complete candidate has passed validation and the user's choices are stored.
class PreparedGameData {
  PreparedGameData._(this._rules);

  factory PreparedGameData.fromMods(Iterable<XmlMod> packs) {
    final changed = <String>{};
    for (final pack in packs) {
      validateModFields(pack);
      changed.addAll(pack.records.keys.map((k) => k.table));
    }
    final catalog = bundledXml.apply(packs);
    final data = PreparedGameData._(_RuleTables(catalog, changed));
    final clothing = catalog.rows('clothes');
    for (final entry in catalog.records.entries) {
      final id = entry.key.id;
      final row = entry.value;
      switch (entry.key.table) {
        case 'clothes':
          final type = ClothingType(id, register: false);
          parseClothingType(type, row, definitions: clothing);
          data.clothes[id] = type;
        case 'armorupgrades':
          final type = ArmorUpgrade(id, register: false);
          parseArmorUpgrade(type, row);
          data.armor[id] = type;
        case 'loot':
          final type = LootType(id, register: false);
          parseLootType(type, row);
          data.loot[id] = type;
        case 'flags':
          final type = FlagType(id, register: false);
          parseFlagType(type, row);
          data.flags[id] = type;
        case 'creatures':
          final type = CreatureType(id, register: false);
          parseCreatureType(type, row);
          data.creatures[id] = type;
        case 'weapons':
          final type = WeaponType(id, register: false);
          parseWeaponType(type, row);
          data.weapons[id] = type;
        case 'ammos':
          final type = AmmoType(id, register: false);
          parseAmmoType(type, row);
          data.ammo[id] = type;
        case 'vehicles':
          final type = VehicleType(id, register: false);
          parseVehicleType(type, row);
          data.vehicles[id] = type;
        case 'shop':
          final type = Shop(id, register: false);
          parseShop(type, row);
          data.shops[id] = type;
      }
    }
    for (final table in [
      data.clothes,
      data.loot,
      data.flags,
      data.weapons,
      data.ammo,
    ]) {
      for (final entry in table.entries) {
        if (data.items.containsKey(entry.key)) {
          throw FormatException(
            'Item ID ${entry.key} is used by more than one type.',
          );
        }
        data.items[entry.key] = entry.value;
      }
    }
    data.jobs = Fundraiser.read(catalog.rows('fundraising'));
    data.dressCodes = DisguiseTable.read(
      catalog.rows('disguises'),
      data.clothes,
    );
    data.penalties = CriminalCode.read(catalog.rows('crimes'));
    data.pursuitTable = PursuitTable.read(
      catalog.rows('pursuits'),
      data.creatures.keys.toSet(),
      data.vehicles.keys.toSet(),
    );
    data.caches = SiteRewards.read(
      catalog.rows('siteRewards'),
      data.items.keys.toSet(),
      data.weapons.keys.toSet(),
    );
    data.checkpoints = SecurityPosts.read(
      catalog.rows('securityPosts'),
      data.creatures.keys.toSet(),
    );
    final visits = PatientVisit.read(catalog.rows('patientVisits'));
    data.personalities = Residents.read(catalog.rows('residents'), visits);
    data.curriculum = readCourses(catalog.rows('courses'));
    data.encounterTables = EncounterTables.read(
      catalog.rows('encounters'),
      data.creatures.keys.toSet(),
    );
    data.drops = SiteLoot.read(
      catalog.rows('siteLoot'),
      data.items.keys.toSet(),
    );
    data.origins = OriginReader({
      'creatures': data.creatures.keys.toSet(),
      'weapons': data.weapons.keys.toSet(),
      'items': data.items.keys.toSet(),
      'clothes': data.clothes.keys.toSet(),
      'vehicles': data.vehicles.keys.toSet(),
      'armorupgrades': data.armor.keys.toSet(),
    }).read(catalog.rows('origins'));
    data.maps = {
      for (final entry in catalog.rows('maps').entries)
        entry.key: XmlSiteMap.read(entry.value),
    };
    data.profiles = readSiteProfiles(catalog.rows('sites'), {
      ...bundledMaps,
      ...data.maps.keys,
    });
    data.layout = readWorld(catalog.rows('world'), data.profiles);
    data.conditions = readWorldConditions(catalog.rows('worldConditions'));
    data.backgrounds = EncounterBackground.read(
      catalog.rows('backgrounds'),
      data.creatures.keys.toSet(),
    );
    final reader = VariantReader(
      data.weapons.keys.toSet(),
      data.clothes.keys.toSet(),
      data.armor.keys.toSet(),
    );
    data.variants = reader.read(catalog.rows('variants'));
    for (final id in reader.naturalWeapons.values) {
      final weapon = data.weapons[id]!;
      if (weapon.usesAmmo || weapon.thrown || weapon.attacks.isEmpty ||
          weapon.attacks.any((a) => a.socialDamage || a.attackDescription.isEmpty)) {
        throw FormatException('Invalid natural weapon: $id.');
      }
    }
    data.naturalWeapons = Map.unmodifiable(reader.naturalWeapons);
    data.units = SiegeUnits.read(
      catalog.rows('siegeUnits'),
      data.creatures.keys.toSet(),
      data.variants,
    );
    for (final c in data.creatures.values) {
      if (c.variant != null && !data.variants.containsKey(c.variant)) {
        throw FormatException('Unknown variant "${c.variant}" on ${c.id}.');
      }
    }
    data.modList = packs.map((pack) => pack.id).join('+');
    data.scenarios =
        readScenarios(catalog.rows('gameplay'), catalog.rows('scenarios'), (
          supplies: data.items.values
              .where(CampaignPreset.canSupply)
              .map((i) => i.idName)
              .toSet(),
          vehicles: data.vehicles.keys.toSet(),
          questions: data.origins,
          homes: {
            for (final city in data.layout.values)
              city.id: city.districts
                  .expand((d) => d.sites)
                  .where((t) => data.profiles[t]!.startingBase)
                  .toSet(),
          },
        ));
    if (packs.isNotEmpty) data._validateLinks();
    return data;
  }

  final _RuleTables _rules;
  final clothes = <String, ClothingType>{};
  final armor = <String, ArmorUpgrade>{};
  final loot = <String, LootType>{};
  final flags = <String, FlagType>{};
  final creatures = <String, CreatureType>{};
  final weapons = <String, WeaponType>{};
  final ammo = <String, AmmoType>{};
  final vehicles = <String, VehicleType>{};
  final shops = <String, Shop>{};
  final items = <String, ItemType>{};
  late final EncounterTables encounterTables;
  late final SiteLoot drops;
  late final Map<String, OriginQuestion> origins;
  late final Map<SiteType, SiteProfile> profiles;
  late final Map<String, CityPlan> layout;
  late final Map<String, XmlSiteMap> maps;
  late final WorldConditions conditions;
  late final Map<String, EncounterBackground> backgrounds;
  late final Map<BodyType, String> naturalWeapons;
  late final Map<String, CreatureEffect> variants;
  late final Map<String, CampaignScenario> scenarios;
  late final String modList;
  late final Map<ActivityType, Fundraiser> jobs;
  late final SiegeUnits units;
  late final DisguiseTable dressCodes;
  late final CriminalCode penalties;
  late final PursuitTable pursuitTable;
  late final Map<RewardSite, SiteRewards> caches;
  late final SecurityPosts checkpoints;
  late final Residents personalities;
  late final Curriculum curriculum;

  void _validateLinks() {
    void require(String owner, String target, Map<String, Object> table) {
      if (!table.containsKey(target)) {
        throw FormatException(
          '$owner refers to missing or incompatible "$target".',
        );
      }
    }

    for (final c in creatures.values) {
      for (final w in c.weaponTypeIds) {
        if (w.isNotEmpty && w != 'CIVILIAN') require(c.id, w, weapons);
      }
      for (final a in c.armorTypeIds) {
        if (a.isNotEmpty) require(c.id, a, clothes);
      }
    }
    for (final c in clothes.values) {
      if (c.intrinsicArmorId != null) {
        require(c.idName, c.intrinsicArmorId!, armor);
      }
      for (final a in c.allowedArmorIds) {
        require(c.idName, a, armor);
      }
      for (final w in c.weaponsPermittedIds) {
        require(c.idName, w, weapons);
      }
    }
    for (final f in flags.values) {
      if (!bundledFlagAssets.contains(f.assetPath)) {
        throw FormatException(
          '${f.idName} needs a bundled flag image, got "${f.asset}".',
        );
      }
    }
    for (final w in weapons.values) {
      if (w.attacks.isEmpty) {
        throw FormatException('${w.idName} needs at least one attack.');
      }
      for (final cartridge in w.acceptableCartridge) {
        if (!ammo.values.any((a) => a.cartridge == cartridge)) {
          throw FormatException('${w.idName} needs ammo for $cartridge.');
        }
      }
    }
    for (final a in ammo.values) {
      if (a.cartridge.isEmpty) {
        throw FormatException('${a.idName} needs a cartridge.');
      }
    }
    for (final v in vehicles.values) {
      if (v.colors.isEmpty) {
        throw FormatException('${v.idName} needs at least one color.');
      }
    }
    void checkShop(String name, Shop shop) {
      for (final item in shop.items) {
        final table = switch (item.itemClass) {
          'WEAPON' => weapons,
          'AMMO' || 'CLIP' => ammo,
          'ARMOR' => clothes,
          'LOOT' => loot,
          _ => throw FormatException('Unknown item class in $name.'),
        };
        require(name, item.itemId, table);
      }
      for (final dept in shop.departments) {
        checkShop(name, dept);
      }
    }

    shops.forEach(checkShop);
  }

  void publish() {
    void replace<T>(Map<String, T> live, Map<String, T> next) {
      live
        ..clear()
        ..addAll(next);
    }

    // Money is registered lazily in Dart. Preserve its identity after reload.
    final cash = lootTypes[Money.typeId];
    replace(clothingTypes, clothes);
    replace(armorUpgrades, armor);
    replace(lootTypes, loot);
    replace(flagTypes, flags);
    replace(creatureTypes, creatures);
    clearRecruitmentCache();
    fundraisers = jobs;
    siegeUnits = units;
    disguises = dressCodes;
    criminalCode = penalties;
    pursuits = pursuitTable;
    siteRewards = caches;
    securityPosts = checkpoints;
    residents = personalities;
    courses = curriculum;
    replace(weaponTypes, weapons);
    replace(ammoTypes, ammo);
    replace(vehicleTypes, vehicles);
    replace(shopTypes, shops);
    replace(itemTypes, items);
    if (cash != null) {
      lootTypes[Money.typeId] = cash;
      itemTypes[Money.typeId] = cash;
    }
    _rules.publish();
    encounters = encounterTables;
    siteLoot = drops;
    originQuestions = origins;
    siteProfiles = profiles;
    worldCities = layout;
    xmlSiteMaps = maps;
    worldConditions = conditions;
    encounterBackgrounds = backgrounds;
    naturalWeaponIds = naturalWeapons;
    creatureVariants = variants;
    campaignScenarios = scenarios;
    campaignModList = modList;
  }
}
