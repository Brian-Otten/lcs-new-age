import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.command, this.pursuer);
  final String command;
  final Vehicle pursuer;
  int contacts = 0;
  bool acted = false;

  String line(int y) => buffer[y].map((cell) => cell.glyph).join().trim();

  @override
  Future<String> getkey() async {
    if (mode != GameMode.carChase || encounter.isEmpty) throw this;
    if (line(12).startsWith('D')) {
      if (acted) throw this;
      acted = true;
      return command;
    }
    // A close pass announces the car before drawing the result on line 10.
    if (line(9).startsWith(pursuer.fullName()) && line(10).isEmpty) {
      contacts++;
    }
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final (command, seed, expected) in [
    ('d', 17, 1),
    ('f', 17, 1),
    ('d', 9, 0), // The squad opens a gap before contact.
  ]) {
    test('close passes after one $command command (seed $seed)', () async {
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
      final chase = chaseSequence = ChaseSequence(sites.single);
      squads.add(Squad());
      activeSquad = squads.single;
      final ours = Vehicle(VehicleTypeIds.policeCar);
      vehiclePool.add(ours);
      Creature()
        ..name = 'Driver'
        ..squad = activeSquad
        ..align = Alignment.liberal
        ..carId = ours.id
        ..isDriver = true;
      final theirs = Vehicle(VehicleTypeIds.policeCar);
      chase.enemycar.add(theirs);
      chase.enemyCarDistance[theirs] = 0;
      encounter.add(
        Creature()
          ..typeId = CreatureTypeIds.gangMember
          ..align = Alignment.conservative
          ..carId = theirs.id
          ..isDriver = true,
      );
      final input = _Input(command, theirs);
      console = input;
      reseedRNG(seed: seed);
      await expectLater(carChaseSequence(), throwsA(same(input)));
      expect(input.acted, isTrue);
      expect(input.contacts, expected);
    });
  }
}
