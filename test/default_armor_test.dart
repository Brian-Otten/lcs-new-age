import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/items/armor_upgrade.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
import 'package:lcs_new_age/items/item_type.dart';

import 'test_support.dart';

class _CountingType extends ClothingType {
  _CountingType() : super('TEST_ARMOR');
  int listsBuilt = 0;

  @override
  Iterable<ArmorUpgrade> get allowedArmor {
    listsBuilt++;
    return super.allowedArmor;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test('every outfit starts with the first armor option at full strength', () {
    for (final type in clothingTypes.values) {
      final expected = type.intrinsicArmor ?? armorUpgrades.values.first;
      final clothing = Clothing(type.idName);
      expect(type.allowedArmor.first, same(expected), reason: type.idName);
      expect(clothing.armor, same(expected), reason: type.idName);
      expect(clothing.damaged, isFalse, reason: type.idName);
    }
  });

  test('construction skips the upgrade list and respects current defaults', () {
    final type = _CountingType();
    addTearDown(() {
      clothingTypes.remove(type.idName);
      itemTypes.remove(type.idName);
    });
    final first = Clothing(type.idName);
    expect(first.armor, same(armorUpgrades.values.first));
    type.intrinsicArmorId = 'ARMOR_MILITARY';
    final second = Clothing(type.idName);
    expect(second.armorId, 'ARMOR_MILITARY');
    final explicit = Clothing(type.idName, armorId: 'ARMOR_HIDDEN');
    expect(explicit.armorId, 'ARMOR_HIDDEN');
    expect(Clothing.fromJson(first.toJson()).armorId, first.armorId);
    expect(type.listsBuilt, 0);
  });
}
