import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/content/content_catalog.dart';
import 'package:lcs_new_age/content/map_document.dart';
import 'package:lcs_new_age/content/map_format.dart' show siteForMap;
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/editor_tools.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';

List<(int, TileSpecial)> snapshot() => [
  for (final tile in levelMap.all) (tile.flag, tile.special),
];

List<(String, List<int>)> readMap(String site) => [
  for (final file in Directory('assets/maps').listSync().whereType<File>())
    if (RegExp(
      '^mapCSV_$site[0-9]*_(Tiles|Specials)[.]csv\$',
    ).hasMatch(file.uri.pathSegments.last))
      (file.uri.pathSegments.last, file.readAsBytesSync()),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    installMapOverrides(const {});
    resetSiteMap();
  });

  final bundled =
      Directory('assets/maps')
          .listSync()
          .map(
            (file) => RegExp(
              r'^mapCSV_([a-zA-Z]+)_Tiles[.]csv$',
            ).firstMatch(file.uri.pathSegments.last)?[1],
          )
          .nonNulls
          .toList()
        ..sort();
  test('only the legacy Church map has no campaign site type', () {
    expect(bundled, hasLength(8));
    expect(bundled.toSet().difference(siteForMap.keys.toSet()), {'Church'});
  });

  for (final site in bundled) {
    test(
      '$site retains all runtime tiles and specials through the ZIP editor',
      () async {
        final original = MapDocument.fromFiles(readMap(site));
        // Reference the original floor-by-floor CSV reader directly.
        resetSiteMap();
        for (var z = 0; z < original.tiles.length; z++) {
          applyMapCsv(original.tiles[z]!, z, readMapCBTiles);
          applyMapCsv(original.specials[z]!, z, readMapCBSpecials);
        }
        final reference = snapshot();
        resetSiteMap();
        expect(await readDAMEMap(site), isTrue);
        expect(snapshot(), orderedEquals(reference));
        final editor = MapEditorController(SiteType.bank);
        addTearDown(editor.dispose);
        editor.loadDocument(original);
        expect(editor.mapBaseName, site);
        expect(editor.siteType, siteForMap[site] ?? SiteType.bank);
        expect(snapshot(), orderedEquals(reference));
        final exported = editor.exportDocument().toZip();
        editor.newBlankMap();
        final loaded = MapDocument.fromZip(exported);
        editor.loadDocument(loaded);
        expect(snapshot(), orderedEquals(reference));
        expect(editor.floorCount, site == 'WhiteHouse' ? 3 : 1);
        expect(editor.canUndo, isFalse);
        expect(editor.dirty, isFalse);
      },
    );
  }

  test(
    'a pending load cannot overwrite a new document or outlive the editor',
    () async {
      final editor = MapEditorController(SiteType.bank);
      final pending = editor.loadSiteType(SiteType.bank);
      editor.loadDocument(MapDocument.fromFiles(readMap('WhiteHouse')));
      await pending;
      expect(editor.mapBaseName, 'WhiteHouse');
      expect(editor.floorCount, 3);
      final before = snapshot();
      final lateLoad = editor.loadSiteType(SiteType.nuclearPlant);
      editor.dispose();
      await lateLoad;
      expect(snapshot(), orderedEquals(before));
    },
  );

  test('retain an intentionally blank top floor on import and export', () {
    final editor = MapEditorController(SiteType.bank);
    addTearDown(editor.dispose);
    editor.loadDocument(MapDocument.fromFiles(readMap('Bank')));
    editor.addFloor();
    final roundTrip = MapDocument.fromZip(editor.exportDocument().toZip());
    editor.loadDocument(roundTrip);
    expect(editor.floorCount, 2);
    expect(editor.currentFloor, 0);
  });

  test('a malformed last layer preserves unsaved edits and undo history', () {
    final editor = MapEditorController(SiteType.bank)
      ..newBlankMap()
      ..selectBrush(
        terrainBrushes.firstWhere((b) => b.kind == TerrainKind.wall),
      )
      ..beginStroke(12, 8)
      ..endStroke();
    addTearDown(editor.dispose);
    final files = readMap('WhiteHouse')..sort((a, b) => a.$1.compareTo(b.$1));
    final last = files.removeLast();
    files.add((
      last.$1,
      utf8.encode(
        utf8.decode(last.$2).replaceFirst(RegExp(r'[0-9]+\s*$'), 'invalid'),
      ),
    ));
    expect(
      () => editor.loadDocument(MapDocument.fromFiles(files)),
      throwsFormatException,
    );
    expect(levelMap[12][8][0].wall, isTrue);
    expect(editor.dirty, isTrue);
    expect(editor.canUndo, isTrue);
    editor.undo();
    expect(levelMap[12][8][0].wall, isFalse);
  });

  test('invalid input cannot partially overwrite the editor', () {
    final bank = readMap('Bank');
    final editor = MapEditorController(SiteType.bank);
    addTearDown(editor.dispose);
    editor.loadDocument(MapDocument.fromFiles(bank));
    final before = snapshot();
    final damaged = utf8.encode(
      utf8.decode(bank.first.$2).replaceFirst(RegExp('[0-9]+'), 'bad'),
    );
    for (final files in <List<(String, List<int>)>>[
      [],
      [bank.first],
      [...bank, bank.first],
      [bank.first, readMap('Courthouse').last],
      [(bank.first.$1, damaged), bank.last],
      [
        (bank.first.$1, [1, 2, 3]),
        bank.last,
      ],
      [
        for (final (name, data) in bank)
          (name.replaceFirst('Bank', 'Bank3'), data),
      ],
      [
        for (final (name, data) in bank)
          (name.replaceFirst('Bank', 'Bank11'), data),
      ],
    ]) {
      expect(
        () => editor.loadDocument(MapDocument.fromFiles(files)),
        throwsFormatException,
      );
    }
    expect(
      () => editor.loadDocument(MapDocument.fromZip([0, 1, 2])),
      throwsFormatException,
    );
    expect(snapshot(), orderedEquals(before));
    expect(editor.mapBaseName, 'Bank');
  });

  test(
    'a map layer overrides only its site and disabling it restores the base',
    () async {
      final editor = MapEditorController(SiteType.bank)..mapBaseName = 'Bank';
      addTearDown(editor.dispose);
      editor.newBlankMap();
      levelMap[1][1][0].special = TileSpecial.parkBench;
      final zip = editor.exportDocument().toZip();
      Future<ContentCatalog> load(String body) => ContentCatalog.load(
        (path) async => path == 'assets/mods/demo.xml'
            ? '<pack format="1">$body</pack>'
            : File(path).readAsString(),
        readBytes: (path) async {
          expect(path, 'assets/mods/test.zip');
          return zip;
        },
        pack: 'demo',
      );
      final catalog = await load('<map archive="test.zip"/>');
      expect(catalog.maps.keys, ['Bank']);
      installMapOverrides(catalog.maps);
      expect(await readDAMEMap('Bank'), isTrue);
      expect(levelMap[1][1][0].special, TileSpecial.parkBench);
      expect(await readDAMEMap('Courthouse'), isTrue);
      expect(
        levelMap.all.any((t) => t.special == TileSpecial.courthouseLockup),
        isTrue,
      );
      await expectLater(
        load('<map archive="../outside.zip"/>'),
        throwsFormatException,
      );
      await expectLater(
        load('<map archive="test.zip"/><map archive="test.zip"/>'),
        throwsFormatException,
      );
      expect(hasMapOverride('Bank'), isTrue);
      installMapOverrides((await load('')).maps);
      expect(await readDAMEMap('Bank'), isTrue);
      expect(levelMap[1][1][0].special, isNot(TileSpecial.parkBench));
      expect(
        levelMap.all.any((t) => t.special == TileSpecial.bankVault),
        isTrue,
      );
    },
  );
}
