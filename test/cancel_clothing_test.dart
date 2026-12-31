import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/basemode/activities.dart';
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

  test(
    'Escape discards the preview and leaves the original task intact',
    () async {
      final person = tailor();
      final original = person.activity;
      final input = _Input(['d', '3', 'a', 'Escape', 'Enter']);
      console = input;
      await assignTask(person);
      expect(input.screens[3], contains('Escape - Cancel Making Clothing'));
      expect(person.activity, same(original));
    },
  );

  test('Enter commits the selected clothing and armor', () async {
    final person = tailor();
    console = _Input(['d', '3', 'a', 'Enter', 'Enter']);
    await assignTask(person);
    expect(person.activity.type, ActivityType.makeClothing);
    expect(person.activity.idString, endsWith(':ARMOR0'));
  });
}
