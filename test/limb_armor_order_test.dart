import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/items/armor_upgrade.dart';
import 'package:lcs_new_age/items/clothing.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  late Clothing suit;
  final left = BodyPart('Left Arm');
  final right = BodyPart('Right Arm');

  setUp(() {
    final armor = armorUpgrades.values.firstWhere((a) => a.limbArmor > 1);
    suit = Clothing('CLOTHING_CLOTHES', armorId: armor.idName);
  });

  test('damage on opposite limbs compares in opposite directions', () {
    final a = suit.clone()..setLimbArmor(left, 0);
    final b = suit.clone()..setLimbArmor(right, 0);
    expect(a.compareTo(b), isNot(0));
    expect(a.compareTo(b).sign, -b.compareTo(a).sign);
    final forward = [a, b, suit]..sort();
    final backward = [suit, b, a]..sort();
    expect(forward, backward);
  });

  test('equivalent protection stacks regardless of damage history', () {
    final a = suit.clone()
      ..setLimbArmor(left, 1)
      ..setLimbArmor(right, 0);
    final b = suit.clone()
      ..setLimbArmor(right, 0)
      ..setLimbArmor(left, 1);
    a.merge(b);
    expect(a.stackSize, 2);
    expect(b.stackSize, 0);
    final restored = suit.clone()..setLimbArmor(left, suit.maxLimbArmor);
    expect(restored.compareTo(suit), 0);
  });
}
