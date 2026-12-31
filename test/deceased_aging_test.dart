import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'only living members recover and change roles on their birthday',
    () async {
      final oldState = gameState;
      addTearDown(() => gameState = oldState);
      gameState = GameState()
        ..disbanding = true
        ..date = DateTime(2024, 2, 29);
      Creature teenager() => Creature()
        ..type = creatureTypes[CreatureTypeIds.teenager]!
        ..birthDate = DateTime(2006, 3, 1);
      final deceased = teenager()
        ..alive = false
        ..blood = 0;
      final living = teenager()..blood = 5;
      pool.addAll([deceased, living]);

      await advanceRosterDay();

      expect(deceased.daysSinceDeath, 1);
      expect(deceased.blood, 0);
      expect(deceased.type.id, CreatureTypeIds.teenager);
      expect(living.daysSinceDeath, 0);
      expect(living.blood, 6);
      expect(living.type.id, CreatureTypeIds.politicalActivist);
    },
  );
}
