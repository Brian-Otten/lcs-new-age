import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/activities/sleeper_join_lcs.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = ['b', ' '];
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
    console = _Input();
    makeWorld();
  });

  test(
    'a sleeper without a specific work site joins the occupied local safehouse',
    () async {
      final local = cities[1];
      final home = local.sites.firstWhere(
        (s) => s.type == SiteType.homelessEncampment,
      );
      final recruiter = Creature()
        ..align = Alignment.liberal
        ..location = home
        ..base = home;
      activeSite = local.sites.firstWhere((s) => s.type == SiteType.publicPark);
      final author = Creature.fromId(CreatureTypeIds.author);
      pool.addAll([recruiter, author]);
      await sleeperizePrompt(author, recruiter, 1);
      expect(author.location?.city, same(local));
      expect(author.site, isNull);
      author.activity = Activity(ActivityType.sleeperJoinLcs);
      await doActivitySleeperJoinLCS([author]);
      expect(author.site, same(home));
      expect(author.base, same(home));
      expect(author.sleeperAgent, isFalse);
    },
  );

  test('a sleeper can still fall back to another city when stranded', () async {
    final local = cities[1];
    for (final site in local.sites) {
      site.controller = SiteController.unaligned;
    }
    final agent = Creature()
      ..location = local.districts.first
      ..sleeperAgent = true
      ..activity = Activity(ActivityType.sleeperJoinLcs);
    await doActivitySleeperJoinLCS([agent]);
    expect(agent.site?.city, same(cities.first));
    expect(agent.sleeperAgent, isFalse);
  });
}
