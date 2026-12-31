import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  test('undo restores the original cells after an overlapping rotation', () {
    final editor = MapEditorController(SiteType.bank)..newBlankMap();
    addTearDown(editor.dispose);
    final corner = levelMap[8][4][0]..wall = true;
    final right = levelMap[9][4][0]..special = TileSpecial.bankVault;
    final below = levelMap[8][5][0]..grass = true;
    editor.beginSelect(8, 4);
    editor.updateRect(9, 4);
    editor.commitSelection();

    editor.rotateSelection();
    expect(corner.wall, isTrue);
    expect(right.special, TileSpecial.none);
    expect(below.special, TileSpecial.bankVault);

    editor.undo();
    expect(corner.wall, isTrue);
    expect(right.special, TileSpecial.bankVault);
    expect(below.grass, isTrue);
    expect(below.special, TileSpecial.none);

    editor.redo();
    expect(corner.wall, isTrue);
    expect(right.special, TileSpecial.none);
    expect(below.special, TileSpecial.bankVault);
  });
}
