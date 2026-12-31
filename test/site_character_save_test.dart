import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/unique_creatures.dart';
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
    city.addDistrict('Central', '').addSites([
      SiteType.apartment,
      SiteType.upscaleApartment,
    ]);
  });

  test(
    'a reload keeps each landlord and reconnects recruits to the roster',
    () {
      const type = CreatureTypeIds.landlord;
      activeSite = sites.first;
      final local = uniqueCreatures.currentSiteCreature(type)
        ..formerHostage = true;
      activeSite = sites.last;
      final recruit = uniqueCreatures.currentSiteCreature(type);
      pool.add(recruit);
      activeSite = null;
      final nextId = gameState.nextCreatureId;

      final saved = jsonDecode(jsonEncode(gameState)) as Map<String, dynamic>;
      gameState = GameState.fromJson(saved);
      uniqueCreatures.syncWithPool();

      activeSite = sites.first;
      final restored = uniqueCreatures.currentSiteCreature(type);
      expect(restored.id, local.id);
      expect(restored.formerHostage, isTrue);
      expect(restored.location, same(activeSite));
      activeSite = sites.last;
      expect(uniqueCreatures.currentSiteCreature(type), same(pool.single));
      expect(gameState.nextCreatureId, nextId);
    },
  );

  test('older saves can add site characters on their first visit', () {
    final restored = UniqueCreatures.fromJson({});
    activeSite = sites.first;
    final landlord = restored.currentSiteCreature(CreatureTypeIds.landlord);
    expect(
      restored.currentSiteCreature(CreatureTypeIds.landlord),
      same(landlord),
    );
  });
}
