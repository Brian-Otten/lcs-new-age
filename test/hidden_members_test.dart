import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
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
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Center', '').addSites([SiteType.warehouse]);
    pool.add(
      Creature()
        ..name = 'Missing'
        ..align = Alignment.liberal
        ..base = sites.first
        ..hidingDaysLeft = -1,
    );
  });

  test('an out-of-contact member cannot make the base playable', () async {
    final member = pool.single;
    expect(member.isActiveLiberal, isFalse);
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.hiding);
    member.hidingDaysLeft = 0;
    member.location = member.base;
    expect(member.isActiveLiberal, isTrue);
    expect(await checkForVision(), isFalse);
  });

  test('the Away count and list both include indefinite hiding', () async {
    pool.add(
      Creature()
        ..name = 'Returning'
        ..align = Alignment.liberal
        ..hidingDaysLeft = 2,
    );
    final input = _Input(['7', 'Enter', 'Enter']);
    console = input;
    await reviewAssetsAndFormSquads();
    expect(input.screens.first, contains('Active Liberals (0)'));
    expect(input.screens.first, contains('Away (2)'));
    expect(input.screens[1], contains('Missing'));
    expect(input.screens[1], contains('<No Contact>'));
    expect(input.screens[1], contains('2 Days'));
  });
}
