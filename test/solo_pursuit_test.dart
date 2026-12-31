import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  @override
  Future<String> getkey() async {
    if (keys.isEmpty) throw this;
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late Creature first;
  late Creature second;
  late Squad original;
  late int nextId;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.base;
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    original = Squad();
    squads.add(original);
    Creature recruit() {
      final person = Creature()
        ..align = Alignment.liberal
        ..base = sites.first
        ..location = sites.first
        ..squad = original;
      pool.add(person);
      return person;
    }

    first = recruit();
    second = recruit();
    activeSquad = original;
    activeSquadMember = second;
    nextId = gameState.nextSquadId;
  });
  void checkContext() {
    expect(chaseSequence, isNull);
    expect(encounter, isEmpty);
    expect(mode, GameMode.base);
    expect(squads, [original]);
    expect(activeSquad, same(original));
    expect(activeSquadMember, same(second));
    expect(gameState.nextSquadId, nextId);
  }

  setUp(() {
    final previous = chaseSequence;
    addTearDown(() {
      chaseSequence?.chaseAnimation.stop();
      chaseSequence = previous;
    });
    chaseSequence = null;
    reseedRNG(seed: 17);
  });

  test('an unopposed trip keeps squad order and a stable selection', () async {
    console = _Input([]);
    expect(await soloChaseSequence(first, 0), ChaseOutcome.victory);
    expect(first.squad, same(original));
    expect(original.members, [first, second]);
    checkContext();
  });

  test('after surrender the remaining member stays selected', () async {
    console = _Input([' ', 'g', ' ']);
    expect(await soloChaseSequence(first, 1), ChaseOutcome.capture);
    expect(first.squad, isNull);
    expect(first.site, same(sites.last));
    expect(original.members, [second]);
    checkContext();
  });

  test('a captured driver does not leave the next person selected', () async {
    final car = Vehicle('PICKUP');
    vehiclePool.add(car);
    activeSquadMember = first;
    console = _Input([' ', 'p', ' ']);
    expect(await soloChaseSequence(first, 1, v: car), ChaseOutcome.capture);
    expect(original.members, [second]);
    expect(activeSquad, same(original));
    expect(activeSquadMember, isNull);
    expect(activeSquadMemberIndex, -1);
    expect(gameState.nextSquadId, nextId);
  });

  test('leaving a car chase early restores the previous encounter', () async {
    final car = Vehicle('PICKUP');
    vehiclePool.add(car);
    encounter.add(second);
    final input = _Input([' ']);
    console = input;
    await expectLater(
      soloChaseSequence(first, 1, v: car),
      throwsA(same(input)),
    );
    expect(encounter, [second]);
    expect(first.carId, isNull);
    expect(first.isDriver, isFalse);
    expect(mode, GameMode.base);
    expect(activeSquadMember, same(second));
    expect(chaseSequence, isNull);
  });

  test(
    'an interrupted chase restores the base selection and membership',
    () async {
      final input = _Input([]);
      console = input;
      first.carId = 42;
      first.isDriver = true;
      await expectLater(soloChaseSequence(first, 1), throwsA(same(input)));
      expect(first.carId, 42);
      expect(first.isDriver, isTrue);
      expect(first.squad, same(original));
      expect(original.members, [first, second]);
      expect(mode, GameMode.base);
      checkContext();
    },
  );
}
