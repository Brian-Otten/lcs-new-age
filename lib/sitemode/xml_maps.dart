import 'dart:typed_data';

import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';
import 'package:xml/xml.dart';

Map<String, XmlSiteMap> xmlSiteMaps = const {};

typedef MapEntrance = ({int x, int y, int z});
typedef _Floor = ({Uint8List tiles, Uint8List specials});

/// Use the same entrance in site mode, editor preview and exported XML.
/// The original White House starts upstairs if the ground entrance is walled.
MapEntrance defaultEntrance(SiteType type, {int floors = MAPZ}) {
  const x = MAPX >> 1;
  final upstairs =
      (type == SiteType.whiteHouse || type.profile.map == 'WhiteHouse') &&
      floors > 1 &&
      levelMap[x][1][0].wall;
  return (x: x, y: 1, z: upstairs ? 1 : 0);
}

/// A local map is parsed into private buffers before touching the live map.
/// Numeric IDs have exactly the same meaning as in the editor's CSV export.
class XmlSiteMap {
  XmlSiteMap._(this._floors, this.entrance);

  factory XmlSiteMap.read(XmlElement row) {
    final id = row.getAttribute('idname');
    checkAttributes(row, const {'idname', 'x', 'y', 'floor'});
    checkContainer(row);
    final floors = <_Floor>[];
    for (final floor in row.childElements) {
      if (floor.localName != 'floor' || floors.length == MAPZ) {
        throw FormatException('Expected up to $MAPZ floors in map $id.');
      }
      checkAttributes(floor, const {});
      checkContainer(floor);
      if (floor.childElements.length != 2) {
        throw FormatException(
          'Map $id needs tiles and specials on every floor.',
        );
      }
      Uint8List layer(String name) {
        final node = floor.findElements(name).singleOrNull;
        if (node == null || node.childElements.isNotEmpty) {
          throw FormatException('Missing or malformed $name in map $id.');
        }
        checkAttributes(node, const {});
        final lines = node.innerText.trim().split('\n');
        if (lines.length != MAPY) {
          throw FormatException('Expected $MAPY rows of $name in map $id.');
        }
        final values = Uint8List(MAPX * MAPY);
        for (int y = 0; y < MAPY; y++) {
          final row = lines[y].split(',');
          if (row.length != MAPX) {
            throw FormatException(
              'Expected $MAPX columns of $name on row ${y + 1} in $id.',
            );
          }
          for (int x = 0; x < MAPX; x++) {
            final i = int.tryParse(row[x].trim(), radix: 10);
            if (i == null ||
                i < 0 ||
                (name == 'tiles'
                    ? i > 11
                    : i != 0 && !specialCsvIds.containsKey(i))) {
              throw FormatException(
                'Invalid $name ID at ($x, $y) on floor ${floors.length + 1} in $id.',
              );
            }
            values[y * MAPX + x] = i;
          }
        }
        return values;
      }

      floors.add((tiles: layer('tiles'), specials: layer('specials')));
    }
    if (floors.isEmpty) throw FormatException('Map $id has no floors.');
    final entrance = (
      x: xmlInt(row, 'x', 1, MAPX - 2, or: MAPX >> 1),
      y: xmlInt(row, 'y', 1, MAPY - 2, or: 1),
      z: xmlInt(row, 'floor', 1, floors.length, or: 1) - 1,
    );
    return XmlSiteMap._(floors, entrance).._checkPaths(id!);
  }

  final List<_Floor> _floors;
  final MapEntrance entrance;
  int get floorCount => _floors.length;

  void _checkPaths(String id) {
    const size = MAPX * MAPY;
    final start = entrance.y * MAPX + entrance.x;
    final tile = _floors[entrance.z].tiles[start];
    if (tile != 0 && tile != 1 && tile != 4 && tile != 7) {
      throw FormatException('Map $id has a blocked entrance.');
    }
    final up = csvIdForSpecial(TileSpecial.stairsUp);
    final down = csvIdForSpecial(TileSpecial.stairsDown);
    for (int z = 0; z < floorCount; z++) {
      final specials = _floors[z].specials;
      if (specials.contains(down) != (z > 0) ||
          specials.contains(up) != (z + 1 < floorCount)) {
        throw FormatException('Check the stairs on floor ${z + 1} of map $id.');
      }
    }

    // Treat doors as passable. The squad must have a way out of the map.
    final seen = Uint8List(size * floorCount);
    final queue = <int>[];
    void visit(int p, int z) {
      final index = p + size * z;
      if (seen[index] != 0) return;
      seen[index] = 1;
      final tile = _floors[z].tiles[p];
      if (tile != 2 && tile != 8 && tile != 10) queue.add(index);
    }

    visit(start, entrance.z);
    while (queue.isNotEmpty) {
      final index = queue.removeLast();
      final p = index % size;
      final z = index ~/ size;
      // Walkable edges are implicit exits, as in SiteTile.exit.
      if (_floors[z].tiles[p] == 3 ||
          p < MAPX ||
          p >= size - MAPX ||
          p % MAPX == 0 ||
          p % MAPX == MAPX - 1) {
        return;
      }
      if (p % MAPX > 0) visit(p - 1, z);
      if (p % MAPX + 1 < MAPX) visit(p + 1, z);
      if (p >= MAPX) visit(p - MAPX, z);
      if (p + MAPX < size) visit(p + MAPX, z);
      final special = _floors[z].specials[p];
      if (special == up) visit(p, z + 1);
      if (special == down) visit(p, z - 1);
    }
    throw FormatException('Map $id needs a reachable exit.');
  }

  void apply() {
    resetSiteMap();
    for (int z = 0; z < floorCount; z++) {
      final floor = _floors[z];
      for (int i = 0; i < floor.tiles.length; i++) {
        readMapCBTiles(i % MAPX, i ~/ MAPX, z, floor.tiles[i]);
        readMapCBSpecials(i % MAPX, i ~/ MAPX, z, floor.specials[i]);
      }
    }
  }
}
