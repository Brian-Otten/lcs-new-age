import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/crime_squad.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final original = gameState;
    gameState = GameState()..nextVehicleId = 78;
    addTearDown(() {
      gameState = original;
      reseedRNG();
    });
  });

  test(
    'reading a stored car preserves its details and the live random stream',
    () {
      final source = Vehicle(VehicleTypeIds.sportsCar, id: 22)
        ..color = 'Maroon'
        ..year = 1983
        ..locationId = 14
        ..heat = 23;
      reseedRNG(seed: 817);
      final expected = nextRngSeed;
      reseedRNG(seed: 817);
      final restored = Vehicle.fromJson(source.toJson());
      expect(restored.toJson(), source.toJson());
      expect(nextRngSeed, expected);
      expect(gameState.nextVehicleId, 78);
    },
  );

  test('an incomplete car cannot consume an ID from the running game', () {
    final json = Vehicle(VehicleTypeIds.suv, id: 46).toJson();
    expect(
      () => Vehicle.fromJson({...json, 'typeName': 'UNKNOWN'}),
      throwsFormatException,
    );
    for (final field in ['id', 'typeName', 'color', 'year', 'heat']) {
      final broken = Map<String, dynamic>.of(json)..remove(field);
      expect(
        () => Vehicle.fromJson(broken),
        throwsA(isA<TypeError>()),
        reason: field,
      );
    }
    expect(gameState.nextVehicleId, 78);
  });

  test('new cars still roll color and year once and receive a fresh ID', () {
    final type = vehicleTypes[VehicleTypeIds.van]!;
    reseedRNG(seed: 9092);
    final color = type.colors.random;
    final year = type.makeYear();
    final expected = nextRngSeed;
    reseedRNG(seed: 9092);
    final car = Vehicle(type.idName);
    expect(car.color, color);
    expect(car.year, year);
    expect(car.id, 78);
    expect(gameState.nextVehicleId, 79);
    expect(nextRngSeed, expected);
  });

  test(
    'restoring historical rosters and fleets leaves the random stream untouched',
    () async {
      final names = [
        'felix_1_0',
        'EQ_1_1',
        'ebony_1_2_9',
        'eevee_1_4_5',
        'moe_1_5',
      ];
      int cars = 0;
      for (final name in names) {
        final raw = await File('test/saves/$name.json').readAsString();
        final data = SaveFile.fromJson(jsonDecode(raw)).saveData;
        reseedRNG(seed: 411);
        final expected = nextRngSeed;
        reseedRNG(seed: 411);
        final roster = CrimeSquad.fromJson(data['lcs']);
        cars += roster.vehiclePool.length;
        expect(nextRngSeed, expected, reason: name);
        expect(gameState.nextVehicleId, 78);
      }
      expect(cars, greaterThan(0));
    },
  );
}
