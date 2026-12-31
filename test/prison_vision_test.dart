import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.prison,
      SiteType.universityHospital,
      SiteType.homelessEncampment,
    ]);
    pool.add(Creature()
      ..align = Alignment.liberal
      ..location = sites.first);
  });

  test('an imprisoned squad gets the prison ending reason', () async {
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.prison);
  });

  test('a free member restores control in either roster order', () async {
    final free = Creature()
      ..align = Alignment.liberal
      ..location = sites.last;
    pool.add(free);
    expect(await checkForVision(), isFalse);
    expect(cantSeeReason, CantSeeReason.none);
    pool.insert(0, pool.removeLast());
    expect(await checkForVision(), isFalse);
    expect(cantSeeReason, CantSeeReason.none);
  });

  test('hospital, vacation and hiding still take priority over prison', () async {
    final member = Creature()
      ..align = Alignment.liberal
      ..hidingDaysLeft = 1;
    pool.add(member);
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.hiding);
    member.vacationDaysLeft = 1;
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.dating);
    member.location = sites[1];
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.hospital);
  });

  test('a dead prisoner does not supply a reason', () async {
    pool.single.alive = false;
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.other);
  });

  test('unavailable nonmembers do not hide an imprisoned squad', () async {
    pool.addAll([
      Creature()
        ..align = Alignment.conservative
        ..location = sites[1],
      Creature()
        ..align = Alignment.liberal
        ..alive = false
        ..hidingDaysLeft = 1,
      Creature()
        ..align = Alignment.liberal
        ..sleeperAgent = true
        ..vacationDaysLeft = 2,
    ]);
    expect(await checkForVision(), isTrue);
    expect(cantSeeReason, CantSeeReason.prison);
  });
}
