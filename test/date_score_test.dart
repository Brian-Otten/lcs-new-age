import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature member;
  late Creature contact;
  late DatingSession date;

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
    final home = sites.single;
    member = Creature()
      ..align = Alignment.liberal
      ..location = home
      ..base = home;
    pool.add(member);
    contact = Creature.fromId(CreatureTypeIds.janitor)
      ..align = Alignment.conservative
      ..location = home;
    date = DatingSession(member.id, city)..dates.add(contact);
    stats.kidnappings = 7;
    reseedRNG(seed: 2);
  });

  test('one contact transferred to the base counts once', () async {
    console = _Input([' ', 'e', ' ', ' ', ' ', 'Enter']);
    await completeDate(date, member);

    expect(interrogationSessions.single.hostage, same(contact));
    expect(contact.base, same(member.base));
    expect(date.dates, isEmpty);
    expect(stats.kidnappings, 8);
  });

  test('breaking off the date leaves the count alone', () async {
    console = _Input([' ', 'd']);
    await completeDate(date, member);

    expect(interrogationSessions, isEmpty);
    expect(date.dates, isEmpty);
    expect(stats.kidnappings, 7);
  });
}
