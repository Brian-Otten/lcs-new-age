import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/newencounter.dart';
import 'package:lcs_new_age/sitemode/siege_units.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  setUp(() {
    final old = gameState;
    addTearDown(() {
      PreparedGameData.fromMods([]).publish();
      gameState = old;
    });
    gameState = GameState();
    reseedRNG(seed: 221);
    makeWorld();
    home = sites.firstWhere((s) => s.type == SiteType.warehouse);
    activeSite = home;
    home.siege.activeSiegeType = SiegeType.police;
    laws[Law.policeReform] = DeepAlignment.moderate;
  });

  test(
    'raid planning responds to the configured interval, collectible bills and timer',
    () async {
      home.controller = SiteController.lcs;
      home.siege.activeSiegeType = SiegeType.none;
      home.heat = 1000;
      pool.add(
        Creature()
          ..location = home
          ..align = Alignment.liberal
          ..medicalBills = 200,
      );
      laws[Law.healthcare] = laws[Law.gunControl] = DeepAlignment.conservative;
      gameState.rules
        ..[Rule.policeRaidDays] = 0
        ..[Rule.enemyCcsDays] = 0
        ..[Rule.collectorDays] = 1
        ..[Rule.medicalDebtThreshold] = 150
        ..[Rule.raidDelay] = 1
        ..[Rule.raidWarning] = 0;
      ledger.forceSetFunds(149);
      await siegeCheck();
      expect(home.siege.timeUntilCops, -1);
      expect(home.siege.timeuntilmedical, -1);
      ledger.forceSetFunds(150);
      gameState.rules
        ..[Rule.policeRaidDays] = 1
        ..[Rule.policeDelay] = 1;
      await siegeCheck();
      expect(home.siege.timeUntilCops, 1);
      expect(home.siege.timeuntilmedical, 1);
    },
  );

  PreparedGameData prepare(String units) => PreparedGameData.fromMods([
    XmlMod.parse('defense.xml', '<siegeUnits>$units</siegeUnits>'),
  ]);

  test(
    'stock groups respond to laws and escalation at the time of the encounter',
    () async {
      for (final (level, expected) in [
        (SiegeEscalation.police, CreatureTypeIds.swat),
        (SiegeEscalation.nationalGuard, CreatureTypeIds.soldier),
        (SiegeEscalation.tanks, CreatureTypeIds.soldier),
        (SiegeEscalation.bombers, CreatureTypeIds.seal),
      ]) {
        encounter.clear();
        home.siege.escalationState = level;
        expect(await addsiegeencounter(SIEGEFLAG_UNIT), isTrue);
        expect(encounter.length, inInclusiveRange(4, 6));
        expect(encounter.map((p) => p.typeId), everyElement(expected));
      }
      home.siege.escalationState = SiegeEscalation.police;
      laws[Law.policeReform] = laws[Law.deathPenalty] =
          DeepAlignment.archConservative;
      encounter.clear();
      await addsiegeencounter(SIEGEFLAG_UNIT);
      expect(
        encounter.map((p) => p.typeId),
        everyElement(CreatureTypeIds.deathSquad),
      );
      home.siege.activeSiegeType = SiegeType.medicalDebtCollectors;
      encounter.clear();
      await addsiegeencounter(SIEGEFLAG_UNIT);
      for (final person in encounter) {
        expect(person.align, Alignment.conservative);
        expect(person.weapon.type.idName, 'WEAPON_AR15');
      }
    },
  );

  test(
    'custom leader, group size, variant, damaged units and free slots are enforced',
    () async {
      prepare(
        '''<unit idname="siege.police" min="3" max="3" first="CREATURE_AGENT"
                  variant="hostileGang"><spawn type="CREATURE_OFFICEWORKER"/></unit>''',
      ).publish();
      gameState.rules
        ..[Rule.siegeGroupSize] = 200
        ..[Rule.siegeWounds] = 1
        ..[Rule.siegeBleeding] = 3;
      expect(await addsiegeencounter(SIEGEFLAG_UNIT_DAMAGED), isTrue);
      expect(encounter, hasLength(6));
      expect(encounter.first.typeId, CreatureTypeIds.agent);
      expect(
        encounter.skip(1).map((e) => e.typeId),
        everyElement(CreatureTypeIds.officeWorker),
      );
      for (final e in encounter) {
        expect(e.align, Alignment.conservative);
        expect(e.body.parts.where((part) => part.bleeding == 3), hasLength(1));
      }
      expect(await addsiegeencounter(SIEGEFLAG_UNIT), isFalse);
      expect(encounter, hasLength(6));
      gameState.rules[Rule.heavySize] = 200;
      expect(await addsiegeencounter(SIEGEFLAG_HEAVYUNIT), isTrue);
      expect(encounter, hasLength(8));
      expect(encounter.last.typeId, CreatureTypeIds.tank);
    },
  );

  test(
    'standalone sites use their own pool and support first-only spawns',
    () async {
      home.siege.activeSiegeType = SiegeType.none;
      prepare(
        '''<unit idname="site.warehouse" min="2" max="2" first="CREATURE_COP">
      <spawn type="CREATURE_SWAT"/>
    </unit>''',
      ).publish();
      await addsiegeencounter(SIEGEFLAG_UNIT);
      await addsiegeencounter(SIEGEFLAG_UNIT);
      expect(encounter.map((e) => e.typeId), [
        CreatureTypeIds.cop,
        ...List.filled(3, CreatureTypeIds.swat),
      ]);
    },
  );

  test(
    'sorties keep the original armored vanguard and reserve space for bystanders',
    () {
      for (final (escalation, count, tanks) in [
        (SiegeEscalation.police, 10, 0),
        (SiegeEscalation.nationalGuard, 10, 0),
        (SiegeEscalation.tanks, 11, 1),
        (SiegeEscalation.bombers, 11, 3),
      ]) {
        home.siege.escalationState = escalation;
        prepareSortie(home);
        expect(encounter, hasLength(count));
        expect(
          encounter.where((e) => e.typeId == CreatureTypeIds.tank),
          hasLength(tanks),
        );
      }
      final camp = sites.firstWhere(
        (s) => s.type == SiteType.homelessEncampment,
      );
      camp.siege.activeSiegeType = SiegeType.police;
      prepareSortie(camp);
      expect(
        encounter.take(6).map((p) => p.typeId),
        everyElement(CreatureTypeIds.cop),
      );
      expect(encounter.length, inInclusiveRange(7, ENCMAX));
      expect(
        encounter.skip(6).map((p) => p.align),
        everyElement(Alignment.liberal),
      );
      PreparedGameData.fromMods([
        XmlMod.parse('sweep.xml', '''
      <mod id="camp">
        <siegeUnits><unit idname="sortie.sweep" mode="merge" min="8" max="8"/></siegeUnits>
        <encounters><pool idname="homelessEncampment" min="10" max="10">
          <spawn type="CREATURE_OFFICEWORKER" weight="1"/>
        </pool></encounters>
      </mod>'''),
      ]).publish();
      prepareSortie(camp);
      expect(encounter, hasLength(ENCMAX));
      expect(
        encounter.skip(8).map((e) => e.align),
        everyElement(Alignment.liberal),
      );
    },
  );

  test('invalid references, empty pools and uncovered states fail before publish', () {
    final before = siegeUnits;
    for (final data in [
      '<unit idname="siege.cia" mode="merge" variant="missing"/>',
      '<unit idname="site.bogus"><spawn type="CREATURE_COP"/></unit>',
      '<unit idname="heavy" min="11" max="11"><spawn type="CREATURE_COP"/></unit>',
      '<unit idname="siege.cia"><spawn type="CREATURE_COP" when="ccs"/></unit>',
      '<unit idname="siege.cia"><spawn type="CREATURE_COP" when="police tanks"/></unit>',
      '<unit idname="siege.cia"><spawn type="CREATURE_NOT_HERE"/></unit>',
      '<unit idname="siege.cia"><spawn type="CREATURE_COP" when="foobar"/></unit>',
      '<unit idname="siege.cia" firstOneIn="2"><spawn type="CREATURE_COP"/></unit>',
      '<unit idname="sortie.sweep"/>',
    ]) {
      expect(() => prepare(data), throwsFormatException, reason: data);
      expect(siegeUnits, same(before));
    }
  });
}
