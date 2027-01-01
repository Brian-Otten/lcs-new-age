import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/keys.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _MenuHost extends SimulationHost {
  void Function()? beforeExit;
  final keys = <int>[];
  final prompts = <String>[];
  final clicks = <Int16List?>[];
  late Uint8List cells;
  Int16List? choices;
  Map<String, Uint8List> saved = {};
  @override
  String preferences = '{}';

  @override
  Future<bool> savePreferences(String json) async {
    preferences = json;
    return true;
  }

  @override
  void frame(Uint8List cells, int cursor) => this.cells = cells;

  @override
  void menuFrame(Uint8List cells, int cursor, Int16List? choices) {
    frame(cells, cursor);
    this.choices = choices;
  }

  @override
  Future<int> readKey() async {
    final text = List.generate(
      25,
      (y) => String.fromCharCodes(
        List.generate(80, (x) => cells[(80 * y + x) * 3]),
      ).trimRight(),
    ).join('\n');
    prompts.add(text);
    clicks.add(choices);
    if (keys.isEmpty) fail('Unexpected prompt\n$text');
    if (keys.length == 1 && keys.first == Key.x) beforeExit?.call();
    return keys.removeAt(0);
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async =>
      saved = snapshot;
  @override
  Future<void> sleep(Duration duration) async {}
}

void main() {
  final files = {
    'init.txt': File('terra/init.txt').readAsBytesSync(),
    'art/animals.xml': File('terra/animals.xml').readAsBytesSync(),
    for (final file in Directory('terra/art').listSync().whereType<File>())
      'art/${file.uri.pathSegments.last}': file.readAsBytesSync(),
  };

  test(
    'the title ignores stray input and disabled entries without creating a save',
    () async {
      final host = _MenuHost()..keys.addAll(' z\nclhn\x1bvb\x1b'.codeUnits);
      await TerraSimulation(host, files).run();
      expect(host.saved, isEmpty);
      for (int i = 0; i <= 6; i++) {
        expect(host.prompts[i], contains('N - Start a New Game'));
        expect(host.clicks[i]![12 * 80 + 10], 0);
        expect(host.clicks[i]![13 * 80 + 10], Key.n);
        expect(host.clicks[i]![15 * 80 + 48], Key.m);
      }
      expect(host.prompts[7], contains('CAMPAIGN MODES'));
      expect(host.prompts[9], contains('CHANGELOG'));
    },
  );

  test(
    'browsing scores and cancelling setup cannot write to an existing slot',
    () async {
      final first = _MenuHost()
        ..keys.addAll('nmmmmm  aaaaaaaaaa Tester\nx'.codeUnits);
      final game = TerraSimulation(first, files);
      await game.run();
      game.saveHighScore(END_WON);
      await game.checkpoint();
      final menu = _MenuHost()..keys.addAll('h nd\x1b\x1b'.codeUnits);
      await TerraSimulation(menu, files, restored: first.saved).run();
      expect(menu.prompts.first, contains('Continue as Tester'));
      expect(menu.prompts[1], contains('The Liberal ELITE'));
      expect(menu.prompts.last, menu.prompts.first);
      expect(menu.saved, isEmpty);
    },
  );

  test(
    'all ten modes are new-game choices only, even after an upgrade',
    () async {
      const old = {
        'classic': 1,
        'strong': 1,
        'nightmare': 1,
        'national': 1,
        'marathon': 1,
        'stalin': 1,
        'agenda': 1,
        'war': 3,
        'field': 2,
        'movies': 5,
        'juiceGainPercent': 175,
      };
      final host = _MenuHost()
        ..preferences = jsonEncode(old)
        ..keys.addAll(
          'ogabcdefywkmtstalin\x1bv\x1b\nb'
                  'nabcdefywkmo5a10\n\x1b\x1b\x1b'
                  'n\x1b\x1b'
              .codeUnits,
        );
      await TerraSimulation(host, files).run();
      expect(jsonDecode(host.preferences), {'juiceGainPercent': 175});
      final modes = host.prompts
          .where((s) => s.contains('CAMPAIGN MODES'))
          .toList();
      expect(modes.first, modes.last);
      expect(modes.first, isNot(contains('[X]')));
      expect(modes.first, contains('Your Agenda: No Compromise'));
      expect(modes.first, contains('Civil War: Normal'));
      expect(modes.first, contains('Field Learning: Fast'));
      expect(modes.first, contains('Movies: Frequent'));
      expect(modes[1], contains('[X] Classic Mode'));
      expect(modes[2], contains('[ ] Classic Mode'));
      expect(modes[2], contains('[X] Strong CCS'));
      final chosen = modes[modes.length - 2];
      for (final name in [
        'Strong CCS',
        'Nightmare Mode',
        'National LCS',
        'Marathon Mode',
        'Stalinist Mode',
      ]) {
        expect(chosen, contains('[X] $name'));
      }
      expect(chosen, contains('Your Agenda: Democrat'));
      expect(chosen, contains('Civil War: Likely'));
      expect(chosen, contains('Field Learning: Classic'));
      expect(chosen, contains('Movies: Common'));
      final labels = RegExp(
        'Classic Mode|Strong CCS|Nightmare Mode|National LCS|Marathon Mode|Stalinist Mode|Your Agenda|Civil War|Field Learning|Movies',
      );
      for (final s in host.prompts.where(
        (s) =>
            s.contains('GAMEPLAY DEFAULTS') ||
            s.contains('GAMEPLAY OPTIONS') ||
            s.contains('CHANGED MENU RULES'),
      )) {
        expect(s, isNot(matches(labels)));
      }
      expect(
        host.prompts.any(
          (s) => s.contains('stalin_') && s.contains('No matches.'),
        ),
        isTrue,
      );
      expect(host.saved, isEmpty);
    },
  );

  test('New Game offers Juice only inside Gameplay Options', () async {
    final host = _MenuHost()..keys.addAll('n5o5\x1b\x1b\x1b\x1b'.codeUnits);
    await TerraSimulation(host, files).run();
    expect(host.prompts[1], contains('CAMPAIGN MODES'));
    expect(host.prompts[1], isNot(contains('Juice and combat rewards')));
    expect(host.clicks[1]!, isNot(contains(Key.num5)));
    expect(host.prompts[2], host.prompts[1]);
    expect(host.prompts[3], contains('5 - Juice and combat rewards'));
    expect(host.clicks[3]![9 * 80 + 20], Key.num5);
    expect(host.prompts[4], contains('JUICE AND COMBAT REWARDS'));
    expect(host.prompts[5], host.prompts[3]);
    expect(host.prompts[6], host.prompts[1]);
    expect(host.saved, isEmpty);
  });

  test(
    'gameplay drafts leave modes intact, and Continue skips the prompt',
    () async {
      final host = _MenuHost()
        ..keys.addAll(
          'ndeywkkmmmmmo5a180\n\x1b\no5a10\n\x1b\x1b  aaaaaaaaaa Tester\nx'
              .codeUnits,
        );
      final game = TerraSimulation(host, files, initialSeed: 12345678);
      await game.run();
      expect(host.preferences, '{}');
      final resume = _MenuHost()..keys.addAll('cx'.codeUnits);
      final loaded = TerraSimulation(resume, files, restored: host.saved);
      await loaded.run();
      expect(resume.prompts.any((s) => s.contains('CAMPAIGN MODES')), isFalse);
      for (final g in [game, loaded]) {
        expect(g.multipleCityMode, isTrue);
        expect(g.noCourtPurge, isTrue);
        expect(g.noTermLimit, isTrue);
        expect(g.winCondition, WINCONDITION_EASY);
        expect(g.globalViolenceThreshold, VIOLENCE_CIVILWAR_LIKELY);
        expect(g.fieldSkillRate, FIELDSKILLRATE_HARD);
        expect(g.movieFrequency, MOVIENUMBER_NEVER);
        expect(g.rules[CampaignRule.juiceGainPercent], 180);
      }
    },
  );

  test(
    'all fifty answers have clickable rewards including both lines of long ones',
    () async {
      final host = _MenuHost()
        ..keys.addAll('nmmmmm  aaaaaaaaaa Tester\nx'.codeUnits);
      final game = TerraSimulation(host, files);
      await game.run();
      final questions = host.prompts.indexWhere(
        (s) => s.startsWith('Insight into'),
      );
      for (int q = 0; q < 10; q++) {
        final rows = host.prompts[questions + q].split('\n');
        final shortcuts = host.clicks[questions + q]!;
        for (int i = 0; i < 5; i++) {
          final row = 6 + 3 * i;
          expect(rows[row], startsWith('${String.fromCharCode(65 + i)} - '));
          expect(rows[row + 1].trim(), isNotEmpty);
          expect(shortcuts[row * 80], Key.a + i);
          expect(shortcuts[(row + 1) * 80 + 4], Key.a + i);
          if (q == 9) expect(shortcuts[(row + 2) * 80 + 4], Key.a + i);
        }
      }
      expect(host.prompts[questions + 2], contains('Heart -1'));
      expect(
        host.prompts[questions + 5],
        contains('Shotgun +1, Rifle +1, Psychology +1'),
      );
      expect(host.prompts[questions + 9], contains('Health +3'));
      expect(
        host.prompts[questions + 9],
        contains(r'Tenement, $50, +50 Juice'),
      );
      expect(game.pool.first.getSkill(SKILL_SECURITY), 6);
    },
  );

  test(
    'saved defaults and preset childhood answers apply only to new campaigns',
    () async {
      final host = _MenuHost()
        ..keys.addAll(
          'ogga12\n\x1bsa5\n\x1bla-2\n\x1bpa67\n\x1bqac\x1b\nb\x1b'.codeUnits,
        );
      await TerraSimulation(host, files).run();
      expect(host.saved, isEmpty);
      final next = _MenuHost()
        ..preferences = host.preferences
        ..keys.addAll('nmmmmm  aaaaaaaaa Tester\nx'.codeUnits);
      final game = TerraSimulation(next, files);
      await game.run();
      expect(
        next.prompts.any((s) => s.contains('The day I was born')),
        isFalse,
      );
      expect(
        next.prompts.firstWhere((s) => s.contains('When I was bad')),
        contains('STR 12   INT 5'),
      );
      expect(game.pool.first.getSkill(0), 5);
      expect(game.laws[0], -2);
      expect(game.attitude[0], 67);
      final resume = _MenuHost()
        ..preferences = '{"stat0":30,"skill0":42,"law0":1,"opinion0":15}'
        ..keys.addAll('cx'.codeUnits);
      final loaded = TerraSimulation(resume, files, restored: next.saved);
      await loaded.run();
      expect(loaded.pool.first.getSkill(0), 5);
      expect(loaded.laws[0], -2);
      expect(loaded.attitude[0], 67);
    },
  );

  test(
    'Juice controls, live search, changed rules, cancel and reset',
    () async {
      final host = _MenuHost()
        ..keys.addAll(
          'og5a200\nb50\nc501\nr150\nxj3\n\x1b\x1b'
                  'v\x1btjuiceattributebonuspercent\na100\n\x1b5b0\x1b\x1b\nb'
                  'no5c80\n\x1br\x1b\x1b\x1b'
              .codeUnits,
        );
      await TerraSimulation(host, files).run();
      expect(jsonDecode(host.preferences), {
        'juiceGainPercent': 200,
        'juiceLossPercent': 50,
        'juiceSeparationLoss': 3,
      });
      final index = host.prompts.indexWhere(
        (s) => s.contains('GAMEPLAY DEFAULTS'),
      );
      expect(host.clicks[index]![9 * 80 + 20], Key.num5);
      final list = host.prompts[index + 1];
      for (final (i, rule) in RuleSection.juice.rules.indexed) {
        expect(list.split('\n')[5 + i], contains(rule.label));
        expect(host.clicks[index + 1]![(5 + i) * 80 + 70], Key.a + i);
      }
      expect(list, isNot(contains('Juice reward cap')));
      expect(
        host.prompts.firstWhere((s) => s.contains('CHANGED MENU RULES')),
        contains('4 of '),
      );
      expect(
        host.prompts.any(
          (s) => s.contains('Changed rules (0)') && s.contains('NEW GAME'),
        ),
        isTrue,
      );
      expect(host.saved, isEmpty);
    },
  );

  test(
    'gameplay rules follow the save, including alongside mission progress',
    () async {
      final host = _MenuHost()
        ..preferences =
            '{"juiceGainPercent":200,"juiceRewardCap":80,"juiceKillBase":1100}'
        ..keys.addAll(
          'no1a2500\nb400\nc32\nd22\ne45\n\x1b2a13\n\x1b'
                  '3a175\nb3\ne200\ngbhb\x1b4a-4\ne\x1b'
                  '5c70\nxi10\n\x1b\x1b\nmmmmm  aaaaaaaaae Tester\nx'
              .codeUnits,
        );
      final game = TerraSimulation(host, files, initialSeed: 12345678);
      await game.run();
      expect(
        host.prompts.any((s) => s.contains(r'Tenement, $50, +100 Juice')),
        isTrue,
      );
      expect(game.rules[CampaignRule.juiceKillBase], 5);
      expect(game.rules[CampaignRule.attributeSkillXp], 1);
      expect(game.rules[CampaignRule.raidSkillUps], 1);
      expect(game.rules[CampaignRule.juiceAttributeBonusPercent], 70);
      expect(game.pool.first.juice, 110);
      expect(game.ledger.getFunds(), 2550);
      expect(game.locations[game.pool.first.base].compoundStores, 32);
      expect(game.locations[game.pool.first.base].renting, 200);
      expect(game.attitude[VIEW_LIBERALCRIMESQUAD], 22);
      expect(game.attitude[VIEW_LIBERALCRIMESQUADPOS], 45);
      expect(game.pool.first.medicalBills, 400);
      expect(game.rules[CampaignRule.enemyStealth], -4);
      expect(game.rules[CampaignRule.capitalAllowed], 0);
      var saved = host.saved;
      for (final progress in [0, 123]) {
        final next = _MenuHost()
          ..preferences =
              '{"juiceGainPercent":0,"juiceRewardCap":1,"skillXpPercent":20}'
          ..keys.addAll('cx'.codeUnits);
        final loaded = TerraSimulation(next, files, restored: saved);
        next.beforeExit = () {
          expect(loaded.necDefeats.last, progress);
          loaded.necDefeats.last = 123;
        };
        await loaded.run();
        saved = next.saved;
        expect(loaded.rules.saved, game.rules.saved);
        expect(loaded.pool.first.medicalBills, 400);
        loaded.pool.first.juice = 0;
        loaded.addJuice(loaded.pool.first, 40, 10);
        expect(loaded.pool.first.juice, 10);
      }
      final save = saved['saveTV3.0.dat']!;
      final bad = Uint8List.sublistView(save, 0, save.length - 1);
      final corrupt = _MenuHost();
      await expectLater(
        TerraSimulation(corrupt, files, restored: {'saveTV3.0.dat': bad}).run(),
        throwsFormatException,
      );
      expect(corrupt.saved, isEmpty);
    },
  );

  test(
    'each Juice control is editable and persists at its upper limit',
    () async {
      final host = _MenuHost();
      final script = StringBuffer('og5');
      final expected = <String, int>{};
      for (final section in [RuleSection.juice, RuleSection.advanced]) {
        if (section == RuleSection.advanced) script.write('x');
        for (final (i, rule) in section.rules.indexed) {
          script.write(String.fromCharCode(Key.a + i));
          script.writeln(rule.max);
          expected[rule.id] = rule.max;
        }
      }
      expect(expected, hasLength(22));
      script.write('\x1b\x1b\nb\x1b');
      host.keys.addAll(script.toString().codeUnits);
      await TerraSimulation(host, files).run();
      expect(jsonDecode(host.preferences), expected);
      final next = _MenuHost()
        ..preferences = host.preferences
        ..keys.addAll('nmmmmm  aaaaaaaaae Tester\nx'.codeUnits);
      await TerraSimulation(next, files).run();
      final resume = _MenuHost()..keys.addAll('cx'.codeUnits);
      final loaded = TerraSimulation(resume, files, restored: next.saved);
      await loaded.run();
      expect(loaded.pool.first.juice, 1000);
      expect(loaded.rules.saved, expected..remove('juiceFounderBonus'));
    },
  );

  test(
    'Update 2 cap is retired without losing the other saved rules',
    () async {
      final host = _MenuHost()
        ..keys.addAll('nmmmmm  aaaaaaaaaa Tester\nx'.codeUnits);
      await TerraSimulation(host, files, initialSeed: 12345678).run();
      const slot = 'saveTV3.0.dat';
      final data = ascii.encode('{"juiceRewardCap":80,"juiceGainPercent":150}');
      final length = ByteData(4)..setInt32(0, data.length, Endian.little);
      final old = Uint8List.fromList([
        ...host.saved[slot]!,
        ...ascii.encode('RUL1'),
        ...length.buffer.asUint8List(),
        ...data,
      ]);
      final next = _MenuHost()..keys.addAll('cx'.codeUnits);
      final game = TerraSimulation(
        next,
        files,
        restored: {...host.saved, slot: old},
      );
      await game.run();
      expect(game.rules.saved, {'juiceGainPercent': 150});
      expect(
        latin1.decode(next.saved[slot]!),
        isNot(contains('juiceRewardCap')),
      );
      final member = game.pool.first..juice = 0;
      game.addJuice(member, 500, 300);
      expect(member.juice, 300);
    },
  );

  test(
    'XP uses aptitude once and instant levels only apply in a raid or its escape',
    () {
      final game = TerraSimulation(_MenuHost(), {});
      final member = Creature(game)
        ..age = 25
        ..blood = 50
        ..setAttribute(ATTRIBUTE_AGILITY, 12);
      final squad = Squad()..squad[0] = member;
      game.activeSquad = squad;
      const skill = SKILL_DODGE;
      member.train(skill, 12, 99);
      expect(member.skillExperience[skill], 24);
      game.rules = CampaignRules({
        'attributeSkillXp': 1,
        'raidSkillUps': 1,
        'skillXpPercent': 200,
      });
      member.train(skill, 12, 99);
      expect(member.skillExperience[skill], 48);
      member.train(skill, 900, 99);
      expect(member.getSkill(skill), 0);
      game.mode = GAMEMODE_CHASEFOOT;
      member.train(skill, 900, 99);
      expect(member.getSkill(skill), 0);
      game.mode = GAMEMODE_SITE;
      final enemy = Creature.copy(game, member);
      enemy.train(skill, 900, 99);
      expect(enemy.getSkill(skill), 0);
      member.train(skill, 900, 3);
      expect(member.getSkill(skill), 3);
      expect(member.getSkillIp(skill), 0);
      game.mode = GAMEMODE_CHASECAR;
      game.escapingSite = true;
      member.train(skill, 900, 99);
      expect(member.getSkill(skill), 6);
      expect(member.getSkillIp(skill), 0);
    },
  );

  test('old animal equipment goes to the squad or base exactly once', () async {
    final host = _MenuHost()
      ..keys.addAll('nmmmmm  aaaaaaaaaa Tester\nx'.codeUnits);
    final game = TerraSimulation(host, files, initialSeed: 12345678);
    const gun = 'WEAPON_REVOLVER_38';
    const ammo = 'CLIP_38';
    late int home;
    late int teamId;
    host.beforeExit = () {
      final squad = game.activeSquad!;
      teamId = squad.id;
      home = game.pool.first.base;
      for (final inSquad in [true, false]) {
        final a = Creature(game)
          ..base = home
          ..location = home
          ..align = ALIGN_LIBERAL
          ..hireId = game.pool.first.id
          ..giveWeaponType(game.weaponTypes[game.weaponTypeIndex(gun)], null)
          ..takeClipsByType(game.clipTypes[game.clipTypeIndex(ammo)], 3)
          ..giveArmorType(
            game.armorTypes[game.armorTypeIndex('ARMOR_CLOTHES')],
            null,
          )
          ..type = inSquad ? CREATURE_GUARDDOG : CREATURE_GENETIC
          ..typeIdname = inSquad ? 'CREATURE_GUARDDOG' : 'CREATURE_GENETIC'
          ..animalGloss = ANIMALGLOSS_ANIMAL
          ..specialAttack = -1
          ..setSkill(SKILL_DODGE, 9);
        a.name.setText(inSquad ? 'Guard Dog' : 'Pet Purple Gorilla');
        if (inSquad) {
          squad.squad[1] = a;
          a.squadId = teamId;
        }
        game.pool.add(a);
      }
    };
    await game.run();
    int count(List<Item> items, String id) => items
        .where((i) => i.getItemtypename() == id)
        .fold(0, (n, i) => n + i.getNumber());
    var saved = host.saved;
    for (var i = 0; i < 2; i++) {
      final next = _MenuHost()..keys.addAll('cx'.codeUnits);
      final resumed = TerraSimulation(next, files, restored: saved);
      await resumed.run();
      final animals = resumed.pool.where((p) => p.isAnimal);
      expect(
        animals.map((a) => a.naturalAttackId),
        unorderedEquals(['WEAPON_BITE', 'WEAPON_CRUSHING_FISTS']),
      );
      for (final a in animals) {
        expect(a.weapon, isNull);
        expect(a.countClips(), 0);
        expect(a.getSkill(SKILL_DODGE), 9);
        expect(a.getArmor().getItemtypename(), 'ARMOR_CLOTHES');
      }
      for (final (before, after) in [
        (game.squadById(teamId)!.loot, resumed.squadById(teamId)!.loot),
        (game.locations[home].loot, resumed.locations[home].loot),
      ]) {
        expect(count(after, gun), count(before, gun) + 1);
        expect(count(after, ammo), count(before, ammo) + 3);
      }
      saved = next.saved;
    }
  });

  test('unmodified campaigns ignore later Juice preferences', () async {
    final host = _MenuHost()
      ..keys.addAll('nmmmmm  aaaaaaaaaa Tester\nx'.codeUnits);
    await TerraSimulation(host, files).run();
    final resume = _MenuHost()
      ..preferences = '{"juiceGainPercent":0,"juiceRewardCap":2}'
      ..keys.addAll('cx'.codeUnits);
    final game = TerraSimulation(resume, files, restored: host.saved);
    await game.run();
    expect(game.rules.saved, isEmpty);
    expect(game.rules.juiceChange(5), 5);
  });

  test(
    'Juice applies once per chain and respects the activity limit even with legacy settings',
    () {
      final game = TerraSimulation(_MenuHost(), {});
      final founder = Creature(game)
        ..id = 1
        ..hireId = -1;
      final recruiter = Creature(game)
        ..id = 2
        ..hireId = 1;
      final member = Creature(game)
        ..id = 3
        ..hireId = 2;
      game.pool.addAll([member, recruiter, founder]);
      game.addJuice(member, 200, 10);
      expect(member.juice, 10);
      for (final person in game.pool) {
        person.juice = 0;
      }
      game.rules = CampaignRules({
        'juiceGainPercent': 200,
        'juiceLossPercent': 50,
        'juiceRewardCap': 150,
      });
      game.addJuice(member, 50, 100);
      expect(game.pool.map((p) => p.juice), [100, 20, 4]);
      game.addJuice(member, -50, -50);
      expect(game.pool.map((p) => p.juice), [75, 15, 3]);
      game.addJuice(member, 50, 100);
      expect(member.juice, 100);
      game.addJuice(member, -200, 100);
      expect(member.juice, 100);
      game.rules = CampaignRules({'juiceRewardCap': 0});
      game.addJuice(member, 300, 1000);
      expect(member.juice, 400);
      game.addJuice(member, -500, -50);
      expect(member.juice, -50);
      game.addJuice(member, 200, 1000);
      expect(member.juice, 150);
      game.rules = CampaignRules({
        'juiceGainPercent': 0,
        'juiceLossPercent': 0,
      });
      game.addJuice(member, 100, 1000);
      game.addJuice(member, -50, -50);
      expect(member.juice, 150);
    },
  );

  test(
    'Juice changes attribute effects and recruiting without moving ranks',
    () {
      final game = TerraSimulation(_MenuHost(), {});
      final member = Creature(game)
        ..age = 25
        ..align = ALIGN_LIBERAL
        ..hireId = 1
        ..setAttribute(ATTRIBUTE_HEART, 10)
        ..setAttribute(ATTRIBUTE_WISDOM, 10)
        ..setSkill(SKILL_PERSUASION, 8);
      game.rules = CampaignRules({
        'juiceAttributeBonusPercent': 200,
        'juiceAttributePenaltyPercent': 50,
        'juiceRecruitPercent': 200,
        'recruitBonus': 3,
      });
      member.juice = 9;
      expect(member.getAttribute(ATTRIBUTE_HEART, true), 10);
      member.juice = 10;
      expect(member.getAttribute(ATTRIBUTE_HEART, true), 12);
      member.juice = 100;
      expect(member.getAttribute(ATTRIBUTE_HEART, true), 20);
      expect(member.getAttribute(ATTRIBUTE_WISDOM, true), 10);
      expect(game.maxSubordinates(member), 11);
      member.hireId = -1;
      expect(game.maxSubordinates(member), 17);
      member.flag |= CREATUREFLAG_BRAINWASHED;
      expect(game.maxSubordinates(member), 0);
      member.juice = -10;
      expect(member.getAttribute(ATTRIBUTE_HEART, true), 8);
      game.rules = CampaignRules({'juiceAttributePenaltyPercent': 500});
      expect(member.getAttribute(ATTRIBUTE_HEART, true), 1);
    },
  );

  test(
    'combat rewards, XP, prices, bills and heat use campaign values',
    () async {
      final host = _MenuHost()..keys.addAll('ba'.codeUnits);
      final game = TerraSimulation(host, {});
      final attacker = Creature(game)
        ..align = ALIGN_LIBERAL
        ..age = 25
        ..setAttribute(ATTRIBUTE_INTELLIGENCE, 12);
      final target = Creature(game)
        ..align = ALIGN_CONSERVATIVE
        ..type = CREATURE_TANK
        ..juice = 100;
      game.rules = CampaignRules({
        'juiceKillBase': 8,
        'juiceKillTargetPercent': 200,
        'juiceMajorKillBonus': 40,
        'juiceKillPenalty': 9,
        'juiceGainPercent': 200,
        'skillXpPercent': 200,
        'shopPricePercent': 50,
        'chargeHeat': 150,
      });
      game.awardKillJuice(attacker, target);
      expect(attacker.juice, 116);
      target.align = ALIGN_MODERATE;
      game.awardKillJuice(attacker, target);
      expect(attacker.juice, 107);
      expect(game.lawFlagHeat(LAWFLAG_MURDER), 30);
      expect(
        ShopItem(
          game,
          '<item><price>100</price></item>',
          false,
          false,
        ).adjustedPrice(),
        50,
      );
      attacker.train(SKILL_SCIENCE, 10, 99);
      expect(attacker.skillExperience[SKILL_SCIENCE], 40);
      attacker.medicalBills = 500;
      game.ledger.forceFunds(300);
      await game.settleMedicalBill(attacker);
      expect(attacker.medicalBills, 500);
      await game.settleMedicalBill(attacker);
      expect(attacker.medicalBills, 200);
      expect(game.ledger.getFunds(), 0);
    },
  );
}
