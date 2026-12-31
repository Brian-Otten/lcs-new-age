import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/sort_creatures.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  const screen = SortingScreens.liberals;

  test('no sorting preserves the original roster even on long lists', () {
    activeSortingChoice[screen] = CreatureSortMethod.none;
    final roster = List.generate(80, (i) => Creature()..name = 'Member $i');
    final order = roster.map((member) => member.id).toList();
    sortLiberals(roster, screen);
    expect(roster.map((member) => member.id), order);
  });

  test('location and name sorts by name within each location', () {
    activeSortingChoice[screen] = CreatureSortMethod.locationAndName;
    final roster = [
      Creature()
        ..name = 'Zoe'
        ..locationId = 'Site2',
      Creature()..name = 'Kim',
      Creature()
        ..name = 'Ben'
        ..locationId = 'Site2',
      Creature()
        ..name = 'Max'
        ..locationId = 'Site1',
      Creature()..name = 'Amy',
      Creature()
        ..name = 'Lou'
        ..locationId = 'Site1',
    ];
    sortLiberals(roster, screen);
    expect(roster.map((member) => member.name), [
      'Amy',
      'Kim',
      'Lou',
      'Max',
      'Ben',
      'Zoe',
    ]);
  });
}
