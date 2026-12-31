import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const startX = MAPX >> 1;

  test(
    'the built-in White House uses the same upstairs entrance as the game',
    () async {
      final editor = MapEditorController(SiteType.whiteHouse);
      addTearDown(editor.dispose);
      await editor.loadSiteType(SiteType.whiteHouse);
      expect(levelMap[startX][1][0].wall, isTrue);
      expect(levelMap[startX][1][1].wall, isFalse);

      editor.enterPreview();

      expect(editor.currentFloor, 1);
      expect(editor.explored, contains((startX, 1, 1)));
      expect(
        editor.validate().where((message) => message.startsWith('Entrance')),
        isEmpty,
      );
    },
  );

  test('an upstairs entrance is used for reachability as well as preview', () {
    final editor = MapEditorController(SiteType.whiteHouse)..newBlankMap();
    addTearDown(editor.dispose);
    editor.addFloor();
    levelMap[startX][1][0].wall = true;
    levelMap[startX][3][0].special = TileSpecial.bankTeller;
    expect(
      editor.validate().any((message) => message.contains('unreachable')),
      isTrue,
    );
  });

  test('a single-floor map with a blocked entrance is still flagged', () {
    final editor = MapEditorController(SiteType.whiteHouse)..newBlankMap();
    addTearDown(editor.dispose);
    levelMap[startX][1][0].wall = true;
    editor.enterPreview();
    expect(editor.currentFloor, 0);
    expect(
      editor.validate().any((message) => message.startsWith('Entrance')),
      isTrue,
    );
  });
}
