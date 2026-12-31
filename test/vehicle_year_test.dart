import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() {
      gameState = oldState;
      reseedRNG();
    });
    gameState = GameState();
    reseedRNG(seed: 42);
  });

  test('SUVs can span the configured start through the current model year', () {
    for (final calendarYear in [2023, 2035]) {
      gameState.date = DateTime(calendarYear);
      final years = List.generate(500, (_) => Vehicle(VehicleTypeIds.suv).year);
      expect(years.reduce(min), 1995);
      expect(years.reduce(max), calendarYear);
    }
  });

  test('fixed-range cars retain their existing model years', () {
    final years = List.generate(100, (_) => Vehicle(VehicleTypeIds.bug).year);
    expect(years.reduce(min), 1969);
    expect(years.reduce(max), 1974);
  });
}
