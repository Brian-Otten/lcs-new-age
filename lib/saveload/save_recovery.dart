import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/interface_options.dart';

enum SaveAction { exit, wait, forcedWait }

/// One base session. A player opting out during a long hospital or prison
/// stay should not have to dismiss the same prompt for every simulated day.
class CampaignAutosave {
  CampaignAutosave({this.save = autoSaveGame, this.exportSave = backupSave});

  final Future<void> Function() save;
  final Future<void> Function(SaveFile) exportSave;
  bool _skipForcedWaits = false;

  void resume() => _skipForcedWaits = false;

  /// Return whether the requested exit or day change may proceed.
  Future<bool> before(SaveAction action, {void Function()? onFailure}) async {
    final forced = action == SaveAction.forcedWait;
    if (forced && _skipForcedWaits) return true;
    while (true) {
      try {
        await save();
        return true;
      } catch (error) {
        onFailure?.call();
        final key = await _recover(action, saveErrorMessage(error));
        if (key == Key.r) continue;
        if (key != Key.w) return false;
        _skipForcedWaits = forced;
        return true;
      }
    }
  }

  Future<int> _recover(SaveAction action, String reason) async {
    final forced = action == SaveAction.forcedWait;
    String? exportError;
    while (true) {
      erase();
      mvaddstrc(1, 1, orange, "Could not finish saving");
      mvaddstrc(3, 1, lightGray, reason);
      mvaddstr(
        5,
        1,
        "Your campaign is still open. Keep this window open until you have a copy.",
      );
      addOptionText(7, 1, "R", "R - Retry saving");
      addOptionText(8, 1, "E", "E - Export the current campaign to a file");
      if (action != SaveAction.exit) {
        addOptionText(
          9,
          1,
          "W",
          forced
              ? "W - Continue without autosaves until you return to base"
              : "W - Wait one day without saving",
        );
      }
      if (!forced) addBackButton(y: 11, x: 1, text: "Enter - Return to base");
      if (exportError != null) {
        mvaddstrc(13, 1, orange, "Could not export a backup");
        mvaddstrc(14, 1, lightGray, exportError);
      }
      final key = await getKey();
      if (key == Key.r || (!forced && isBackKey(key))) return key;
      if (key == Key.w && action != SaveAction.exit) return key;
      if (key == Key.e) {
        try {
          await exportSave(SaveFile.fromCampaign(gameState));
          exportError = null;
        } catch (error) {
          exportError = saveErrorMessage(error);
        }
      }
    }
  }
}
