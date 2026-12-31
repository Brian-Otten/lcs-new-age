import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.command);
  final String command;
  final offers = <bool>[];

  @override
  Future<String> getkey() async {
    if (mode != GameMode.carChase || encounter.isEmpty) throw this;
    final options = buffer[12].map((cell) => cell.glyph).join().trim();
    if (!options.startsWith('D')) return ' ';
    offers.add(chaseSequence!.canpullover);
    if (offers.length == 2) throw this;
    return command;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  for (final (command, officer, maySurrender) in [
    ('d', CreatureTypeIds.deathSquad, false),
    ('f', CreatureTypeIds.deathSquad, false),
    ('f', CreatureTypeIds.cop, true),
    ('0', CreatureTypeIds.deathSquad, true),
  ]) {
    test('surrender after $command against $officer', () async {
      final oldState = gameState;
      final oldConsole = console;
      final oldChase = chaseSequence;
      addTearDown(() {
        chaseSequence?.chaseAnimation.stop();
        chaseSequence = oldChase;
        gameState = oldState;
        console = oldConsole;
        reseedRNG();
      });
      gameState = GameState()..mode = GameMode.site;
      final city = City('Washington', 'DC', '');
      cities.add(city);
      city.addDistrict('Central', '').addSites([SiteType.warehouse]);
      final chase = chaseSequence = ChaseSequence(sites.single)
        ..canpullover = true;
      squads.add(Squad());
      activeSquad = squads.single;
      final ours = Vehicle(VehicleTypeIds.policeCar);
      vehiclePool.add(ours);
      final driver = Creature()
        ..name = 'Driver'
        ..squad = activeSquad
        ..align = Alignment.liberal
        ..carId = ours.id
        ..isDriver = true;
      final theirs = Vehicle(VehicleTypeIds.policeCar);
      chase.enemycar.add(theirs);
      chase.enemyCarDistance[theirs] = 22;
      encounter.add(
        Creature()
          ..typeId = officer
          ..align = Alignment.conservative
          ..carId = theirs.id
          ..isDriver = true,
      );
      final input = _Input(command);
      console = input;
      reseedRNG(seed: 17);
      await expectLater(carChaseSequence(), throwsA(same(input)));
      expect(
        driver.wantedForCrimes[Crime.resistingArrest],
        command == '0' ? 0 : 1,
      );
      expect(input.offers, [true, maySurrender]);
    });
  }
}
