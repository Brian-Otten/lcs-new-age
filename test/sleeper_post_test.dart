import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  test(
    'a sleeper recruited at the courthouse reports to the police station',
    () async {
      final oldState = gameState;
      final oldConsole = console;
      addTearDown(() {
        gameState = oldState;
        console = oldConsole;
        reseedRNG();
      });
      gameState = GameState();
      console = _Input();
      final city = City('City', 'City', '');
      cities.add(city);
      city.addDistrict('Central', '').addSites([
        SiteType.whiteHouse,
        SiteType.ceoHouse,
        SiteType.courthouse,
        SiteType.policeStation,
        SiteType.homelessEncampment,
      ]);
      final office = sites.firstWhere((s) => s.type == SiteType.courthouse);
      final station = sites.firstWhere((s) => s.type == SiteType.policeStation);
      final recruiter = Creature()
        ..align = Alignment.liberal
        ..sleeperAgent = true
        ..juice = 1000
        ..location = office
        ..workLocation = office
        ..base = office;
      pool.add(recruiter);
      // Initialize the incumbent before seeding the courthouse encounter.
      final _ = uniqueCreatures.president;
      reseedRNG(seed: 5);
      await sleeperRecruit(recruiter, {});

      expect(pool, hasLength(2));
      final recruit = pool.last;
      expect(recruit.sleeperAgent, isTrue);
      expect(recruit.hireId, recruiter.id);
      expect(recruit.workSite, same(station));
      expect(recruit.location, same(station));
      expect(recruit.base, same(station));
      expect(station.mapped, isTrue);
      expect(recruiter.location, same(office));
    },
  );
}
