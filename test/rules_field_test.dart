import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/attack.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/stealth.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => 'Enter';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final bloody = currentTile.bloody;
    addTearDown(() {
      currentTile.bloody = bloody;
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    console = _Input();
    makeWorld();
    activeSite = sites.firstWhere((s) => s.type == SiteType.policeStation);
    squads.add(Squad());
    activeSquad = squads.first;
  });

  test(
    'site hits apply variance, sneak damage, block and wear independently',
    () async {
      final attacker = Creature();
      final target = Creature()
        ..equippedClothing = Clothing('CLOTHING_CLOTHES');
      final attack = Attack()
        ..ranged = true
        ..damage = 10;
      final part = BodyPart('Left Arm', naturalArmor: 20);
      gameState.rules[Rule.damageVariance] = 0;
      gameState.rules[Rule.sneakAttackBonus] = 2;
      gameState.rules[Rule.armorWear] = 0;
      gameState.rules[Rule.armorProtection] = 100;
      final start = target.blood;
      await hit(attacker, target, attack, part, true, false, 1);
      expect(target.blood, start);
      expect(part.naturalArmor, 20);

      gameState.rules[Rule.armorProtection] = 0;
      gameState.rules[Rule.armorWear] = 50;
      await hit(attacker, target, attack, part, true, false, 1);
      expect(target.blood, start - 6);
      expect(part.naturalArmor, 14);

      attack.bruises = true;
      gameState.rules[Rule.bruiseProtection] = 100;
      await hit(attacker, target, attack, part, false, false, 1);
      expect(target.blood, start - 6);
      expect(part.naturalArmor, 9);
    },
  );

  test(
    'natural attack effects parse, round trip and reject out-of-range mods',
    () {
      expect(weaponTypes['WEAPON_CRUSHING_FISTS']!.attack!.stunChance, 20);
      expect(weaponTypes['WEAPON_HORN_GORE']!.attack!.armorPenetration, 30);
      expect(weaponTypes['WEAPON_PROBOSCIS']!.attack!.bloodDrainPercent, 25);
      for (final field in [
        'stun_chance',
        'armor_penetration',
        'blood_drain_percent',
      ]) {
        for (final n in [-1, 101]) {
          expect(
            () => PreparedGameData.fromMods([
              XmlMod.parse(
                'bad.xml',
                '<mod id="bad"><weapons><weapontype idname="WEAPON_AXE"><attack><$field>$n</$field></attack></weapontype></weapons></mod>',
              ),
            ]),
            throwsFormatException,
          );
        }
      }
      final attack = Attack()
        ..stunChance = 20
        ..armorPenetration = 30
        ..bloodDrainPercent = 25;
      final restored = Attack.fromJson(attack.toJson());
      expect(restored.stunChance, 20);
      expect(restored.armorPenetration, 30);
      expect(restored.bloodDrainPercent, 25);
      expect(
        Attack.fromJson(attack.toJson()..remove('stunChance')).stunChance,
        0,
      );
    },
  );

  test(
    'penetration affects the current hit, stun does not stack and drain uses final damage',
    () async {
      final attacker = Creature()..rawAttributes[Attribute.strength] = 20;
      final target = Creature()..rawAttributes[Attribute.strength] = 20;
      attacker.blood = 50;
      final attack = Attack()
        ..ranged = true
        ..damage = 40
        ..stunChance = 100
        ..bloodDrainPercent = 25;
      final part = BodyPart('Left Arm', naturalArmor: 40);
      gameState.rules[Rule.damageVariance] = 0;
      gameState.rules[Rule.armorWear] = 0;
      gameState.rules[Rule.armorProtection] = 100;
      final start = target.blood;
      await hit(attacker, target, attack, part, false, false, 1);
      expect(attacker.blood, 50);
      expect(target.stunned, 0);
      attack.armorPenetration = 30;
      await hit(attacker, target, attack, part, false, false, 1);
      expect(target.blood, start - 6);
      expect(part.naturalArmor, 40);
      expect(target.stunned, 1);
      expect(attacker.blood, 51);
      target.stunned = 5;
      attacker.blood = attacker.maxBlood;
      await hit(attacker, target, attack, part, false, false, 1);
      expect(target.stunned, 5);
      expect(attacker.blood, attacker.maxBlood);
      attacker.blood = 50;
      target.typeId = CreatureTypeIds.tank;
      await hit(attacker, target, attack, part, false, false, 1);
      expect(attacker.blood, 50);
    },
  );

  test('blood drain excludes overkill and further hits on a corpse', () async {
    final attacker = Creature()..rawAttributes[Attribute.strength] = 20;
    attacker.blood = 50;
    // Isolate drain from the same-alignment kill penalty changing max blood.
    gameState.rules[Rule.juiceKillPenalty] = 0;
    final target = Creature()..blood = 8;
    final attack = Attack()
      ..ranged = true
      ..damage = 40
      ..bloodDrainPercent = 25;
    gameState.rules[Rule.damageVariance] = 0;
    final part = BodyPart('Torso', critical: true);
    await hit(attacker, target, attack, part, false, false, 1);
    expect(target.alive, isFalse);
    expect(attacker.blood, 52);
    await hit(attacker, target, attack, part, false, false, 1);
    expect(attacker.blood, 52);
  });

  test('repeated suspicion consumes the configured countdown', () async {
    final member = Creature()
      ..align = Alignment.liberal
      ..equippedClothing = Clothing('CLOTHING_CLOTHES')
      ..squad = activeSquad;
    pool.add(member);
    final observer = Creature()
      ..type = creatureTypes[CreatureTypeIds.cop]!
      ..align = Alignment.conservative
      ..rawAttributes[Attribute.wisdom] = 5
      ..rawAttributes[Attribute.intelligence] = 5;
    encounter.add(observer);
    siteAlarmTimer = -1;
    gameState.rules[Rule.suspicionTime] = 100;
    gameState.rules[Rule.suspicionLoss] = 3;
    // Lingering guarantees detection independently of the observer's roll.
    await disguisecheck(1000);
    expect(siteAlarmTimer, greaterThan(60));
    siteAlarmTimer = 9;
    await disguisecheck(1000);
    expect(siteAlarmTimer, 6);
    await disguisecheck(1000);
    expect(siteAlarmTimer, 0);
  });
}
