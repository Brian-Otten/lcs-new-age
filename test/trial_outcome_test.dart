import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/blind_time_log.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature defendant;
  setUp(() {
    final oldState = gameState;
    addTearDown(() {
      gameState = oldState;
      clearBlindLog();
    });
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.courthouse,
      SiteType.prison,
      SiteType.homelessEncampment,
    ]);
    defendant = Creature()
      ..location = sites.last
      ..equippedClothing = Clothing('CLOTHING_PRISONER')
      ..wantedForCrimes[Crime.arson] = 2
      ..wantedForCrimes[Crime.theft] = 1
      ..heat = 30
      ..confessions = 2;
  });

  test('a retrial keeps the charges, witnesses, heat and prison clothes', () {
    final clothes = defendant.equippedClothing;
    finishTrial(defendant, TrialOutcome.retrial);
    expect(defendant.site?.type, SiteType.courthouse);
    expect(defendant.wantedForCrimes[Crime.arson], 2);
    expect(defendant.wantedForCrimes[Crime.theft], 1);
    expect(defendant.confessions, 2);
    expect(defendant.heat, 30);
    expect(defendant.equippedClothing, same(clothes));
  });

  test('an earlier sentence does not bypass a pending retrial', () {
    defendant.sentence = 8;
    finishTrial(defendant, TrialOutcome.retrial);
    expect(defendant.site?.type, SiteType.courthouse);
    expect(defendant.sentence, 8);
  });

  test('a final verdict clears the case and resumes an earlier sentence', () {
    defendant.sentence = 8;
    finishTrial(defendant, TrialOutcome.acquittal);
    expect(defendant.site?.type, SiteType.prison);
    expect(defendant.isCriminal, isFalse);
    expect(defendant.confessions, 0);
    expect(defendant.heat, 0);
  });
}
