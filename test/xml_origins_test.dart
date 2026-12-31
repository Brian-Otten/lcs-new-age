import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/title_screen/campaign_options.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:lcs_new_age/title_screen/origins.dart';
import 'package:lcs_new_age/title_screen/questions.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<Object> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    if (keys.isEmpty) fail('Unexpected screen\n${screens.last}');
    final key = keys.removeAt(0);
    if (key is (int, int)) {
      return buffer[key.$1][key.$2].mouseClickKey ??
          fail('No button at $key\n${screens.last}');
    }
    return key as String;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final previous = gameState;
    final previousConsole = console;
    addTearDown(() {
      gameState = previous;
      console = previousConsole;
      PreparedGameData.fromMods([]).publish();
    });
    SharedPreferences.setMockInitialValues({});
    gameState = GameState();
    makeWorld();
  });

  Creature founder() {
    final home = sites.firstWhere((s) => s.type == SiteType.homelessEncampment);
    final liberal = Creature.fromId(CreatureTypeIds.politicalActivist)
      ..base = home
      ..location = home;
    pool.add(liberal);
    return liberal;
  }

  void install(String xml) =>
      PreparedGameData.fromMods([XmlMod.parse('history.xml', xml)]).publish();

  test(
    'all 50 stock answers and 10 prompts are available and can be preselected',
    () async {
      expect(originQuestions, hasLength(10));
      expect(originQuestions.values.expand((q) => q.answers), hasLength(50));
      final person = founder();
      final preset = CampaignPreset();
      for (final question in originQuestions.values) {
        preset.answers[question.id] = question.answers.first.id;
      }
      preset.answers['birthday'] = 'c';
      ledger.forceSetFunds(100);
      final saved = CampaignPreset.decode(preset.encode());
      console = _Input([]);
      await characterCreationQuestions(person, true, answers: saved.answers);
      expect(person.birthDate, DateTime(2004, 6, 30));
      expect(ledger.funds, 1000);
      expect(person.type.id, CreatureTypeIds.thief);
    },
  );

  test(
    'Q handles mouse and keyboard, persists choices and allows restoring a prompt',
    () async {
      console = _Input([(18, 5), 'a', 'b', 'Enter', 'Enter']);
      await campaignOptions(editDefaults: true);
      expect((await CampaignPreset.loadDefaults()).answers, {'birth': 'b'});
      console = _Input(['q', 'a', 'r', 'Enter', 'Enter']);
      expect((await campaignOptions())!.answers, isEmpty);
      expect((await CampaignPreset.loadDefaults()).answers, {'birth': 'b'});
    },
  );

  test(
    'a custom sixth choice and new question grant their effects through creation',
    () async {
      install(File('mods/bike_shop.xml').readAsStringSync());
      final answers = {for (final id in originQuestions.keys) id: 'a'}
        ..remove('career')
        ..remove('bikeShop');
      final person = founder();
      ledger.forceSetFunds(15);
      final input = _Input(['f', 'c', 'b']);
      console = input;
      await characterCreationQuestions(person, true, answers: answers);
      expect(input.screens.first, contains('repairing bicycles'));
      expect(input.screens.last, contains('The co-op'));
      expect(ledger.funds, 215);
      expect(person.skill(Skill.science), greaterThanOrEqualTo(3));
      final cloth = person.base!.loot.firstWhere(
        (x) => x.typeName == 'LOOT_FINECLOTH',
      );
      expect(cloth.stackSize, 3);
      expect(input.keys, isEmpty);
    },
  );

  test(
    'patching text retains effects, disabling an answer preserves other answer IDs',
    () async {
      install('''<origins>
     <question idname="birth"><answer id="a" enabled="false"/><answer id="b" text="A June birthday"/></question>
   </origins>''');
      final q = originQuestions['birth']!;
      expect(q.answers.length, 4);
      expect(q.answers.first.id, 'b');
      final person = founder();
      q.answers.first.apply(OriginStory(person));
      expect(person.birthDate, DateTime(2004, 6, 5));
      expect(
        () => CampaignPreset.decode(
          '{"format":1,"rules":{},"answers":{"birth":"a"}}',
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'invalid origin references are rejected before the active choices change',
    () {
      final before = originQuestions;
      for (final effect in [
        '<birth year="2004" month="2" day="31"/>',
        '<skill name="typo" by="1"/>',
        '<contact type="CREATURE_LAWYER" workplace="wrong"/>',
        '<weapon type="UNKNOWN"/>',
        '<recruits type="CREATURE_TEENAGER" value="8"/>',
        '<clothing type="CLOTHING_CLOTHES" armor="broken"/>',
        '<vehicle type="UNKNOWN"/>',
        '<juice rule="startingCash"/>',
        '<script/>',
      ]) {
        expect(
          () => install(
            '<origins><question idname="birth"><answer id="a">$effect</answer></question></origins>',
          ),
          throwsFormatException,
          reason: effect,
        );
        expect(originQuestions, same(before));
      }
    },
  );
}
