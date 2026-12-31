import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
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
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = [' ', 'd', ' ', ' ', ' ', ' ', ' '];

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final inCar in [false, true]) {
    test(
      'a single ${inCar ? "driving" : "running"} turn applies bleeding once',
      () async {
        final oldState = gameState;
        final oldConsole = console;
        final oldChase = chaseSequence;
        addTearDown(() {
          chaseSequence?.chaseAnimation.stop();
          chaseSequence = oldChase;
          gameState = oldState;
          console = oldConsole;
        });
        console = _Input();
        gameState = GameState()..mode = GameMode.site;
        final city = City('Washington', 'DC', '');
        cities.add(city);
        city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
        final chase = chaseSequence = ChaseSequence(sites.single);
        squads.add(Squad());
        activeSquad = squads.single;
        final runner = Creature()
          ..align = Alignment.liberal
          ..squad = activeSquad
          ..birthDate = DateTime(1995)
          ..rawAttributes[Attribute.agility] = 20
          ..rawSkill[Skill.driving] = 20;
        final pursuer = Creature()
          ..typeId = CreatureTypeIds.gangMember
          ..align = Alignment.conservative
          ..rawAttributes[Attribute.agility] = 1;
        encounter.add(pursuer);
        if (inCar) {
          final ours = Vehicle(VehicleTypeIds.sportsCar);
          vehiclePool.add(ours);
          runner
            ..carId = ours.id
            ..isDriver = true;
          final theirs = Vehicle(VehicleTypeIds.policeCar);
          chase.enemycar.add(theirs);
          chase.enemyCarDistance[theirs] = 45;
          pursuer
            ..carId = theirs.id
            ..isDriver = true;
        }
        final before = runner.blood;
        runner.body.parts.first.bleeding = 3;
        reseedRNG(seed: 123);

        final result = inCar
            ? await carChaseSequence()
            : await footChaseSequence();

        expect(result, ChaseOutcome.escape);
        expect(runner.blood, before - 3);
      },
    );
  }
}
