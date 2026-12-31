import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  const type = 'WEAPON_MOLOTOV';

  for (final count in [1, 4]) {
    test('a full stack leaves all $count items in the loot pile', () {
      final equipped = Weapon(type, stackSize: 10);
      final member = Creature()..equippedWeapon = equipped;
      final source = Weapon(type, stackSize: count);
      final pile = <Item>[source];

      member.giveWeapon(source, pile);

      expect(member.equippedWeapon, same(equipped));
      expect(equipped.stackSize, 10);
      expect(pile, [source]);
      expect(source.stackSize, count);
    });

    test('the last free slot takes exactly one of $count items', () {
      final equipped = Weapon(type, stackSize: 9);
      final member = Creature()..equippedWeapon = equipped;
      final source = Weapon(type, stackSize: count);
      final pile = <Item>[source];

      member.giveWeapon(source, pile);

      expect(member.equippedWeapon, same(equipped));
      expect(equipped.stackSize, 10);
      expect(source.stackSize, count - 1);
      expect(pile, [if (count > 1) source]);
    });
  }

  test('equipping a different weapon still returns the old stack', () {
    final equipped = Weapon(type, stackSize: 10);
    final member = Creature()..equippedWeapon = equipped;
    final other = Weapon('WEAPON_22_REVOLVER');
    final pile = <Item>[other];

    member.giveWeapon(other, pile);

    expect(member.equippedWeapon, same(other));
    expect(pile, [equipped]);
    expect(equipped.stackSize, 10);
  });
}
