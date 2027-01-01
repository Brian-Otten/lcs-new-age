import 'dart:convert';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/time.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/district.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/modding/mod_library.dart';
import 'package:lcs_new_age/modding/mod_save.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';
import 'package:lcs_new_age/saveload/storage/storage_factory.dart';
import 'package:lcs_new_age/title_screen/launch_game.dart';
import 'package:lcs_new_age/title_screen/title_screen.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/interface_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'save_load.g.dart';

late GameStorage _storage;

Future<void> initStorage() async {
  _storage = createGameStorage();
  await _storage.init();
  await migrateLegacySaves(await SharedPreferences.getInstance(), _storage);
}

Future<void> migrateLegacySaves(
  SharedPreferences prefs,
  GameStorage storage,
) async {
  const completed = 'has_migrated_to_indexeddb';
  // Do not guess which records were retired if the index needs repair.
  // Existing database saves should still be available at the title screen.
  final flag = prefs.get(completed);
  if (flag != null && (flag is! bool || flag)) return;
  final index = prefs.get('savedGameIds') ?? const <String>[];
  if (index is! List || index.any((id) => id is! String)) return;
  final ids = index.cast<String>();
  final pending = <String>[];
  final imported = <String>[];
  for (final gameId in ids.toSet()) {
    try {
      final version = prefs.getString('gameVersion$gameId');
      final savedGame = prefs.getString('savedGame$gameId');
      final lastPlayed = prefs.getString('lastPlayed$gameId');
      if (savedGame == null ||
          version == null ||
          version.split('.').any((part) => int.tryParse(part) == null)) {
        throw const FormatException('Missing save data or invalid version');
      }
      final saveFile = SaveFile(
        version: version,
        saveData: jsonDecode(savedGame),
        gameId: gameId,
        lastPlayed: lastPlayed == null ? null : DateTime.tryParse(lastPlayed),
      );
      // On a conflict, keep both copies but never retry the legacy one.
      if (await storage.saveGameIfAbsent(saveFile)) imported.add(gameId);
    } catch (e) {
      debugPrint('Error migrating save game $gameId: $e');
      pending.add(gameId);
    }
  }

  // Retire IDs before cleanup so retries cannot restore deleted games.
  if (ids.isNotEmpty) {
    final saved = pending.isEmpty
        ? await prefs.remove('savedGameIds')
        : await prefs.setStringList('savedGameIds', pending);
    if (!saved) return;
  }
  for (final gameId in imported) {
    await prefs.remove('savedGame$gameId');
    await prefs.remove('gameVersion$gameId');
    await prefs.remove('lastPlayed$gameId');
  }
  if (pending.isEmpty) await prefs.setBool(completed, true);
}

Future<void> autoSaveGame() => saveCampaign(gameState, _storage);

Future<void> saveCampaign(GameState state, GameStorage storage) async {
  final savedAt = DateTime.now();
  var id = state.uniqueGameId;
  while (true) {
    final save = SaveFile.fromCampaign(state, id: id, savedAt: savedAt);
    if (state.hasSaveSlot) {
      await storage.saveGame(save);
    } else {
      // Check and insert atomically, even if another tab just saved a game.
      if (!await storage.saveGameIfAbsent(save)) {
        id++;
        continue;
      }
      state.uniqueGameId = id;
      state.hasSaveSlot = true;
    }
    await storage.updateLastGameId(save.gameId);
    return;
  }
}

@JsonSerializable()
class SaveFile {
  SaveFile({
    required this.version,
    required this.saveData,
    required this.gameId,
    required this.lastPlayed,
    this.gameState,
    this.recoveryText,
  });
  factory SaveFile.fromCampaign(GameState state, {int? id, DateTime? savedAt}) {
    final slot = id ?? state.uniqueGameId;
    return SaveFile(
      version: gameVersion,
      saveData: {
        ...state.toJson(),
        'uniqueGameId': slot,
        if (xmlMods.active.isNotEmpty) 'xmlMods': modManifest(xmlMods.active),
      },
      gameId: slot.toString(),
      lastPlayed: savedAt ?? DateTime.now(),
      gameState: state,
    );
  }

  factory SaveFile.fromJson(Map<String, dynamic> json) {
    // Older (pre-1.0.2) saves stored saveData as a JSON-encoded string rather
    // than a nested object. Previously this code decoded it based on version
    // number, but migrating between save formats could cause this to be already
    // decoded regardless of version.
    if (json["saveData"] is String) {
      json = {...json, "saveData": jsonDecode(json["saveData"] as String)};
    }
    return _$SaveFileFromJson(json);
  }

  /// Stored records have an independent key. Keep a damaged header available
  /// for export or deletion, without relaxing validation of imported files.
  factory SaveFile.fromStorage(String key, Map<String, dynamic> json) {
    final version = json['version'];
    final played = json['lastPlayed'];
    return SaveFile.fromJson({
      ...json,
      'gameId': key,
      'version': version is String && json['gameId'] == key ? version : 'ERROR',
      if (played is! String || DateTime.tryParse(played) == null)
        'lastPlayed': null,
    });
  }

  /// Stored text may be truncated or contain an unreadable legacy body.
  /// Keep the exact source available for export, keyed by its actual slot.
  factory SaveFile.fromStoredText(String key, String source) {
    try {
      return SaveFile.fromStorage(key, jsonDecode(source) as Map<String, dynamic>);
    } on FormatException {
      // Invalid JSON in the outer record or legacy saveData string.
    } on TypeError {
      // The record is JSON but does not have the expected shape.
    }
    return SaveFile(
      gameId: key,
      version: 'ERROR',
      saveData: const {},
      lastPlayed: null,
      recoveryText: source,
    );
  }

  Map<String, dynamic> toJson() => _$SaveFileToJson(this);

  final String gameId;
  final String version;
  // Some migrated saves use "ERROR" when the version was missing.
  bool get hasValidVersion =>
      version.split('.').every((part) => int.tryParse(part) != null);

  // Autosaves and end-of-game deletions use the campaign's internal ID.
  // Loading a different ID would write to another slot on the next save.
  bool get hasMatchingId {
    final id = saveData['uniqueGameId'];
    if (gameState != null && gameState!.uniqueGameId.toString() != gameId) {
      return false;
    }
    return id == null ||
        (id is num &&
            id.isFinite &&
            id == id.toInt() &&
            id.toInt().toString() == gameId);
  }

  ModCompatibility get modStatus => ModCompatibility.check(saveData);
  bool get canLoad => hasValidVersion && hasMatchingId && modStatus.blocked == null;

  final Map<String, dynamic> saveData;
  final DateTime? lastPlayed;
  @JsonKey(includeToJson: false, includeFromJson: false)
  final GameState? gameState;
  @JsonKey(includeToJson: false, includeFromJson: false)
  final String? recoveryText;
}

String _nameOfFounder(GameState gameState) {
  return gameState.lcs.pool
          .firstWhereOrNull(
              (e) => e.hireId == null && e.align == Alignment.liberal)
          ?.name ??
      "Unknown";
}

void drawSaveRow(int y, String key, SaveFile save) {
  String displayDate(DateTime date) =>
      "${getMonthShort(date.month)} ${date.day}, ${date.year}";

  final state = save.gameState;
  final played = save.lastPlayed?.toLocal();
  final needsMod = save.modStatus.blocked != null;
  final founder = needsMod ? "Requires XML mod" :
      state == null ? "Unreadable #${save.gameId}" : _nameOfFounder(state);
  setColor(state == null ? red : lightGray);
  addOptionText(y, 0, key, "$key - ");
  void field(int x, String text) =>
      console.mvaddstr(y, x, text, mouseClickKey: key);
  field(4, needsMod ? "XML Mods" : state == null ? "Error" : displayDate(state.date));
  // Leave one blank cell before Last Played, including for imported names.
  field(20, founder.length <= 29 ? founder : "${founder.substring(0, 26)}...");
  field(50, played == null ? "Unknown" : displayDate(played));
  if (!save.hasValidVersion) {
    setColor(red);
    field(70, "Unknown");
  } else {
    setColor(compareVersionStrings(save.version, "1.2.0") < 0 ? orange : lightGray);
    field(70, save.version);
  }
}

Future<bool> loadGameMenu() async {
  while (true) {
    List<SaveFile> saveFiles = await loadGameList();
    if (saveFiles.isEmpty) {
      return false;
    }
    int selectedGame = -1;
    bool import = false;
    erase();
    await pagedInterface(
        count: saveFiles.length,
        headerPrompt: "Liberal Save Game Management System",
        headerKey: {
          4: "IN GAME DATE",
          20: "LCS LEADER",
          50: "LAST PLAYED",
          70: "VERSION",
        },
        footerPrompt: "&B+&w - Import a save",
        footerKey: "+",
        backButtonText: "Enter - Return to main menu",
        lineBuilder: (y, key, index) => drawSaveRow(y, key, saveFiles[index]),
        onChoice: (index) async {
          selectedGame = index;
          return true;
        },
        onOtherKey: (key) {
          if (key == Key.plus) {
            import = true;
            return true;
          } else if (isBackKey(key)) {
            return true;
          }
          return false;
        });
    if (import) {
      await importSave();
      continue;
    }
    SaveFile? selectedSave = selectedGame >= 0 ? saveFiles[selectedGame] : null;
    if (selectedSave != null) {
      if (await loadGame(selectedSave)) {
        return true;
      }
    } else {
      return false;
    }
  }
}

bool _drawSaveActions(SaveFile selectedSave) {
  final missing = selectedSave.modStatus.blocked;
  final broken = selectedSave.gameState == null && missing == null;
  String brokenText = broken ? "Damaged " : "";
  erase();
  int y = 3;
  // The manager already tried decoding this campaign for the preview.
  // Retrying a failed decode here could take down the whole title screen.
  final canLoad = !broken && selectedSave.canLoad;
  if (!selectedSave.hasMatchingId) {
    mvaddstrc(y++, 1, orange,
        "Campaign ID does not match this save slot. Export a copy for recovery.");
  } else if (broken) {
    mvaddstrc(y++, 1, orange,
        "Cannot read this campaign. Export a copy for recovery.");
  } else if (!selectedSave.hasValidVersion) {
    mvaddstrc(y++, 1, orange,
        "Unknown save version. Export a copy to inspect or repair its metadata.");
  } else if (missing != null) {
    setColor(orange);
    addparagraph(y, 1, missing, x2: 76, y2: y + 3);
    y += 5;
  } else if (compareVersionStrings(selectedSave.version, "1.2.0") < 0) {
    brokenText = "Outdated (${selectedSave.version}) ";
    setColor(orange);
    mvaddstr(y++, 1,
        "This older save is expected to load, but some major changes are expected:");
    mvaddstr(y++, 1, "- Many weapons will be renamed or replaced");
    mvaddstr(y++, 1,
        "- Clips in inventory will be replaced with single bullets or shells");
    mvaddstr(y++, 1,
        "- Existing Black Bloc Armor items will become Black Bloc Outfits");
    y++;
  }
  mvaddstrc(1, 1, lightGray, "Manage ${brokenText}Saved Game");
  if (canLoad) {
    addOptionText(y++, 1, "L", "L - Load Game");
  }
  addOptionText(y++, 1, "D", "D - Delete Save");
  addOptionText(y++, 1, "E", "E - Export Save File");
  addBackButton(y: y + 1, x: 1);
  return canLoad;
}

Future<bool> loadGame(
  SaveFile selectedSave, {
  Future<void> Function(SaveFile) exportSave = backupSave,
}) async {
  while (true) {
    final canLoad = _drawSaveActions(selectedSave);
    int c = await getKey();
    if (c == Key.l && canLoad) {
      return await openSavedCampaign(selectedSave);
    } else if (c == Key.d) {
      await deleteSave(selectedSave);
      return false;
    } else if (c == Key.e) {
      try {
        await exportSave(selectedSave);
      } catch (error) {
        await _showFileError('exporting', error);
      }
    } else if (c == Key.q || isBackKey(c)) {
      return false;
    }
  }
}

Future<bool> openSavedCampaign(SaveFile? save) async {
  if (save?.gameState != null && await loadGameFromSave(save!)) return true;
  erase();
  mvaddstrc(1, 1, orange, "This campaign could not be opened.");
  mvaddstrc(3, 1, lightGray,
      "If the save is listed in Load & Manage Saves, export a copy for recovery.");
  addBackButton(y: 5, x: 1);
  await getKey();
  return false;
}

Future<bool> loadGameFromSave(SaveFile selectedSave) async {
  if (!selectedSave.canLoad) return false;
  if (selectedSave.modStatus.changed) {
    erase();
    mvaddstrc(6, 4, yellow, "XML mods have changed since this game was saved.");
    mvaddstrc(8, 4, lightGray, "Continuing uses the active files. Changes can affect the next autosave.");
    addOptionText(11, 4, 'Y', 'Y - Load with the current XML mods');
    addOptionText(12, 4, 'N', 'N - Cancel');
    if (await getKey() != Key.y) return false;
  }
  final previous = gameState;
  try {
    gameState = selectedSave.gameState ?? GameState.fromJson(selectedSave.saveData);
    // A readable preview can still lack a location needed for an upgrade.
    applyBugFixes(selectedSave.version);
    return true;
  } catch (error, stack) {
    gameState = previous;
    debugPrint("Error opening save ${selectedSave.gameId}: $error\n$stack");
    return false;
  }
}

Future<void> deleteSave(SaveFile selectedSave) async {
  erase();
  mvaddstrc(1, 1, lightGray, "Delete Saved Game");
  mvaddstr(3, 1, "Are you SURE you want to delete this saved game?");
  addOptionText(5, 1, "Y", "Y - Yes, delete the save.");
  addOptionText(6, 1, "N", "N - No, do not delete the save.");
  while (true) {
    int c = await getKey();
    if (c == Key.y) {
      await deleteSaveGameId(selectedSave.gameId);
      return;
    } else if (c == Key.n || c == Key.q || isBackKey(c)) {
      return;
    }
  }
}

Future<void> deleteSaveGameId(String gameId) async {
  await _storage.deleteGame(gameId);
}

String backupFileName(SaveFile save, DateTime now) {
  // The save manager also offers export when the world cannot be loaded.
  final state = save.gameState;
  final first = state == null
      ? ''
      : _nameOfFounder(state).trim().split(RegExp(r'\s+')).first.toLowerCase();
  // Keep the label portable across platforms. Fifty Unicode code points
  // leave room for the prefix, timestamp and extension even in UTF-8.
  final label = String.fromCharCodes(first.runes.take(50))
      .replaceAll(RegExp(r'[\x00-\x1f<>:"/\\|?*]+'), '_');
  final founder = label.isEmpty ? 'unknown' : label;
  final timestamp = now.toIso8601String()
      .replaceAll('-', '_')
      .replaceAll('T', '-')
      .replaceAll(':', '_')
      .replaceAll('.', '-')
      .replaceAll('Z', '');
  return 'lcsna_${founder}_$timestamp.json';
}

Uint8List saveExportBytes(SaveFile save) =>
    utf8.encode(save.recoveryText ?? jsonEncode(save.toJson()));

Future<void> backupSave(SaveFile selectedSave) async {
  await FileSaver.instance.saveFile(
    name: backupFileName(selectedSave, DateTime.now()),
    bytes: saveExportBytes(selectedSave),
  );
}

SaveFile decodeSaveForImport(Uint8List? bytes) {
  if (bytes == null) {
    throw const FormatException('Could not read the selected file.');
  }
  final Map<String, dynamic> data = jsonDecode(utf8.decode(bytes));
  final save = SaveFile.fromJson(data);
  final missing = save.modStatus.blocked;
  if (missing != null) throw FormatException(missing);
  if (save.version.split('.').any((part) => int.tryParse(part) == null)) {
    throw const FormatException('Invalid save version.');
  }

  // Saved IDs belong to the decoded world. Only the version upgrades
  // need to run with that campaign selected.
  final previous = gameState;
  try {
    final state = GameState.fromJson(save.saveData);
    // The generated reader truncates numeric IDs to an int. Check the
    // original value too, before an import can replace an existing slot.
    if (state.uniqueGameId.toString() != save.gameId ||
        save.saveData['uniqueGameId'] != state.uniqueGameId) {
      throw const FormatException('The campaign and save IDs do not match.');
    }
    gameState = state;
    applyBugFixes(save.version);
  } finally {
    gameState = previous;
  }
  return save;
}

String saveErrorMessage(Object error) {
  final detail = error.toString().replaceAll(RegExp(r'\s+'), ' ');
  return detail.length <= 78 ? detail : "${detail.substring(0, 75)}...";
}

Future<void> _showFileError(String action, Object error) async {
  erase();
  mvaddstrc(1, 1, orange, "Error $action save");
  mvaddstrc(2, 1, lightGray, saveErrorMessage(error));
  if (error is Error) {
    addOptionText(4, 1, "R", "R - Generate a Crash Report");
    addOptionText(5, 1, "Any Other Key", "Any Other Key - Return");
  } else {
    addOptionText(4, 1, "Any Key", "Any Key - Return");
  }
  final key = await getKey();
  if (key == Key.r && error is Error) await errorScreen(error);
}

Future<FilePickerResult?> _pickSave() => FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["json"],
      withData: true,
      dialogTitle: "Select an LCS: New Age Save File",
    );

Future<SaveFile?> importSave({
  Future<FilePickerResult?> Function() pick = _pickSave,
}) async {
  try {
    final result = await pick();
    if (result == null || result.files.isEmpty) return null;
    final saveFile = decodeSaveForImport(result.files.single.bytes);
    if (!await storeImportedSave(saveFile, _storage)) return null;
    erase();
    mvaddstrc(1, 1, lightGray, "Save imported successfully.");
    addOptionText(3, 1, "Any Key", "Any Key - Continue");
    await getKey();
    return saveFile;
  } catch (error) {
    await _showFileError('importing', error);
    return null;
  }
}

Future<bool> storeImportedSave(SaveFile save, GameStorage storage) async {
  // Check and insert together, including when a stored record is unreadable.
  if (await storage.saveGameIfAbsent(save)) return true;

  erase();
  mvaddstrc(1, 1, white, "Replace Saved Game?");
  mvaddstrc(3, 1, lightGray, "Campaign #${save.gameId} is already saved here.");
  mvaddstr(4, 1, "Importing this file will replace your current progress.");
  addOptionText(6, 1, "Y", "Y - Replace the saved game");
  addOptionText(7, 1, "N", "N - Keep the current save");
  while (true) {
    final key = await getKey();
    if (key == Key.y) {
      await storage.saveGame(save);
      return true;
    }
    if (key == Key.n || key == Key.q || isBackKey(key)) return false;
  }
}

Future<void> saveGameFile(SaveFile saveFile) async {
  await _storage.saveGame(saveFile);
}

SaveFile _preview(SaveFile save) {
  if (save.recoveryText != null || save.modStatus.blocked != null) return save;
  try {
    return SaveFile(
      version: save.version,
      saveData: save.saveData,
      lastPlayed: save.lastPlayed,
      gameId: save.gameId,
      gameState: GameState.fromJson(save.saveData),
    );
  } catch (e) {
    debugPrint('Error loading save game ${save.gameId}: $e');
    return save;
  }
}

Future<SaveFile?> loadSaveById(String gameId) async {
  final save = await _storage.loadGame(gameId);
  return save == null ? null : _preview(save);
}

Future<List<SaveFile>> loadGameList({GameStorage? storage}) async {
  final saves = await (storage ?? _storage).loadGames();
  return saves.map(_preview).toList();
}

Future<void> deleteSaveGame() async {
  if (!gameState.hasSaveSlot) return;
  await deleteSaveGameId(gameState.uniqueGameId.toString());
}

int compareVersionStrings(String a, String b) {
  List<int> aParts = a.split(".").map(int.parse).toList();
  List<int> bParts = b.split(".").map(int.parse).toList();
  for (int i = 0; i < aParts.length; i++) {
    if (i >= bParts.length) {
      return 1;
    }
    if (aParts[i] > bParts[i]) {
      return 1;
    } else if (aParts[i] < bParts[i]) {
      return -1;
    }
  }
  if (aParts.length < bParts.length) {
    return -1;
  }
  return 0;
}

// Move the original stacks (including loaded rounds) only on actual load.
void returnAnimalEquipment() {
  for (final animal in poolAndProspects.followedBy(encounter)) {
    if (!animal.type.animal ||
        (animal.equippedWeapon == null && animal.spareAmmo == null)) {
      continue;
    }
    final storage = animal.squad?.loot ??
        animal.base?.loot ??
        activeSafehouse?.loot ??
        sites.firstWhereOrNull((s) => s.isSafehouse)?.loot ??
        animal.site?.loot;
    if (storage != null) animal.dropWeaponAndAmmo(lootPile: storage);
  }
}

void applyBugFixes(String version) {
  gameState.uniqueCreatures.syncWithPool();
  resolveRecruiters();
  returnAnimalEquipment();
  if (compareVersionStrings(version, "1.0.5") < 0) {
    // Fix for the bug where CCS safehouses don't get marked as such if you
    // play in "We Didn't Start The Fire" mode
    if (ccsActive) {
      for (Site s in sites.where((s) =>
          s.controller == SiteController.unaligned &&
          [SiteType.barAndGrill, SiteType.bombShelter, SiteType.bunker]
              .contains(s.type))) {
        s.controller = SiteController.ccs;
      }
    }
  }
  if (compareVersionStrings(version, "1.3.4") < 0) {
    for (NewsStory newsStory in gameState.newsArchive) {
      if (newsStory.byline == "") newsStory.byline = null;
      if (newsStory.newspaperPhotoId == 0 &&
          newsStory.headline != "HELL ON EARTH") {
        newsStory.newspaperPhotoId = null;
      }
    }
  }
  if (compareVersionStrings(version, "1.5.0") < 0) {
    // Match the 1.5 world layout using landmarks. District names differ
    // between cities and changed across versions, notably in New York and DC.
    void addNear(City city, SiteType type, SiteType landmark) {
      if (city.sites.any((site) => site.type == type)) return;
      final District? district = city.districts.firstWhereOrNull(
        (d) => d.sites.any((site) => site.type == landmark),
      );
      if (district == null) return;
      district.addSites([type]);
      // These indexes may already have been read during loading.
      final added = district.sites.last;
      siteMap[added.idString] = added;
      locationMap[added.idString] = added;
    }

    for (final city in gameState.cities) {
      addNear(city, SiteType.insuranceOffice, SiteType.bank);
      addNear(city, SiteType.nursingHome, SiteType.universityHospital);
    }
  }
  // Fix ceo and president locations
  if (!uniqueCreatures.ceo.kidnapped &&
      !uniqueCreatures.ceo.missing &&
      uniqueCreatures.ceo.align == Alignment.conservative &&
      uniqueCreatures.ceo.site?.type != SiteType.ceoHouse) {
    uniqueCreatures.ceo.location =
        sites.firstWhere((s) => s.type == SiteType.ceoHouse);
    uniqueCreatures.ceo.workLocation = uniqueCreatures.ceo.location;
  }
  if (!uniqueCreatures.president.kidnapped &&
      !uniqueCreatures.president.missing &&
      uniqueCreatures.president.align == Alignment.conservative &&
      uniqueCreatures.president.site?.type != SiteType.whiteHouse) {
    uniqueCreatures.president.location =
        sites.firstWhere((s) => s.type == SiteType.whiteHouse);
    uniqueCreatures.president.workLocation = uniqueCreatures.president.location;
  }
  // Populate any missing laws
  Map<DeepAlignment, int> lawAlignments = {};
  for (DeepAlignment alignment in gameState.politics.laws.values) {
    lawAlignments[alignment] = (lawAlignments[alignment] ?? 0) + 1;
  }
  MapEntry<DeepAlignment, int>? mostCommonLawAlignment = lawAlignments.entries
      .fold(
          null, (max, entry) => entry.value > (max?.value ?? 0) ? entry : max);
  for (Law law in Law.values) {
    gameState.politics.laws[law] ??=
        mostCommonLawAlignment?.key ?? DeepAlignment.conservative;
  }
  // Recognition and approval are outside View.issues but use the same
  // opinion, interest and influence tables. Start the LCS at new-game values.
  double publicMood = gameState.politics.publicMood();
  publicOpinion[View.lcsKnown] ??= 0;
  publicOpinion[View.lcsLiked] ??= 5;
  for (View view in View.values) {
    gameState.politics.publicOpinion[view] ??= publicMood;
    gameState.politics.publicInterest[view] ??= 0;
    gameState.politics.backgroundInfluence[view] ??= 0;
  }

  // Restore absent character fields on load, leaving raw previews untouched.
  void complete<T>(Map<T, int> values, List<T> keys, {int fallback = 0}) {
    if (values.length == keys.length) return;
    for (final key in keys) {
      values[key] ??= fallback;
    }
  }

  final people = poolAndProspects.followedBy(uniqueCreatures.allCreatures());
  for (final person in people) {
    complete(person.rawAttributes, Attribute.values, fallback: 10);
    complete(person.rawSkill, Skill.values);
    complete(person.rawSkillXP, Skill.values);
    complete(person.wantedForCrimes, Crime.values);
    complete(person.pastConvictions, Crime.values);
  }
}
