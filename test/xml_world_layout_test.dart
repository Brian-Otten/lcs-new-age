import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/location/world_layout.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

PreparedGameData prepare(String source) =>
    PreparedGameData.fromMods([XmlMod.parse('city.xml', source)]);

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = gameState;
    addTearDown(() {
      gameState = old;
      PreparedGameData.fromMods([]).publish();
    });
    gameState = GameState();
    ccsState = CCSStrength.sieges;
    reseedRNG(seed: 531);
  });

  test(
    'stock XML preserves the city order, shopping district and faction bases',
    () {
      makeWorld();
      expect(cities.map((city) => city.shortName), ['SEA', 'NYC', 'LA', 'DC']);
      expect(cities.first.districts.first.sites.map((s) => s.type), [
        SiteType.departmentStore,
        SiteType.pawnShop,
        SiteType.oubliette,
        SiteType.carDealership,
      ]);
      expect(sites.where((s) => s.isSafehouse), hasLength(8));
      expect(
        sites.where((s) => s.controller == SiteController.ccs),
        hasLength(3),
      );
      expect(ccsBasesToDefeat, 3);
      expect(dameMapNameForSiteType(SiteType.bank), 'Bank');
      expect(securityable(SiteType.bank), 2);
      expect(Site(SiteType.bunker).heatProtection, 80);
      expect(Site(SiteType.homelessEncampment).heatProtection, 3);
      expect(Site(SiteType.apartment).heatProtection, 60);
    },
  );

  test(
    'a new city inherits districts by ID and uses its own hospital and base',
    () {
      final source = File('mods/rose_city.xml').readAsStringSync();
      final seed = nextRngSeed;
      reseedRNG(seed: 531);
      final id = gameState.nextCityId;
      final data = prepare(source);
      expect(nextRngSeed, seed);
      expect(gameState.nextCityId, id);
      expect(worldCities, hasLength(4));
      data.publish();
      makeWorld();
      final city = cities.last;
      expect(city.shortName, 'PDX');
      expect(city.districts, hasLength(6));
      expect(city.districts[1].name, 'Downtown Portland');
      expect(city.districts[4].area, -city.area);
      expect(city.districts.last.shortName, 'Pearl');
      expect(cities.first.districts[1].name, 'Downtown Seattle');
      expect(
        findSiteInSameCity(city, SiteType.universityHospital)!.shortName,
        'Rose City',
      );
      final cafe = findSiteInSameCity(city, SiteType.internetCafe)!;
      expect(cafe.isSafehouse && cafe.upgradable, isTrue);
      expect(cafe.shortName, 'Net Cafe');
      final warehouse = findSiteInSameCity(city, SiteType.warehouse)!;
      expect(warehouse.heatProtection, 45);
      expect(warehouse.mapped, isTrue);
      expect(ccsBasesToDefeat, 4);
      final preset = CampaignPreset.decode(
        '{"format":1,"rules":{},"city":"PDX","base":"internetCafe"}',
      );
      expect(preset.availableBases, contains(SiteType.internetCafe));
      final saved = jsonEncode(gameState.toJson());
      PreparedGameData.fromMods([]).publish();
      gameState = GameState.fromJson(jsonDecode(saved));
      expect(cities.last.shortName, 'PDX');
      expect(cities.last.districts, hasLength(6));
      expect(
        findSiteInSameCity(cities.last, SiteType.internetCafe)!.isSafehouse,
        isTrue,
      );
      expect(
        () => CampaignPreset.decode(preset.encode()),
        throwsFormatException,
      );
    },
  );

  test(
    'patching one district retains everything else and uses city IDs for hospitals',
    () {
      prepare('''<world>
      <city idname="SEA" enabled="false"/>
      <city idname="NYC"><district id="outskirts" enabled="false"/></city>
      <city idname="DC"><district id="wards" short="Districts"/></city>
    </world>''').publish();
      makeWorld();
      expect(cities.first.shortName, 'NYC');
      expect(cities.first.districts, hasLength(4));
      expect(cities.last.districts[2].name, 'Outer Wards');
      expect(cities.last.districts[2].shortName, 'Districts');
      expect(
        findSiteInSameCity(
          cities.first,
          SiteType.universityHospital,
        )!.shortName,
        'NYP Hospital',
      );
      expect(ccsBasesToDefeat, 2);
    },
  );

  test('security, deployment and recovery use the live site profile', () async {
    prepare('''<sites>
      <site idname="bank" security="1" map="Church" securityDecayOneIn="1"
            reopenOneIn="1" securityDays="19" reportsCrime="false"/>
      <site idname="bunker" ccsBase="false" frontProtection="22"/>
    </sites>''').publish();
    makeWorld();
    final bank = findSiteInSameCity(cities.first, SiteType.bank)!..closed = 1;
    expect(securityable(bank.type), 1);
    expect(dameMapNameForSiteType(bank.type), 'Church');
    expect(bank.type.profile.reportsCrime, isFalse);
    await advanceLocations();
    expect(bank.highSecurity, 19);
    await advanceLocations();
    expect(bank.highSecurity, 18);
    final bunker = sites.firstWhere((s) => s.type == SiteType.bunker);
    expect(bunker.controller, SiteController.unaligned);
    expect(bunker.heatProtection, 22);
    expect(ccsBasesToDefeat, 2);
  });

  test('unusable worlds and profile typos fail before changing the active game', () {
    final seed = nextRngSeed;
    reseedRNG(seed: 531);
    for (final source in [
      '<world><city idname="LA" enabled="false"/></world>',
      '<world><city idname="DC" enabled="false"/></world>',
      '<world><city idname="A" base="B"/><city idname="B" base="A"/></world>',
      '<world><city idname="A" base="missing"/></world>',
      '<world><city idname="SEA"><district id="downtown" sites="bank"/></city></world>',
      '<world><city idname="SEA"><district id="downtown" sites="banks"/></city></world>',
      '<world><city idname="SEA"><district id="downtown" wrong="x"/></city></world>',
      '<sites><site idname="bank" map="../Secret"/></sites>',
      '<sites><site idname="bank" protection="96"/></sites>',
      '<sites><site idname="bank" security="3"/></sites>',
      '<sites><site idname="bank" securityDecayOneIn="0"/></sites>',
      '<sites><site idname="bank" reportCrime="true"/></sites>',
      '<sites><site idname="bunker" startingBase="true"/></sites>',
      '<sites><site idname="hotel"/></sites>',
    ]) {
      expect(() => prepare(source), throwsFormatException, reason: source);
    }
    expect(worldCities, hasLength(4));
    expect(nextRngSeed, seed);
    expect(cities, isEmpty);
  });
}
