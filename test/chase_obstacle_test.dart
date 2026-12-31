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
  _Input(this.testKey);
  final String testKey;
  int presses = 0;
  bool seen = false;
  String? before;
  String? after;

  @override
  Future<String> getkey() async {
    final actions = buffer[12].map((cell) => cell.glyph).join();
    presses++;
    if (presses == 1) return ' ';
    if (presses == 2) return 'd';
    if (seen) {
      after = actions;
      throw this;
    }
    if (actions.contains('D-')) {
      seen = true;
      before = actions;
      return testKey;
    }
    if (actions.contains('Drive hard') || presses > 8) throw this;
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  for (final key in ['b', 'p']) {
    test('a hidden $key cannot bypass a car chase obstacle', () async {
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
      for (int seed = 0; seed < 30; seed++) {
        final input = _Input(key);
        console = input;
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
          ..rawSkill[Skill.driving] = 5;
        final pursuer = Creature()
          ..typeId = CreatureTypeIds.gangMember
          ..align = Alignment.conservative
          ..rawAttributes[Attribute.agility] = 1;
        encounter.add(pursuer);
        chase.canpullover = true;
        final ours = Vehicle(VehicleTypeIds.sportsCar);
        vehiclePool.add(ours);
        runner
          ..carId = ours.id
          ..isDriver = true;
        final theirs = Vehicle(VehicleTypeIds.policeCar);
        chase.enemycar.add(theirs);
        chase.enemyCarDistance[theirs] = 25;
        pursuer
          ..carId = theirs.id
          ..isDriver = true;

        reseedRNG(seed: seed);
        try {
          await carChaseSequence();
        } on _Input {
          if (!input.seen) continue;
          expect(input.before, isNot(contains('Bail out')));
          expect(input.before, isNot(contains('Pull over')));
          expect(input.after, input.before);
          expect(mode, GameMode.carChase);
          expect(vehiclePool, [ours]);
          expect(runner.squad, same(activeSquad));
          return;
        } finally {
          chase.chaseAnimation.stop();
        }
      }
      fail('No obstacle tested');
    });
  }
}
