import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_sleepers.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/activities/solo_activities.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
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
    makeWorld();
  });

  test('a hospital employee can take and complete sleeper orders', () async {
    final home = sites.firstWhere((s) => s.type == SiteType.homelessEncampment);
    final hospital = sites.firstWhere(
      (s) => s.type == SiteType.universityHospital,
    );
    final recruiter = Creature()
      ..align = Alignment.liberal
      ..location = home
      ..base = home;
    final doctor = Creature.fromId(CreatureTypeIds.doctor)
      ..workLocation = hospital
      ..boss = recruiter;
    pool.addAll([recruiter, doctor]);
    console = _Input(['b', 'a', 'c', 'Enter', 'Enter', ' ']);
    await sleeperizePrompt(doctor, recruiter, 1);
    expect(doctor.site, same(hospital));
    expect(doctor.sleeperAgent, isTrue);

    await activateSleepers();
    expect(doctor.activity.type, ActivityType.sleeperJoinLcs);
    expect(doctor.hospitalized, isFalse);
    await soloActivities(false);
    expect(doctor.sleeperAgent, isFalse);
    expect(doctor.site, same(home));
  });

  test('a regular member admitted to hospital is still a patient', () {
    final patient = Creature()
      ..align = Alignment.liberal
      ..location = sites.firstWhere(
        (s) => s.type == SiteType.universityHospital,
      );
    expect(patient.hospitalized, isTrue);
    expect(patient.isActiveLiberal, isFalse);
  });
}
