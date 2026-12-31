import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final old = gameState;
    addTearDown(() => gameState = old);
    gameState = GameState();
  });

  Future<void> startWith(void Function(Map<String, dynamic>) change) async {
    final raw =
        jsonDecode(await File('test/saves/moe_1_5.json').readAsString())
            as Map<String, dynamic>;
    final data = raw['saveData'] as Map<String, dynamic>;
    change(data['politics'] as Map<String, dynamic>);
    expect(await loadGameFromSave(SaveFile.fromJson(raw)), isTrue);
  }

  test(
    'a partial opinion table can show and change both approval scores',
    () async {
      await startWith((saved) {
        final values = saved['publicOpinion'] as Map<String, dynamic>;
        values.remove('lcsKnown');
        values.remove('lcsLiked');
        values.remove('ccsLiked');
      });
      expect(politics.lcsApproval(), 0);
      expect(publicOpinion[View.lcsLiked], 5);
      expect(politics.ccsApproval(), closeTo(politics.publicMood(), 0.0001));
      politics.changePublicOpinion(View.lcsKnown, 5);
      expect(politics.lcsApproval(), greaterThan(0));
    },
  );

  test(
    'missing support counters do not reset saved campaign opinion',
    () async {
      await startWith((saved) {
        final values = saved['publicOpinion'] as Map<String, dynamic>;
        values['lcsKnown'] = 40;
        values['lcsLiked'] = 25;
        values['ccsLiked'] = 63;
        for (final name in ['backgroundInfluence', 'publicInterest']) {
          final counters = saved[name] as Map<String, dynamic>;
          counters.remove('lcsKnown');
          counters.remove('lcsLiked');
          counters.remove('ccsLiked');
        }
      });
      for (final view in [View.lcsKnown, View.lcsLiked, View.ccsHated]) {
        politics.addBackgroundInfluence(view, 8);
        expect(politics.backgroundInfluence[view], 8);
        expect(politics.publicInterest[view], 1);
      }
      expect(politics.lcsApproval(), 10);
      expect(politics.ccsApproval(), 63);
    },
  );
}
