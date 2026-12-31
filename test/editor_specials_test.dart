import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/map_editor/editor_tools.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  final special = specialBrushes.firstWhere(
    (b) => b.special == TileSpecial.bankVault,
  );

  for (final kind in [
    TerrainKind.wall,
    TerrainKind.metalWall,
    TerrainKind.door,
    TerrainKind.chainlink,
    TerrainKind.exit,
  ]) {
    test(
      'a special cannot be hidden on ${kind.name} in either painting order',
      () {
        final tile = SiteTile(8, 8, 0);
        special.apply(tile);
        applyTerrain(tile, kind);
        expect(tile.special, TileSpecial.none);
        special.apply(tile);
        expect(tile.special, TileSpecial.none);
        expect(terrainKindOf(tile), kind);
      },
    );
  }

  test('specials preserve restricted floors and grass', () {
    for (final kind in [
      TerrainKind.restricted,
      TerrainKind.grass,
      TerrainKind.floor,
    ]) {
      final tile = SiteTile(8, 8, 0);
      applyTerrain(tile, kind);
      special.apply(tile);
      expect(tile.special, TileSpecial.bankVault);
      expect(terrainKindOf(tile), kind);
    }
  });
}
