import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;
  final clicked = <String?>[];

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event is String) return event;
    final (y, x) = event as (int, int);
    clicked.add(buffer[y][x].mouseClickKey);
    handleMouseClick(y, x);
    return super.getkey();
  }
}

class _State extends GameState {
  int lookups = 0;
  @override
  Site? siteById(int? id) {
    lookups++;
    return super.siteById(id);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _State state;
  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    state = _State();
    gameState = state;
    for (final name in ['North', 'South']) {
      final city = City(name, name, '');
      cities.add(city);
      city.addDistrict('Center', '').addSites(List.filled(3, SiteType.warehouse));
    }
  });

  Creature member(Site base) {
    final person = Creature()
      ..align = Alignment.liberal
      ..name = 'Sam &Bob'
      ..location = base
      ..base = base;
    pool.add(person);
    return person;
  }

  test('clicking the name on page two assigns only the visible member',
      () async {
    final people = List.generate(20, (_) => member(sites.first));
    final input = _Input([(3, 51), ']', (2, 9), 'Enter']);
    console = input;
    await assignNewBasesToTheSquadless();
    expect(input.clicked, ['2', 'A']);
    expect(people.last.base, same(sites[1]));
    expect(people.first.base, same(sites.first));
  });

  test('sieges and city boundaries block clicks and shortcuts alike', () async {
    final besieged = member(sites[1]);
    sites[1].siege.activeSiegeType = SiegeType.police;
    final distant = member(sites.last);
    final input = _Input([(2, 0), (3, 5), 'a', 'b', 'Enter']);
    console = input;
    await assignNewBasesToTheSquadless();
    expect(input.clicked, [null, null]);
    expect(besieged.base, same(sites[1]));
    expect(distant.base, same(sites.last));
  });

  test('redrawing a full page does not scan the world for each base',
      () async {
    for (var i = 0; i < 19; i++) {
      member(sites.first);
    }
    state.lookups = 0;
    console = _Input(['2', 'a', 'Enter']);
    await assignNewBasesToTheSquadless();
    expect(state.lookups, 0);
    expect(pool.first.baseId, sites[1].id);
  });
}
