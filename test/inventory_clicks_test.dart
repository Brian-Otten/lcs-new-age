import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';

import 'test_support.dart';

class _Clicks extends Console {
  _Clicks(this.clicks);
  final List<(int, int)> clicks;
  @override
  Future<String> getkey() async {
    if (clicks.isEmpty) return 'Enter';
    final (y, x) = clicks.removeAt(0);
    final key = buffer[y][x].mouseClickKey;
    expect(key, isNotNull, reason: 'inactive cell at ($y, $x)');
    return key!;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
  });

  test(
    'a click on the item title selects the same slot as its letter',
    () async {
      final destination = <Item>[];
      final source = <Item>[
        Weapon('WEAPON_22_REVOLVER'),
        Weapon('WEAPON_9MM_HANDGUN'),
      ];
      final selected = source.last;
      console = _Clicks([(10, 32)]);
      await moveLoot(destination, source);
      expect(destination.single, same(selected));
      expect(source, hasLength(1));
    },
  );

  test(
    'clicking the page controls and a label retains the selected slot',
    () async {
      final source = <Item>[
        for (final id in weaponTypes.keys.take(19)) Weapon(id),
      ];
      final destination = <Item>[];
      final last = source.last;
      console = _Clicks([(17, 53), (10, 1), (17, 1)]);
      await moveLoot(destination, source);
      expect(destination.single, same(last));
      expect(source, hasLength(18));
    },
  );
}
