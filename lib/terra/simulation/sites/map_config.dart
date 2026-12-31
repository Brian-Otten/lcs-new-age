// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

// - configurable is a base class object for anything
// that is implemented in the config file
// - configurable objects implement a configure() method
// that takes two strings, a command and a value
abstract class MapInstruction {
  MapInstruction(this.game);
  final TerraSimulation game;

  void configure(String command, String value);
}

extension SitesMapConfigRules on TerraSimulation {
  // Constructs the new object, returns a pointer to it
  MapInstruction? createObject(String objectType) {
    MapInstruction? object;
    if (objectType == "SITEMAP") {
      siteMaps.add(((object = SiteMap(this)) as SiteMap?)!);
    }
    return object;
  }

  void readMapCBSpecials(int x, int y, int z, int i) {
    switch (i) {
      case 1:
        levelMap[x][y][z].special = SPECIAL_LAB_COSMETICS_CAGEDANIMALS;
      case 2:
        levelMap[x][y][z].special = SPECIAL_LAB_GENETIC_CAGEDANIMALS;
      case 3:
        levelMap[x][y][z].special = SPECIAL_POLICESTATION_LOCKUP;
      case 4:
        levelMap[x][y][z].special = SPECIAL_COURTHOUSE_LOCKUP;
      case 5:
        levelMap[x][y][z].special = SPECIAL_COURTHOUSE_JURYROOM;
      case 6:
        levelMap[x][y][z].special = SPECIAL_PRISON_CONTROL;
      case 7:
        levelMap[x][y][z].special = SPECIAL_PRISON_CONTROL_LOW;
      case 8:
        levelMap[x][y][z].special = SPECIAL_PRISON_CONTROL_MEDIUM;
      case 9:
        levelMap[x][y][z].special = SPECIAL_PRISON_CONTROL_HIGH;
      case 10:
        levelMap[x][y][z].special = SPECIAL_INTEL_SUPERCOMPUTER;
      case 11:
        levelMap[x][y][z].special = SPECIAL_SWEATSHOP_EQUIPMENT;
      case 12:
        levelMap[x][y][z].special = SPECIAL_POLLUTER_EQUIPMENT;
      case 13:
        levelMap[x][y][z].special = SPECIAL_NUCLEAR_ONOFF;
      case 14:
        levelMap[x][y][z].special = SPECIAL_HOUSE_PHOTOS;
      case 15:
        levelMap[x][y][z].special = SPECIAL_HOUSE_CEO;
      case 16:
        levelMap[x][y][z].special = SPECIAL_CORPORATE_FILES;
      case 17:
        levelMap[x][y][z].special = SPECIAL_RADIO_BROADCASTSTUDIO;
      case 18:
        levelMap[x][y][z].special = SPECIAL_NEWS_BROADCASTSTUDIO;
      case 19:
        levelMap[x][y][z].special = SPECIAL_APARTMENT_LANDLORD;
      case 20:
        levelMap[x][y][z].special = SPECIAL_SIGN_ONE;
      case 21:
        levelMap[x][y][z].special = SPECIAL_RESTAURANT_TABLE;
      case 22:
        levelMap[x][y][z].special = SPECIAL_CAFE_COMPUTER;
      case 23:
        levelMap[x][y][z].special = SPECIAL_PARK_BENCH;
      case 24:
        levelMap[x][y][z].special = SPECIAL_STAIRS_UP;
      case 25:
        levelMap[x][y][z].special = SPECIAL_STAIRS_DOWN;
      case 26:
        levelMap[x][y][z].special = SPECIAL_CLUB_BOUNCER;
      case 27:
        levelMap[x][y][z].special = SPECIAL_CLUB_BOUNCER_SECONDVISIT;
      case 28:
        levelMap[x][y][z].special = SPECIAL_ARMORY;
      case 29:
        levelMap[x][y][z].special = SPECIAL_DISPLAY_CASE;
      case 30:
        levelMap[x][y][z].special = SPECIAL_SIGN_TWO;
      case 31:
        levelMap[x][y][z].special = SPECIAL_SIGN_THREE;
      case 32:
        levelMap[x][y][z].special = SPECIAL_SECURITY_CHECKPOINT;
      case 33:
        levelMap[x][y][z].special = SPECIAL_SECURITY_METALDETECTORS;
      case 34:
        levelMap[x][y][z].special = SPECIAL_SECURITY_SECONDVISIT;
      case 35:
        levelMap[x][y][z].special = SPECIAL_BANK_VAULT;
      case 36:
        levelMap[x][y][z].special = SPECIAL_BANK_TELLER;
      case 37:
        levelMap[x][y][z].special = SPECIAL_BANK_MONEY;
      case 38:
        levelMap[x][y][z].special = SPECIAL_CCS_BOSS;
      case 39:
        levelMap[x][y][z].special = SPECIAL_OVAL_OFFICE_NW;
      case 40:
        levelMap[x][y][z].special = SPECIAL_OVAL_OFFICE_NE;
      case 41:
        levelMap[x][y][z].special = SPECIAL_OVAL_OFFICE_SW;
      case 42:
        levelMap[x][y][z].special = SPECIAL_OVAL_OFFICE_SE;
      case 43:
        levelMap[x][y][z].special = SPECIAL_TV_FOUNDER_OFFICE;
      case 44:
        levelMap[x][y][z].special = SPECIAL_TV_FOUNDER_BEDROOM;
      case 45:
        levelMap[x][y][z].special = SPECIAL_WILDERNESS_TREE;
      case 46:
        levelMap[x][y][z].special = SPECIAL_CHURCH_ALTAR;
      case 47:
        levelMap[x][y][z].special = SPECIAL_MAFIA_FILES;
      case 48:
        levelMap[x][y][z].special = SPECIAL_MAFIA_DON;
      case 49:
        levelMap[x][y][z].special = SPECIAL_EVIL_SUPERVILLAIN;
      case 50:
        levelMap[x][y][z].special = SPECIAL_EVIL_TRAP;
      case 51:
        levelMap[x][y][z].special = SPECIAL_CHURCH_SAFE;
      case 52:
        levelMap[x][y][z].special = SPECIAL_MOVIES_SCRIPT;
      case 53:
        levelMap[x][y][z].special = SPECIAL_MOVIES_LEAD;
      case 54:
        levelMap[x][y][z].special = SPECIAL_MOVIES_DIRECTOR;
      case 55:
        levelMap[x][y][z].special = SPECIAL_MOVIES_FUNDS;
      case 0:
      default:
        levelMap[x][y][z].special = SPECIAL_NONE;
    }
  }

  void makeDoor(int x, int y, int z, int flags) {
    levelMap[x][y][z].flag = SITEBLOCK_DOOR | flags;
    if (x > 0 && levelMap[x - 1][y][z].flag & SITEBLOCK_RESTRICTED != 0 ||
        y > 0 && levelMap[x][y - 1][z].flag & SITEBLOCK_RESTRICTED != 0) {
      levelMap[x][y][z].flag |= SITEBLOCK_RESTRICTED;
    }
  }

  void readMapCBTiles(int x, int y, int z, int i) {
    switch (i) {
      case 2:
        levelMap[x][y][z].flag = SITEBLOCK_BLOCK;
      case 3:
        levelMap[x][y][z].flag = SITEBLOCK_EXIT;
      case 4:
        levelMap[x][y][z].flag = SITEBLOCK_GRASSY;
      case 5:
        makeDoor(x, y, z, 0);
      case 6:
        makeDoor(x, y, z, SITEBLOCK_LOCKED);
      case 7:
        levelMap[x][y][z].flag = SITEBLOCK_RESTRICTED;
        if (x > 0 && levelMap[x - 1][y][z].flag & SITEBLOCK_DOOR != 0) {
          levelMap[x - 1][y][z].flag |= SITEBLOCK_RESTRICTED;
        }
        if (y > 0 && levelMap[x][y - 1][z].flag & SITEBLOCK_DOOR != 0) {
          levelMap[x][y - 1][z].flag |= SITEBLOCK_RESTRICTED;
        }
      case 8:
        levelMap[x][y][z].flag = SITEBLOCK_CHAINLINK;
      case 9:
        makeDoor(x, y, z, SITEBLOCK_LOCKED | SITEBLOCK_ALARMED);
      case 10:
        levelMap[x][y][z].flag = SITEBLOCK_BLOCK | SITEBLOCK_METAL;
      case 11:
        makeDoor(x, y, z, SITEBLOCK_LOCKED | SITEBLOCK_METAL);
      case 0:
      default:
        levelMap[x][y][z].flag = 0;
    }
  }
}
