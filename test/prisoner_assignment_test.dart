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

  @override
  Future<String> getkey() async {
    final key = keys.removeAt(0);
    if (key == 'click') {
      expect(buffer[2].skip(4).take(3).map((cell) => cell.glyph).join(), 'A&B');
      expect(buffer[2][4].mouseClickKey, 'A');
      return buffer[2][4].mouseClickKey!;
    }
    if (key == 'cancel') {
      expect(buffer[2][25].glyph, '0');
      return 'Escape';
    }
    return key;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late Creature lead;

  Creature prisoner(String name) {
    final person = Creature()
      ..align = Alignment.conservative
      ..location = sites.first
      ..name = name;
    pool.add(person);
    return person;
  }

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.apartment,
    ]);
    lead = Creature()
      ..align = Alignment.liberal
      ..base = sites.first
      ..location = sites.first
      ..activity = Activity(ActivityType.recruiting);
    pool.add(lead);
  });

  test('clicking the name on the second page selects that prisoner', () async {
    prisoner('Away').location = sites.last;
    prisoner('Deceased').alive = false;
    for (int i = 0; i < 20; i++) {
      prisoner('First page $i');
    }
    final last = prisoner('A&B');
    console = _Input(['i', ']', 'click', 'Enter']);
    await assignTask(lead);
    expect(lead.activity.type, ActivityType.interrogation);
    expect(lead.activity.creature, same(last));
  });

  test(
    'a blank skill list displays zero and Escape preserves the plan',
    () async {
      prisoner('One').rawSkill.clear();
      prisoner('Two');
      console = _Input(['i', 'cancel', 'Enter']);
      await assignTask(lead);
      expect(lead.activity.type, ActivityType.recruiting);
    },
  );

  test('with one local prisoner there is no selection screen', () async {
    final person = prisoner('One');
    console = _Input(['i', 'Enter']);
    await assignTask(lead);
    expect(lead.activity.creature, same(person));
  });
}
