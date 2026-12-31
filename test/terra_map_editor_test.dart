import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/content/map_document.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/editor_tools.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';
import 'package:lcs_new_age/terra/maps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all 32 supplied map layers round-trip byte for byte through the editor',
    () async {
      final maps = await loadTerraMaps(rootBundle);
      final controller = MapEditorController(SiteType.bank);
      addTearDown(controller.dispose);
      expect(maps, hasLength(14));
      expect(maps['WhiteHouse']!.tiles.length, 3);
      var count = 0;
      for (final entry in maps.entries) {
        controller.loadDocument(entry.value);
        final result = MapDocument.fromZip(
          controller.exportDocument().toZip(),
          terraVitae: true,
        );
        expect(result.name, entry.key);
        for (final floor in result.tiles.keys) {
          final suffix = floor == 0 ? '' : (floor + 1).toString();
          final prefix = 'terra/art/mapCSV_${entry.key}$suffix';
          for (final (kind, data) in [
            ('Tiles', result.tiles),
            ('Specials', result.specials),
          ]) {
            final path = '${prefix}_$kind.csv';
            expect(
              utf8.encode(data[floor]!),
              orderedEquals(File(path).readAsBytesSync()),
              reason: path,
            );
            count++;
          }
        }
      }
      expect(count, 32);
    },
  );

  test(
    'Plaza door modifiers match the actual exported and reloaded doors',
    () async {
      final maps = await loadTerraMaps(rootBundle);
      final original = maps['Plaza']!;
      final editor = MapEditorController(SiteType.bank)
        ..loadDocument(original)
        ..selectBrush(
          terrainBrushes.firstWhere((b) => b.kind == TerrainKind.door),
        );
      addTearDown(editor.dispose);
      final painted = <int>[];
      void paint(int id) {
        final x = 30 + painted.length;
        editor.beginStroke(x, 2);
        editor.endStroke();
        final tile = levelMap[x][2][0];
        expect(csvIdForTile(tile), id);
        expect(tile.locked, id != 5);
        expect(tile.alarm, id == 9);
        expect(tile.metal, id == 11);
        expect(tile.flag & legacyFloorMarker, 0);
        painted.add(tile.flag);
      }

      paint(5);
      editor.toggleDoorAlarmed();
      paint(9);
      editor.toggleDoorMetal();
      paint(11);
      editor.toggleDoorLocked();
      paint(5);
      editor.toggleDoorLocked();
      paint(6);
      editor.toggleDoorMetal();
      editor.toggleDoorAlarmed();
      paint(9);
      editor.toggleDoorAlarmed();
      paint(6);
      editor.pickAt(32, 2);
      paint(11);

      final exported = editor.exportDocument().toZip();
      for (var i = 0; i < painted.length; i++) {
        editor.undo();
      }
      expect(editor.exportDocument().tiles[0], original.tiles[0]);
      editor.loadDocument(MapDocument.fromZip(exported, terraVitae: true));
      expect(editor.exportDocument().specials[0], isEmpty);
      for (var i = 0; i < painted.length; i++) {
        expect(levelMap[30 + i][2][0].flag, painted[i]);
      }
    },
  );

  test('each Terra Vitae special has a stable reversible CSV ID', () {
    expect(
      terraSpecialCsvIds.keys,
      containsAll(List.generate(55, (i) => i + 1)),
    );
    for (final entry in terraSpecialCsvIds.entries) {
      expect(csvIdForSpecial(entry.value), entry.key);
      if (entry.key >= 43) {
        expect(
          terraBrushes.where((b) => b.special == entry.value),
          hasLength(1),
        );
      }
    }
    expect(specialCsvIds.length, 42);
  });

  test('reject invalid TV IDs and keep New Age validation independent', () {
    final maps = <(String, List<int>)>[
      (
        'mapCSV_Test_Tiles.csv',
        File('terra/art/mapCSV_Bank_Tiles.csv').readAsBytesSync(),
      ),
      (
        'mapCSV_Test_Specials.csv',
        File('terra/art/mapCSV_Movies_Specials.csv').readAsBytesSync(),
      ),
    ];
    expect(() => MapDocument.fromFiles(maps), throwsFormatException);
    final doc = MapDocument.fromFiles(maps, terraVitae: true);
    expect(doc.terraVitae, isTrue);
    maps[1] = (
      maps[1].$1,
      utf8.encode(doc.specials[0]!.replaceFirst('0', '56')),
    );
    expect(
      () => MapDocument.fromFiles(maps, terraVitae: true),
      throwsFormatException,
    );
  });
}
