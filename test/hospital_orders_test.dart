import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/activities/solo_activities.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/daily/shopsnstuff.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  @override
  Future<String> getkey() async {
    final key = keys.removeAt(0);
    if (key == 'click') {
      expect(buffer[10][40].mouseClickKey, '1');
      return buffer[10][40].mouseClickKey!;
    }
    return key;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature patient;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.universityHospital,
    ]);
    patient = Creature()
      ..align = Alignment.liberal
      ..birthDate = DateTime(2000, 3, 10)
      ..activity = Activity(ActivityType.communityService)
      ..location = sites.first
      ..base = sites.first;
    pool.add(patient);
  });

  test(
    'regaining the final point of blood does not hide an untreated injury',
    () async {
      console = _Input(['m', 'Enter', ' ']);
      (patient.body as HumanoidBody).lowerSpine = InjuryState.untreated;
      patient.blood = patient.maxBlood - 1;
      await advanceRosterDay();
      expect(patient.blood, patient.maxBlood);
      expect(clinictime(patient), greaterThan(0));
      await assignTask(patient);
      expect(patient.activity.type, ActivityType.clinic);
      await soloActivities(false);
      expect(patient.hospitalized, isTrue);
      expect(patient.activity.type, ActivityType.none);
    },
  );

  test('a broken rib enables the hospital menu at full blood', () async {
    console = _Input(['m', 'click', 'Enter']);
    (patient.body as HumanoidBody).ribs--;
    await assignTask(patient);
    expect(patient.activity.type, ActivityType.clinic);
  });

  test('a fully treated patient keeps their previous task', () async {
    console = _Input(['m', '1', 'Enter']);
    (patient.body as HumanoidBody).lowerSpine = InjuryState.treated;
    expect(clinictime(patient), 0);
    await assignTask(patient);
    expect(patient.activity.type, ActivityType.communityService);
  });

  test('blood loss alone still permits admission', () async {
    console = _Input(['m', '1', 'Enter']);
    patient.blood--;
    await assignTask(patient);
    expect(patient.activity.type, ActivityType.clinic);
  });
}
