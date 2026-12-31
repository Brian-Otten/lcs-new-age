import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/crime_squad.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  tearDown(() => reseedRNG());

  test('reading stored politics and slogan does not roll fresh defaults', () {
    final campaign = GameState();
    final json = jsonDecode(jsonEncode(campaign));
    reseedRNG(seed: 641);
    final expected = nextRngSeed;
    reseedRNG(seed: 641);
    final restored = GameState.fromJson(json);
    expect(jsonDecode(jsonEncode(restored)), json);
    expect(nextRngSeed, expected);
  });

  test('new campaigns still roll the ID, politics and slogan in order', () {
    reseedRNG(seed: 42);
    final id = lcsRandom(10000000);
    final politics = Politics.newGame();
    final squad = CrimeSquad();
    final next = nextRngSeed;
    final expected = jsonEncode(politics);

    reseedRNG(seed: 42);
    final fresh = GameState();
    expect(fresh.uniqueGameId, id);
    expect(fresh.lcs.slogan, squad.slogan);
    expect(nextRngSeed, next);
    expect(jsonEncode(fresh.politics), expected);
    expect(fresh.politics.senate, hasLength(100));
    expect(fresh.politics.house, hasLength(435));
    expect(fresh.politics.court, hasLength(9));
  });

  test('missing required fields cannot silently start a replacement game', () {
    final source = jsonEncode(GameState());
    for (final field in ['uniqueGameId', 'politics', 'lcs']) {
      final broken = jsonDecode(source) as Map<String, dynamic>..remove(field);
      expect(() => GameState.fromJson(broken), throwsA(isA<TypeError>()));
    }
  });
}
