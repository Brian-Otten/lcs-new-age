import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/item_type.dart';
import 'package:lcs_new_age/modding/mod_examples.dart';
import 'package:lcs_new_age/modding/mod_library.dart';
import 'package:lcs_new_age/modding/mod_save.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';
import 'package:lcs_new_age/saveload/save_load.dart';
import 'package:lcs_new_age/saveload/storage/game_storage.dart';
import 'package:lcs_new_age/title_screen/xml_mod_menu.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_support.dart';

class _XmlPicker extends FilePicker {
  Map<String, String>? files;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    if (files == null) return null;
    final backup = files!.keys.first.endsWith('.json');
    expect(allowedExtensions, backup ? ['json'] : ['xml']);
    expect(withData, isTrue);
    expect(allowMultiple, !backup);
    return FilePickerResult([
      for (final e in files!.entries)
        PlatformFile(
          name: e.key,
          size: utf8.encode(e.value).length,
          bytes: utf8.encode(e.value),
        ),
    ]);
  }
}

class _Slots extends Fake implements GameStorage {
  final slots = {'12': 'existing campaign'};
  String? latest;

  @override
  Future<bool> saveGameIfAbsent(SaveFile file) async {
    if (slots.containsKey(file.gameId)) return false;
    await saveGame(file);
    return true;
  }

  @override
  Future<void> saveGame(SaveFile file) async {
    slots[file.gameId] = jsonEncode(file);
  }

  @override
  Future<void> updateLastGameId(String id) async => latest = id;
}

class _Input extends Console {
  _Input(this.keys);
  final List<Object> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    if (keys.isEmpty) fail('Unexpected screen\n${screens.last}');
    final key = keys.removeAt(0);
    if (key is (int, int)) {
      return buffer[key.$1][key.$2].mouseClickKey ??
          fail('No button at $key\n${screens.last}');
    }
    return key as String;
  }
}

const cheap = '<economy><price idname="mask" value="4"/></economy>';
const costly = '<economy><price idname="mask" value="151"/></economy>';
const gear =
    '<loot><loottype idname="LOOT_RECORD"><name>Record</name><fencevalue>23</fencevalue></loottype></loot>';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() async {
    final oldState = gameState;
    final oldConsole = console;
    gameState = GameState();
    SharedPreferences.setMockInitialValues({});
    PreparedGameData.fromMods([]).publish();
    await xmlMods.restore();
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      PreparedGameData.fromMods([]).publish();
    });
  });
  test(
    'the downloadable kit contains every stock table and all four working examples',
    () async {
      final kit = ZipDecoder().decodeBytes(await buildModKit(), verify: true);
      final paths = [
        for (final file in Directory('assets/xml').listSync().whereType<File>())
          if (file.path.endsWith('.xml'))
            'assets/xml/${file.uri.pathSegments.last}',
        for (final sample in ModExample.values) sample.path,
        'mods/README.md',
        'mods/RULES.md',
      ];
      expect(kit.files.map((file) => file.name), unorderedEquals(paths));
      for (final file in kit.files) {
        expect(
          utf8.decode(file.content as List<int>),
          File(file.name).readAsStringSync(),
          reason: file.name,
        );
      }
      final packs = [
        for (final sample in ModExample.values) await sample.load(),
      ];
      PreparedGameData.fromMods(packs).publish();
      expect(itemTypes, contains('LOOT_RECORD'));
    },
  );

  test(
    'sample choices stage edits, apply, survive reopening and allow cancellation',
    () async {
      final menu = _Input([(21, 4), (6, 10), 'Enter']);
      console = menu;
      await xmlModMenu();
      expect(menu.screens[1], contains('Rose City'));
      expect(xmlMods.active.single.id, 'neighborhood');
      expect(itemTypes, contains('LOOT_RECORD'));
      console = _Input(['s', '4', 'Escape']);
      await xmlModMenu();
      expect(xmlMods.active.single.id, 'neighborhood');
      console = _Input(['s', '2', 's', '3', 's', '4', 'Enter']);
      await xmlModMenu();
      final restored = ModLibrary();
      await restored.restore();
      expect(restored.active.map((e) => e.id), [
        'neighborhood',
        'street-music',
        'bike-shop',
        'rose-city',
      ]);
    },
  );

  test(
    'restoring a backup keeps order, enabled flags and exact UTF-8 sources',
    () async {
      final draft = ModDraft([])
        ..install([
          XmlMod.parse('cheap.xml', cheap),
          await ModExample.roseCity.load(),
          XmlMod.parse('costly.xml', costly),
        ])
        ..toggle(2)
        ..move(1, 0);
      final data = draft.backup();
      final picker = _XmlPicker()..files = {'backup.json': data};
      FilePicker.platform = picker;
      console = _Input(['k', 'i', 'y', 'Escape']);
      await xmlModMenu();
      expect(xmlMods.installed, isEmpty);
      console = _Input(['k', 'i', 'n', 'Escape', 'Enter']);
      await xmlModMenu();
      expect(xmlMods.installed, isEmpty);
      console = _Input(['k', 'i', 'y', 'Enter']);
      await xmlModMenu();
      expect(economy.mask, 4);
      expect(xmlMods.installed.map((m) => m.mod.id), [
        'rose-city',
        'cheap',
        'costly',
      ]);
      expect(xmlMods.active.map((m) => m.id), ['rose-city', 'cheap']);
      expect(ModDraft(xmlMods.installed).backup(), data);
    },
  );

  test(
    'reject foreign, corrupt or duplicate backups without replacing the draft',
    () async {
      final draft = ModDraft([])..install([XmlMod.parse('cheap.xml', cheap)]);
      final original = draft.backup();
      final slot = {...draft.entries.first.mod.toJson(), 'enabled': true};
      for (final data in [
        'oops',
        '{}',
        '[]',
        jsonEncode({
          'format': ModDraft.backupFormat,
          'mods': [slot, slot],
        }),
        jsonEncode({
          'format': ModDraft.backupFormat,
          'mods': [
            {...slot, 'enabled': 1},
          ],
        }),
        jsonEncode({
          'format': ModDraft.backupFormat,
          'mods': [
            {...slot, 'file': '../file.xml'},
          ],
        }),
      ]) {
        expect(
          () => draft.replace(ModDraft.readBackup(utf8.encode(data))),
          throwsFormatException,
        );
        expect(draft.backup(), original);
      }
    },
  );

  test(
    'import two XML files together, review overlaps, change order, persist and return to vanilla',
    () async {
      final stock = economy.mask;
      final picker = _XmlPicker()
        ..files = {'cheap.xml': cheap, 'costly.xml': costly};
      FilePicker.platform = picker;
      final ui = _Input([(2, 4), 'v', 'Enter', 'd', 'Enter']);
      console = ui;
      await xmlModMenu();
      expect(
        ui.screens.any((screen) => screen.contains('Also edited by')),
        isTrue,
      );
      expect(xmlMods.active.map((m) => m.id), ['costly', 'cheap']);
      expect(economy.mask, 4);
      PreparedGameData.fromMods([]).publish();
      expect(economy.mask, stock);
      final afterReload = ModLibrary();
      await afterReload.restore();
      expect(economy.mask, 4);
      console = _Input(['2', 't', 'Enter']);
      await xmlModMenu(library: afterReload);
      expect(economy.mask, 151);
      console = _Input(['b', 'Enter']);
      await xmlModMenu(library: afterReload);
      expect(economy.mask, stock);
      expect(afterReload.installed, hasLength(2));
      expect(afterReload.active, isEmpty);
      console = _Input(['r', 'y', 'Enter']);
      await xmlModMenu(library: afterReload);
      expect(afterReload.installed, hasLength(1));
      expect(afterReload.installed.single.mod.id, 'cheap');
    },
  );

  test(
    'replacing by stable ID is explicit and cancellation keeps the live files',
    () async {
      final picker = _XmlPicker()..files = {'price.xml': cheap};
      FilePicker.platform = picker;
      console = _Input(['i', 'Enter']);
      await xmlModMenu();
      picker.files = {'price.xml': costly};
      console = _Input(['i', 'n', 'Enter']);
      await xmlModMenu();
      expect(economy.mask, 4);
      console = _Input(['i', 'y', 'Escape']);
      await xmlModMenu();
      expect(economy.mask, 4);
      console = _Input(['i', 'y', 'Enter']);
      await xmlModMenu();
      expect(economy.mask, 151);
      expect(xmlMods.active, hasLength(1));
    },
  );

  test(
    'mixed invalid selection and missing cross-file dependency never commit partially',
    () async {
      final initial = ModDraft([])..install([XmlMod.parse('cheap.xml', cheap)]);
      await xmlMods.apply(initial);
      final draft = ModDraft(xmlMods.installed);
      expect(
        () => draft.install([
          XmlMod.parse('cost.xml', costly),
          XmlMod.parse(
            'oops.xml',
            '<loot><loottype idname="X"><naem>X</naem></loottype></loot>',
          ),
        ]),
        throwsFormatException,
      );
      expect(draft.entries, hasLength(1));
      const shop =
          '<shop name="PAWNSHOP" mode="merge"><item><class>LOOT</class><type>LOOT_RECORD</type><price>45</price></item></shop>';
      draft.install([XmlMod.parse('warehouse.xml', shop)]);
      await expectLater(xmlMods.apply(draft), throwsFormatException);
      expect(xmlMods.installed, hasLength(1));
      expect(economy.mask, 4);
      draft.install([XmlMod.parse('new_loot.xml', gear)]);
      await xmlMods.apply(draft);
      expect(Item('LOOT_RECORD').type.name, 'Record');
      draft.remove(2);
      await expectLater(xmlMods.apply(draft), throwsFormatException);
      expect(itemTypes.containsKey('LOOT_RECORD'), isTrue);
      draft.disableAll();
      await xmlMods.apply(draft);
      expect(itemTypes.containsKey('LOOT_RECORD'), isFalse);
    },
  );

  test(
    'recover from bad storage and prevent another tab overwriting newer choices',
    () async {
      SharedPreferences.setMockInitialValues({ModLibrary.storageKey: '{bad'});
      await xmlMods.restore();
      expect(xmlMods.warning, isNotNull);
      final second = ModLibrary();
      await second.restore();
      final draft = ModDraft([])..install([XmlMod.parse('cheap.xml', cheap)]);
      await xmlMods.apply(draft);
      expect(xmlMods.warning, isNull);
      await expectLater(second.apply(ModDraft([])), throwsFormatException);
      expect(economy.mask, 4);
      await second.restore();
      expect(second.active.single.id, 'cheap');
    },
  );

  test(
    'modded saves use a free slot and preserve the original on cancelled reload',
    () async {
      final slots = _Slots();
      final draft = ModDraft([])..install([XmlMod.parse('vinyl.xml', gear)]);
      await xmlMods.apply(draft);
      final baseline = SaveFile.fromJson(
        jsonDecode(File('test/saves/moe_1_5.json').readAsStringSync()),
      );
      gameState = GameState.fromJson(baseline.saveData)..hasSaveSlot = false;
      gameState.uniqueGameId = 12;
      gameState.rules[Rule.classFee] = 45;
      await saveCampaign(gameState, slots);
      expect(slots.latest, '13');
      expect(slots.slots['12'], 'existing campaign');
      final save = SaveFile.fromJson(jsonDecode(slots.slots['13']!));
      expect(save.hasMatchingId, isTrue);
      expect(save.saveData['xmlMods'], modManifest(xmlMods.active));
      expect(save.modStatus.changed, isFalse);
      await xmlMods.apply(ModDraft([]));
      expect(save.modStatus.changed, isTrue);
      final previous = gameState = GameState();
      console = _Input(['n']);
      expect(await loadGameFromSave(save), isFalse);
      expect(gameState, same(previous));
      final incomplete = SaveFile(
        saveData: {
          ...jsonDecode(jsonEncode(previous)) as Map<String, dynamic>,
          'xmlMods': save.saveData['xmlMods'],
        },
        gameId: previous.uniqueGameId.toString(),
        version: save.version,
        lastPlayed: save.lastPlayed,
      );
      console = _Input(['y']);
      expect(await loadGameFromSave(incomplete), isFalse);
      expect(gameState, same(previous));
      console = _Input(['y']);
      expect(await loadGameFromSave(save), isTrue);
      expect(gameState.rules[Rule.classFee], 45);
      await saveCampaign(gameState, slots);
      expect(slots.slots.keys, ['12', '13']);
      expect(slots.slots['12'], 'existing campaign');
      expect(
        SaveFile.fromJson(jsonDecode(slots.slots['13']!)).saveData,
        isNot(contains('xmlMods')),
      );
    },
  );

  test(
    'a removed custom item blocks loading and importing until available again',
    () async {
      final draft = ModDraft([])..install([XmlMod.parse('vinyl.xml', gear)]);
      await xmlMods.apply(draft);
      final Map<String, dynamic> raw = jsonDecode(
        await File('test/saves/moe_1_5.json').readAsString(),
      );
      final state = GameState.fromJson(raw['saveData']);
      gameState = state;
      state.cities.first.districts.first.sites.first.loot.add(
        Item('LOOT_RECORD'),
      );
      raw['saveData'] = {
        ...state.toJson(),
        'xmlMods': modManifest(xmlMods.active),
      };
      final bytes = utf8.encode(jsonEncode(raw));
      final save = decodeSaveForImport(bytes);
      expect(save.modStatus.changed, isFalse);
      expect(save.canLoad, isTrue);
      await xmlMods.apply(ModDraft([]));
      expect(save.modStatus.blocked, contains('vinyl'));
      expect(save.canLoad, isFalse);
      expect(await loadGameFromSave(save), isFalse);
      expect(() => decodeSaveForImport(bytes), throwsFormatException);
      await xmlMods.apply(draft);
      expect(decodeSaveForImport(bytes).canLoad, isTrue);
      expect(await loadGameFromSave(save), isTrue);
      expect(
        gameState.cities.first.districts.first.sites.first.loot.last.type.name,
        'Record',
      );
    },
  );
  test(
    'a balance change prompts without blocking a save with no custom types',
    () async {
      final original = XmlMod.parse('prices.xml', cheap);
      final save = {
        'xmlMods': modManifest([original]),
      };
      final modified = XmlMod.parse('prices.xml', costly);
      final changed = ModCompatibility.check(save, mods: [modified]);
      expect(changed.changed, isTrue);
      expect(changed.blocked, isNull);
      expect(ModCompatibility.check(save, mods: [original]).changed, isFalse);
      expect(ModCompatibility.check({'xmlMods': false}).blocked, isNotNull);
      expect(ModCompatibility.check({}).changed, isFalse);
    },
  );
}
