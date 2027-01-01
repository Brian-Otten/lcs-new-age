import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';
import 'package:lcs_new_age/terra/terminal.dart';

class _Host extends SimulationHost {
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() => throw StateError('Unexpected prompt');
  @override
  Future<void> persist(Map<String, Uint8List> snapshot) =>
      throw StateError('Unexpected save');
}

void main() {
  test('equal-month victories compare income plus spending on both sides', () {
    final game = TerraSimulation(_Host(), {});
    game.ledger.totalExpense = 100;
    game.saveHighScore(END_WON);
    game.ledger.totalExpense = 5;
    game.ledger.totalIncome = 150;
    game.saveHighScore(END_WON);
    expect(game.yourScore, 0);
    expect(game.scores.first.statFunds, 150);
    game.month++;
    game.ledger.totalIncome = 5000;
    game.saveHighScore(END_WON);
    expect(game.yourScore, 2);
  });

  test('only current, explicitly marked cells submit a menu command', () {
    final game = TerraSimulation(_Host(), {});
    final clicks = <int>[];
    final terminal = TerraConsole(
      (_, _) => fail('Unexpected keyboard input'),
      onChoice: clicks.add,
    );
    game.markChoice(0, -1, 3, 97);
    game.markChoice(0, 79, 5, 258);
    game.markChoice(25, 0, 80, 90);
    game.charAt(0, 1, 32);
    terminal.render(game.screen.cells, -1, game.screen.choices);
    terminal.handleMouseClick(0, 0);
    terminal.handleMouseClick(0, 1);
    terminal.handleMouseClick(0, 79);
    terminal.handleMouseClick(1, 0);
    terminal.handleMouseClick(25, 0);
    game.erase();
    terminal.render(game.screen.cells, -1, game.screen.choices);
    terminal.handleMouseClick(0, 0);
    expect(clicks, [97, 258]);
  });
  test('White House stair pairs connect open landings on every floor', () {
    final files = {
      'art/animals.xml': File('terra/animals.xml').readAsBytesSync(),
      for (final file in Directory('terra/art').listSync().whereType<File>())
        if (file.path.contains('mapCSV_WhiteHouse'))
          'art/${file.uri.pathSegments.last}': file.readAsBytesSync(),
    };
    final game = TerraSimulation(_Host(), files);
    expect(game.readMap('WhiteHouse'), isTrue);
    var stairs = 0;
    for (final column in game.levelMap) {
      for (final stack in column) {
        for (var z = 0; z < stack.length; z++) {
          final tile = stack[z];
          if (tile.special != SPECIAL_STAIRS_UP &&
              tile.special != SPECIAL_STAIRS_DOWN) {
            continue;
          }
          stairs++;
          final up = tile.special == SPECIAL_STAIRS_UP;
          expect(tile.flag & SITEBLOCK_BLOCK, 0);
          expect(
            stack[z + (up ? 1 : -1)].special,
            up ? SPECIAL_STAIRS_DOWN : SPECIAL_STAIRS_UP,
          );
        }
      }
    }
    expect(stairs, 8);
    // An edited map with a deliberately relocated staircase stays intact.
    const key = 'art/mapCSV_WhiteHouse2_Specials.csv';
    files[key] = Uint8List.fromList([...files[key]!, 10, 44]);
    expect(game.readMap('WhiteHouse'), isTrue);
    expect(game.levelMap[25][1][1].special, SPECIAL_STAIRS_DOWN);
  });

  test(
    'Recruiter shares truncate toward zero and respect the original cap',
    () {
      final game = TerraSimulation(_Host(), {});
      final boss = Creature(game)
        ..id = 5
        ..hireId = -1
        ..juice = 0;
      final member = Creature(game)
        ..hireId = 5
        ..juice = 0;
      game.pool.addAll([boss, member]);
      game.addJuice(member, 4, 100);
      expect(boss.juice, 0);
      game.addJuice(member, 10, 100);
      expect(boss.juice, 2);
      game.addJuice(member, -20, -50);
      expect(boss.juice, -2);
      game.addJuice(member, -20, -5);
      expect(member.juice, -6);
    },
  );
}
