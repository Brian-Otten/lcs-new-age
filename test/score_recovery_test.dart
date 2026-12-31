import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/title_screen/game_over.dart';
import 'package:lcs_new_age/title_screen/high_scores.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SharedPreferences> storage(
    String raw, {
    int version = scoreVersion,
  }) async {
    SharedPreferences.setMockInitialValues({
      'scoreVersion': version,
      'score': raw,
    });
    return SharedPreferences.getInstance();
  }

  test(
    'malformed history lets the game load and is backed up before replacement',
    () async {
      for (final raw in ['{', '[3]', 'null']) {
        final prefs = await storage(raw);
        final scores = HighScores.read(prefs);
        expect(scores.scoreList, isEmpty);
        expect(prefs.getString('score'), raw);
        expect(prefs.containsKey('scoreBackup'), isFalse);
        scores.universalLosses++;
        await scores.write(prefs);
        expect(prefs.getString('scoreBackup'), raw);
        expect(HighScores.read(prefs).universalLosses, 1);
      }
    },
  );

  test('skip bad rows and totals independently of valid neighbors', () async {
    final valid = {'month': 2, 'endType': Ending.victory.index};
    final raw = jsonEncode({
      'universalFunds': 7,
      'universalKills': 'invalid',
      'highScores': [
        null,
        {...valid, 'month': 13},
        {...valid, 'endType': -1},
        {...valid, 'statKills': 'invalid'},
        valid,
        {...valid, 'slogan': 'two'},
      ],
    });
    final prefs = await storage(raw);
    final scores = HighScores.read(prefs);
    expect(scores.universalFunds, 7);
    expect(scores.universalKills, 0);
    expect(scores.wins.map((s) => s.slogan), ['', 'two']);
    await scores.write(prefs);
    expect(prefs.getString('scoreBackup'), raw);
    expect(HighScores.read(prefs).wins, hasLength(2));
  });

  test(
    'healthy scores round trip without a backup or changes to later formats',
    () async {
      final prefs = await storage(
        jsonEncode(HighScores(universalKills: 7).toJson()),
      );
      final scores = HighScores.read(prefs);
      expect(scores.universalKills, 7);
      await scores.write(prefs);
      expect(prefs.containsKey('scoreBackup'), isFalse);
      final future = await storage('future', version: scoreVersion + 1);
      await HighScores.read(future).write(future);
      expect(future.getString('score'), 'future');
      expect(future.getInt('scoreVersion'), scoreVersion + 1);
    },
  );
}
