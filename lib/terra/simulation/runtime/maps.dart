// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MapReader on TerraSimulation {
  bool readMapConfig() {
    addText('Attempting to open filename: sitemaps.txt ');
    MapInstruction? object;
    for (final raw in const LineSplitter().convert(
      readText('art/sitemaps.txt'),
    )) {
      if (raw.isEmpty || raw.startsWith('#')) continue;
      final words = raw.trim().split(RegExp(r'[ \t]+'));
      final command = words.first;
      final value = words.length > 1 ? words[1] : '';
      if (command == 'OBJECT') {
        object = createObject(value);
      } else if (object != null) {
        object.configure(command, value);
      } else {
        return false;
      }
    }
    return true;
  }

  bool _readLayer(
    String file,
    int floor,
    void Function(int, int, int, int) apply,
  ) {
    addText('Attempting to open filename: $file ');
    final input = content['art/$file'];
    if (input == null) return false;
    final rows = const LineSplitter().convert(latin1.decode(input));
    // The supplied maps only commit comma-terminated cells. The pack
    // installer terminates every edited row, including its 70th cell.
    for (int y = 0; y < math.min(rows.length, MAPY); y++) {
      final values = rows[y].split(',');
      for (int x = 0; x < math.min(values.length - 1, MAPX); x++) {
        apply(x, y, floor, parseInt(values[x]));
      }
    }
    return true;
  }

  bool readMap(String name) {
    for (final column in levelMap) {
      for (final stack in column) {
        for (final tile in stack) {
          tile.flag = 0;
          tile.special = SPECIAL_NONE;
          tile.siegeflag = 0;
        }
      }
    }
    for (int z = 0; z < MAPZ; z++) {
      final prefix = 'mapCSV_$name${z == 0 ? '' : z + 1}';
      if (!_readLayer('${prefix}_Tiles.csv', z, readMapCBTiles) ||
          !_readLayer('${prefix}_Specials.csv', z, readMapCBSpecials)) {
        return z > 0;
      }
      if (name == 'WhiteHouse' && z == 1) {
        // The original entrance lands inside the wall beside the return
        // stairs. Match only that layout. Pack rows end with a comma.
        final landing = levelMap[24][1][1];
        final adjacent = levelMap[25][1][1];
        if (levelMap[24][1][0].special == SPECIAL_STAIRS_UP &&
            levelMap[25][1][0].special == SPECIAL_NONE &&
            landing.flag == SITEBLOCK_BLOCK &&
            landing.special == SPECIAL_NONE &&
            adjacent.special == SPECIAL_STAIRS_DOWN &&
            adjacent.flag == 0 &&
            !latin1
                .decode(content['art/${prefix}_Specials.csv']!)
                .trimRight()
                .endsWith(',')) {
          landing.flag = 0;
          landing.special = SPECIAL_STAIRS_DOWN;
          adjacent.special = SPECIAL_NONE;
        }
      }
    }
    return true;
  }
}
