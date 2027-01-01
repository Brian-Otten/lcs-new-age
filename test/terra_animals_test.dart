import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _MenuHost extends SimulationHost {
  bool inCombat = false;
  final keys = 'nmmmmm  aaaaaaaaaa Tester\nx'.codeUnits.iterator;
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async {
    if (inCombat) return 32;
    if (!keys.moveNext()) throw StateError('Unexpected prompt');
    return keys.current;
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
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

  late TerraSimulation game;
  late _MenuHost host;
  setUp(() async {
    host = _MenuHost();
    game = TerraSimulation(host, files, initialSeed: 12345678);
    await game.run();
    game.curSite = 0;
  });
  Future<Creature> generate(int type) async {
    final animal = Creature(game);
    await game.makeCreature(animal, type);
    return animal;
  }

  test(
    'animals use adult attributes, XML skills and all nine natural weapons',
    () async {
      final attacks = <String>{};
      for (final type in [CREATURE_GUARDDOG, CREATURE_GENETIC]) {
        final dog = type == CREATURE_GUARDDOG;
        for (var i = 0; i < 120; i++) {
          final a = await generate(type);
          expect(a.age, inInclusiveRange(2, 6));
          expect(
            a.getAttribute(ATTRIBUTE_STRENGTH, false),
            a.attributes[ATTRIBUTE_STRENGTH].value,
          );
          final cap = a.skillCap(SKILL_DODGE, true);
          for (final skill in [SKILL_HANDTOHAND, SKILL_DODGE]) {
            final min = dog ? (skill == SKILL_DODGE ? 3 : 4) : 6;
            final max = dog ? min + 1 : 8;
            expect(
              a.getSkill(skill),
              inInclusiveRange(min.clamp(0, cap), max.clamp(0, cap)),
            );
          }
          expect(a.skills.where((s) => s.value > 0), hasLength(2));
          final weapon = a.getWeapon();
          attacks.add(weapon.getItemtypename());
          expect(weapon.getAttack(false, true, true)!.skill, SKILL_HANDTOHAND);
          expect(game.canCounterMelee(a, 11), isTrue);
          expect(game.canCounterMelee(a, 10), isFalse);
          a.blood = 70;
          expect(game.canCounterMelee(a, 11), isFalse);
          a.name.setText('Buddy');
          expect(
            Creature.fromXml(game, a.showXml()).naturalAttackId,
            a.naturalAttackId,
          );
        }
      }
      expect(attacks, hasLength(9));
      final tank = Creature(game)..animalGloss = ANIMALGLOSS_TANK;
      expect(game.canCounterMelee(tank, 20), isFalse);
    },
  );
  test(
    'natural attacks retain fire and cuts and respect damage and target limits',
    () async {
      final a = await generate(CREATURE_GENETIC);
      final t = Creature(game);
      a.specialAttack = ATTACK_FLAME;
      expect(a.willDoRangedAttack(false, false), isTrue);
      final breath = a.getWeapon().getAttack(true, false, true)!;
      expect(breath.burns, isTrue);
      expect(breath.fire.chance, 10);
      expect(a.getWeapon().getAttack(false, true, true)!.tears, isTrue);
      a.specialAttack = ATTACK_GORE;
      expect(a.getWeapon().getAttack(false, true, true)!.armorPenetration, 30);
      a.specialAttack = ATTACK_CRUSH;
      final fists = a.getWeapon().getAttack(false, true, true)!;
      expect(fists.stunChance, 20);
      fists.stunChance = 100;
      fists.applyHitEffects(a, t, 100);
      expect(t.stunned, 0);
      t.blood = 90;
      fists.applyHitEffects(a, t, 100);
      expect(t.stunned, 1);
      a.specialAttack = ATTACK_SUCK;
      final drain = a.getWeapon().getAttack(false, true, true)!;
      expect(drain.cuts, isTrue);
      a.blood = 50;
      t.blood = -50;
      drain.applyHitEffects(a, t, 40);
      expect(a.blood, 60);
      t.animalGloss = ANIMALGLOSS_TANK;
      drain.applyHitEffects(a, t, 40);
      expect(a.blood, 60);
      t.animalGloss = ANIMALGLOSS_NONE;
      a.blood = 98;
      drain.applyHitEffects(a, t, 40);
      expect(a.blood, 100);
    },
  );
  test(
    'animals keep armor and decline weapons without consuming inventory',
    () async {
      final dog = await generate(CREATURE_GUARDDOG);
      final item = Weapon(
        game,
        game.weaponTypes[game.weaponTypeIndex('WEAPON_REVOLVER_38')],
        1,
      );
      dog.giveWeapon(item, null);
      expect(item.getNumber(), 1);
      expect(dog.weapon, isNull);
      expect(
        dog.takeClipsByType(game.clipTypes[game.clipTypeIndex('CLIP_38')], 2),
        isFalse,
      );
      dog.giveArmorType(
        game.armorTypes[game.armorTypeIndex('ARMOR_CLOTHES')],
        null,
      );
      expect(dog.getArmor().getItemtypename(), 'ARMOR_CLOTHES');
      expect(dog.getWeapon().getItemtypename(), 'WEAPON_BITE');
    },
  );

  test(
    'a hostile rabbit can start a fire without adding to party crime',
    () async {
      host.inCombat = true;
      final a = await generate(CREATURE_GENETIC);
      a.specialAttack = ATTACK_FLAME;
      a.getWeapon().getAttack(true, false, true)!.fire.chance = 100;
      final target = game.pool.first;
      game.mode = GAMEMODE_SITE;
      game.playerAttack = false;
      game.siteStory = NewsStory();
      game.levelMap[game.locx][game.locy][game.locz].flag = 0;
      final before = game.siteCrime;
      await game.attack(
        a,
        target,
        0,
        Value<int>(0),
        AIM_PREFERENCE_LIMBS,
        false,
      );
      expect(
        game.levelMap[game.locx][game.locy][game.locz].flag &
            SITEBLOCK_FIRE_START,
        isNot(0),
      );
      expect(game.siteCrime, before);
      expect(game.siteStory!.crime, isNot(contains(CRIME_ARSON)));
    },
  );
}
