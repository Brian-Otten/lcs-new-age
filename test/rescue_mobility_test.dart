import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/miscactions.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature carrier;

  Creature injuredPrisoner() {
    final inmate = Creature()
      ..align = Alignment.liberal
      ..location = activeSite;
    (inmate.body as HumanoidBody).lowerSpine = InjuryState.untreated;
    pool.add(inmate);
    return inmate;
  }

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.site;
    console = _Input();
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    activeSite = sites.last;
    squads.add(Squad());
    activeSquad = squads.single;
    carrier = Creature()
      ..align = Alignment.liberal
      ..base = sites.first
      ..squad = activeSquad;
    pool.add(carrier);
  });

  test(
    'injured inmates cannot walk out or carry each other when the rescuer is occupied',
    () async {
      carrier.prisoner = Creature();
      final inmates = [injuredPrisoner(), injuredPrisoner()];

      await partyrescue(TileSpecial.policeStationLockup);

      expect(squad, [carrier]);
      for (final inmate in inmates) {
        expect(inmate.location, same(activeSite));
        expect(inmate.squad, isNull);
        expect(inmate.justEscaped, isFalse);
        expect(inmate.wantedForCrimes[Crime.escapingPrison], 0);
      }
    },
  );

  test('a free rescuer can carry one injured inmate', () async {
    final first = injuredPrisoner();
    final second = injuredPrisoner();

    await partyrescue(TileSpecial.policeStationLockup);

    expect(carrier.prisoner, same(first));
    expect(first.justEscaped, isTrue);
    expect(second.location, same(activeSite));
    expect(squad, [carrier]);
  });

  test('an inmate with a wheelchair can leave without being carried', () async {
    carrier.prisoner = Creature();
    final inmate = injuredPrisoner()..hasWheelchair = true;

    await partyrescue(TileSpecial.policeStationLockup);

    expect(squad, [carrier, inmate]);
    expect(inmate.justEscaped, isTrue);
  });
}
