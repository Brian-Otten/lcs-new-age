import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/common_actions.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/gameplay_ini.dart';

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

  test('campaign multipliers apply once before recruiter shares', () {
    final founder = Creature();
    final recruiter = Creature()..boss = founder;
    final member = Creature()..boss = recruiter;
    gameState.lcs.pool = [founder, recruiter, member];
    gameState.rules[Rule.juiceGainPercent] = 200;
    gameState.rules[Rule.juiceLossPercent] = 50;
    gameState.rules[Rule.juiceRewardCap] = 150;
    addjuice(member, 50, 100);
    expect([member.juice, recruiter.juice, founder.juice], [100, 20, 4]);
    addjuice(member, -50, -50);
    expect([member.juice, recruiter.juice, founder.juice], [75, 15, 3]);
    addjuice(member, 50, 100);
    expect(member.juice, 150);
    addjuice(member, -200, 100);
    expect(member.juice, 100);
    expect(GameRules.fromSave(gameState.rules.toJson()).juiceChange(10), 20);
    expect(GameRules.fromSave(<String, dynamic>{}).juiceChange(10), 10);
  });

  test('one direct ceiling can raise and lower different activity caps', () {
    final member = Creature();
    addjuice(member, 200, 10);
    expect(member.juice, 10);
    gameState.rules[Rule.juiceRewardCap] = 80;
    addjuice(member, 200, 10);
    expect(member.juice, 80);
    member.juice = 0;
    addjuice(member, 200, 1000);
    expect(member.juice, 80);
    gameState.rules[Rule.juiceRewardCap] = 0;
    addjuice(member, 50, 1000);
    expect(member.juice, 80);
    addjuice(member, -200, -50);
    expect(member.juice, -50);
    addjuice(member, 200, 1000);
    expect(member.juice, 0);
  });

  test('legacy Juice entries do not invalidate other INI settings', () {
    var warned = false;
    final overrides = parseGameplayIni('''
[juice]
juiceRankPercent = 200
juiceGainPercent = 150
juiceCapPercent = 50
juiceCouragePercent = 125
''', onLegacyJuice: () => warned = true);
    expect(warned, isTrue);
    expect(overrides, {Rule.juiceCouragePercent: 125});
  });

  test('zero multipliers disable rewards and losses independently', () {
    final member = Creature()..juice = 20;
    gameState.rules[Rule.juiceGainPercent] = 0;
    addjuice(member, 50, 100);
    expect(member.juice, 20);
    addjuice(member, -10, -50);
    expect(member.juice, 10);
    gameState.rules[Rule.juiceLossPercent] = 0;
    addjuice(member, -10, -50);
    expect(member.juice, 10);
  });
}
