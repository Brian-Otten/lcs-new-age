import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/flag.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/utils/colors.dart';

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
  });

  test('crafting previews keep both heat and difficulty visible', () {
    console = Console();
    flagMenuDetail(
      flagTypes.values.first,
      difficulty: 5,
      costLine: r'Cost: $40',
      costColor: lightGray,
    );
    final row = console.buffer[21].map((cell) => cell.glyph).join();
    expect(row, contains('Heat: '));
    expect(row, contains('Difficulty: Above Average'));
  });

  test('the flag selection preview labels its price once', () async {
    final input = _Input(['Escape']);
    console = input;
    await selectAndFlyFlag(sites.first);
    expect(input.screens.single, contains('Cost: '));
    expect(input.screens.single, isNot(contains('Cost: Cost:')));
  });
}
