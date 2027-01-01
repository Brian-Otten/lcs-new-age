import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _Input extends SimulationHost {
  final keys = <int>[];
  Int16List? choices;
  late Uint8List cells;
  void Function()? check;

  @override
  void frame(Uint8List cells, int cursor) => this.cells = cells;
  @override
  void menuFrame(Uint8List cells, int cursor, Int16List? choices) {
    frame(cells, cursor);
    this.choices = choices;
  }

  int choice(int row, int col) => choices?[row * 80 + col] ?? 0;
  @override
  Future<int> readKey() async {
    check?.call();
    return keys.removeAt(0);
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
  @override
  Future<void> sleep(Duration duration) async {}
}

void main() {
  late _Input host;
  late TerraSimulation game;
  final files = {
    'init.txt': File('terra/init.txt').readAsBytesSync(),
    'art/animals.xml': File('terra/animals.xml').readAsBytesSync(),
    for (final file in Directory('terra/art').listSync().whereType<File>())
      'art/${file.uri.pathSegments.last}': file.readAsBytesSync(),
  };

  setUp(() {
    host = _Input();
    game = TerraSimulation(host, files, initialSeed: 12345678);
  });

  Future<void> campaign() async {
    host.keys.addAll('n  a aaaaaaaa a TestFounderz\b\nx'.codeUnits);
    await game.run();
    expect(host.keys, isEmpty);
  }

  test(
    'mutant meetings and the menu follow current laws without reopening',
    () {
      game.laws[LAW_NUCLEARPOWER] = 0;
      game.laws[LAW_POLLUTION] = 0;
      expect(game.recruitFindDifficulty(CREATURE_MUTANT), 9);
      game.laws[LAW_NUCLEARPOWER] = -2;
      expect(game.recruitFindDifficulty(CREATURE_MUTANT), 6);
      game.laws[LAW_POLLUTION] = -2;
      expect(game.recruitFindDifficulty(CREATURE_MUTANT), 2);
    },
  );

  test('base selection stays visible and wraps both ways', () {
    expect(game.nextBaseSelection(2, 9, 46), 2);
    expect(game.nextBaseSelection(7, 10, 46), 9);
    expect(game.nextBaseSelection(9, 10, 46), 0);
    expect(game.nextBaseSelection(0, 20, 44), 18);
    expect(game.nextBaseSelection(19, 20, 44), 9);
  });

  test(
    'promotion hierarchy retains sibling order and ignores detached cycles',
    () {
      Creature person(int id, int boss) => Creature(game)
        ..id = id
        ..hireId = boss;
      final roster = [
        person(4, 2),
        person(3, 1),
        person(1, -1),
        person(2, 1),
        person(5, 5),
      ];
      final levels = <int>[];
      game.sortByHire(roster, levels);
      expect(roster.map((p) => p.id), [1, 3, 2, 4]);
      expect(levels, [0, 1, 1, 2]);
    },
  );

  test(
    'Escape cancels a quantity even after typing, Enter defaults to max',
    () async {
      host.keys.addAll([50, ESC, ENTER]);
      expect(await game.promptAmount(0, 8), 0);
      expect(await game.promptAmount(0, 8), 8);
      expect(host.keys, isEmpty);
    },
  );

  test(
    'invalid sleeper numbers leave the current assignment untouched',
    () async {
      await campaign();
      final member = game.pool.first;
      member.activity.type = ACTIVITY_SLEEPER_EMBEZZLE;
      host.keys.addAll('b9a4\n'.codeUnits);
      await game.activateSleeper(member);
      expect(member.activity.type, ACTIVITY_SLEEPER_EMBEZZLE);
    },
  );

  test(
    'equipment commands add and return one spare without losing the last item',
    () async {
      await campaign();
      final member = game.activeSquad!.squad.first!;
      final type = game.weaponTypes.firstWhere((w) => w.isThrowable());
      final items = <Item>[Weapon(game, type, 3)];
      member.giveWeapon(Weapon(game, type, 1), null);
      host.check = () {
        expect(host.choice(22, 1), KEY_UP);
        expect(host.choice(22, 40), KEY_DOWN);
        expect(host.choice(2, 0), 49);
        expect(host.choice(24, 1), ENTER);
      };
      host.keys.addAll([KEY_UP, ENTER]);
      await game.equip(items, -1);
      expect(member.countWeapons(), 2);
      expect(items.single.getNumber(), 2);
      host.keys.addAll([KEY_DOWN, KEY_DOWN, ENTER]);
      await game.equip(items, -1);
      expect(member.countWeapons(), 1);
      expect(items.single.getNumber(), 3);
    },
  );

  test(
    'an upgrade is charged once and its unaffordable alternatives stay disabled',
    () async {
      await campaign();
      final base = game.pool.first.base;
      game.selectedSiege = base;
      game.locations[base].compoundWalls = 0;
      game.ledger.forceFunds(4000);
      host.keys.addAll('ccgx'.codeUnits);
      await game.investLocation();
      expect(game.locations[base].compoundWalls, COMPOUND_CAMERAS);
      expect(game.ledger.getFunds(), 2000);
    },
  );

  test(
    'headquarters exposes enabled choices and keeps disabled vehicles inert',
    () async {
      await campaign();
      game.vehicles.clear();
      host.keys.add(120);
      host.check = () {
        expect(host.choice(19, 40), 101);
        expect(host.choice(19, 60), 0);
        expect(host.choice(20, 40), 114);
        expect(host.choice(23, 1), 119);
        expect(host.choice(23, 40), 120);
      };
      await game.baseMode();
    },
  );

  test('last review page includes the equipment row and can return', () async {
    await campaign();
    while (game.squads.length < 12) {
      game.squads.add(Squad()..id = game.squads.length + 100);
    }
    game.locations[game.pool.first.base].loot.add(Money(game, 20));
    host.keys.addAll([game.pageDown, ENTER]);
    host.check = () {
      if (host.keys.length == 1) expect(host.choice(2, 0), 56);
    };
    await game.review();
    expect(host.keys, isEmpty);
  });
}
