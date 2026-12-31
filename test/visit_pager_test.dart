import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/plan_site_visit.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/game_options.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<String> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (!event.startsWith('click ')) return event;
    final label = event.substring(6);
    for (int y = 0; y < buffer.length; y++) {
      final x = buffer[y].map((c) => c.glyph).join().indexOf(label);
      if (x == -1) continue;
      expect(buffer[y][x].mouseClickKey, isNotNull, reason: label);
      handleMouseClick(y, x);
      return checkkey();
    }
    fail('No button labelled $label');
  }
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
    final previous = gameOptions.interfacePgUp;
    addTearDown(() => gameOptions.interfacePgUp = previous);
    makeWorld();
    final home = cities[1].sites.firstWhere(
      (s) => s.type == SiteType.homelessEncampment,
    );
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..location = home
      ..base = home
      ..squad = activeSquad;
  });

  for (final previous in ['[', ';']) {
    test('Manhattan paging by mouse with previous key $previous', () async {
      gameOptions.interfacePgUp = previous;
      final input = _Input([
        'b', 'click Next', 'click Previous', 'click Next', 'a',
      ]);
      console = input;
      await planSiteVisit();
      expect(input.events, isEmpty);
      expect(activeSquad!.activity.location?.type, SiteType.prison);
    });
  }
}
