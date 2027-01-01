import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/title_screen/campaign_options.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:lcs_new_age/title_screen/new_game.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  @override
  Future<String> getkey() async {
    if (keys.isEmpty) fail('Unexpected input');
    return keys.removeAt(0);
  }
}

const example = '''
<mod id="open-house">
  <gameplay><rule idname="classFee" value="10"/></gameplay>
  <scenarios>
    <scenario idname="default" city="NYC" base="warehouse" vehicle="VAN"
              maps="city" upgrades="generator solarPanels">
      <rule idname="startingCash" value="425"/>
      <law idname="healthcare" value="liberal"/>
      <opinion idname="healthcare" value="61"/>
      <skill idname="teaching" value="8"/>
      <supply idname="BOOK" value="3"/>
      <answer idname="birth" value="a"/>
    </scenario>
    <scenario idname="custom"/>
  </scenarios>
  <loot>
    <loottype idname="BOOK"><name>Handbook</name><stackable>true</stackable></loottype>
  </loot>
</mod>''';

PreparedGameData prepare(String xml) =>
    PreparedGameData.fromMods([XmlMod.parse('scenario.xml', xml)]);

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final old = gameState;
    final oldConsole = console;
    addTearDown(() {
      PreparedGameData.fromMods([]).publish();
      gameState = old;
      console = oldConsole;
    });
    gameState = GameState();
  });

  test('bundled XML names every campaign key once with its stock value', () {
    final table = bundledXml.rows('gameplay');
    expect(table.keys.toSet(), Rule.values.map((rule) => rule.name).toSet());
    for (final rule in Rule.values) {
      expect(table[rule.name]!.getAttribute('value'), rule.standard.toString());
    }
    expect(campaignScenarios.keys, ['default']);
    expect(campaignScenarios['default']!.source, CampaignPreset().encode());
  });

  test(
    'XML defaults and per-list preferences never rewrite existing games or global defaults',
    () async {
      final original = CampaignPreset()..rules[Rule.classFee] = 45;
      await original.saveDefaults();
      final stockSave =
          jsonDecode(jsonEncode(gameState.toJson())) as Map<String, dynamic>;
      prepare(example).publish();
      final xml = await CampaignPreset.loadDefaults();
      expect(xml.rules[Rule.classFee], 10);
      expect(xml.rules[Rule.startingCash], 425);
      expect(xml.city, 'NYC');
      expect(xml.base, SiteType.warehouse);
      expect(xml.maps, StartingMaps.city);
      expect(xml.vehicle, 'VAN');
      expect(xml.upgrades, {
        CompoundUpgrade.generator,
        CompoundUpgrade.solarPanels,
      });
      expect(xml.laws[Law.healthcare], DeepAlignment.liberal);
      expect(xml.opinion[View.healthcare], 61);
      expect(xml.skills[Skill.teaching], 8);
      expect(xml.answers['birth'], 'a');
      expect(xml.supplies['BOOK'], 3);
      xml.rules[Rule.classFee] = 17;
      await xml.saveDefaults();
      expect((await CampaignPreset.loadDefaults()).rules[Rule.classFee], 17);
      expect(campaignScenarios['default']!.create().rules[Rule.classFee], 10);
      expect(campaignScenarios['custom']!.create().rules[Rule.classFee], 10);
      expect(
        GameState.fromJson(stockSave).rules[Rule.classFee],
        Rule.classFee.standard,
      );
      stockSave.remove('rules');
      expect(
        GameState.fromJson(stockSave).rules[Rule.classFee],
        Rule.classFee.standard,
      );
      PreparedGameData.fromMods([]).publish();
      expect((await CampaignPreset.loadDefaults()).encode(), original.encode());
      prepare(example).publish();
      expect((await CampaignPreset.loadDefaults()).encode(), xml.encode());
    },
  );

  test(
    'scenarios support cancel, confirmation, further edits and page navigation',
    () async {
      final extra = List.generate(
        7,
        (i) =>
            '<scenario idname="extra$i"><rule idname="startingCash" value="${500 + i}"/></scenario>',
      ).join();
      prepare('<scenarios>$extra</scenarios>').publish();
      final input = _Input([
        'd',
        'b',
        'n',
        'Enter',
        'd',
        ']',
        'a',
        'y',
        '1',
        'a',
        '+',
        'Enter',
        'Enter',
        'Enter',
      ]);
      console = input;
      final preset = (await campaignOptions())!;
      expect(preset.rules[Rule.startingCash], 507);
      expect(
        campaignScenarios['extra6']!.create().rules[Rule.startingCash],
        506,
      );
      expect(input.keys, isEmpty);
    },
  );

  test(
    'a custom scenario can refer to a city and starting site added by its own file',
    () async {
      prepare(File('mods/rose_city.xml').readAsStringSync()).publish();
      console = _Input(['d', 'b', 'y', 'Enter']);
      final selected = (await setupNewGame())!;
      expect(selected.city, 'PDX');
      expect(selected.base, SiteType.internetCafe);
      expect(selected.skills[Skill.computers], 5);
      makeWorld();
      console = _Input([
        'Enter',
        ...List.filled(8, 'a'),
        'c',
        'b',
        'Enter',
        'Enter',
      ]);
      await makeCharacter(preset: selected);
      expect(pool.first.base!.city.shortName, 'PDX');
      expect(pool.first.base!.compound.hackerDen, isTrue);
      expect(pool.first.base!.type, SiteType.internetCafe);
    },
  );

  test(
    'two packs can override different keys without losing the previous scenario',
    () {
      PreparedGameData.fromMods([
        XmlMod.parse('a.xml', example),
        XmlMod.parse('b.xml', '''<scenarios>
        <scenario idname="default" vehicle="JEEP">
          <rule idname="startingCash" value="125"/>
          <rule idname="startingRations" value="10"/>
        </scenario></scenarios>'''),
      ]).publish();
      final combo = campaignScenarios['default']!.create();
      expect(combo.rules[Rule.startingCash], 125);
      expect(combo.rules[Rule.startingRations], 10);
      expect(combo.rules[Rule.classFee], 10);
      expect(combo.vehicle, 'JEEP');
      expect(combo.supplies['BOOK'], 3);
    },
  );

  test('invalid scenarios are rejected without publishing other changes', () {
    final before = campaignScenarios;
    for (final entry in [
      '<gameplay><rule idname="typo" value="1"/></gameplay>',
      '<gameplay><rule idname="classFee" value="-1"/></gameplay>',
      '<gameplay><rule idname="classFee"/></gameplay>',
      '<scenarios><scenario idname="example" city="UNKNOWN"/></scenarios>',
      '<scenarios><scenario idname="example" base="bank"/></scenarios>',
      '<scenarios><scenario idname="example" upgrades="solarPanels aaGun"/></scenarios>',
      '<scenarios><scenario idname="example"><skill idname="art" value="50"/></scenario></scenarios>',
      '<scenarios><scenario idname="example"><answer idname="birth" value="unknown"/></scenario></scenarios>',
      '<scenarios><scenario idname="example"><supply idname="missing" value="1"/></scenario></scenarios>',
      '<scenarios><scenario idname="example"><law idname="drugs" value="liberal"/><law idname="drugs" value="moderate"/></scenario></scenarios>',
    ]) {
      expect(() => prepare(entry), throwsFormatException, reason: entry);
      expect(campaignScenarios, same(before));
    }
  });
}
