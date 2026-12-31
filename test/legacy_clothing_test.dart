import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
  });

  for (final name in ['felix_1_0.json', 'EQ_1_1.json']) {
    test('members keep their equipped outfits in $name', () async {
      final raw = jsonDecode(await File('test/saves/$name').readAsString());
      final data = SaveFile.fromJson(raw).saveData;
      gameState = GameState.fromJson(data);
      final lcs = data['lcs'] as Map<String, dynamic>;
      final members = (lcs['pool'] as List).cast<Map<String, dynamic>>();
      expect(members, isNotEmpty);
      for (final member in members) {
        final armor = member['equippedArmor'] as Map<String, dynamic>;
        final person = pool.firstWhere((c) => c.id == member['id']);
        final clothing = person.equippedClothing!;
        expect(clothing.typeName, mapOutdatedItem(armor['typeName']));
        expect(clothing.bloody, armor['bloody']);
        expect(clothing.damaged, armor['damaged']);
      }
      if (name == 'EQ_1_1.json') {
        final suit = pool.firstWhere((c) => c.id == 15).equippedClothing!;
        expect(suit.typeName, 'CLOTHING_POLICEARMOR');
        expect(suit.bodyArmor, greaterThan(0));
        expect(suit.bodyArmor, suit.maxBodyArmor);
      }
    });
  }

  test('old inventory stacks preserve condition and protection', () {
    final item =
        Item.fromJson({
              'typeName': 'ARMOR_HEAVYARMOR',
              'stackSize': 2,
              'bloody': true,
              'damaged': false,
            })
            as Clothing;
    expect(item.stackSize, 2);
    expect(item.bloody, isTrue);
    expect(item.damaged, isFalse);
    expect(item.bodyArmor, greaterThan(0));
    expect(Clothing.fromJson(item.toJson()).bodyArmor, item.bodyArmor);
  });

  test('modern empty slots and zero armor values are authoritative', () {
    final Map<String, dynamic> raw = jsonDecode(jsonEncode(Creature()));
    raw['equippedArmor'] = {'typeName': 'ARMOR_SEALSUIT', 'bloody': false};
    expect(Creature.fromJson(raw).equippedClothing, isNull);
    final damaged = Clothing('CLOTHING_POLICEARMOR')..bodyArmor = 0;
    expect(Clothing.fromJson(damaged.toJson()).bodyArmor, 0);
  });
}
