import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/talk/talk_in_combat.dart';
import 'package:lcs_new_age/utils/colors.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    squads.add(Squad());
    activeSquad = squads.single;
  });

  test(
    'unavailable combat actions ignore keys and provide no click targets',
    () async {
      final input = _Input(['b', 'c', 'd', 'e']);
      console = input;
      final speaker = Creature()..squad = activeSquad;
      final target = Creature()
        ..typeId = CreatureTypeIds.gangMember
        ..isWillingToTalk = false;

      expect(await talkInCombat(speaker, target), isFalse);

      expect(input.keys, isEmpty);
      for (final row in [12, 13, 14]) {
        final letter = input.buffer[row][1];
        expect(letter.mouseClickKey, isNull);
        expect(letter.foreground, darkGray);
      }
      expect(input.buffer[11][1].mouseClickKey, 'A');
      expect(input.buffer[15][1].mouseClickKey, 'E');
    },
  );

  test('a willing officer and a living hostage enable all options', () async {
    final input = _Input(['e']);
    console = input;
    final speaker = Creature()
      ..squad = activeSquad
      ..prisoner = (Creature()..align = Alignment.conservative);
    final officer = Creature()
      ..typeId = CreatureTypeIds.cop
      ..isWillingToTalk = true;

    expect(await talkInCombat(speaker, officer), isFalse);

    for (int i = 0; i < 5; i++) {
      expect(input.buffer[11 + i][1].mouseClickKey, 'ABCDE'[i]);
    }
  });
}
