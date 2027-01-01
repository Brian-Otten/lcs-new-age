import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/disguise_rules.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site bank;
  setUp(() {
    final old = gameState;
    final flag = currentTile.flag;
    addTearDown(() {
      PreparedGameData.fromMods([]).publish();
      gameState = old;
      currentTile.flag = flag;
    });
    gameState = GameState();
    makeWorld();
    activeSite = bank = sites.firstWhere((s) => s.type == SiteType.bank);
    bank.controller = SiteController.unaligned;
    currentTile.flag = SITEBLOCK_RESTRICTED;
  });

  Creature wear(String id) =>
      Creature()..equippedClothing = Clothing('CLOTHING_$id');
  PreparedGameData prepare(String body) => PreparedGameData.fromMods([
    XmlMod.parse('uniforms.xml', '<mod id="uniforms">$body</mod>'),
  ]);

  test(
    'private sites, apartments, uniforms and siege stages use distinct stock codes',
    () {
      expect(SiteType.values.where(disguisesite), hasLength(9));
      expect(disguises.immediateAlarm(SiteType.apartment), isTrue);
      expect(disguises.immediateAlarm(SiteType.bank), isFalse);
      final cop = wear('POLICEUNIFORM');
      expect(disguiseQuality(cop), DisguiseQuality.inconspicuous);
      expect(disguiseQuality(wear('OVERALLS')), DisguiseQuality.trespassing);
      bank.siege.activeSiegeType = SiegeType.police;
      expect(disguiseQuality(cop), DisguiseQuality.inconspicuous);
      bank.siege.escalationState = SiegeEscalation.tanks;
      expect(disguiseQuality(cop), DisguiseQuality.authorityFigure);
      expect(disguiseQuality(wear('MILITARY')), DisguiseQuality.inconspicuous);
      bank.controller = SiteController.lcs;
      expect(disguiseQuality(wear('OVERALLS')), DisguiseQuality.inconspicuous);
    },
  );

  test('temporary tags follow the law without changing the clothing type', () {
    final cr = wear('DEATHSQUADUNIFORM');
    final original = List.of(cr.clothing.type.culture);
    laws[Law.policeReform] = DeepAlignment.moderate;
    expect(disguiseQuality(cr), isNot(DisguiseQuality.inconspicuous));
    laws[Law.policeReform] = laws[Law.deathPenalty] =
        DeepAlignment.archConservative;
    expect(disguiseQuality(cr), DisguiseQuality.inconspicuous);
    expect(cr.clothing.type.culture, original);
  });

  test(
    'merged dress codes append and refine inherited checks while the draft is isolated',
    () {
      final data = prepare('''<disguises>
      <code idname="template.office" base="bank" private="true" alarm="true"/>
      <code idname="corporateHQ" base="template.office" />
      <code idname="bank" mode="merge">
        <match clothes="CLOTHING_OVERALLS" when="restricted !security" quality="inconspicuous"/>
        <match cultures="FORMAL|POLICE" when="fire" except="CLOTHING_POLICEUNIFORM" quality="unusual"/>
      </code>
    </disguises>''');
      final worker = wear('OVERALLS');
      expect(disguiseQuality(worker), DisguiseQuality.trespassing);
      data.publish();
      expect(disguiseQuality(worker), DisguiseQuality.inconspicuous);
      bank.highSecurity = 1;
      expect(disguiseQuality(worker), DisguiseQuality.trespassing);
      expect(disguiseQuality(wear('CHEAPSUIT')), DisguiseQuality.inconspicuous);
      siteOnFire = true;
      expect(disguiseQuality(wear('CHEAPSUIT')), DisguiseQuality.unusual);
      expect(
        disguiseQuality(wear('POLICEUNIFORM')),
        DisguiseQuality.inconspicuous,
      );
      expect(disguisesite(SiteType.corporateHQ), isTrue);
      expect(disguises.immediateAlarm(SiteType.corporateHQ), isTrue);
    },
  );

  test(
    'observer difficulty follows the profession, and penalties follow the save',
    () {
      expect(creatureTypes[CreatureTypeIds.guardDog]!.seeThroughStealth, 17);
      expect(creatureTypes[CreatureTypeIds.guardDog]!.seeThroughDisguise, 9);
      prepare('''<creatures>
      <creaturetype idname="CREATURE_GUARDDOG"><seethroughstealth>1</seethroughstealth></creaturetype>
      <creaturetype idname="CREATURE_LOOKOUT"><type_name>Lookout</type_name>
        <seeThroughDisguise>12</seeThroughDisguise></creaturetype>
    </creatures>''').publish();
      expect(creatureTypes[CreatureTypeIds.guardDog]!.seeThroughStealth, 1);
      expect(creatureTypes[CreatureTypeIds.guardDog]!.seeThroughDisguise, 9);
      expect(creatureTypes['CREATURE_LOOKOUT']!.seeThroughStealth, 5);
      expect(creatureTypes['CREATURE_LOOKOUT']!.seeThroughDisguise, 12);
      expect(DisguiseQuality.trespassing.penalty, -100);
      gameState.rules[Rule.trespassPenalty] = 4;
      expect(DisguiseQuality.trespassing.penalty, -4);
      expect(DisguiseQuality.alarming.penalty, -100);
    },
  );

  test('reject invalid dress and observer edits before updating live codes', () {
    for (final body in [
      '<code idname="bannk"/>',
      '<code idname="bank" base="bank"/>',
      '<code idname="bank" base="traits"/>',
      '<code idname="bank"><match when="high" quality="alarming"/></code>',
      '<code idname="bank"><match clothes="CLOTHING_NO" quality="unusual"/></code>',
      '<code idname="bank"><match quality="hidden"/></code>',
      '<code idname="bank"><tag add="POLICE"/></code>',
      '<code idname="bank" alarm="y"/>',
    ]) {
      expect(
        () => prepare('<disguises>$body</disguises>'),
        throwsFormatException,
        reason: body,
      );
    }
    expect(
      () => prepare(
        '''<creatures><creaturetype idname="CREATURE_COP">
      <seethroughdisguise>-2</seethroughdisguise></creaturetype></creatures>''',
      ),
      throwsFormatException,
    );
    expect(disguiseQuality(wear('OVERALLS')), DisguiseQuality.trespassing);
  });
}
