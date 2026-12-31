import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/encounter_tables.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/newencounter.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void install(String xml) {
  PreparedGameData.fromMods([XmlMod.parse('street.xml', xml)]).publish();
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final previous = gameState;
    final restricted = currentTile.restricted;
    addTearDown(() {
      currentTile.restricted = restricted;
      gameState = previous;
      PreparedGameData.fromMods([]).publish();
    });
    gameState = GameState();
    makeWorld();
    activeSite = sites.firstWhere((s) => s.type == SiteType.policeStation);
    mode = GameMode.site;
    currentTile.restricted = false;
    reseedRNG(seed: 25);
  });

  test(
    'the original tables distinguish public areas, security, alarms and political conditions',
    () {
      final tenement = encounters.plan(SiteType.tenement, false);
      expect(tenement.max, 3);
      currentTile.restricted = true;
      final restricted = encounters.plan(SiteType.tenement, false);
      expect(restricted.weights, tenement.weights);
      expect(restricted.max, 1);
      expect(
        encounters.plan(SiteType.bank, false).weights['CREATURE_SECURITYGUARD'],
        1000,
      );
      expect(
        encounters
            .plan(SiteType.bank, true)
            .weights
            .containsKey('CREATURE_SECURITYGUARD'),
        isFalse,
      );
      postAlarmTimer = 81;
      expect(
        encounters.plan(SiteType.armyBase, false).weights['CREATURE_TANK'],
        100,
      );
      activeSite!.controller = SiteController.ccs;
      expect(encounters.plan(SiteType.policeStation, false).ccsBase, isTrue);
      expect(encounters.plan(SiteType.barAndGrill, false).ccsBase, isFalse);
    },
  );

  test(
    'a new creature actually spawns, including when its XML follows the pool',
    () {
      install('''<mod id="market">
      <encounters><pool idname="publicPark" min="2" max="2">
        <spawn type="CREATURE_BUSKER" weight="3" securityWeight="7" when="public !alarm"/>
      </pool></encounters>
      <creatures><creaturetype idname="CREATURE_BUSKER">
        <type_name>Busker</type_name>
        <armor>CLOTHING_CLOTHES</armor>
        <weapon>WEAPON_GUITAR</weapon>
      </creaturetype></creatures>
    </mod>''');
      expect(encounters.plan(SiteType.publicPark, true).weights, {
        'CREATURE_BUSKER': 7,
      });
      prepareEncounter(SiteType.publicPark, false);
      expect(encounter, hasLength(2));
      expect(encounter.every((e) => e.type.id == 'CREATURE_BUSKER'), isTrue);
      siteAlarm = true;
      prepareEncounter(SiteType.publicPark, false);
      expect(encounter, isEmpty);
    },
  );

  test(
    'merge updates a weight conditionally, zero removes it, absent keys remain intact',
    () {
      install('''<encounters><pool idname="tenement" mode="merge">
     <spawn type="CREATURE_SECURITYGUARD" when="labor.liberal" weight="55"/>
     <spawn type="CREATURE_TEENAGER" weight="0"/>
    </pool></encounters>''');
      laws[Law.labor] = DeepAlignment.liberal;
      final first = encounters.plan(SiteType.tenement, true);
      expect(first.weights['CREATURE_SECURITYGUARD'], 55);
      expect(first.weights.containsKey('CREATURE_TEENAGER'), isFalse);
      expect(first.weights.length, greaterThan(8));
      laws[Law.labor] = DeepAlignment.moderate;
      expect(
        encounters
            .plan(SiteType.tenement, true)
            .weights['CREATURE_SECURITYGUARD'],
        1,
      );
    },
  );

  test(
    'site finds carry custom quantities and allow exact equipment condition',
    () {
      install('''<mod id="stock">
      <loot><loottype idname="LOOT_RECORD"><name>Record</name><stackable>true</stackable></loottype></loot>
      <siteLoot>
        <table idname="tenement" mode="merge"><drop item="LOOT_RECORD" quantity="4"/></table>
        <table idname="apartment" base="tenement"/>
        <table idname="prison"><drop item="CLOTHING_CLOTHES" damagedOneIn="1"/></table>
        <table idname="bank"><drop item="WEAPON_9MM_HANDGUN" loadedOneIn="0"/></table>
        <table idname="armyBase"><drop item="WEAPON_DESERT_EAGLE" loadedOneIn="0"/></table>
      </siteLoot>
    </mod>''');
      final records = lootItemForSite(SiteType.apartment)!;
      expect(records.typeName, 'LOOT_RECORD');
      expect(records.stackSize, 4);
      expect((lootItemForSite(SiteType.prison)! as Clothing).damaged, isTrue);
      expect((lootItemForSite(SiteType.bank)! as Weapon).ammo, 0);
      final loaded = lootItemForSite(SiteType.armyBase)! as Weapon;
      expect(loaded.ammo, loaded.type.ammoCapacity);
      expect(loaded.loadedAmmoType, isNotNull);
    },
  );

  test('malformed pools, bad references and cycles never change the active tables', () {
    final before = encounters;
    for (final source in [
      '<encounters><pool idname="bank" base="bank"/></encounters>',
      '<encounters><pool idname="typo"/></encounters>',
      '<encounters><pool idname="bank" min="5" max="2"/></encounters>',
      '<encounters><pool idname="bank"><spawn type="CREATURE_UNKNOWN" weight="2"/></pool></encounters>',
      '<encounters><pool idname="bank"><spawn type="CREATURE_TEENAGER" weight="2" when="tired"/></pool></encounters>',
      '<siteLoot><table idname="bank"><drop item="LOOT_UNKNOWN"/></table></siteLoot>',
      '<siteLoot><table idname="prison" base="bank"/><table idname="bank" base="prison"/></siteLoot>',
      '<siteLoot><table idname="bank"><drop choose="WEAPON_M4" trimByGunLaw="true"/></table></siteLoot>',
      '<siteLoot><table idname="bank"><drop quantity="0" item="WEAPON_M4"/></table></siteLoot>',
    ]) {
      expect(() => install(source), throwsFormatException, reason: source);
      expect(encounters, same(before));
    }
  });

  test('site mod example participates in actual visits', () {
    install(File('mods/street_music.xml').readAsStringSync());
    expect(
      encounters.plan(SiteType.publicPark, false).weights['CREATURE_BUSKER'],
      60,
    );
    expect(lootItemForSite(SiteType.publicPark)?.typeName, 'LOOT_FLYER');
  });
}
