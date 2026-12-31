import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing_type.dart';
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
    final old = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = old;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
  });

  Creature tailor() {
    final member = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first
      ..activity = Activity(ActivityType.recruiting);
    pool.add(member);
    return member;
  }

  for (final (letter, arrow) in [('l', 'Down'), ('a', 'Up')]) {
    test('follow selection onto another page with $arrow', () async {
      final person = tailor();
      final input = _Input(['d', '3', letter, arrow, 'Enter', 'Enter']);
      console = input;
      await assignTask(person);
      final id = person.activity.idString!.split(':').first;
      final selected = clothingTypes[id]!.name;
      final rows = input.screens[4].split('\n').skip(2).take(12);
      expect(
        rows.any(
          (r) => r.startsWith('A - $selected') || r.contains(' - $selected '),
        ),
        isTrue,
        reason: '$selected should be on the visible page.',
      );
    });
  }

  test(
    'the page shortcut still browses without changing the preview',
    () async {
      final input = _Input(['d', '3', 'a', ']', 'Enter', 'Enter']);
      console = input;
      await assignTask(tailor());
      final old = input.screens[3].split('\n');
      final after = input.screens[4].split('\n');
      expect(old[2], isNot(after[2]));
      expect(old[17], after[17]);
    },
  );
}
