import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/editor_tools.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  late MapEditorController editor;
  setUp(() {
    editor = MapEditorController(SiteType.bank)
      ..newBlankMap()
      ..selectBrush(
        terrainBrushes.firstWhere((b) => b.kind == TerrainKind.wall),
      )
      ..beginStroke(12, 8)
      ..endStroke();
    addTearDown(editor.dispose);
  });

  test(
    'a malformed specials file leaves the current map and undo history intact',
    () {
      expect(
        () => editor.loadImportedCsv('Test', {0: '2,5,7'}, {0: '0,invalid'}),
        throwsFormatException,
      );
      expect(levelMap[12][8][0].wall, isTrue);
      expect(levelMap[0][0][0].wall, isFalse);
      expect(editor.dirty, isTrue);
      expect(editor.canUndo, isTrue);
      editor.undo();
      expect(levelMap[12][8][0].wall, isFalse);
    },
  );

  test('an out-of-range floor does not overwrite the current layout', () {
    expect(
      () => editor.loadImportedCsv('Test', {MAPZ: '2'}, {}),
      throwsFormatException,
    );
    expect(levelMap[12][8][0].wall, isTrue);
  });

  test(
    'a valid import keeps blank upper floors and applies door restrictions',
    () {
      editor.loadImportedCsv('Test', {0: '2,5,7', 1: '0,0,0'}, {0: '0,0,24'});
      expect(editor.floorCount, 2);
      expect(editor.mapBaseName, 'Test');
      expect(editor.canUndo, isFalse);
      expect(editor.dirty, isFalse);
      expect(levelMap[12][8][0].wall, isFalse);
      expect(levelMap[1][0][0].door, isTrue);
      expect(levelMap[1][0][0].restricted, isTrue);
      expect(levelMap[2][0][0].special, TileSpecial.stairsUp);
    },
  );
}
