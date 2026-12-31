import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/body.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.armyBase]);
    activeSite = sites.first;
  });

  test('a tank recruited by a sleeper does not break the campaign save', () {
    final recruit = Creature.fromId(CreatureTypeIds.tank)..sleeperAgent = true;
    (recruit.body as TankBody).leftTrack.shot = true;
    pool.add(recruit);
    final saved = jsonDecode(jsonEncode(gameState)) as Map<String, dynamic>;
    final restored = GameState.fromJson(saved).lcs.pool.single;
    expect(restored.sleeperAgent, isTrue);
    expect(restored.body, isA<TankBody>());
    expect((restored.body as TankBody).leftTrack.shot, isTrue);
    expect(restored.body.toJson()['type'], 'tank');
  });

  test('older tank bodies without a type tag keep their turret damage', () {
    final body = TankBody()..turretRear.relativeHealth = 0.5;
    final saved = jsonDecode(jsonEncode(body)) as Map<String, dynamic>;
    saved.remove('type');
    final restored = Body.fromJson(saved);
    expect(restored, isA<TankBody>());
    expect((restored as TankBody).turretRear.relativeHealth, 0.5);
  });
}
