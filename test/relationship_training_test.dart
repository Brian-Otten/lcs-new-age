import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart' show CantSeeReason;
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/advance_month.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _CountingRoster extends ListBase<Creature> {
  _CountingRoster(this.members);
  final List<Creature> members;
  int reads = 0;
  @override
  int get length => members.length;
  @override
  set length(int value) => members.length = value;
  @override
  Creature operator [](int index) {
    reads++;
    return members[index];
  }

  @override
  void operator []=(int index, Creature value) => members[index] = value;
}

class _TestConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    reseedRNG(seed: 9);
    gameState = GameState()
      ..date = DateTime(2026, 1, 1)
      ..cantSeeReason = CantSeeReason.other;
    console = _TestConsole();
    makeWorld();
  });

  Creature member() {
    final home = sites.firstWhere((s) => s.type == SiteType.homelessEncampment);
    return Creature()
      ..align = Alignment.liberal
      ..base = home
      ..location = home;
  }

  test(
    "monthly training counts both partners and uses each member's health",
    () async {
      final founder = member();
      final partner = member()
        ..boss = founder
        ..seduced = true
        ..permanentHealthDamage = 2;
      final second = member()
        ..boss = founder
        ..seduced = true;
      final indirect = member()
        ..boss = partner
        ..seduced = true;
      final ordinary = member()..boss = founder;
      pool.addAll([founder, partner, second, indirect, ordinary]);
      final expected = [
        for (final p in pool) p.relationships.length * p.health,
      ];
      await advanceMonth();
      expect(pool.map((p) => p.skillXP(Skill.seduction)), expected);
    },
  );

  test('a month with a large roster avoids per-member scans', () async {
    final members = [member()];
    for (int i = 1; i < 128; i++) {
      members.add(
        member()
          ..boss = members[(i - 1) ~/ 3]
          ..seduced = i.isEven,
      );
    }
    final roster = _CountingRoster(members);
    gameState.lcs.pool = roster;
    await advanceMonth();
    expect(roster.reads, lessThan(64 * roster.length));
  });
}
