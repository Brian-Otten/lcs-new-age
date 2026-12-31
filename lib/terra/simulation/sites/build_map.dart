// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

// configSiteCommand is anything the configSiteMap stores in its array of stuff to build
abstract class SiteCommand extends MapInstruction {
  SiteCommand(super.game);

  void build();
}

// configSiteMap derives from configurable, is a sitemap
class SiteMap extends MapInstruction {
  SiteMap(super.game);
  String name = '';
  String parent = '';
  List<SiteCommand> commands = <SiteCommand>[];
  SiteCommand? currentCommand;

  @override
  void configure(String command, String value) {
    if (command == "NAME") {
      name = value;
    } else if (command == "USE") {
      parent = value;
    } else if (command == "TILE") {
      currentCommand = MapTile(game, value);
      commands.add(currentCommand!);
    } else if (command == "SCRIPT") {
      currentCommand = MapScript(game, value);
      commands.add(currentCommand!);
    } else if (command == "SPECIAL") {
      currentCommand = MapSpecial(game, value);
      commands.add(currentCommand!);
    } else if (command == "UNIQUE") {
      currentCommand = MapUnique(game, value);
      commands.add(currentCommand!);
    } else if (command == "LOOT") {
      currentCommand = MapLoot(game, value);
      commands.add(currentCommand!);
    } else {
      currentCommand!.configure(command, value);
    }
  }

  void build() {
    if (parent.isNotEmpty) {
      game.buildSite(parent);
    }
    for (int step = 0; step < commands.length; step++) {
      commands[step].build();
    }
  }
}

// Paints tiles during map creation
class MapTile extends SiteCommand {
  MapTile(super.game, String value) {
    if (value == "EXIT") {
      tile = SITEBLOCK_EXIT;
    } else if (value == "BLOCK") {
      tile = SITEBLOCK_BLOCK;
    } else if (value == "DOOR") {
      tile = SITEBLOCK_DOOR;
    } else if (value == "KNOWN") {
      tile = SITEBLOCK_KNOWN;
    } else if (value == "LOOT") {
      tile = SITEBLOCK_LOOT;
    } else if (value == "LOCKED") {
      tile = SITEBLOCK_LOCKED;
    } else if (value == "KLOCK") {
      tile = SITEBLOCK_KLOCK;
    } else if (value == "CLOCK") {
      tile = SITEBLOCK_CLOCK;
    } else if (value == "RESTRICTED") {
      tile = SITEBLOCK_RESTRICTED;
    } else if (value == "BLOODY") {
      tile = SITEBLOCK_BLOODY;
    } else if (value == "BLOODY2") {
      tile = SITEBLOCK_BLOODY2;
    } else if (value == "GRASSY") {
      tile = SITEBLOCK_GRASSY;
    } else if (value == "OUTDOOR") {
      tile = SITEBLOCK_OUTDOOR;
    } else if (value == "DEBRIS") {
      tile = SITEBLOCK_DEBRIS;
    } else if (value == "GRAFFITI") {
      tile = SITEBLOCK_GRAFFITI;
    } else if (value == "GRAFFITI_CCS") {
      tile = SITEBLOCK_GRAFFITI_CCS;
    } else if (value == "GRAFFITI_OTHER") {
      tile = SITEBLOCK_GRAFFITI_OTHER;
    } else if (value == "FIRE_START") {
      tile = SITEBLOCK_FIRE_START;
    } else if (value == "FIRE_PEAK") {
      tile = SITEBLOCK_FIRE_PEAK;
    } else if (value == "FIRE_END") {
      tile = SITEBLOCK_FIRE_END;
    } else if (value == "OPEN") {
      tile = 0;
    }
  }

  int xstart = 0;
  int xend = 0;
  int ystart = 0;
  int yend = 0;
  int zstart = 0;
  int zend = 0;
  int tile = 0;
  int addtype = 0;

  @override
  void configure(String command, String value) {
    if (command == "XSTART") {
      xstart = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "XEND") {
      xend = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "X") {
      xstart = xend = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "YSTART") {
      ystart = parseInt(value);
    } else if (command == "YEND") {
      yend = parseInt(value);
    } else if (command == "Y") {
      ystart = yend = parseInt(value);
    } else if (command == "ZSTART") {
      zstart = parseInt(value);
    } else if (command == "ZEND") {
      zend = parseInt(value);
    } else if (command == "Z") {
      zstart = zend = parseInt(value);
    } else if (command == "NOTE") {
      if (value == "ADD") {
        addtype = SITEMAP_ADDTYPE_OR;
      } else if (value == "SUBTRACT") {
        addtype = SITEMAP_ADDTYPE_ANDNOT;
      }
    }
  }

  @override
  void build() {
    for (int x = xstart; x <= xend; x++) {
      for (int y = ystart; y <= yend; y++) {
        for (int z = zstart; z <= zend; z++) {
          if (addtype == SITEMAP_ADDTYPE_OR) {
            game.levelMap[x][y][z].flag |= tile;
          } else if (addtype == SITEMAP_ADDTYPE_ANDNOT) {
            game.levelMap[x][y][z].flag &= ~tile;
          } else {
            game.levelMap[x][y][z].flag = tile;
          }
        }
      }
    }
  }
}

// Executes a complex set of code during map creation
class MapScript extends SiteCommand {
  MapScript(super.game, String value) {
    if (value == "ROOM") {
      script = SITEMAPSCRIPT_ROOM;
    } else if (value == "HALLWAY_YAXIS") {
      script = SITEMAPSCRIPT_HALLWAY_YAXIS;
    } else if (value == "STAIRS") {
      script = SITEMAPSCRIPT_STAIRS;
    } else if (value == "STAIRS_RANDOM") {
      script = SITEMAPSCRIPT_STAIRS_RANDOM;
    }
  }

  int xstart = 0;
  int xend = 0;
  int ystart = 0;
  int yend = 0;
  int zstart = 0;
  int zend = 0;
  int script = 0;

  @override
  void configure(String command, String value) {
    if (command == "XSTART") {
      xstart = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "XEND") {
      xend = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "YSTART") {
      ystart = parseInt(value);
    } else if (command == "YEND") {
      yend = parseInt(value);
    } else if (command == "ZSTART") {
      zstart = parseInt(value);
    } else if (command == "ZEND") {
      zend = parseInt(value);
    }
  }

  @override
  void build() {
    if (script == SITEMAPSCRIPT_ROOM) {
      for (int z = zstart; z <= zend; z++) {
        generateRoom(xstart, ystart, xend - xstart, yend - ystart, z);
      }
    } else if (script == SITEMAPSCRIPT_HALLWAY_YAXIS) {
      for (int z = zstart; z <= zend; z++) {
        generatehallwayY(xstart, ystart, xend - xstart, yend - ystart, z);
      }
    } else if (script == SITEMAPSCRIPT_STAIRS) {
      generatestairs(
        xstart,
        ystart,
        zstart,
        xend - xstart,
        yend - ystart,
        zend - zstart,
      );
    } else if (script == SITEMAPSCRIPT_STAIRS_RANDOM) {
      generatestairsrandom(
        xstart,
        ystart,
        zstart,
        xend - xstart,
        yend - ystart,
        zend - zstart,
      );
    }
  }

  void generateRoom(int rx, int ry, int dx, int dy, int z) {
    for (int x = rx; x < rx + dx; x++) {
      for (int y = ry; y < ry + dy; y++) {
        game.levelMap[x][y][z].flag &= ~SITEBLOCK_BLOCK;
      }
    }
    // Chance to stop iterating for large rooms
    if ((dx <= ROOMDIMENSION + 1 || dy <= ROOMDIMENSION + 1) &&
        dx < dy * 2 &&
        dy < dx * 2 &&
        game.rng.draw(2) == 0) {
      return;
    }
    // Very likely to stop iterating for small rooms
    if (dx <= ROOMDIMENSION && dy <= ROOMDIMENSION) {
      return;
    }
    // Guaranteed to stop iterating for hallways
    if (dx <= 1 || dy <= 1) {
      return;
    }
    // LAY DOWN WALL AND ITERATE
    if ((game.rng.draw(2) == 0 || dy <= ROOMDIMENSION) && dx > ROOMDIMENSION) {
      final wx = rx + game.rng.draw(dx - ROOMDIMENSION) + 1;
      for (int wy = 0; wy < dy; wy++) {
        game.levelMap[wx][ry + wy][z].flag |= SITEBLOCK_BLOCK;
      }
      final rny = game.rng.draw(dy);
      game.levelMap[wx][ry + rny][z].flag &= ~SITEBLOCK_BLOCK;
      game.levelMap[wx][ry + rny][z].flag |= SITEBLOCK_DOOR;
      if (game.rng.draw(3) == 0) {
        game.levelMap[wx][ry + rny][z].flag |= SITEBLOCK_LOCKED;
      }
      generateRoom(rx, ry, wx - rx, dy, z);
      generateRoom(wx + 1, ry, rx + dx - wx - 1, dy, z);
    } else {
      final wy = ry + game.rng.draw(dy - ROOMDIMENSION) + 1;
      for (int wx = 0; wx < dx; wx++) {
        game.levelMap[rx + wx][wy][z].flag |= SITEBLOCK_BLOCK;
      }
      final rnx = game.rng.draw(dx);
      game.levelMap[rx + rnx][wy][z].flag &= ~SITEBLOCK_BLOCK;
      game.levelMap[rx + rnx][wy][z].flag |= SITEBLOCK_DOOR;
      if (game.rng.draw(3) == 0) {
        game.levelMap[rx + rnx][wy][z].flag |= SITEBLOCK_LOCKED;
      }
      generateRoom(rx, ry, dx, wy - ry, z);
      generateRoom(rx, wy + 1, dx, ry + dy - wy - 1, z);
    }
  }

  void generatehallwayY(int rx, int ry, int dx, int dy, int z) {
    for (int y = ry; y < ry + dy; y++) {
      game.levelMap[rx][y][z].flag = 0;
      // Every four tiles
      if (y.remainder(4) == 0) {
        // Pick a door location for the left
        int doorY = (y + game.rng.draw(3) - 1).toSigned(8);
        // Create the left door
        game.levelMap[rx - 1][doorY][z].flag &= ~SITEBLOCK_BLOCK;
        game.levelMap[rx - 1][doorY][z].flag |= SITEBLOCK_DOOR;
        // Construct apartment on the left
        generateRoom(rx - dx - 1, y - 1, dx, 3, z);
        // Pick a door location for the right
        doorY = (y + game.rng.draw(3) - 1).toSigned(8);
        // Create the right door
        game.levelMap[rx + 1][doorY][z].flag &= ~SITEBLOCK_BLOCK;
        game.levelMap[rx + 1][doorY][z].flag |= SITEBLOCK_DOOR;
        // Construct apartment on the right
        generateRoom(rx + 2, y - 1, dx, 3, z);
      }
    }
  }

  void generatestairs(int rx, int ry, int rz, int dx, int dy, int dz) {
    for (int z = rz; z <= rz + dz; z++) {
      if (z > rz) {
        if (z.remainder(2) != 0) {
          game.levelMap[rx + dx][ry + dy][z].flag &= SITEBLOCK_RESTRICTED;
          game.levelMap[rx + dx][ry + dy][z].special = SPECIAL_STAIRS_DOWN;
        } else {
          game.levelMap[rx][ry][z].flag &= SITEBLOCK_RESTRICTED;
          game.levelMap[rx][ry][z].special = SPECIAL_STAIRS_DOWN;
        }
      }
      if (z < rz + dz) {
        if (z.remainder(2) == 0) {
          game.levelMap[rx + dx][ry + dy][z].flag &= SITEBLOCK_RESTRICTED;
          game.levelMap[rx + dx][ry + dy][z].special = SPECIAL_STAIRS_UP;
        } else {
          game.levelMap[rx][ry][z].flag &= SITEBLOCK_RESTRICTED;
          game.levelMap[rx][ry][z].special = SPECIAL_STAIRS_UP;
        }
      }
    }
  }

  void generatestairsrandom(int rx, int ry, int rz, int dx, int dy, int dz) {
    int x = 0;
    int y = 0;
    int z = 0;
    List<(int, int)> secure = <(int, int)>[];
    final secureAbove = <(int, int)>[];
    List<(int, int)> unsecure = <(int, int)>[];
    final unsecureAbove = <(int, int)>[];
    // Look through bottom level for secure and unsecure tiles.
    for (final xi = Value<int>(xstart); xi.value <= xend; xi.value++) {
      for (final yi = Value<int>(ystart); yi.value <= yend; yi.value++) {
        if (game.levelMap[xi.value][yi.value][0].flag &
                    (SITEBLOCK_DOOR |
                        SITEBLOCK_BLOCK |
                        SITEBLOCK_EXIT |
                        SITEBLOCK_OUTDOOR) ==
                0 &&
            game.levelMap[xi.value][yi.value][0].special == SPECIAL_NONE) {
          if (game.levelMap[xi.value][yi.value][0].flag &
                  SITEBLOCK_RESTRICTED !=
              0) {
            secure.add((xi.value, yi.value));
          } else {
            unsecure.add((xi.value, yi.value));
          }
        }
      }
    }
    for (int zi = zstart + 1; zi <= zend; zi++) {
      // Look through level above for secure and unsecure tiles.
      for (final xi = Value<int>(xstart); xi.value <= xend; xi.value++) {
        for (final yi = Value<int>(ystart); yi.value <= yend; yi.value++) {
          if (game.levelMap[xi.value][yi.value][zi].flag &
                      (SITEBLOCK_DOOR |
                          SITEBLOCK_BLOCK |
                          SITEBLOCK_EXIT |
                          SITEBLOCK_OUTDOOR) ==
                  0 &&
              game.levelMap[xi.value][yi.value][zi].special == SPECIAL_NONE) {
            if (game.levelMap[xi.value][yi.value][zi].flag &
                    SITEBLOCK_RESTRICTED !=
                0) {
              secureAbove.add((xi.value, yi.value));
            } else {
              unsecureAbove.add((xi.value, yi.value));
            }
          }
        }
      }
      // Stairs in secure areas should only lead into secure areas.
      // Removing secure tiles without secure tiles above them.
      int i = 0;
      int j = 0;
      for (i = unsecure.length - 1; i >= 0; i--) {
        for (j = 0; j < secureAbove.length; j++) {
          if (secureAbove[j] == secure[i]) {
            break;
          } else if (secureAbove[j].$1 == secure[i].$1 &&
                  secureAbove[j].$2 > secure[i].$2 ||
              secureAbove[j].$1 > secure[i].$1) {
            secure.removeAt(i);
            break;
          }
        }
        if (j == secureAbove.length) {
          secure.removeAt(i);
        }
      }
      // Stairs in unsecure areas should only lead into unsecure areas.
      // Removing unsecure tiles without unsecure tiles above them.
      for (i = unsecure.length - 1; i >= 0; i--) {
        for (j = 0; j < unsecureAbove.length; j++) {
          if (unsecureAbove[j] == unsecure[i]) {
            break;
          } else if (unsecureAbove[j].$1 == unsecure[i].$1 &&
                  unsecureAbove[j].$2 > unsecure[i].$2 ||
              unsecureAbove[j].$1 > unsecure[i].$1) {
            unsecure.removeAt(i);
            break;
          }
        }
        if (j == unsecureAbove.length) {
          unsecure.removeAt(i);
        }
      }
      // Place stairs in secure area if possible, otherwise unsecure area.
      if (secure.isNotEmpty) {
        final choice = game.rng.pick(secure);
        x = choice.$1;
        y = choice.$2;
        z = zi - 1;
        // The tile receiving the stairs down will not eligible for stairs
        // up later.
        for (j = 0; j < secureAbove.length; j++) {
          if (secureAbove[j].$1 == x && secureAbove[j].$2 == y) {
            secureAbove.removeAt(j);
            break;
          }
        }
      } else if (unsecure.isNotEmpty) {
        final choice = game.rng.pick(unsecure);
        x = choice.$1;
        y = choice.$2;
        z = zi - 1;
        // The tile receiving the stairs down will not eligible for stairs
        // up later.
        for (j = 0; j < unsecureAbove.length; j++) {
          if (unsecureAbove[j].$1 == x && unsecureAbove[j].$2 == y) {
            unsecureAbove.removeAt(j);
            break;
          }
        }
      } else {
        continue;
      }
      game.levelMap[x][y][z].special = SPECIAL_STAIRS_UP;
      game.levelMap[x][y][z + 1].special = SPECIAL_STAIRS_DOWN;
      // Move up on level for next iteration.
      secure = secureAbove.toList();
      secureAbove.clear();
      unsecure = unsecureAbove.toList();
      unsecureAbove.clear();
    }
  }
}

// Drops specials down during map creation
class MapSpecial extends SiteCommand {
  MapSpecial(super.game, String value) {
    freq = 1;
    if (value == "LAB_COSMETICS_CAGEDANIMALS") {
      special = SPECIAL_LAB_COSMETICS_CAGEDANIMALS;
    } else if (value == "LAB_GENETIC_CAGEDANIMALS") {
      special = SPECIAL_LAB_GENETIC_CAGEDANIMALS;
    } else if (value == "POLICESTATION_LOCKUP") {
      special = SPECIAL_POLICESTATION_LOCKUP;
    } else if (value == "COURTHOUSE_LOCKUP") {
      special = SPECIAL_COURTHOUSE_LOCKUP;
    } else if (value == "COURTHOUSE_JURYROOM") {
      special = SPECIAL_COURTHOUSE_JURYROOM;
    } else if (value == "PRISON_CONTROL") {
      special = SPECIAL_PRISON_CONTROL;
    } else if (value == "PRISON_CONTROL_LOW") {
      special = SPECIAL_PRISON_CONTROL_LOW;
    } else if (value == "PRISON_CONTROL_MEDIUM") {
      special = SPECIAL_PRISON_CONTROL_MEDIUM;
    } else if (value == "PRISON_CONTROL_HIGH") {
      special = SPECIAL_PRISON_CONTROL_HIGH;
    } else if (value == "INTEL_SUPERCOMPUTER") {
      special = SPECIAL_INTEL_SUPERCOMPUTER;
    } else if (value == "SWEATSHOP_EQUIPMENT") {
      special = SPECIAL_SWEATSHOP_EQUIPMENT;
    } else if (value == "POLLUTER_EQUIPMENT") {
      special = SPECIAL_POLLUTER_EQUIPMENT;
    } else if (value == "NUCLEAR_ONOFF") {
      special = SPECIAL_NUCLEAR_ONOFF;
    } else if (value == "HOUSE_PHOTOS") {
      special = SPECIAL_HOUSE_PHOTOS;
    } else if (value == "ARMYBASE_ARMORY") {
      special = SPECIAL_ARMORY;
    } else if (value == "HOUSE_CEO") {
      special = SPECIAL_HOUSE_CEO;
    } else if (value == "CORPORATE_FILES") {
      special = SPECIAL_CORPORATE_FILES;
    } else if (value == "RADIO_BROADCASTSTUDIO") {
      special = SPECIAL_RADIO_BROADCASTSTUDIO;
    } else if (value == "NEWS_BROADCASTSTUDIO") {
      special = SPECIAL_NEWS_BROADCASTSTUDIO;
    } else if (value == "APARTMENT_LANDLORD") {
      special = SPECIAL_APARTMENT_LANDLORD;
    } else if (value == "APARTMENT_SIGN") {
      special = SPECIAL_SIGN_ONE;
    } else if (value == "RESTAURANT_TABLE") {
      special = SPECIAL_RESTAURANT_TABLE;
    } else if (value == "CAFE_COMPUTER") {
      special = SPECIAL_CAFE_COMPUTER;
    } else if (value == "PARK_BENCH") {
      special = SPECIAL_PARK_BENCH;
    } else if (value == "STAIRS_UP") {
      special = SPECIAL_STAIRS_UP;
    } else if (value == "STAIRS_DOWN") {
      special = SPECIAL_STAIRS_DOWN;
    } else if (value == "CLUB_BOUNCER") {
      special = SPECIAL_CLUB_BOUNCER;
    } else if (value == "CLUB_BOUNCER_SECONDVISIT") {
      special = SPECIAL_CLUB_BOUNCER_SECONDVISIT;
    } else if (value == "WILDERNESS_TREE") {
      special = SPECIAL_WILDERNESS_TREE;
    } else if (value == "EVIL_SUPERVILLAIN") {
      special = SPECIAL_EVIL_SUPERVILLAIN;
    } else if (value == "EVIL_TRAP") {
      special = SPECIAL_EVIL_TRAP;
    } else if (value == "MOVIES_SCRIPT") {
      special = SPECIAL_MOVIES_SCRIPT;
    } else if (value == "MOVIES_LEAD") {
      special = SPECIAL_MOVIES_LEAD;
    } else if (value == "MOVIES_DIRECTOR") {
      special = SPECIAL_MOVIES_DIRECTOR;
    } else if (value == "MOVIES_FUNDS") {
      special = SPECIAL_MOVIES_FUNDS;
    }
  }

  int xstart = 0;
  int xend = 0;
  int ystart = 0;
  int yend = 0;
  int zstart = 0;
  int zend = 0;
  int special = 0;
  int freq = 0;

  @override
  void configure(String command, String value) {
    if (command == "XSTART") {
      xstart = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "XEND") {
      xend = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "X") {
      xstart = xend = (parseInt(value) + (MAPX >> 1)).toSigned(8);
    } else if (command == "YSTART") {
      ystart = parseInt(value);
    } else if (command == "YEND") {
      yend = parseInt(value);
    } else if (command == "Y") {
      ystart = yend = parseInt(value);
    } else if (command == "ZSTART") {
      zstart = parseInt(value);
    } else if (command == "ZEND") {
      zend = parseInt(value);
    } else if (command == "Z") {
      zstart = zend = parseInt(value);
    } else if (command == "FREQ") {
      freq = parseInt(value);
    }
  }

  @override
  void build() {
    for (int x = xstart; x <= xend; x++) {
      for (int y = ystart; y <= yend; y++) {
        for (int z = zstart; z <= zend; z++) {
          if (game.rng.draw(freq) == 0) {
            game.levelMap[x][y][z].special = special;
          }
        }
      }
    }
  }
}

// Creates a unique during map creation
class MapUnique extends SiteCommand {
  MapUnique(super.game, String value) {
    xstart = ((MAPX >> 1) - 5).toSigned(8);
    xend = ((MAPX >> 1) + 5).toSigned(8);
    ystart = 10;
    yend = 20;
    if (value == "LAB_COSMETICS_CAGEDANIMALS") {
      unique = SPECIAL_LAB_COSMETICS_CAGEDANIMALS;
    } else if (value == "LAB_GENETIC_CAGEDANIMALS") {
      unique = SPECIAL_LAB_GENETIC_CAGEDANIMALS;
    } else if (value == "POLICESTATION_LOCKUP") {
      unique = SPECIAL_POLICESTATION_LOCKUP;
    } else if (value == "COURTHOUSE_LOCKUP") {
      unique = SPECIAL_COURTHOUSE_LOCKUP;
    } else if (value == "COURTHOUSE_JURYROOM") {
      unique = SPECIAL_COURTHOUSE_JURYROOM;
    } else if (value == "PRISON_CONTROL") {
      unique = SPECIAL_PRISON_CONTROL;
    } else if (value == "PRISON_CONTROL_LOW") {
      unique = SPECIAL_PRISON_CONTROL_LOW;
    } else if (value == "PRISON_CONTROL_MEDIUM") {
      unique = SPECIAL_PRISON_CONTROL_MEDIUM;
    } else if (value == "PRISON_CONTROL_HIGH") {
      unique = SPECIAL_PRISON_CONTROL_HIGH;
    } else if (value == "INTEL_SUPERCOMPUTER") {
      unique = SPECIAL_INTEL_SUPERCOMPUTER;
    } else if (value == "SWEATSHOP_EQUIPMENT") {
      unique = SPECIAL_SWEATSHOP_EQUIPMENT;
    } else if (value == "POLLUTER_EQUIPMENT") {
      unique = SPECIAL_POLLUTER_EQUIPMENT;
    } else if (value == "NUCLEAR_ONOFF") {
      unique = SPECIAL_NUCLEAR_ONOFF;
    } else if (value == "HOUSE_PHOTOS") {
      unique = SPECIAL_HOUSE_PHOTOS;
    } else if (value == "ARMYBASE_ARMORY") {
      unique = SPECIAL_ARMORY;
    } else if (value == "HOUSE_CEO") {
      unique = SPECIAL_HOUSE_CEO;
    } else if (value == "CORPORATE_FILES") {
      unique = SPECIAL_CORPORATE_FILES;
    } else if (value == "RADIO_BROADCASTSTUDIO") {
      unique = SPECIAL_RADIO_BROADCASTSTUDIO;
    } else if (value == "NEWS_BROADCASTSTUDIO") {
      unique = SPECIAL_NEWS_BROADCASTSTUDIO;
    } else if (value == "APARTMENT_LANDLORD") {
      unique = SPECIAL_APARTMENT_LANDLORD;
    } else if (value == "APARTMENT_SIGN") {
      unique = SPECIAL_SIGN_ONE;
    } else if (value == "RESTAURANT_TABLE") {
      unique = SPECIAL_RESTAURANT_TABLE;
    } else if (value == "CAFE_COMPUTER") {
      unique = SPECIAL_CAFE_COMPUTER;
    } else if (value == "PARK_BENCH") {
      unique = SPECIAL_PARK_BENCH;
    } else if (value == "STAIRS_UP") {
      unique = SPECIAL_STAIRS_UP;
    } else if (value == "STAIRS_DOWN") {
      unique = SPECIAL_STAIRS_DOWN;
    } else if (value == "CLUB_BOUNCER") {
      unique = SPECIAL_CLUB_BOUNCER;
    } else if (value == "CLUB_BOUNCER_SECONDVISIT") {
      unique = SPECIAL_CLUB_BOUNCER_SECONDVISIT;
    } else if (value == "WILDERNESS_TREE") {
      unique = SPECIAL_WILDERNESS_TREE;
    } else if (value == "EVIL_SUPERVILLAIN") {
      unique = SPECIAL_EVIL_SUPERVILLAIN;
    } else if (value == "EVIL_TRAP") {
      unique = SPECIAL_EVIL_TRAP;
    } else if (value == "MOVIES_SCRIPT") {
      unique = SPECIAL_MOVIES_SCRIPT;
    } else if (value == "MOVIES_LEAD") {
      unique = SPECIAL_MOVIES_LEAD;
    } else if (value == "MOVIES_DIRECTOR") {
      unique = SPECIAL_MOVIES_DIRECTOR;
    } else if (value == "MOVIES_FUNDS") {
      unique = SPECIAL_MOVIES_FUNDS;
    }
  }

  int xstart = 0;
  int xend = 0;
  int ystart = 0;
  int yend = 0;
  int zstart = 0;
  int zend = 0;
  int unique = 0;

  @override
  void configure(String command, String value) {
    if (command == "Z") {
      zstart = zend = parseInt(value);
    }
  }

  @override
  void build() {
    int x = 0;
    int y = 0;
    int z = 0;
    final secure = <Coordinates>[];
    final unsecure = <Coordinates>[];
    // Clear out restrictions
    int acted = 0;
    do {
      acted = 0;
      for (int x = 2; x < MAPX - 2; x++) {
        for (int y = 2; y < MAPY - 2; y++) {
          for (int z = 0; z < MAPZ; z++) {
            // Un-restrict blocks if they have neighboring
            // unrestricted blocks
            if (game.levelMap[x][y][z].flag & SITEBLOCK_DOOR == 0 &&
                game.levelMap[x][y][z].flag & SITEBLOCK_BLOCK == 0 &&
                game.levelMap[x][y][z].flag & SITEBLOCK_RESTRICTED != 0) {
              if (game.levelMap[x - 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      game.levelMap[x - 1][y][z].flag & SITEBLOCK_BLOCK == 0 ||
                  game.levelMap[x + 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      game.levelMap[x + 1][y][z].flag & SITEBLOCK_BLOCK == 0 ||
                  game.levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      game.levelMap[x][y - 1][z].flag & SITEBLOCK_BLOCK == 0 ||
                  game.levelMap[x][y + 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      game.levelMap[x][y + 1][z].flag & SITEBLOCK_BLOCK == 0) {
                game.levelMap[x][y][z].flag &= ~SITEBLOCK_RESTRICTED;
                acted = 1;
                continue;
              }
            } else if (game.levelMap[x][y][z].flag & SITEBLOCK_DOOR != 0 &&
                game.levelMap[x][y][z].flag & SITEBLOCK_BLOCK == 0 &&
                game.levelMap[x][y][z].flag & SITEBLOCK_RESTRICTED != 0) {
              if (game.levelMap[x - 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      game.levelMap[x + 1][y][z].flag & SITEBLOCK_RESTRICTED ==
                          0 ||
                  game.levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      game.levelMap[x][y + 1][z].flag & SITEBLOCK_RESTRICTED ==
                          0) {
                // Unlock and unrestrict
                game.levelMap[x][y][z].flag &= ~SITEBLOCK_LOCKED;
                game.levelMap[x][y][z].flag &= ~SITEBLOCK_RESTRICTED;
                acted = 1;
                continue;
              } else if ((game.levelMap[x - 1][y][z].flag &
                              SITEBLOCK_RESTRICTED ==
                          0 ||
                      game.levelMap[x + 1][y][z].flag & SITEBLOCK_RESTRICTED ==
                          0 ||
                      game.levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED ==
                          0 ||
                      game.levelMap[x][y + 1][z].flag & SITEBLOCK_RESTRICTED ==
                          0) &&
                  game.levelMap[x][y][z].flag & SITEBLOCK_LOCKED == 0) {
                game.levelMap[x][y][z].flag |= SITEBLOCK_LOCKED;
                acted = 1;
                continue;
              }
            }
          }
        }
      }
    } while (acted != 0);
    // Place unique
    for (x = xstart; x <= xend; x++) {
      for (y = ystart; y <= yend; y++) {
        for (z = zstart; z <= zend; z++) {
          if (game.levelMap[x][y][z].flag &
                      (SITEBLOCK_DOOR |
                          SITEBLOCK_BLOCK |
                          SITEBLOCK_EXIT |
                          SITEBLOCK_OUTDOOR) ==
                  0 &&
              game.levelMap[x][y][z].special == SPECIAL_NONE) {
            if (game.levelMap[x][y][z].flag & SITEBLOCK_RESTRICTED != 0) {
              secure.add(Coordinates(x, y, z));
            } else {
              unsecure.add(Coordinates(x, y, z));
            }
          }
        }
      }
    }
    if (secure.isNotEmpty) {
      final choice = game.rng.pick(secure);
      x = choice.x;
      y = choice.y;
      z = choice.z;
    } else if (unsecure.isNotEmpty) {
      final choice = game.rng.pick(unsecure);
      x = choice.x;
      y = choice.y;
      z = choice.z;
    } else {
      return;
    }
    game.levelMap[x][y][z].special = unique;
  }
}

// Adds a loot type during map creation
class MapLoot extends SiteCommand {
  // Adds a loot type during map creation
  MapLoot(super.game, String value) {
    if (value == "FINECLOTH") {
      loot = "LOOT_FINECLOTH";
    } else if (value == "CHEMICAL") {
      loot = "LOOT_CHEMICAL";
    } else if (value == "PDA") {
      loot = "LOOT_PDA";
    } else if (value == "LABEQUIPMENT") {
      loot = "LOOT_LABEQUIPMENT";
    } else if (value == "LAPTOP") {
      loot = "LOOT_COMPUTER";
    } else if (value == "CHEAPJEWELERY") {
      loot = "LOOT_CHEAPJEWELERY";
    } else if (value == "SECRETDOCUMENTS") {
      loot = "LOOT_SECRETDOCUMENTS";
    } else if (value == "CEOPHOTOS") {
      loot = "LOOT_CEOPHOTOS";
    } else if (value == "INTHQDISK") {
      loot = "LOOT_INTHQDISK";
    } else if (value == "CORPFILES") {
      loot = "LOOT_CORPFILES";
    } else if (value == "JUDGEFILES") {
      loot = "LOOT_JUDGEFILES";
    } else if (value == "RESEARCHFILES") {
      loot = "LOOT_RESEARCHFILES";
    } else if (value == "PRISONFILES") {
      loot = "LOOT_PRISONFILES";
    } else if (value == "CABLENEWSFILES") {
      loot = "LOOT_CABLENEWSFILES";
    } else if (value == "AMRADIOFILES") {
      loot = "LOOT_AMRADIOFILES";
    } else if (value == "POLICERECORDS") {
      loot = "LOOT_POLICERECORDS";
    } else if (value == "FINEJEWELERY") {
      loot = "LOOT_EXPENSIVEJEWELERY";
    } else if (value == "CELLPHONE") {
      loot = "LOOT_CELLPHONE";
    } else if (value == "MICROPHONE") {
      loot = "LOOT_MICROPHONE";
    } else if (value == "WATCH") {
      loot = "LOOT_WATCH";
    } else if (value == "SILVERWARE") {
      loot = "LOOT_SILVERWARE";
    } else if (value == "TRINKET") {
      loot = "LOOT_TRINKET";
    }
  }

  String loot = '';
  int weight = 0;

  @override
  void configure(String command, String value) {
    if (command == "WEIGHT") {
      weight = parseInt(value);
    }
  }

  @override
  void build() {}
}

class Coordinates {
  Coordinates(int x1, int y1, int z1) {
    x = x1;
    y = y1;
    z = z1;
  }

  int x = 0;
  int y = 0;
  int z = 0;
}

extension SitesBuildMapRules on TerraSimulation {
  void initSite(Location loc) {
    if (activeSquad == null) {
      return;
    }
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        activeSquad!.squad[p]!.forceinc = 0;
      }
    }
    groundLoot.clear();
    // MAKE MAP
    final oldseed = List<int>.filled(4, 0);
    oldseed.setRange(0, 4, rng.words);
    rng.words.setRange(0, 4, loc.mapSeed);
    // With love,
    // Fox
    // Try to load from a map file
    bool loaded = false;
    switch (loc.type) {
      case SITE_RESIDENTIAL_TENEMENT:
        loaded = readMap("ApartmentIndustrial");
      case SITE_RESIDENTIAL_APARTMENT:
        loaded = readMap("ApartmentUniversity");
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        loaded = readMap("ApartmentDowntown");
      case SITE_INDUSTRY_WAREHOUSE:
        loaded = readMap("Warehouse");
      case SITE_RESIDENTIAL_SHELTER:
        loaded = readMap("HomelessShelter");
      case SITE_BUSINESS_CRACKHOUSE:
        loaded = readMap("CrackHouse");
      case SITE_BUSINESS_BARANDGRILL:
        loaded = readMap("BarAndGrill");
      case SITE_RESIDENTIAL_BOMBSHELTER:
        loaded = readMap("BombShelter");
      case SITE_OUTDOOR_BUNKER:
        loaded = readMap("Bunker");
      case SITE_LABORATORY_COSMETICS:
        loaded = readMap("CosmeticsLab");
      case SITE_LABORATORY_GENETIC:
        loaded = readMap("GeneticsLab");
      case SITE_GOVERNMENT_POLICESTATION:
        loaded = readMap("PoliceStation");
      case SITE_GOVERNMENT_COURTHOUSE:
        loaded = readMap("Courthouse");
      case SITE_GOVERNMENT_PRISON:
        loaded = readMap("Prison");
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
        loaded = readMap("IntelligenceHQ");
      case SITE_GOVERNMENT_ARMYBASE:
        loaded = readMap("ArmyBase");
      case SITE_GOVERNMENT_FIRESTATION:
        loaded = readMap("FireStation");
      case SITE_INDUSTRY_SWEATSHOP:
        loaded = readMap("Sweatshop");
      case SITE_INDUSTRY_POLLUTER:
        loaded = readMap("Factory");
      case SITE_CORPORATE_HEADQUARTERS:
        loaded = readMap("CorporateHQ");
      case SITE_CORPORATE_HOUSE:
        loaded = readMap("CEOHouse");
      case SITE_MEDIA_AMRADIO:
        loaded = readMap("RadioStation");
      case SITE_MEDIA_CABLENEWS:
        loaded = readMap("CableNews");
      case SITE_BUSINESS_JUICEBAR:
        loaded = readMap("JuiceBar");
      case SITE_BUSINESS_INTERNETCAFE:
        loaded = readMap("InternetCafe");
      case SITE_BUSINESS_CIGARBAR:
        loaded = readMap("CigarBar");
      case SITE_BUSINESS_LATTESTAND:
        loaded = readMap("LatteStand");
      case SITE_BUSINESS_VEGANCOOP:
        loaded = readMap("VeganCoOp");
      case SITE_OUTDOOR_PUBLICPARK:
        loaded = readMap("Park");
      case SITE_BUSINESS_BANK:
        loaded = readMap("Bank");
      case SITE_INDUSTRY_NUCLEAR:
        loaded = readMap("NuclearPlant");
      case SITE_GOVERNMENT_WHITE_HOUSE:
        loaded = readMap("WhiteHouse");
      case SITE_RESIDENTIAL_RESERVATION:
        loaded = readMap("Reservation");
      case SITE_OUTDOOR_PLAZA:
        loaded = readMap("City Plaza");
      case SITE_BUSINESS_CHURCH:
        loaded = readMap("Church");
      case SITE_RESIDENTIAL_MAFIA:
        loaded = readMap("MafiaMansion");
      case SITE_BUSINESS_TERRAVITAE:
        loaded = readMap("TerraVitaeOffice");
      case SITE_RESIDENTIAL_TERRAVITAE:
        loaded = readMap("TerraVitaeHouse");
      case SITE_OUTDOOR_WILDERNESS:
        loaded = readMap("Wilderness");
      case SITE_MEDIA_MOVIES:
        loaded = readMap("Movies");
      default:
        break;
    }
    int x = 0;
    int y = 0;
    int z = 0;
    if (!loaded) {
      for (x = 0; x < MAPX; x++) {
        for (y = 0; y < MAPY; y++) {
          for (z = 0; z < MAPZ; z++) {
            levelMap[x][y][z].flag = SITEBLOCK_BLOCK;
            levelMap[x][y][z].special = -1;
            levelMap[x][y][z].siegeflag = 0;
          }
        }
      }
    }
    if (loaded) {
      if (loc.renting == RENTING_PERMANENT &&
          loc.type != SITE_RESIDENTIAL_APARTMENT &&
          loc.type != SITE_RESIDENTIAL_APARTMENT_UPSCALE &&
          loc.type != SITE_RESIDENTIAL_TENEMENT) {
        for (x = 0; x < MAPX; x++) {
          for (y = 0; y < MAPY; y++) {
            for (z = 0; z < MAPZ; z++) {
              // from LCS non-apartment safehouses
              levelMap[x][y][z].flag &= ~SITEBLOCK_LOCKED;
              levelMap[x][y][z].flag &= ~SITEBLOCK_RESTRICTED;
              levelMap[x][y][z].flag &= ~SITEBLOCK_ALARMED;
              levelMap[x][y][z].special = -1;
            }
          }
        }
      }
    } else if (oldMapMode == 0) {
      switch (loc.type) {
        case SITE_RESIDENTIAL_TENEMENT:
        case SITE_RESIDENTIAL_APARTMENT:
        case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
          buildSite("RESIDENTIAL_APARTMENT");
        case SITE_INDUSTRY_WAREHOUSE:
        case SITE_RESIDENTIAL_SHELTER:
        case SITE_BUSINESS_CRACKHOUSE:
          buildSite("GENERIC_UNSECURE");
        case SITE_BUSINESS_BANK:
        case SITE_BUSINESS_BARANDGRILL:
        case SITE_RESIDENTIAL_BOMBSHELTER:
        case SITE_OUTDOOR_BUNKER:
        case SITE_GOVERNMENT_FIRESTATION:
          buildSite("GENERIC_LOBBY");
        case SITE_LABORATORY_COSMETICS:
          buildSite("LABORATORY_COSMETICS");
        case SITE_LABORATORY_GENETIC:
          buildSite("LABORATORY_GENETICS");
        case SITE_GOVERNMENT_POLICESTATION:
          buildSite("GOVERNMENT_POLICESTATION");
        case SITE_GOVERNMENT_COURTHOUSE:
          buildSite("GOVERNMENT_COURTHOUSE");
        case SITE_GOVERNMENT_PRISON:
          buildSite("GOVERNMENT_PRISON");
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          buildSite("GOVERNMENT_INTELLIGENCEHQ");
        case SITE_GOVERNMENT_WHITE_HOUSE:
          buildSite("GOVERNMENT_WHITE_HOUSE");
        case SITE_GOVERNMENT_ARMYBASE:
          buildSite("GOVERNMENT_ARMYBASE");
        case SITE_INDUSTRY_SWEATSHOP:
          buildSite("INDUSTRY_SWEATSHOP");
        case SITE_INDUSTRY_POLLUTER:
          buildSite("INDUSTRY_POLLUTER");
        case SITE_INDUSTRY_NUCLEAR:
          buildSite("INDUSTRY_NUCLEAR");
        case SITE_CORPORATE_HEADQUARTERS:
          buildSite("CORPORATE_HEADQUARTERS");
        case SITE_CORPORATE_HOUSE:
          buildSite("CORPORATE_HOUSE");
        case SITE_MEDIA_AMRADIO:
          buildSite("MEDIA_AMRADIO");
        case SITE_MEDIA_CABLENEWS:
          buildSite("MEDIA_CABLENEWS");
        case SITE_BUSINESS_JUICEBAR:
          buildSite("BUSINESS_CAFE");
        case SITE_BUSINESS_INTERNETCAFE:
          buildSite("BUSINESS_INTERNETCAFE");
        case SITE_BUSINESS_CIGARBAR:
          buildSite("BUSINESS_RESTRICTEDCAFE");
        case SITE_BUSINESS_LATTESTAND:
          buildSite("OUTDOOR_LATTESTAND");
        case SITE_BUSINESS_VEGANCOOP:
          buildSite("GENERIC_ONEROOM");
        case SITE_OUTDOOR_PUBLICPARK:
          buildSite("OUTDOOR_PUBLICPARK");
        case SITE_OUTDOOR_WILDERNESS:
          buildSite("OUTDOOR_WILDERNESS");
        case SITE_OUTDOOR_PLAZA:
          buildSite("OUTDOOR_PLAZA");
        case SITE_MEDIA_MOVIES:
          buildSite("MEDIA_MOVIES");
        case SITE_LABORATORY_SUPERHERO:
          buildSite("GENERIC_LOBBY");
        case SITE_EVIL_SUPERVILLAIN:
          buildSite("EVIL_SUPERVILLAIN");
      }
    } else {
      // Last resort -- generate random map
      levelMap[MAPX >> 1][0][0].flag = SITEBLOCK_EXIT;
      levelMap[(MAPX >> 1) + 1][0][0].flag = SITEBLOCK_EXIT;
      levelMap[(MAPX >> 1) + 1][1][0].flag = SITEBLOCK_EXIT;
      levelMap[(MAPX >> 1) - 1][0][0].flag = SITEBLOCK_EXIT;
      levelMap[(MAPX >> 1) - 1][1][0].flag = SITEBLOCK_EXIT;
      levelMap[MAPX >> 1][1][0].flag = 0;
      levelMap[MAPX >> 1][2][0].flag = SITEBLOCK_DOOR;
      if (loc.type == SITE_RESIDENTIAL_APARTMENT_UPSCALE ||
          loc.type == SITE_RESIDENTIAL_APARTMENT ||
          loc.type == SITE_RESIDENTIAL_TENEMENT) {
        levelMap[MAPX >> 1][1][0].special = SPECIAL_SIGN_ONE;
        int height = 0;
        final floors = rng.draw(6) + 1;
        int swap = 0;
        for (int z = 0; z < floors; z++) {
          for (int y = 3; y < MAPY - 3; y++) {
            levelMap[MAPX >> 1][y][z].flag = 0;
            if (y.remainder(4) == 0) {
              height = (y + rng.draw(3) - 1).toSigned(16);
              levelMap[(MAPX >> 1) - 1][height][z].flag = SITEBLOCK_DOOR;
              generateRoom((MAPX >> 1) - 8, y - 1, 7, 3, z);
              height = (y + rng.draw(3) - 1).toSigned(16);
              levelMap[(MAPX >> 1) + 1][height][z].flag = SITEBLOCK_DOOR;
              generateRoom((MAPX >> 1) + 2, y - 1, 7, 3, z);
              if (y == 4 && z == 0) {
                levelMap[(MAPX >> 1) + 2][height][z].flag = 0;
                levelMap[(MAPX >> 1) + 2][height][z].special =
                    SPECIAL_APARTMENT_LANDLORD;
              }
            }
          }
          swap = z.remainder(2) * 2 - 1;
          if (z > 0) {
            levelMap[(MAPX >> 1) + 1 * swap][MAPY - 4][z].flag = 0;
            levelMap[(MAPX >> 1) + 1 * swap][MAPY - 4][z].special =
                SPECIAL_STAIRS_DOWN;
          }
          if (z < floors - 1) {
            levelMap[(MAPX >> 1) - 1 * swap][MAPY - 4][z].flag = 0;
            levelMap[(MAPX >> 1) - 1 * swap][MAPY - 4][z].special =
                SPECIAL_STAIRS_UP;
          }
        }
      } else {
        switch (loc.type) {
          case SITE_BUSINESS_LATTESTAND:
            for (int x = (MAPX >> 1) - 4; x <= (MAPX >> 1) + 4; x++) {
              for (int y = 0; y < 7; y++) {
                levelMap[x][y][0].flag =
                    x == (MAPX >> 1) - 4 ||
                        x == (MAPX >> 1) + 4 ||
                        y == 0 ||
                        y == 6
                    ? SITEBLOCK_EXIT
                    : 0;
                levelMap[x][y][0].special = -1;
                levelMap[x][y][0].siegeflag = 0;
              }
            }
          case SITE_BUSINESS_JUICEBAR:
          case SITE_BUSINESS_CIGARBAR:
          case SITE_BUSINESS_VEGANCOOP:
          case SITE_BUSINESS_INTERNETCAFE:
            for (int x = (MAPX >> 1) - 4; x <= (MAPX >> 1) + 4; x++) {
              for (int y = 3; y < 10; y++) {
                levelMap[x][y][0].flag = 0;
                levelMap[x][y][0].special = -1;
                levelMap[x][y][0].siegeflag = 0;
              }
            }
          case SITE_BUSINESS_CRACKHOUSE:
            {
              final dx = rng.draw(5) * 2 + 19;
              final dy = rng.draw(3) * 2 + 7;
              final rx = (MAPX >> 1) - (dx >> 1);
              const ry = 3;
              generateRoom(rx, ry, dx, dy, 0);
              break;
            }
          default:
            {
              final dx = rng.draw(5) * 2 + 35;
              final dy = rng.draw(3) * 2 + 15;
              final rx = (MAPX >> 1) - (dx >> 1);
              const ry = 3;
              generateRoom(rx, ry, dx, dy, 0);
              break;
            }
        }
      }
    }
    // CLEAR AWAY BLOCKED DOORWAYS
    int block = 0;
    for (x = 0; x < MAPX; x++) {
      for (int y = 0; y < MAPY; y++) {
        for (int z = 0; z < MAPZ; z++) {
          if (levelMap[x][y][z].flag & SITEBLOCK_DOOR != 0) {
            block = (1 << 0 | 1 << 1 | 1 << 2 | 1 << 3).toSigned(8);
            if (x > 0) {
              if (levelMap[x - 1][y][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 1);
              }
            }
            if (x < MAPX - 1) {
              if (levelMap[x + 1][y][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 2);
              }
            }
            if (y > 0) {
              if (levelMap[x][y - 1][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 0);
              }
            }
            if (y < MAPY - 1) {
              if (levelMap[x][y + 1][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 3);
              }
            }
            // Blast open everything around a totally blocked door
            // (door will later be deleted)
            if (block == 1 << 0 | 1 << 1 | 1 << 2 | 1 << 3) {
              if (x > 0) {
                levelMap[x - 1][y][z].flag &= ~SITEBLOCK_BLOCK;
              }
              if (x < MAPX - 1) {
                levelMap[x + 1][y][z].flag &= ~SITEBLOCK_BLOCK;
              }
              if (y > 0) {
                levelMap[x][y - 1][z].flag &= ~SITEBLOCK_BLOCK;
              }
              if (y < MAPY - 1) {
                levelMap[x][y + 1][z].flag &= ~SITEBLOCK_BLOCK;
              }
            }
            // Open up past doors that lead to walls
            if (block & 1 << 0 == 0) {
              if (y < MAPY - 1) {
                int y1 = y + 1;
                do {
                  levelMap[x][y1][z].flag &= ~SITEBLOCK_BLOCK;
                  levelMap[x][y1][z].flag &= ~SITEBLOCK_DOOR;
                  y1++;
                } while (x > 0 &&
                    x < MAPX - 1 &&
                    y1 >= 0 &&
                    y1 < MAPY &&
                    levelMap[x + 1][y1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0 &&
                    levelMap[x - 1][y1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0);
              } else {
                levelMap[x][y][z].flag |= SITEBLOCK_BLOCK;
              }
            } else if (block & 1 << 3 == 0) {
              if (y > 0) {
                int y1 = y - 1;
                do {
                  levelMap[x][y1][z].flag &= ~SITEBLOCK_BLOCK;
                  levelMap[x][y1][z].flag &= ~SITEBLOCK_DOOR;
                  y1--;
                } while (x > 0 &&
                    x < MAPX - 1 &&
                    y1 >= 0 &&
                    y1 < MAPY &&
                    levelMap[x + 1][y1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0 &&
                    levelMap[x - 1][y1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0);
              } else {
                levelMap[x][y][z].flag |= SITEBLOCK_BLOCK;
              }
            } else if (block & 1 << 1 == 0) {
              if (x < MAPX - 1) {
                int x1 = x + 1;
                do {
                  levelMap[x1][y][z].flag &= ~SITEBLOCK_BLOCK;
                  levelMap[x1][y][z].flag &= ~SITEBLOCK_DOOR;
                  x1++;
                } while (y > 0 &&
                    y < MAPY - 1 &&
                    x1 >= 0 &&
                    x1 < MAPX &&
                    levelMap[x1][y + 1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0 &&
                    levelMap[x1][y - 1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0);
              } else {
                levelMap[x][y][z].flag |= SITEBLOCK_BLOCK;
              }
            } else if (block & 1 << 2 == 0) {
              if (x > 0) {
                int x1 = x - 1;
                do {
                  levelMap[x1][y][z].flag &= ~SITEBLOCK_BLOCK;
                  levelMap[x1][y][z].flag &= ~SITEBLOCK_DOOR;
                  x1--;
                } while (y > 0 &&
                    y < MAPY - 1 &&
                    x1 >= 0 &&
                    x1 < MAPX &&
                    levelMap[x1][y + 1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0 &&
                    levelMap[x1][y - 1][z].flag &
                            (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) ==
                        0);
              } else {
                levelMap[x][y][z].flag |= SITEBLOCK_BLOCK;
              }
            }
          }
        }
      }
    }
    // DELETE NON-DOORS
    for (x = 0; x < MAPX; x++) {
      for (int y = 0; y < MAPY; y++) {
        for (int z = 0; z < MAPZ; z++) {
          if (levelMap[x][y][z].flag & SITEBLOCK_DOOR != 0) {
            block = (1 << 0 | 1 << 1 | 1 << 2 | 1 << 3).toSigned(8);
            if (x > 0) {
              if (levelMap[x - 1][y][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 1);
              }
            }
            if (x < MAPX - 1) {
              if (levelMap[x + 1][y][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 2);
              }
            }
            if (y > 0) {
              if (levelMap[x][y - 1][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 0);
              }
            }
            if (y < MAPY - 1) {
              if (levelMap[x][y + 1][z].flag & SITEBLOCK_BLOCK == 0) {
                block &= ~(1 << 3);
              }
            }
            if (block & 1 << 0 != 0 && block & 1 << 3 != 0) {
              continue;
            }
            if (block & 1 << 1 != 0 && block & 1 << 2 != 0) {
              continue;
            }
            levelMap[x][y][z].flag &= ~SITEBLOCK_DOOR;
            levelMap[x][y][z].flag &= ~SITEBLOCK_LOCKED;
          }
        }
      }
    }
    if (oldMapMode != 0) {
      switch (loc.type) {
        case SITE_LABORATORY_COSMETICS:
        case SITE_LABORATORY_GENETIC:
        case SITE_GOVERNMENT_POLICESTATION:
        case SITE_GOVERNMENT_COURTHOUSE:
        case SITE_GOVERNMENT_PRISON:
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
        case SITE_GOVERNMENT_ARMYBASE:
        case SITE_GOVERNMENT_WHITE_HOUSE:
        case SITE_MEDIA_AMRADIO:
        case SITE_MEDIA_CABLENEWS:
          for (x = 2; x < MAPX - 2; x++) {
            for (int y = 2; y < MAPY - 2; y++) {
              for (int z = 0; z < MAPZ; z++) {
                levelMap[x][y][z].flag |= SITEBLOCK_RESTRICTED;
              }
            }
          }
      }
      // ADD ACCESSORIES
      rng.words.setRange(0, 4, oldseed);
      for (x = 2; x < MAPX - 2; x++) {
        for (int y = 2; y < MAPY - 2; y++) {
          for (int z = 0; z < MAPZ; z++) {
            if (levelMap[x][y][0].flag & SITEBLOCK_DOOR == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_BLOCK == 0 &&
                rng.draw(10) == 0) {
              switch (loc.type) {
                case SITE_BUSINESS_BANK:
                case SITE_RESIDENTIAL_SHELTER:
                case SITE_BUSINESS_CRACKHOUSE:
                case SITE_BUSINESS_JUICEBAR:
                case SITE_BUSINESS_CIGARBAR:
                case SITE_BUSINESS_LATTESTAND:
                case SITE_BUSINESS_VEGANCOOP:
                case SITE_BUSINESS_INTERNETCAFE:
                case SITE_INDUSTRY_WAREHOUSE:
                case SITE_BUSINESS_BARANDGRILL:
                case SITE_OUTDOOR_BUNKER:
                case SITE_RESIDENTIAL_BOMBSHELTER:
                  break;
                default:
                  levelMap[x][y][z].flag |= SITEBLOCK_LOOT;
              }
            }
            if (levelMap[x][y][0].flag & SITEBLOCK_DOOR == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_BLOCK == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_LOOT == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_RESTRICTED != 0 &&
                loc.type == SITE_LABORATORY_COSMETICS &&
                rng.draw(10) == 0) {
              levelMap[x][y][z].special = SPECIAL_LAB_COSMETICS_CAGEDANIMALS;
            }
            if (levelMap[x][y][0].flag & SITEBLOCK_DOOR == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_BLOCK == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_LOOT == 0 &&
                levelMap[x][y][0].flag & SITEBLOCK_RESTRICTED != 0 &&
                loc.type == SITE_LABORATORY_GENETIC &&
                rng.draw(10) == 0) {
              levelMap[x][y][z].special = SPECIAL_LAB_GENETIC_CAGEDANIMALS;
            }
            if (levelMap[x][y][0].flag == 0 &&
                loc.type == SITE_INDUSTRY_SWEATSHOP &&
                rng.draw(10) == 0) {
              levelMap[x][y][z].special = SPECIAL_SWEATSHOP_EQUIPMENT;
            }
            if (levelMap[x][y][0].flag == 0 &&
                loc.type == SITE_INDUSTRY_POLLUTER &&
                rng.draw(10) == 0) {
              levelMap[x][y][z].special = SPECIAL_POLLUTER_EQUIPMENT;
            }
            if (levelMap[x][y][0].flag == 0 &&
                (loc.type == SITE_BUSINESS_JUICEBAR ||
                    loc.type == SITE_BUSINESS_CIGARBAR ||
                    loc.type == SITE_BUSINESS_LATTESTAND ||
                    loc.type == SITE_BUSINESS_INTERNETCAFE) &&
                rng.draw(10) == 0) {
              levelMap[x][y][z].special = SPECIAL_RESTAURANT_TABLE;
            }
            if (levelMap[x][y][z].flag == 0 &&
                loc.type == SITE_BUSINESS_INTERNETCAFE &&
                rng.draw(10) == 0) {
              levelMap[x][y][z].special = SPECIAL_CAFE_COMPUTER;
            }
          }
        }
      }
      int freex = 0;
      int freey = 0;
      const freez = 0;
      // ADD FIRST SPECIAL
      int count = 100000;
      do {
        freex = rng.draw(MAPX - 4) + 2;
        freey = rng.draw(MAPY - 4) + 2;
        if (freex >= (MAPX >> 1) - 2 && freex <= (MAPX >> 1) + 2) {
          freey = rng.draw(MAPY - 6) + 4;
        }
        count--;
      } while ((levelMap[freex][freey][freez].flag & SITEBLOCK_DOOR != 0 ||
              levelMap[freex][freey][freez].flag & SITEBLOCK_BLOCK != 0 ||
              levelMap[freex][freey][freez].flag & SITEBLOCK_LOOT != 0 ||
              levelMap[freex][freey][freez].special != -1) &&
          count > 0);
      switch (loc.type) {
        case SITE_INDUSTRY_NUCLEAR:
          levelMap[freex][freey][freez].special = SPECIAL_NUCLEAR_ONOFF;
        case SITE_GOVERNMENT_POLICESTATION:
          levelMap[freex][freey][freez].special = SPECIAL_POLICESTATION_LOCKUP;
        case SITE_GOVERNMENT_COURTHOUSE:
          levelMap[freex][freey][freez].special = SPECIAL_COURTHOUSE_LOCKUP;
        case SITE_GOVERNMENT_PRISON:
          levelMap[freex][freey][freez].special = SPECIAL_PRISON_CONTROL;
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          levelMap[freex][freey][freez].special = SPECIAL_INTEL_SUPERCOMPUTER;
        case SITE_CORPORATE_HEADQUARTERS:
          levelMap[freex][freey][freez].special = SPECIAL_CORPORATE_FILES;
        case SITE_CORPORATE_HOUSE:
          levelMap[freex][freey][freez].special = SPECIAL_HOUSE_PHOTOS;
        case SITE_GOVERNMENT_ARMYBASE:
          levelMap[freex][freey][freez].special = SPECIAL_ARMORY;
        case SITE_MEDIA_AMRADIO:
          levelMap[freex][freey][freez].special = SPECIAL_RADIO_BROADCASTSTUDIO;
        case SITE_MEDIA_CABLENEWS:
          levelMap[freex][freey][freez].special = SPECIAL_NEWS_BROADCASTSTUDIO;
      }
      count = 100000;
      // ADD SECOND SPECIAL
      do {
        freex = rng.draw(MAPX - 4) + 2;
        freey = rng.draw(MAPY - 4) + 2;
        if (freex >= (MAPX >> 1) - 2 && freex <= (MAPX >> 1) + 2) {
          freey = rng.draw(MAPY - 6) + 4;
        }
        count--;
      } while ((levelMap[freex][freey][freez].flag & SITEBLOCK_DOOR != 0 ||
              levelMap[freex][freey][freez].flag & SITEBLOCK_BLOCK != 0 ||
              levelMap[freex][freey][freez].flag & SITEBLOCK_LOOT != 0 ||
              levelMap[freex][freey][freez].special != -1) &&
          count > 0);
      switch (loc.type) {
        case SITE_GOVERNMENT_COURTHOUSE:
          levelMap[freex][freey][freez].special = SPECIAL_COURTHOUSE_JURYROOM;
      }
    }
    // SAV - End more old map stuff.
    // Clear out restrictions
    int acted = 0;
    do {
      acted = 0;
      for (int x = 2; x < MAPX - 2; x++) {
        for (int y = 2; y < MAPY - 2; y++) {
          for (int z = 0; z < MAPZ; z++) {
            // unrestricted blocks
            if (levelMap[x][y][z].flag & SITEBLOCK_DOOR == 0 &&
                levelMap[x][y][z].flag & SITEBLOCK_BLOCK == 0 &&
                levelMap[x][y][z].flag & SITEBLOCK_RESTRICTED != 0) {
              if (levelMap[x - 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x - 1][y][z].flag & SITEBLOCK_BLOCK == 0 ||
                  levelMap[x + 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x + 1][y][z].flag & SITEBLOCK_BLOCK == 0 ||
                  levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x][y - 1][z].flag & SITEBLOCK_BLOCK == 0 ||
                  levelMap[x][y + 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x][y + 1][z].flag & SITEBLOCK_BLOCK == 0) {
                levelMap[x][y][z].flag &= ~SITEBLOCK_RESTRICTED;
                acted = 1;
                continue;
              }
            } else if (levelMap[x][y][z].flag & SITEBLOCK_DOOR != 0 &&
                levelMap[x][y][z].flag & SITEBLOCK_BLOCK == 0 &&
                levelMap[x][y][z].flag & SITEBLOCK_RESTRICTED != 0) {
              if (levelMap[x - 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x - 1][y][z].flag & SITEBLOCK_BLOCK == 0 &&
                      levelMap[x + 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x + 1][y][z].flag & SITEBLOCK_BLOCK == 0 ||
                  levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x][y - 1][z].flag & SITEBLOCK_BLOCK == 0 &&
                      levelMap[x][y + 1][z].flag & SITEBLOCK_RESTRICTED == 0 &&
                      levelMap[x][y + 1][z].flag & SITEBLOCK_BLOCK == 0) {
                levelMap[x][y][z].flag &= ~SITEBLOCK_LOCKED;
                levelMap[x][y][z].flag &= ~SITEBLOCK_RESTRICTED;
                acted = 1;
                continue;
              } else if ((levelMap[x - 1][y][z].flag & SITEBLOCK_RESTRICTED ==
                          0 ||
                      levelMap[x + 1][y][z].flag & SITEBLOCK_RESTRICTED == 0 ||
                      levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED == 0 ||
                      levelMap[x][y + 1][z].flag & SITEBLOCK_RESTRICTED == 0) &&
                  levelMap[x][y][z].flag & SITEBLOCK_LOCKED == 0) {
                levelMap[x][y][z].flag |= SITEBLOCK_LOCKED;
                acted = 1;
                continue;
              }
            }
          }
        }
      }
    } while (acted != 0);
    // ADD LOOT
    rng.words.setRange(0, 4, oldseed);
    for (x = 2; x < MAPX - 2; x++) {
      for (int y = 2; y < MAPY - 2; y++) {
        for (int z = 0; z < MAPZ; z++) {
          if (levelMap[x][y][0].flag & SITEBLOCK_DOOR == 0 &&
              levelMap[x][y][0].flag & SITEBLOCK_BLOCK == 0 &&
              levelMap[x][y][0].flag & SITEBLOCK_RESTRICTED != 0 &&
              rng.draw(10) == 0) {
            switch (loc.type) {
              case SITE_BUSINESS_BANK:
              case SITE_RESIDENTIAL_SHELTER:
              case SITE_BUSINESS_CRACKHOUSE:
              case SITE_BUSINESS_JUICEBAR:
              case SITE_BUSINESS_CIGARBAR:
              case SITE_BUSINESS_LATTESTAND:
              case SITE_BUSINESS_VEGANCOOP:
              case SITE_BUSINESS_INTERNETCAFE:
              case SITE_INDUSTRY_WAREHOUSE:
              case SITE_BUSINESS_BARANDGRILL:
              case SITE_OUTDOOR_BUNKER:
              case SITE_RESIDENTIAL_BOMBSHELTER:
                break;
              default:
                levelMap[x][y][z].flag |= SITEBLOCK_LOOT;
            }
          }
        }
      }
    }
    // Some sites need a minimum amount of graffiti
    int graffitiquota = 0;
    if (loc.type == SITE_OUTDOOR_PUBLICPARK) {
      graffitiquota = 5;
    }
    if (loc.type == SITE_BUSINESS_CRACKHOUSE) {
      graffitiquota = 30;
    }
    if (loc.type == SITE_RESIDENTIAL_TENEMENT) {
      graffitiquota = 10;
    }
    for (int i = 0; i < loc.changes.length; i++) {
      final x = loc.changes[i].x;
      final y = loc.changes[i].y;
      final z = loc.changes[i].z;
      switch (loc.changes[i].flag) {
        case SITEBLOCK_GRAFFITI_OTHER:
        case SITEBLOCK_GRAFFITI_CCS:
        case SITEBLOCK_GRAFFITI:
          graffitiquota--;
        case SITEBLOCK_DEBRIS:
          levelMap[x][y][z].flag &= ~SITEBLOCK_BLOCK;
          levelMap[x][y][z].flag &= ~SITEBLOCK_DOOR;
      }
      levelMap[x][y][z].flag |= loc.changes[i].flag;
    }
    // A custom floor may have fewer eligible walls than the site's quota.
    // Cap it without consuming any random draws or changing placement order.
    bool canTag(int x, int y, int z) {
      final flags = levelMap[x][y][z].flag;
      if (flags &
              (SITEBLOCK_BLOCK |
                  SITEBLOCK_EXIT |
                  SITEBLOCK_GRAFFITI |
                  SITEBLOCK_GRAFFITI_OTHER |
                  SITEBLOCK_GRAFFITI_CCS) !=
          0) {
        return false;
      }
      if (flags & SITEBLOCK_RESTRICTED != 0 &&
          loc.type != SITE_BUSINESS_CRACKHOUSE) {
        return false;
      }
      return (levelMap[x + 1][y][z].flag |
                  levelMap[x - 1][y][z].flag |
                  levelMap[x][y + 1][z].flag |
                  levelMap[x][y - 1][z].flag) &
              SITEBLOCK_BLOCK !=
          0;
    }

    final floors = loc.type == SITE_RESIDENTIAL_TENEMENT ? 6 : 1;
    int available = 0;
    for (int z = 0; z < floors && available < graffitiquota; z++) {
      for (int y = 1; y < MAPY - 1 && available < graffitiquota; y++) {
        for (int x = 1; x < MAPX - 1 && available < graffitiquota; x++) {
          if (canTag(x, y, z)) {
            ++available;
          }
        }
      }
    }
    while (available > 0) {
      final x = rng.draw(MAPX - 2) + 1;
      final y = rng.draw(MAPY - 2) + 1;
      int z = 0;
      if (floors > 1) {
        z = rng.draw(floors);
      }
      if (!canTag(x, y, z)) {
        continue;
      }
      loc.changes.add(SiteChange.at(x, y, z, SITEBLOCK_GRAFFITI_OTHER));
      levelMap[x][y][z].flag |= SITEBLOCK_GRAFFITI_OTHER;
      --available;
    }
  }

  void generateRoom(int rx, int ry, int dx, int dy, int z) {
    for (int x = rx; x < rx + dx; x++) {
      for (int y = ry; y < ry + dy; y++) {
        levelMap[x][y][z].flag &= ~SITEBLOCK_BLOCK;
      }
    }
    if ((dx <= 3 || dy <= 3) && rng.draw(2) == 0) {
      return;
    }
    if (dx <= 2 && dy <= 2) {
      return;
    }
    // LAY DOWN WALL AND ITERATE
    if ((rng.draw(2) == 0 || dy <= 2) && dx > 2) {
      final wx = rx + rng.draw(dx - 2) + 1;
      for (int wy = 0; wy < dy; wy++) {
        levelMap[wx][ry + wy][z].flag |= SITEBLOCK_BLOCK;
      }
      final rny = rng.draw(dy);
      levelMap[wx][ry + rny][z].flag &= ~SITEBLOCK_BLOCK;
      levelMap[wx][ry + rny][z].flag |= SITEBLOCK_DOOR;
      if (rng.draw(3) == 0) {
        levelMap[wx][ry + rny][z].flag |= SITEBLOCK_LOCKED;
      }
      generateRoom(rx, ry, wx - rx, dy, z);
      generateRoom(wx + 1, ry, rx + dx - wx - 1, dy, z);
    } else {
      final wy = ry + rng.draw(dy - 2) + 1;
      for (int wx = 0; wx < dx; wx++) {
        levelMap[rx + wx][wy][z].flag |= SITEBLOCK_BLOCK;
      }
      final rnx = rng.draw(dx);
      levelMap[rx + rnx][wy][z].flag &= ~SITEBLOCK_BLOCK;
      levelMap[rx + rnx][wy][z].flag |= SITEBLOCK_DOOR;
      if (rng.draw(3) == 0) {
        levelMap[rx + rnx][wy][z].flag |= SITEBLOCK_LOCKED;
      }
      generateRoom(rx, ry, dx, wy - ry, z);
      generateRoom(rx, wy + 1, dx, ry + dy - wy - 1, z);
    }
  }

  void knowMap(int locx, int locy, int locz) {
    levelMap[locx][locy][locz].flag |= SITEBLOCK_KNOWN;
    if (locx > 0) {
      levelMap[locx - 1][locy][locz].flag |= SITEBLOCK_KNOWN;
    }
    if (locx < MAPX - 1) {
      levelMap[locx + 1][locy][locz].flag |= SITEBLOCK_KNOWN;
    }
    if (locy > 0) {
      levelMap[locx][locy - 1][locz].flag |= SITEBLOCK_KNOWN;
    }
    if (locy < MAPY - 1) {
      levelMap[locx][locy + 1][locz].flag |= SITEBLOCK_KNOWN;
    }
    if (locx > 0 && locy > 0) {
      if (levelMap[locx - 1][locy][locz].flag & SITEBLOCK_BLOCK == 0 ||
          levelMap[locx][locy - 1][locz].flag & SITEBLOCK_BLOCK == 0) {
        levelMap[locx - 1][locy - 1][locz].flag |= SITEBLOCK_KNOWN;
      }
    }
    if (locx < MAPX - 1 && locy > 0) {
      if (levelMap[locx + 1][locy][locz].flag & SITEBLOCK_BLOCK == 0 ||
          levelMap[locx][locy - 1][locz].flag & SITEBLOCK_BLOCK == 0) {
        levelMap[locx + 1][locy - 1][locz].flag |= SITEBLOCK_KNOWN;
      }
    }
    if (locx > 0 && locy < MAPY - 1) {
      if (levelMap[locx - 1][locy][locz].flag & SITEBLOCK_BLOCK == 0 ||
          levelMap[locx][locy + 1][locz].flag & SITEBLOCK_BLOCK == 0) {
        levelMap[locx - 1][locy + 1][locz].flag |= SITEBLOCK_KNOWN;
      }
    }
    if (locx < MAPX - 1 && locy < MAPY - 1) {
      if (levelMap[locx + 1][locy][locz].flag & SITEBLOCK_BLOCK == 0 ||
          levelMap[locx][locy + 1][locz].flag & SITEBLOCK_BLOCK == 0) {
        levelMap[locx + 1][locy + 1][locz].flag |= SITEBLOCK_KNOWN;
      }
    }
  }

  // Builds a site based on the name provided
  void buildSite(String name) {
    for (int i = 0; i < siteMaps.length; i++) {
      if (siteMaps[i].name == name) {
        siteMaps[i].build();
        return;
      }
    }
    // Backup: use a generic
    if (name == "GENERIC_UNSECURE") {
      throw const FormatException("Missing fallback map");
    }
    buildSite("GENERIC_UNSECURE");
  }
}
