import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  int nameWrites = 0;
  @override
  Future<String> getkey() async => ' ';

  @override
  void move(int y, int x) {
    if (y == 12 && x == 2) nameWrites++;
    super.move(y, x);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature worker;
  late _Input input;

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldPosition = (locx, locy, locz);
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      locx = oldPosition.$1;
      locy = oldPosition.$2;
      locz = oldPosition.$3;
      resetSiteMap();
      reseedRNG();
    });
    gameState = GameState()..mode = GameMode.site;
    activeSite = Site(SiteType.bank);
    console = input = _Input();
    locx = locy = 10;
    locz = 0;
    siteAlarm = true;
    worker = Creature()
      ..typeId = CreatureTypeIds.officeWorker
      ..align = Alignment.conservative
      ..name = 'Worker';
    encounter.add(worker);
  });

  test(
    'a redraw cannot make a wounded opponent flee before their turn',
    () async {
      worker.blood = 1;
      printEncounter();
      expect(worker.nonCombatant, isFalse);
      expect(console.buffer[12][2].glyph, 'W');

      await enemyMemberAttacks(worker, encounter);
      expect(worker.nonCombatant, isTrue);
      expect(encounter, isEmpty);
    },
  );

  test('a known noncombatant is displayed in lowercase immediately', () {
    worker.nonCombatant = true;
    printEncounter();
    expect(console.buffer[12][2].glyph, 'w');
    expect(console.buffer[12][2].foreground, darkRed);
  });

  test('repainting a room preserves the next gameplay roll', () {
    reseedRNG(seed: 19);
    final expected = nextRngSeed;
    reseedRNG(seed: 19);
    printSiteMapSmall(locx, locy, locz);
    printSiteMapSmall(locx, locy, locz);
    expect(nextRngSeed, expected);
  });

  test('a loot marker does not redraw the encounter a second time', () {
    currentTile.loot = true;
    printSiteMapSmall(locx, locy, locz);
    expect(input.nameWrites, 1);
    expect(console.buffer[24][57].glyph, 'L');
  });
}
