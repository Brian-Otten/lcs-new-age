import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _Host extends SimulationHost {
  final List<Int16List> menus = [];
  final List<int> keys = [];
  @override
  void menuFrame(Uint8List cells, int cursor, Int16List? choices) {
    if (choices != null) menus.add(Int16List.fromList(choices));
  }

  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async {
    if (keys.isEmpty) throw StateError('Unexpected prompt');
    return keys.removeAt(0);
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) =>
      throw StateError('Unexpected save');
}

void main() {
  late TerraSimulation game;
  late _Host host;
  setUp(() {
    host = _Host();
    game = TerraSimulation(host, {}, initialSeed: 42);
  });

  test(
    'bank menu ignores invalid keys and keeps mouse choices active',
    () async {
      host.keys.addAll('zc'.codeUnits);
      final result = await game.talkToBankTeller(
        Creature(game),
        Creature(game),
      );
      expect(result, 0);
      expect(host.keys, isEmpty);
      expect(host.menus, hasLength(2));
      for (final menu in host.menus) {
        expect(menu[11 * 80 + 1], 'a'.codeUnitAt(0));
        expect(menu[12 * 80 + 1], 'b'.codeUnitAt(0));
        expect(menu[13 * 80 + 1], 'c'.codeUnitAt(0));
      }
    },
  );

  test('disabled combat dialogue has no mouse targets', () async {
    final speaker = Creature(game);
    final target = Creature(game)
      ..type = CREATURE_HICK
      ..cantBluff = 2;
    game.activeSquad = Squad()..squad[0] = speaker;
    await expectLater(game.talkInCombat(speaker, target), throwsStateError);
    final choices = host.menus.single;
    expect(choices[11 * 80 + 1], 'a'.codeUnitAt(0));
    expect(choices.sublist(12 * 80, 15 * 80), everyElement(0));
  });

  test(
    'random stairs require matching security and leave objectives intact',
    () {
      for (int x = 1; x <= 3; x++) {
        for (int z = 1; z <= 2; z++) {
          game.levelMap[x][1][z].special = SPECIAL_NONE;
        }
      }
      game.levelMap[1][1][1].special = SPECIAL_ARMORY;
      game.levelMap[2][1][2].flag = SITEBLOCK_RESTRICTED;
      MapScript(game, 'STAIRS_RANDOM').generatestairsrandom(1, 1, 1, 2, 0, 1);
      expect(game.levelMap[3][1][1].special, SPECIAL_STAIRS_UP);
      expect(game.levelMap[3][1][2].special, SPECIAL_STAIRS_DOWN);
      final overlay = MapSpecial(game, 'LAB_COSMETICS_CAGEDANIMALS')
        ..xstart = 1
        ..xend = 3
        ..ystart = 1
        ..yend = 1
        ..zstart = 1
        ..zend = 1;
      overlay.build();
      expect(game.levelMap[1][1][1].special, SPECIAL_ARMORY);
      expect(
        game.levelMap[2][1][1].special,
        SPECIAL_LAB_COSMETICS_CAGEDANIMALS,
      );
      expect(game.levelMap[3][1][1].special, SPECIAL_STAIRS_UP);
    },
  );

  test(
    'siege deployments respect a tiny floor, no overlaps or blocked draws',
    () {
      for (final column in game.levelMap) {
        for (final stack in column) {
          stack[0].flag = SITEBLOCK_BLOCK;
        }
      }
      final spare = game.levelMap[35][1][0]..flag = 0;
      final start = game.levelMap[36][2][0]..flag = 0;
      game.chooseSiegeStart();
      expect((game.locx, game.locy), (36, 2));
      expect(game.placeSiegeForces(true), isTrue);
      expect(spare.siegeflag, SIEGEFLAG_HEAVYUNIT);
      expect(start.siegeflag, 0);
      expect(game.placeSiegeForces(true), isFalse);
      expect(game.levelMap[36][3][0].flag, SITEBLOCK_BLOCK);
      spare.flag = SITEBLOCK_BLOCK;
      game.placeSiegeSupplies(10, true);
      expect(start.flag, SITEBLOCK_LOOT);
      expect(start.siegeflag, 0);
    },
  );

  test('reserves replace fallen members even when roster counts match', () {
    final team = Squad()..id = 8;
    final dead = Creature(game)
      ..squadId = 8
      ..alive = false;
    final reserve = Creature(game)
      ..location = 0
      ..alive = true
      ..align = ALIGN_LIBERAL
      ..squadId = -1;
    team.squad[0] = dead;
    game.activeSquad = team;
    game.pool.addAll([dead, reserve]);
    game.autoPromote(0);
    expect(team.squad[0], same(reserve));
    expect(reserve.squadId, 8);
    expect(dead.squadId, -1);
  });

  test(
    'solo pursuit restores selection by identity and returns removed gear',
    () {
      final team = Squad()..id = 5;
      final lost = Creature(game);
      final survivor = Creature(game);
      team.squad[0] = lost;
      team.squad[1] = survivor;
      game.squads.add(team);
      game.finishSoloChase(lost, Squad(), team, survivor, 5, false);
      expect(game.partyStatus, 0);
      expect(game.activeSquad!.squad[0], same(survivor));
      final solo = Squad();
      final gear = Money(game, 90);
      solo.loot.add(gear);
      game.finishSoloChase(survivor, solo, team, survivor, 5, true);
      expect(team.loot.single, same(gear));
      expect(solo.loot, isEmpty);
    },
  );

  test('an injured rescuer needs mobility and a free carrying slot', () {
    final member = Creature(game)..alive = true;
    member.special[SPECIALWOUND_NECK] = 0;
    expect(game.canCarryRescue(member), isFalse);
    member.flag |= CREATUREFLAG_WHEELCHAIR;
    expect(game.canCarryRescue(member), isTrue);
    member.prisoner = Creature(game);
    expect(game.canCarryRescue(member), isFalse);
    member.alive = false;
    member.prisoner = null;
    expect(game.canCarryRescue(member), isFalse);
  });
}
