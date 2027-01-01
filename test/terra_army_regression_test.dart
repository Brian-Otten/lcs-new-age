import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _WarHost extends SimulationHost {
  int prompts = 0;
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async {
    prompts++;
    return 32;
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
}

void main() {
  Future<TerraSimulation> start(
    List<String> codes, {
    bool stalin = false,
  }) async {
    final game = TerraSimulation(_WarHost(), {
      'art/test.txt': Uint8List.fromList(
        codes
            .asMap()
            .entries
            .map((e) => 'NewArmy ${e.value} Team${e.key}\nEndArmy\n')
            .join()
            .codeUnits,
      ),
    }, initialSeed: 42);
    game.globalDifficultyCounter = 0;
    if (stalin) game.executive[0] = ALIGN_STALINIST;
    for (final type in [
      SITE_CITY_SEATTLE,
      SITE_CITY_LOS_ANGELES,
      SITE_CITY_WASHINGTON_DC,
    ]) {
      game.locations.add(Location(game)..type = type);
    }
    await game.initializeRevolutionaryArmies('test.txt');
    return game;
  }

  test(
    'twelve armies divide exactly 100 points and respect friendly cities',
    () async {
      final game = await start(['L+', 'N+', ...List.filled(10, 'm=')]);
      expect(
        game.revolutionaryArmies.fold<int>(
          0,
          (n, army) => n + army.mapcoverage,
        ),
        100,
      );
      expect(game.locations[0].armyController, 0);
      expect(game.locations[1].armyController, 1);
    },
  );

  test(
    'constitutional armies adjust speech, religion and guns around their base',
    () async {
      final game = await start(['C/', 'm/', 'L/']);
      for (int i = 0; i < 3; i++) {
        final laws = game.revolutionaryArmies[i].laws;
        final base = ALIGN_CONSERVATIVE + i;
        expect(laws[LAW_TAX], base);
        expect(laws[LAW_GUNCONTROL], base - 1);
        for (final law in [LAW_FREESPEECH, LAW_FLAGBURNING, LAW_RELIGION]) {
          expect(laws[law], base + 1);
        }
      }
    },
  );

  test('DC chooses the closest platform under a Stalinist executive', () async {
    final game = await start(['m=', 'S+'], stalin: true);
    expect(game.locations.last.armyController, 1);
  });

  test('empty army content cannot roll an opponent', () async {
    final game = await start([]);
    expect(game.civilwarcherry, -1);
  });
}
