import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/aging.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState()..disbanding = true;
  });

  test('leap birthdays still occur exactly once in a leap year', () {
    final birthday = DateTime(2008, 2, 29);
    expect(isBirthday(birthday, DateTime(2024, 2, 28)), isFalse);
    expect(isBirthday(birthday, DateTime(2024, 2, 29)), isTrue);
    expect(isBirthday(birthday, DateTime(2024, 3, 1)), isFalse);
  });

  test(
    'a child born on February 29 becomes a teenager when age reaches 13',
    () async {
      final child = Creature()
        ..type = creatureTypes[CreatureTypeIds.childLaborer]!
        ..birthDate = DateTime(2012, 2, 29);
      pool.add(child);
      gameState.date = DateTime(2025, 2, 27);
      await advanceRosterDay();
      expect(child.age, 12);
      expect(child.type.id, CreatureTypeIds.childLaborer);

      await advanceRosterDay();
      expect(child.age, 13);
      expect(child.type.id, CreatureTypeIds.teenager);
    },
  );

  test(
    'a teenager born on February 29 becomes an activist when age reaches 18',
    () async {
      final teen = Creature()
        ..type = creatureTypes[CreatureTypeIds.teenager]!
        ..birthDate = DateTime(2008, 2, 29);
      pool.add(teen);
      gameState.date = DateTime(2026, 2, 28);
      await advanceRosterDay();
      expect(teen.age, 18);
      expect(teen.type.id, CreatureTypeIds.politicalActivist);
    },
  );

  test(
    'ordinary birthdays still trigger on their exact date in leap years',
    () async {
      final teen = Creature()
        ..type = creatureTypes[CreatureTypeIds.teenager]!
        ..birthDate = DateTime(2006, 3, 1);
      pool.add(teen);
      gameState.date = DateTime(2024, 2, 28);
      await advanceRosterDay();
      expect(teen.age, 17);
      expect(teen.type.id, CreatureTypeIds.teenager);
      await advanceRosterDay();
      expect(teen.age, 18);
      expect(teen.type.id, CreatureTypeIds.politicalActivist);
    },
  );
}
