import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/creature_variants.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/newencounter.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

PreparedGameData prepare(String effects) => PreparedGameData.fromMods([
  XmlMod.parse('changes.xml', '''<mod id="changes">
    <creatures>
      <creaturetype idname="VISITOR">
        <type_name>Visitor</type_name>
        <variant>visit</variant>
      </creaturetype>
    </creatures>
    <variants><variant idname="visit">$effects</variant></variants>
  </mod>'''),
]);

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = gameState;
    addTearDown(() {
      gameState = old;
      PreparedGameData.fromMods([]).publish();
    });
    gameState = GameState();
    makeWorld();
    activeSite = findSiteInSameCity(cities.first, SiteType.publicPark);
    mode = GameMode.site;
    reseedRNG(seed: 531);
  });

  test('invalid or conflicting natural weapons cannot replace the catalog', () {
    for (final id in ['MISSING', 'WEAPON_MP5', 'WEAPON_AXE']) {
      expect(
        () => prepare('<body type="dog" naturalWeapon="$id"/>'),
        throwsFormatException,
      );
    }
  });

  test('sample NPC responds to alarms on the current visit', () {
    PreparedGameData.fromMods([
      XmlMod.parse(
        'music.xml',
        File('mods/street_music.xml').readAsStringSync(),
      ),
    ]).publish();
    final musician = Creature.fromId('CREATURE_BUSKER');
    expect(musician.name, 'Park Musician');
    expect(musician.rawSkill[Skill.music], 10);
    siteAlarm = true;
    expect(Creature.fromId('CREATURE_BUSKER').name, 'Startled Musician');
  });

  test(
    'the original guard loadout changes with the law, and besiegers keep their weapon',
    () {
      for (final (law, weapon) in [
        (DeepAlignment.archConservative, 'WEAPON_MP5'),
        (DeepAlignment.moderate, 'WEAPON_9MM_HANDGUN'),
        (DeepAlignment.liberal, 'WEAPON_NIGHTSTICK'),
      ]) {
        laws[Law.gunControl] = law;
        final guard = Creature.fromId(CreatureTypeIds.securityGuard);
        expect(guard.weapon.type.idName, weapon);
        final original = guard.equippedWeapon;
        ensureIsArmed(guard);
        expect(guard.align, Alignment.conservative);
        expect(guard.equippedWeapon, same(original));
      }
    },
  );

  test(
    'conditions, named references, actions and weighted choices apply in order',
    () {
      prepare('''
      <if when="siteMode site=publicPark !alarm">
        <name text="Guest"/>
        <alignment type="liberal"/>
      </if>
      <select>
        <case when="alignment=liberal">
          <use variant="securityGuard"/>
          <name text=" Guard" append="true"/>
        </case>
        <case><name text="Other"/></case>
      </select>
      <attribute type="heart" value="12"/>
      <attribute type="heart" add="true" value="-3"/>
      <crime type="theft"/>
      <roll law="gunControl">
        <case weight="0 0 0 1 1"><money value="85"/></case>
        <case weight="1 1 1 0 0"><money value="43"/></case>
      </roll>''').publish();
      laws[Law.gunControl] = DeepAlignment.liberal;
      final guard = Creature.fromId('VISITOR');
      expect(guard.name, 'Guest Guard');
      expect(guard.rawAttributes[Attribute.heart], 9);
      expect(guard.wantedForCrimes[Crime.theft], greaterThan(0));
      expect(guard.money, 85);
      expect(guard.weapon.type.idName, 'WEAPON_NIGHTSTICK');
      laws[Law.gunControl] = DeepAlignment.conservative;
      expect(Creature.fromId('VISITOR').money, 43);
    },
  );

  test(
    'mode merge appends to behavior and none removes inherited behavior',
    () {
      final extra = XmlMod.parse('jobs.xml', '''<variants>
      <variant idname="securityGuard" mode="merge">
        <name text="Volunteer"/><money value="73"/>
      </variant>
    </variants>''');
      PreparedGameData.fromMods([extra]).publish();
      final guard = Creature.fromId(CreatureTypeIds.securityGuard);
      expect(guard.equippedWeapon, isNotNull);
      expect(guard.name, 'Volunteer');
      expect(guard.money, 73);
      final remove = XmlMod.parse('remove.xml', '''<creatures>
      <creaturetype idname="${CreatureTypeIds.securityGuard}"><variant>none</variant></creaturetype>
    </creatures>''');
      PreparedGameData.fromMods([extra, remove]).publish();
      expect(creatureTypes[CreatureTypeIds.securityGuard]!.variant, isNull);
      expect(
        Creature.fromId(CreatureTypeIds.securityGuard).name,
        isNot('Volunteer'),
      );
    },
  );

  test(
    'invalid references, branches and roll weights fail without applying',
    () {
      final original = creatureVariants;
      for (final effects in [
        '<use variant="visit"/>',
        '<use variant="absent"/>',
        '<roll><case weight="0"/></roll>',
        '<roll><case weight="1 2"/></roll>',
        '<roll ccsWindow="3"><case weight="2"/></roll>',
        '<roll law="gunControl"><case weight="1 1 0 1 1"/></roll>',
        '<select><action/></select>',
        '<if oneIn="0"/>',
        '<if when="unknown"/>',
        '<if when="gunControl=neutral"/>',
        '<if when="clothes=unknown"/>',
        '<weapon type="WRONG"/>',
        '<clothes type="CLOTHING_CLOTHES" armor="WRONG"/>',
        '<skill type="notASkill" value="12"/>',
        '<attribute type="heart" value="-1"/>',
        '<money min="10" max="5"/>',
        '<name text="Guest"><money value="2"/></name>',
        '<crime type="unknown"/>',
        '<body type="unknown"/>',
        '<command/>',
      ]) {
        expect(() => prepare(effects), throwsFormatException, reason: effects);
        expect(creatureVariants, same(original));
        expect(creatureTypes.containsKey('VISITOR'), isFalse);
      }
    },
  );
}
