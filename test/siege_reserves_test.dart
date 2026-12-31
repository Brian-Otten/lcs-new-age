import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/advance.dart';
import 'package:lcs_new_age/sitemode/fight.dart' show autopromote;

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  late Squad defense;
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.homelessEncampment,
    ]);
    home = sites.first..siege.activeSiegeType = SiegeType.police;
    defense = Squad();
    squads.add(defense);
    activeSquad = defense;
  });

  Creature resident({Squad? team}) {
    final p = Creature()
      ..align = Alignment.liberal
      ..location = home
      ..squad = team;
    pool.add(p);
    return p;
  }

  test(
    'the last available reserve keeps the defense alive at end of round',
    () async {
      final oldConsole = console;
      addTearDown(() => console = oldConsole);
      console = _Input();
      mode = GameMode.site;
      activeSite = home;
      final fallen = resident(team: defense)..alive = false;
      final reserve = resident();
      await creatureadvance();
      expect(squad, [reserve]);
      expect(reserve.squad, same(defense));
      expect(fallen.squadId, isNull);
      expect(fallen.location, same(home));
    },
  );

  test(
    'surviving defenders keep their places and replacements follow roster order',
    () {
      final survivors = List.generate(5, (_) => resident(team: defense));
      final fallen = resident(team: defense)..alive = false;
      final reserve = resident();
      final next = resident();
      autopromote(home);
      autopromote(home);
      expect(squad, [...survivors, reserve]);
      expect(next.squad, isNull);
      expect(fallen.squadId, isNull);
    },
  );

  test(
    'reserve selection skips dead, nonlocal and already assigned members',
    () {
      final other = Squad();
      squads.add(other);
      final defender = resident(team: defense);
      resident()..location = sites.last;
      resident()..alive = false;
      resident()..align = Alignment.conservative;
      final elsewhere = resident(team: other);
      final reserve = resident();
      autopromote(home);
      expect(squad, [defender, reserve]);
      expect(other.members, [elsewhere]);
    },
  );
}
