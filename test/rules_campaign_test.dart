import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/gameplay_ini.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/title_screen/campaign_options.dart';
import 'package:lcs_new_age/title_screen/campaign_preset.dart';
import 'package:lcs_new_age/title_screen/new_game.dart';
import 'package:lcs_new_age/title_screen/title_screen.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_support.dart';

class _PresetPicker extends FilePicker {
  String? source;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    if (source == null) return null;
    final bytes = utf8.encode(source!);
    return FilePickerResult([
      PlatformFile(
        name: 'test.json',
        size: bytes.length,
        bytes: withData ? bytes : null,
      ),
    ]);
  }
}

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
    SharedPreferences.setMockInitialValues({});
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
  });

  test(
    'import replaces the draft only after validation and confirmation',
    () async {
      final picker = _PresetPicker();
      FilePicker.platform = picker;
      final draft = CampaignPreset()..rules[Rule.classFee] = 77;
      await draft.saveDefaults();
      console = _Input(['i', 'Enter']);
      expect((await campaignOptions())!.encode(), draft.encode());

      picker.source = '{"format":1,"rules":{"classFee":12,"maxBills":0}}';
      final input = _Input(['i', 'Enter']);
      console = input;
      expect((await campaignOptions())!.encode(), draft.encode());
      expect(input.screens.last, contains('Import failed'));

      picker.source = File('mods/head_start.json').readAsStringSync();
      console = _Input(['i', 'n', 'Enter']);
      expect((await campaignOptions())!.encode(), draft.encode());
      console = _Input(['i', 'y', 'Enter']);
      expect(
        (await campaignOptions())!.encode(),
        CampaignPreset.decode(picker.source!).encode(),
      );
      expect((await CampaignPreset.loadDefaults()).encode(), draft.encode());
    },
  );

  test('every rule accepts its bounds and survives a save round trip', () {
    for (final rule in Rule.values) {
      expect(rule.accepts(rule.standard), isTrue);
      gameState.rules[rule] = rule.min;
      gameState.rules[rule] = rule.max;
      expect(() => gameState.rules[rule] = rule.max + 1, throwsRangeError);
    }
    final encoded = jsonEncode(gameState.toJson());
    final restored = GameState.fromJson(jsonDecode(encoded));
    expect(restored.rules.toJson(), gameState.rules.toJson());
    gameState.rules[Rule.startingCash] = 123;
    expect(restored.rules[Rule.startingCash], Rule.startingCash.max);
  });

  test(
    'old saves and missing or invalid values always use standard rules',
    () async {
      final prefs = CampaignPreset()..rules[Rule.classFee] = 49;
      await prefs.saveDefaults();
      final Map<String, dynamic> data = jsonDecode(
        jsonEncode(gameState.toJson()),
      );
      data.remove('rules');
      expect(GameState.fromJson(data).rules.toJson(), GameRules().toJson());
      data['rules'] = {
        'classFee': -8,
        'skillXpBase': 0,
        'maxBills': 5,
        'unknown': 40,
        'startingCash': 'oops',
      };
      final rules = GameState.fromJson(data).rules;
      expect(rules[Rule.classFee], 30);
      expect(rules[Rule.skillXpBase], 100);
      expect(rules[Rule.maxBills], 5);
      expect(rules[Rule.startingCash], 7);
    },
  );

  test(
    'versioned preset validates keys, bounds, types and item references',
    () {
      for (final source in [
        '[]',
        '{}',
        '{"format":2,"rules":{}}',
        '{"format":1,"rules":{"missing":42}}',
        '{"format":1,"rules":{"skillXpBase":0}}',
        '{"format":1,"rules":{"startingCash":1.5}}',
        '{"format":1,"rules":{"classFee":true}}',
        '{"format":1,"rules":{},"law":{}}',
        '{"format":1,"rules":{},"laws":{"labor":"bad"}}',
        '{"format":1,"rules":{},"opinion":{"taxes":101}}',
        '{"format":1,"rules":{},"skills":{"art":-1}}',
        '{"format":1,"rules":{},"supplies":{"MISSING":1}}',
        '{"format":1,"rules":{},"supplies":{"WEAPON_DAISHO":0}}',
      ]) {
        expect(
          () => CampaignPreset.decode(source),
          throwsFormatException,
          reason: source,
        );
      }
      final preset = CampaignPreset.decode(
        '{"format":1,"rules":{"classFee":0}}',
      );
      expect(preset.rules[Rule.classFee], 0);
      expect(preset.rules[Rule.startingCash], 7);
    },
  );

  test(
    'title defaults, one-off edits, invalid input and cancellation are isolated',
    () async {
      console = _Input([
        'g',
        '1',
        'a',
        '5',
        '0',
        'Enter',
        'Enter',
        'Enter',
        'b',
      ]);
      await optionsMenu();
      expect(
        (await CampaignPreset.loadDefaults()).rules[Rule.startingCash],
        50,
      );
      final oldState = gameState;
      console = _Input(['b', 'c', '1', 'a', '7', 'Enter', 'Enter', 'Escape']);
      expect(await setupNewGame(), isNull);
      expect(gameState, same(oldState));
      // Invalid zero cannot be applied to Heart. Correct it and click Apply.
      console = _Input([
        (2, 42),
        (10, 5),
        (5, 58),
        'Right',
        'Enter',
        'Enter',
        '2',
        'a',
        '0',
        'Enter',
        'Backspace',
        '9',
        (21, 6),
        'Enter',
        'Enter',
      ]);
      final campaign = (await setupNewGame())!;
      expect(campaign.rules[Rule.politicalClimate], 1);
      expect(campaign.rules[Rule.startingCash], 60);
      expect(campaign.rules[Rule.founderHeart], 9);
      expect(laws.values, everyElement(DeepAlignment.archConservative));
      console = _Input(['Enter']);
      await setupNewGame();
      expect(gameState.rules[Rule.startingCash], 50);
      expect(gameState.rules[Rule.founderHeart], 8);
      expect(gameState.rules[Rule.politicalClimate], 0);
    },
  );

  test(
    'find a rule by ID, edit it and reset it from the changed list',
    () async {
      final input = _Input([
        (9, 28),
        ...'shopPricePercent'.split(''),
        'Enter',
        'a',
        '5',
        '7',
        'Enter',
        'Escape',
        (9, 55),
        'a',
        'r',
        'Enter',
        'Escape',
        'Enter',
      ]);
      console = input;
      final preset = (await campaignOptions())!;
      expect(
        preset.rules[Rule.shopPricePercent],
        Rule.shopPricePercent.standard,
      );
      expect(
        input.screens.any((screen) => screen.contains('Changed rules (1)')),
        isTrue,
      );
      expect(
        input.screens.any(
          (screen) => screen.contains('All rules have their standard values.'),
        ),
        isTrue,
      );
      expect(input.keys, isEmpty);
    },
  );

  test(
    'finder handles paging, no results, words and clicks while typing',
    () async {
      final input = _Input([
        't',
        ']',
        '[',
        ...'nonsense'.split(''),
        for (int i = 0; i < 8; i++) 'Backspace',
        ...'stealth observer'.split(''),
        (5, 23),
        '4',
        'Enter',
        'Tab',
        'Escape',
        'Enter',
      ]);
      console = input;
      final preset = (await campaignOptions())!;
      expect(preset.rules[Rule.enemyStealth], 4);
      expect(
        input.screens.any((screen) => screen.contains('No matches.')),
        isTrue,
      );
      expect(input.keys, isEmpty);
    },
  );

  test(
    'Growth opens separate editors and saves keyboard and mouse changes',
    () async {
      final input = _Input([
        '3',
        'g',
        ' ',
        'Enter',
        (12, 57),
        (10, 24),
        (21, 7),
        'Enter',
        'Enter',
      ]);
      console = input;
      await campaignOptions(editDefaults: true);
      const description = 'XP gain is affected by attributes.';
      const example =
          'A score of 3 gives half XP, 6 gives normal XP and 12 doubles it.';
      const raid = 'New levels count on the next roll, even in the same raid.';
      const cap =
          'There is no per-raid limit. The attribute cap still applies.';
      expect(
        input.screens[1],
        matches(RegExp(r'Attribute-based skill XP +Off')),
      );
      expect(input.screens[1], matches(RegExp(r'Instant raid level-ups +Off')));
      for (final line in [description, example, raid, cap]) {
        expect(input.screens[1], isNot(contains(line)));
      }
      final attributePage = input.screens[2].split('\n');
      expect(attributePage[5].trim(), description);
      expect(attributePage[6].trim(), example);
      expect(input.screens[2], isNot(contains(raid)));
      expect(input.screens[2], contains('[ Off ]'));
      expect(input.screens[3], contains('[ On ]'));
      expect(
        input.screens[4],
        matches(RegExp(r'Attribute-based skill XP +On')),
      );
      expect(input.screens[4], matches(RegExp(r'Instant raid level-ups +Off')));
      expect(input.screens[5], contains(raid));
      expect(input.screens[5], contains(cap));
      expect(input.screens[5], isNot(contains(description)));
      expect(input.screens[5], contains('[ Off ]'));
      expect(input.screens[6], contains('[ On ]'));
      expect(input.screens[7], matches(RegExp(r'Instant raid level-ups +On')));
      expect(input.screens.last, contains('Growth and economy (2)'));
      expect(input.keys, isEmpty);

      final saved = await CampaignPreset.loadDefaults();
      expect(saved.rules[Rule.attributeSkillXp], 1);
      expect(saved.rules[Rule.raidSkillUps], 1);
      console = _Input([
        't',
        ...'raidSkillUps'.split(''),
        'Enter',
        'a',
        'r',
        'Enter',
        'Escape',
        'Enter',
      ]);
      final campaign = (await campaignOptions())!;
      expect(campaign.rules[Rule.attributeSkillXp], 1);
      expect(campaign.rules[Rule.raidSkillUps], 0);
      expect((await CampaignPreset.loadDefaults()).rules[Rule.raidSkillUps], 1);
    },
  );

  test(
    'opening or cancelling a Growth editor leaves its value alone',
    () async {
      final input = _Input([
        '3',
        'g',
        'Enter',
        'h',
        ' ',
        'Escape',
        'g',
        (10, 8),
        (21, 50),
        'Enter',
        'Enter',
      ]);
      console = input;
      final preset = (await campaignOptions())!;
      expect(preset.rules[Rule.attributeSkillXp], 0);
      expect(preset.rules[Rule.raidSkillUps], 0);
      expect(input.screens.last, contains('Changed rules (0)'));
      expect(input.keys, isEmpty);
    },
  );

  test(
    'category five edits all Juice rules by mouse and persists defaults',
    () async {
      const group = CampaignSection.juice;
      expect(group.rules.length, 11);
      final input = _Input([
        (12, 8),
        for (int i = 0; i < group.rules.length; i++) ...[
          (5 + i, 8),
          '1',
          '7',
          '5',
          'Enter',
        ],
        'Enter',
        'Enter',
      ]);
      console = input;
      await campaignOptions(editDefaults: true);
      expect(input.screens.first, contains('5 - Juice and combat rewards'));
      expect(input.screens[1], contains('Per activity'));
      expect(input.screens.last, contains('Juice and combat rewards (11)'));
      final saved = await CampaignPreset.loadDefaults();
      for (final rule in group.rules) {
        expect(saved.rules[rule], 175, reason: rule.name);
      }
      expect(saved.rules.juiceCap(10), 175);
      expect(input.keys, isEmpty);
    },
  );

  test(
    'old presets preserve other settings without rescaling ranks or caps',
    () {
      final preset = CampaignPreset.fromData({
        'format': 1,
        'rules': {
          'juiceCapPercent': 250,
          'juiceRankPercent': 150,
          'juiceGainPercent': 125,
        },
      });
      expect(preset.rules.juiceCap(10), 10);
      expect(preset.rules[Rule.juiceGainPercent], 125);
      expect(preset.encode(), isNot(contains('juiceRankPercent')));
      expect(preset.encode(), isNot(contains('juiceCapPercent')));
    },
  );

  test('signed detection adjustments accept typed values', () async {
    final input = _Input(['4', 'a', '1', '3', 's', 'Enter', 'Enter', 'Enter']);
    console = input;
    final preset = (await campaignOptions())!;
    expect(preset.rules[Rule.enemyStealth], -13);
    expect(input.keys, isEmpty);
  });

  test(
    'all rule groups and paginated overrides accept keyboard edits',
    () async {
      final input = _Input([
        for (final key in '12345'.split('')) ...[
          key,
          'a',
          '+',
          'Enter',
          'Enter',
        ],
        'l',
        ']',
        'a',
        'Enter',
        's',
        'a',
        '3',
        'Enter',
        'Enter',
        'p',
        'a',
        '0',
        'Enter',
        'Enter',
        'g',
        ']',
        'a',
        '2',
        'Enter',
        'Enter',
        'Enter',
      ]);
      console = input;
      final preset = (await campaignOptions())!;
      for (final group in CampaignSection.values) {
        final first = group.rules.first;
        expect(preset.rules[first], first.standard + 1, reason: group.name);
      }
      expect(preset.laws[Law.values[15]], DeepAlignment.archConservative);
      expect(preset.skills[Skill.art], 3);
      expect(preset.opinion[View.issues.first], 0);
      expect(preset.supplies.values.single, 2);
      expect(input.keys, isEmpty);
      expect(CampaignPreset.decode(preset.encode()).encode(), preset.encode());
    },
  );

  test(
    'cancelled reset keeps choices and confirmed reset clears all sections',
    () async {
      final preset = CampaignPreset()
        ..rules[Rule.classFee] = 150
        ..supplies['WEAPON_DAISHO'] = 1
        ..opinion[View.drugs] = 75;
      await preset.saveDefaults();
      console = _Input(['r', 'n', 'Enter']);
      expect((await campaignOptions())!.encode(), preset.encode());
      console = _Input(['r', 'y', 'Enter']);
      expect(
        (await campaignOptions(editDefaults: true))!.encode(),
        CampaignPreset().encode(),
      );
      expect(
        (await CampaignPreset.loadDefaults()).encode(),
        CampaignPreset().encode(),
      );
    },
  );

  test('damaged preferences cannot block the new game screen', () async {
    SharedPreferences.setMockInitialValues({'newGamePreset': '{'});
    final input = _Input(['Enter']);
    console = input;
    await setupNewGame();
    expect(input.screens.single, contains('invalid'));
    expect(gameState.rules.toJson(), GameRules().toJson());
  });

  test(
    'home options support clicks, keyboard, presets, setup and saved starting gear',
    () async {
      final input = _Input([
        (18, 44),
        'a',
        'a',
        (5, 37),
        'c',
        'c',
        'd',
        'i',
        'j',
        'k',
        'Enter',
        'Enter',
      ]);
      console = input;
      final selected = (await setupNewGame())!;
      expect(selected.city, 'NYC');
      expect(selected.base, SiteType.warehouse);
      expect(selected.maps, StartingMaps.city);
      expect(selected.upgrades, {
        CompoundUpgrade.generator,
        CompoundUpgrade.aaGun,
      });
      expect(selected.vehicle, isNotNull);
      final saved = CampaignPreset.decode(selected.encode());
      expect(saved.encode(), selected.encode());
      makeWorld();
      console = _Input([
        'Enter',
        ...List.filled(8, 'a'),
        'c',
        'b',
        'Enter',
        'Enter',
      ]);
      await makeCharacter(preset: saved);
      final home = pool.first.base!;
      expect(home.city.shortName, 'NYC');
      expect(home.type, SiteType.warehouse);
      expect(home.compound.generator, isTrue);
      expect(home.compound.aaGun, isTrue);
      expect(home.compound.solarPanels, isFalse);
      expect(home.city.sites.every((s) => s.mapped), isTrue);
      expect(cities.first.sites.any((s) => s.mapped), isFalse);
      expect(
        vehiclePool.any(
          (v) => v.typeName == saved.vehicle && v.location == home,
        ),
        isTrue,
      );
      expect(input.keys, isEmpty);
      await saved.saveDefaults();
      console = _Input(['w', 'r', 'Enter', 'Enter']);
      expect((await campaignOptions())!.locationChanges, 0);
    },
  );

  test(
    'home presets reject incompatible upgrades and unavailable locations',
    () {
      for (final entry in [
        '"city":"XXX"',
        '"base":"bank"',
        '"base":"Warehouse"',
        '"vehicle":"XYZ"',
        '"maps":"everything"',
        '"upgrades":["solarPanels","aaGun"]',
        '"upgrades":["cameras","cameras"]',
        '"upgrades":["unknown"]',
      ]) {
        expect(
          () => CampaignPreset.decode('{"format":1,"rules":{},$entry}'),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'sample mod starts a custom campaign and survives actual character creation',
    () async {
      final preset = CampaignPreset.decode(
        File('mods/head_start.json').readAsStringSync(),
      );
      await preset.saveDefaults();
      console = _Input(['a', 'b', 'c', 'Enter']);
      final selected = (await setupNewGame())!;
      expect(ccsState, CCSStrength.sieges);
      expect(gameState.alternatingInitiative, isTrue);
      expect(laws[Law.healthcare], DeepAlignment.liberal);
      expect(laws[Law.labor], DeepAlignment.archConservative);
      expect(publicOpinion[View.healthcare], 73);
      expect(publicOpinion[View.lcsKnown], 12);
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
      final founder = pool.first;
      expect(ledger.funds, 1500);
      expect(founder.rawAttributes[Attribute.heart], greaterThanOrEqualTo(12));
      expect(founder.skill(Skill.throwing), 4);
      expect(founder.base!.compound.rations, 35);
      expect(founder.base!.compound.diesel, 9);
      expect(
        founder.base!.loot
            .where((i) => i.typeName == 'CLOTHING_CLOTHES')
            .any((i) => i.stackSize == 3),
        isTrue,
      );
      expect(squad, hasLength(3));
      final restored = GameState.fromJson(
        jsonDecode(jsonEncode(gameState.toJson())),
      );
      expect(restored.rules[Rule.skillXpPercent], 150);
      expect(restored.lcs.pool.first.skill(Skill.throwing), 4);
      expect(restored.politics.laws[Law.healthcare], DeepAlignment.liberal);
    },
  );
}
