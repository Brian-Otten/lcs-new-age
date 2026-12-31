import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/common_actions.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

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

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
  });

  test('one-point community service rewards need no recruiter searches', () {
    final founder = Creature();
    final members = List.generate(20, (_) => Creature()..boss = founder);
    final roster = _CountingRoster([...members, founder]);
    gameState.lcs.pool = roster;

    for (final member in members) {
      addjuice(member, 1, 10);
    }

    expect(members.map((member) => member.juice), everyElement(1));
    expect(founder.juice, 0);
    expect(roster.reads, 0);
  });

  test('rounded shares travel up the chain until they reach the founder', () {
    final founder = Creature();
    final recruiter = Creature()..boss = founder;
    final recruit = Creature()..boss = recruiter;
    final roster = _CountingRoster([founder, recruiter, recruit]);
    gameState.lcs.pool = roster;

    addjuice(recruit, 100, 1000);
    expect([recruit.juice, recruiter.juice, founder.juice], [100, 20, 4]);
    expect(roster.reads, 3);

    addjuice(recruit, -40, -50);
    expect([recruit.juice, recruiter.juice, founder.juice], [60, 12, 2]);
    addjuice(recruit, 50, 60);
    expect([recruit.juice, recruiter.juice, founder.juice], [60, 12, 2]);
  });
}
