import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import 'test_support.dart';

PreparedGameData profile(
  String id,
  String fields,
) => PreparedGameData.fromMods([
  XmlMod.parse(
    'npc.xml',
    '<creatures><creaturetype idname="$id">$fields</creaturetype></creatures>',
  ),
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
    activeSite = findSiteInSameCity(cities.first, SiteType.bank);
  });

  test('stock workplaces and special roles can change independently', () {
    final id = CreatureTypeIds.policeChief;
    final original = creatureTypes[id]!;
    expect(original.majorEnemy && original.lawEnforcement, isTrue);
    expect(original.deathOpinion, {View.policeBehavior: 5});
    profile(
      id,
      '<workplaces>publicPark</workplaces><roles>none</roles>',
    ).publish();
    final person = Creature.fromId(id);
    expect(person.workSite!.type, SiteType.publicPark);
    expect(person.workSite!.city, activeSite!.city);
    expect(person.type.majorEnemy || person.type.lawEnforcement, isFalse);
    expect(person.type.deathOpinion, original.deathOpinion);
    profile(
      id,
      '<workplaces>none</workplaces><death_opinion>none</death_opinion>',
    ).publish();
    final local = Creature.fromId(id);
    expect(local.workLocation, activeSite!.district);
    expect(local.type.deathOpinion, isEmpty);
  });

  test(
    'a new profession can be freeable under a law and affect support for multiple issues',
    () {
      profile('CREATURE_ADVOCATE', '''
      <type_name>Advocate</type_name>
      <roles>majorEnemy ruralMobFavorite</roles>
      <workplaces>bank courthouse</workplaces>
      <freeable_when>labor=moderate</freeable_when>
      <death_opinion>justices=6 corporateCulture=-4</death_opinion>
    ''').publish();
      final person = Creature.fromId('CREATURE_ADVOCATE');
      expect(person.workSite, activeSite);
      expect(person.type.majorEnemy, isTrue);
      expect(person.type.preciousToAngryRuralMobs, isTrue);
      laws[Law.labor] = DeepAlignment.liberal;
      expect(person.type.freeable, isFalse);
      laws[Law.labor] = DeepAlignment.moderate;
      expect(person.type.freeable, isTrue);
      publicOpinion[View.justices] = 50;
      publicOpinion[View.corporateCulture] = 50;
      person.type.applyOnDeathPublicOpinionEffects();
      expect(publicOpinion[View.justices], greaterThan(50));
      expect(publicOpinion[View.corporateCulture], lessThan(50));
    },
  );

  test('the sample musician works at the current park', () {
    final source = File('mods/street_music.xml').readAsStringSync();
    PreparedGameData.fromMods([XmlMod.parse('street.xml', source)]).publish();
    activeSite = findSiteInSameCity(cities.first, SiteType.publicPark);
    expect(Creature.fromId('CREATURE_BUSKER').workSite, activeSite);
  });

  test('invalid site, role, law and opinion declarations are rejected', () {
    for (final fields in [
      '<workplaces>bank wrong</workplaces>',
      '<workplaces>downtown</workplaces>',
      '<roles>lawEnforcement lawEnforcement</roles>',
      '<roles>unknown</roles>',
      '<freeable_when>laws=liberal</freeable_when>',
      '<freeable_when>labor=yes</freeable_when>',
      '<death_opinion>justices=101</death_opinion>',
      '<death_opinion>justices=5 justices=2</death_opinion>',
      '<death_opinion>missing=1</death_opinion>',
    ]) {
      expect(
        () => profile(CreatureTypeIds.cop, fields),
        throwsFormatException,
        reason: fields,
      );
    }
    expect(creatureTypes[CreatureTypeIds.cop]!.lawEnforcement, isTrue);
  });
}
