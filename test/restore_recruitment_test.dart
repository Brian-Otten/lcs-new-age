import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = gameState;
    addTearDown(() {
      gameState = old;
      reseedRNG();
    });
    gameState = GameState();
  });

  Map<String, dynamic> meeting() {
    final recruiter = Creature();
    final prospect = Creature()..name = 'On file';
    final stored = RecruitmentSession(prospect, recruiter)..rawEagerness = 7;
    return jsonDecode(jsonEncode(stored));
  }

  test('saved meetings do not need opinion polls from the running game', () {
    final data = meeting();
    publicOpinion.remove(View.lcsKnown);
    publicOpinion.remove(View.lcsLiked);
    final restored = RecruitmentSession.fromJson(data);
    expect(restored.rawEagerness, 7);
    expect(restored.recruiterId, data['recruiter']);
    expect(restored.recruit.name, 'On file');
    expect(jsonDecode(jsonEncode(restored)), data);
  });

  test('both successful and failed meeting reads preserve the next roll', () {
    final data = meeting();
    reseedRNG(seed: 711);
    final expected = nextRngSeed;
    reseedRNG(seed: 711);
    RecruitmentSession.fromJson(data);
    data.remove('rawEagerness');
    expect(() => RecruitmentSession.fromJson(data), throwsA(isA<TypeError>()));
    expect(nextRngSeed, expected);
  });

  test('new meetings still roll recognition and set starting eagerness', () {
    final recruiter = Creature();
    final prospect = Creature();
    publicOpinion[View.lcsKnown] = 0;
    reseedRNG(seed: 313);
    lcsRandom(100);
    final expected = nextRngSeed;
    reseedRNG(seed: 313);
    final session = RecruitmentSession(prospect, recruiter);
    expect(session.rawEagerness, 2);
    expect(session.recruiter, same(recruiter));
    expect(nextRngSeed, expected);
  });
}
