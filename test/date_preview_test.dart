import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

class _BrokenConsole extends Console {
  @override
  void move(int y, int x) => throw StateError('Cannot draw');
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(erase);

  test('the preview hides real gear without consuming ammunition', () {
    final weapon = Weapon('WEAPON_22_REVOLVER')..ammo = 4;
    final spare = Ammo('AMMO_22', stackSize: 17);
    final armor = Clothing('CLOTHING_ARMYARMOR')..damaged = true;
    final person = Creature()
      ..equippedWeapon = weapon
      ..spareAmmo = spare
      ..equippedClothing = armor;

    printDatePreview(person);
    final line = console.buffer[6].map((cell) => cell.glyph).join();
    expect(line, startsWith('Weapon: '));
    expect(line, isNot(contains(weapon.type.shortName)));
    expect(
      console.buffer[7].map((cell) => cell.glyph).join(),
      startsWith('Clothes: Clothes'),
    );
    expect(person.equippedWeapon, same(weapon));
    expect(weapon.ammo, 4);
    expect(person.spareAmmo, same(spare));
    expect(spare.stackSize, 17);
    expect(person.equippedClothing, same(armor));
    expect(armor.damaged, isTrue);
  });

  test('repeated previews preserve a thrown stack and empty clothing slot', () {
    final stack = Weapon('WEAPON_MOLOTOV', stackSize: 6);
    final person = Creature()..equippedWeapon = stack;
    printDatePreview(person);
    printDatePreview(person);
    expect(person.equippedWeapon, same(stack));
    expect(stack.stackSize, 6);
    expect(person.spareAmmo, isNull);
    expect(person.equippedClothing, isNull);
  });

  test('drawing failures restore the original gear', () {
    final original = console;
    addTearDown(() => console = original);
    console = _BrokenConsole();
    final weapon = Weapon('WEAPON_22_REVOLVER');
    final person = Creature()..equippedWeapon = weapon;
    expect(() => printDatePreview(person), throwsStateError);
    expect(person.equippedWeapon, same(weapon));
    expect(person.equippedClothing, isNull);
  });
}
