// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesDisplayRules on TerraSimulation {
  // The five-by-five minimap overlaps the edge when the party arrives.
  // A cell beyond that edge cannot be seen, remembered or painted.
  bool insideSite(int x, int y, int z) {
    return x >= 0 && x < MAPX && y >= 0 && y < MAPY && z >= 0 && z < MAPZ;
  }

  // Imperfect but quick and dirty line of sight check
  // Only works if the target point is at most two spaces
  // away in any direction
  bool lineOfSight(int x, int y, int z) {
    if (!insideSite(x, y, z)) {
      return false;
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_KNOWN != 0) {
      return true;
    }
    if ((x < locx ? locx - x : x - locx) > 2 ||
        (y < locy ? locy - y : y - locy) > 2) {
      return false;
    }
    if ((x < locx ? locx - x : x - locx) <= 1 &&
        (y < locy ? locy - y : y - locy) <= 1) {
      return true;
    }
    int x1 = 0;
    int x2 = 0;
    int y1 = 0;
    int y2 = 0;
    if ((x < locx ? locx - x : x - locx) == 1) {
      x1 = locx;
      x2 = x;
    } else {
      x1 = x2 = (x + locx) ~/ 2;
    }
    if ((y < locy ? locy - y : y - locy) == 1) {
      y1 = locy;
      y2 = y;
    } else {
      y1 = y2 = (y + locy) ~/ 2;
    }
    // Check for obstructions
    if (levelMap[x1][y2][z].flag &
                (SITEBLOCK_BLOCK | SITEBLOCK_DOOR | SITEBLOCK_EXIT) !=
            0 &&
        levelMap[x2][y1][z].flag &
                (SITEBLOCK_BLOCK | SITEBLOCK_DOOR | SITEBLOCK_EXIT) !=
            0) {
      return false;
    }
    return true;
  }

  // Prints the map graphics in the bottom right of the screen
  void printsitemap(int x, int y, int z) {
    mapShowing = true;
    int xscreen = 0;
    int xsite = 0;
    int yscreen = 0;
    int ysite = 0;
    // Build the frame
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    textAt(
      8,
      53,
      "\u00c2\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c2",
    );
    textAt(
      24,
      53,
      "\u00c0\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00d9",
    );
    for (yscreen = 9; yscreen < 24; yscreen++) {
      textAt(yscreen, 53, "\u00b3                         \u00b3");
    }
    // Do a preliminary Line of Sight iteration for better Line of Sight detection
    for (xsite = x - 2; xsite < x + 3; xsite++) {
      for (ysite = y - 2; ysite < y + 3; ysite++) {
        if (lineOfSight(xsite, ysite, z)) {
          levelMap[xsite][ysite][z].flag |= SITEBLOCK_KNOWN;
        }
      }
    }
    // Display the map
    xsite = x - 2;
    xscreen = 79 - 5 * 5;
    for (; xsite < x + 3; xscreen += 5, xsite++) {
      ysite = y - 2;
      yscreen = 24 - 3 * 5;
      for (; ysite < y + 3; yscreen += 3, ysite++) {
        printblock(xsite, ysite, z, xscreen, yscreen);
      }
    }
    // PRINT SPECIAL
    final str = FixedText(200);
    switch (levelMap[locx][locy][locz].special) {
      case SPECIAL_LAB_COSMETICS_CAGEDANIMALS:
        str.setText("Caged Animals");
      case SPECIAL_NUCLEAR_ONOFF:
        str.setText("Reactor Control Room");
      case SPECIAL_LAB_GENETIC_CAGEDANIMALS:
        str.setText("Caged \"Animals\"");
      case SPECIAL_POLICESTATION_LOCKUP:
        str.setText("Police Detention Room");
      case SPECIAL_COURTHOUSE_LOCKUP:
        str.setText("Courthouse Jail");
      case SPECIAL_COURTHOUSE_JURYROOM:
        str.setText("Jury Room");
      case SPECIAL_PRISON_CONTROL:
      case SPECIAL_PRISON_CONTROL_LOW:
      case SPECIAL_PRISON_CONTROL_MEDIUM:
      case SPECIAL_PRISON_CONTROL_HIGH:
        str.setText("Prison Control Room");
      case SPECIAL_INTEL_SUPERCOMPUTER:
        str.setText("Supercomputer");
      case SPECIAL_SWEATSHOP_EQUIPMENT:
        str.setText("Textile Equipment");
      case SPECIAL_POLLUTER_EQUIPMENT:
        str.setText("Factory Equipment");
      case SPECIAL_ARMORY:
        str.setText("Armory");
      case SPECIAL_HOUSE_CEO:
        str.setText("CEO's Study");
      case SPECIAL_HOUSE_PHOTOS:
      case SPECIAL_CORPORATE_FILES:
        str.setText("Safe");
      case SPECIAL_RADIO_BROADCASTSTUDIO:
        str.setText("Radio Broadcast Room");
      case SPECIAL_NEWS_BROADCASTSTUDIO:
        str.setText("News Broadcast Studio");
      case SPECIAL_APARTMENT_LANDLORD:
        str.setText("Landlord's Office");
      case SPECIAL_SIGN_ONE:
      case SPECIAL_SIGN_TWO:
      case SPECIAL_SIGN_THREE:
        str.setText("Sign");
      case SPECIAL_DISPLAY_CASE:
        str.setText("Display Case");
      case SPECIAL_STAIRS_UP:
        str.setText("Stairs Up");
      case SPECIAL_STAIRS_DOWN:
        str.setText("Stairs Down");
      case SPECIAL_RESTAURANT_TABLE:
        str.setText("Table");
      case SPECIAL_CAFE_COMPUTER:
        str.setText("Computer");
      case SPECIAL_PARK_BENCH:
        str.setText("Bench");
      case SPECIAL_BANK_VAULT:
        str.setText("Bank Vault");
      case SPECIAL_BANK_TELLER:
        str.setText("Bank Teller");
      case SPECIAL_BANK_MONEY:
        str.setText("Oh Wow So Much Money");
      case SPECIAL_CCS_BOSS:
        str.setText("CCS Boss");
      case SPECIAL_OVAL_OFFICE_NW:
      case SPECIAL_OVAL_OFFICE_NE:
      case SPECIAL_OVAL_OFFICE_SW:
      case SPECIAL_OVAL_OFFICE_SE:
        str.setText("The Office of the President");
      case SPECIAL_TV_FOUNDER_OFFICE:
        str.setText("The Terra Vitae Leader's Study");
      case SPECIAL_TV_FOUNDER_BEDROOM:
        str.setText("The Terra Vitae Leader's Bedroom");
      case SPECIAL_WILDERNESS_TREE:
        switch (rng.draw(18)) {
          case 0:
            str.setText("An Endangered Redwood");
          case 1:
            str.setText("An Endangered Cypress");
          case 2:
            str.setText("An Endangered Juniper");
          case 3:
            str.setText("An Endangered Pine");
          case 4:
            str.setText("An Endangered Spruce");
          case 5:
            str.setText("An Endangered Hemlock");
          case 6:
            str.setText("An Endangered Oak");
          case 7:
            str.setText("An Endangered Hickory");
          case 8:
            str.setText("An Endangered Elm");
          case 9:
            str.setText("An Endangered Maple");
          case 10:
            str.setText("An Endangered Chestnut");
          case 11:
            str.setText("An Endangered Buckeye");
          case 12:
            str.setText("An Endangered Laurel");
          case 13:
            str.setText("An Endangered Palm");
          case 14:
            str.setText("An Endangered Yucca");
          case 15:
            str.setText("An Endangered Cycad");
          case 16:
            str.setText("An Endangered Tree Fern");
          case 17:
            str.setText("An Endangered Lycopod");
        }
      case SPECIAL_CHURCH_ALTAR:
        str.setText("Altar");
      case SPECIAL_MAFIA_FILES:
        str.setText("Safe");
      case SPECIAL_MAFIA_DON:
        str.setText("Mafia Don's Office");
      case SPECIAL_EVIL_SUPERVILLAIN:
        str.setText("Supervillain's Inner Sanctum");
      case SPECIAL_EVIL_TRAP:
        str.setText("");
      case SPECIAL_CHURCH_SAFE:
        str.setText("Safe");
      case SPECIAL_MOVIES_SCRIPT:
        str.setText("Movie Script");
      case SPECIAL_MOVIES_LEAD:
        str.setText("Lead's Office");
      case SPECIAL_MOVIES_DIRECTOR:
        str.setText("Director's Office");
      case SPECIAL_MOVIES_FUNDS:
        str.setText("Movie Funds");
      default:
        str.setText("");
    }
    if (levelMap[locx][locy][locz].special != -1) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(24, 67 - (str.length >> 1), str);
    }
    // PRINT PARTY
    int partyalive = 0;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive) {
          partyalive++;
        }
      }
    }
    if (partyalive > 0) {
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    } else {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
    }
    textAt(16, 64, "SQUAD");
    int encsize = 0;
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists) {
        encsize++;
      }
    }
    // PRINT ANY OPPOSING FORCE INFO
    if (encsize != 0) {
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      if (levelMap[locx][locy][locz].siegeflag & SIEGEFLAG_HEAVYUNIT != 0) {
        textAt(17, 64, "ARMOR");
      } else if (levelMap[locx][locy][locz].siegeflag & SIEGEFLAG_UNIT != 0) {
        textAt(17, 64, "ENEMY");
      } else if (levelMap[locx][locy][locz].siegeflag &
              SIEGEFLAG_UNIT_DAMAGED !=
          0) {
        textAt(17, 64, "enemy");
      } else {
        textAt(17, 64, "ENCTR");
      }
      printencounter();
    }
    if (groundLoot.isNotEmpty) {
      setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
      textAt(15, 64, "LOOT!");
      printencounter();
    }
  }

  void printwall(int x, int y, int z, int px, int py) {
    final visible = <bool>[
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
    ];
    final bloody = <bool>[
      false,
      false,
      false,
      false,
      false,
      false,
      false,
      false,
    ];
    final graffiti = List.generate(4, (_) => FixedText.fromString("   "));
    final graffiticolor = FixedText.fromBytes([
      COLOR_BLACK,
      COLOR_BLACK,
      COLOR_BLACK,
      COLOR_BLACK,
    ], 4);
    final type = levelMap[x][y][z].flag;
    // 1) Check for directional visibility
    if (x > locx && x < MAPX) {
      visible[WALL_LEFT] = true;
    }
    if (x > 0 && x < locx) {
      visible[WALL_RIGHT] = true;
    }
    if (y > locy && y < MAPY) {
      visible[WALL_UP] = true;
    }
    if (y > 0 && y < locy) {
      visible[WALL_DOWN] = true;
    }
    if (y > locy && y < MAPY && x > locx && x < MAPX) {
      visible[CORNER_UL] = true;
    }
    if (y > locy && y < MAPY && x > 0 && x < locx) {
      visible[CORNER_UR] = true;
    }
    if (y > 0 && y < locy && x > locx && x < MAPX) {
      visible[CORNER_DL] = true;
    }
    if (y > 0 && y < locy && x > 0 && x < locx) {
      visible[CORNER_DR] = true;
    }
    // Check each side and corner once. Remembered cells override the
    // sight test, but never a wall or door. Off-map neighbours stay hidden.
    final dx = <int>[-1, 1, 0, 0, -1, 1, -1, 1];
    final dy = <int>[0, 0, -1, 1, -1, -1, 1, 1];
    for (int dir = 0; dir < 8; ++dir) {
      final nx = x + dx[dir];
      final ny = y + dy[dir];
      if (!insideSite(nx, ny, z)) {
        visible[dir] = false;
        continue;
      }
      final flags = levelMap[nx][ny][z].flag;
      visible[dir] =
          flags & (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) == 0 &&
          (flags & SITEBLOCK_KNOWN != 0 ||
              visible[dir] && lineOfSight(nx, ny, z));
      if (type & SITEBLOCK_BLOCK == 0) {
        continue;
      }
      bloody[dir] = flags & SITEBLOCK_BLOODY2 != 0;
      if (dir >= 4) {
        continue;
      }
      // Preserve the original overwrite order for overlapping marks.
      if (flags & SITEBLOCK_GRAFFITI != 0) {
        graffiti[dir].setText("LCS");
        graffiticolor[dir] = COLOR_GREEN;
      } else if (flags & SITEBLOCK_GRAFFITI_CCS != 0) {
        graffiti[dir].setText("CCS");
        graffiticolor[dir] = COLOR_RED;
      } else if (flags & SITEBLOCK_GRAFFITI_OTHER != 0) {
        graffiti[dir].setText("GNG");
      }
    }
    for (int dir = 4; dir < 8; dir++) {
      x = px;
      y = py;
      // Draw the corner
      if (visible[dir] && type & SITEBLOCK_BLOCK != 0) {
        final blink = type & SITEBLOCK_METAL != 0;
        if (dir == CORNER_UR) {
          x += 4;
        }
        if (dir == CORNER_DL) {
          y += 2;
        }
        if (dir == CORNER_DR) {
          y += 2;
          x += 4;
        }
        // Blood overrides gray base wall color
        if (bloody[dir]) {
          setColor(COLOR_RED, COLOR_RED, false, false);
        } else {
          setColor(COLOR_WHITE, COLOR_WHITE, false, blink);
        }
        // The corner's ready to draw now
        charAt(y, x, Key.space);
      }
    }
    for (int dir = 0; dir < 4; dir++) {
      x = px;
      y = py;
      // Draw the wall/door
      if (visible[dir]) {
        if (type & SITEBLOCK_BLOCK != 0) {
          final blink = type & SITEBLOCK_METAL != 0;
          if (dir == WALL_RIGHT) {
            x += 4;
          }
          if (dir == WALL_UP) {
            x++;
          }
          if (dir == WALL_DOWN) {
            y += 2;
            x++;
          }
          // Blood overrides graffiti overrides gray base wall color
          if (bloody[dir]) {
            setColor(COLOR_RED, COLOR_RED, false, false);
          } else if (graffiti[dir][0] != Key.space) {
            setColor(graffiticolor[dir], COLOR_WHITE, false, blink);
          } else {
            setColor(COLOR_WHITE, COLOR_WHITE, false, blink);
          }
          // Draw the chunk of wall where the graffiti would/will go
          for (int gchar = 0; gchar < 3; gchar++) {
            charAt(y, x, graffiti[dir][gchar]);
            if (dir == WALL_RIGHT || dir == WALL_LEFT) {
              y++;
            } else {
              x++;
            }
          }
          if (dir == WALL_UP || dir == WALL_DOWN) {
            if (bloody[dir]) {
              setColor(COLOR_RED, COLOR_RED, false, false);
            } else {
              setColor(COLOR_WHITE, COLOR_WHITE, false, blink);
            }
            if (!visible[WALL_LEFT]) {
              charAt(y, px, Key.space);
            }
            if (!visible[WALL_RIGHT]) {
              charAt(y, px + 4, Key.space);
            }
          }
        } else if (type & SITEBLOCK_DOOR != 0) {
          // Position cursor at the start of face
          if (dir == WALL_DOWN) {
            y += 2;
          }
          if (dir == WALL_RIGHT) {
            x += 4;
          }
          // Pick color
          if (type & SITEBLOCK_METAL != 0) {
            setColor(COLOR_WHITE, COLOR_WHITE, true, false);
          } else if (type & SITEBLOCK_CLOCK != 0 &&
              type & SITEBLOCK_LOCKED != 0) {
            setColor(COLOR_RED, COLOR_BLACK, false, false);
          } else if (type & SITEBLOCK_KLOCK != 0 &&
              type & SITEBLOCK_LOCKED != 0) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
          }
          // Draw face
          if (dir == WALL_RIGHT || dir == WALL_LEFT) {
            for (int i = 0; i < 3; i++) {
              textAt(y++, x, "\u00ba");
            }
          } else {
            for (int i = 0; i < 5; i++) {
              textAt(y, x++, "\u00cd");
            }
          }
          // Corners are possible if walls nearby are blown away, although this is rare
          if (dir == WALL_LEFT && visible[WALL_UP] ||
              dir == WALL_UP && visible[WALL_LEFT]) {
            textAt(py, px, "\u00c9");
          }
          if (dir == WALL_RIGHT && visible[WALL_UP] ||
              dir == WALL_UP && visible[WALL_RIGHT]) {
            textAt(py, px + 4, "\u00bb");
          }
          if (dir == WALL_LEFT && visible[WALL_DOWN] ||
              dir == WALL_DOWN && visible[WALL_LEFT]) {
            textAt(py + 2, px, "\u00c8");
          }
          if (dir == WALL_RIGHT && visible[WALL_DOWN] ||
              dir == WALL_DOWN && visible[WALL_RIGHT]) {
            textAt(py + 2, px + 4, "\u00bc");
          }
        }
      }
    }
  }

  void printblock(int x, int y, int z, int px, int py) {
    if (!lineOfSight(x, y, z)) {
      setColor(COLOR_BLACK, COLOR_BLACK, false, false);
      for (x = px; x < px + 5; x++) {
        for (y = py; y < py + 3; y++) {
          charAt(y, x, Key.space);
        }
      }
      return;
    }
    levelMap[x][y][z].flag |= SITEBLOCK_KNOWN;
    if (levelMap[x][y][z].flag & (SITEBLOCK_BLOCK | SITEBLOCK_DOOR) != 0) {
      printwall(x, y, z, px, py);
      return;
    }
    const backcolor = COLOR_BLACK;
    const blink = 0;
    int ch = Key.space;
    if (levelMap[x][y][z].flag & SITEBLOCK_RESTRICTED != 0) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      ch = Key.plus;
    } else if (levelMap[x][y][z].flag & SITEBLOCK_GRASSY != 0) {
      setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      ch = 46;
    } else if (levelMap[x][y][z].flag & SITEBLOCK_OUTDOOR != 0) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      ch = Key.space;
    } else {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      ch = Key.space;
    }
    for (int px2 = px; px2 < px + 5; px2++) {
      for (int py2 = py; py2 < py + 3; py2++) {
        charAt(py2, px2, ch);
      }
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_DEBRIS != 0) {
      setColor(COLOR_WHITE, backcolor, true, blink != 0);
      charAt(py + 0, px + 1, 46);
      charAt(py + 0, px + 4, 94);
      charAt(py + 1, px + 0, 61);
      charAt(py + 1, px + 3, 46);
      charAt(py + 1, px + 4, 124);
      charAt(py + 2, px + 1, 46);
      charAt(py + 2, px + 4, 92);
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_FIRE_START != 0) {
      setColor(COLOR_RED, backcolor, true, blink != 0);
      charAt(py + 0, px + 1, 46);
      setColor(COLOR_YELLOW, backcolor, true, blink != 0);
      charAt(py + 1, px + 3, 46);
      charAt(py + 2, px + 1, 46);
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_FIRE_PEAK != 0) {
      setColor(COLOR_RED, backcolor, true, blink != 0);
      charAt(py + 0, px + 1, 58);
      charAt(py + 1, px + 0, 42);
      setColor(COLOR_YELLOW, backcolor, true, blink != 0);
      charAt(py + 0, px + 4, 36);
      charAt(py + 1, px + 3, 58);
      charAt(py + 1, px + 4, 37);
      charAt(py + 2, px + 1, 58);
      charAt(py + 2, px + 4, 42);
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_FIRE_END != 0) {
      setColor(COLOR_RED, backcolor, true, blink != 0);
      charAt(py + 1, px + 0, 42);
      setColor(COLOR_YELLOW, backcolor, true, blink != 0);
      charAt(py + 0, px + 4, 126);
      charAt(py + 2, px + 4, 35);
      setColor(COLOR_WHITE, backcolor, true, blink != 0);
      charAt(py + 0, px + 1, 46);
      charAt(py + 1, px + 3, 46);
      charAt(py + 1, px + 4, 124);
      charAt(py + 2, px + 1, 46);
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_BLOODY2 != 0) {
      setColor(COLOR_RED, backcolor, false, blink != 0);
      charAt(py + 1, px + 1, 37);
      charAt(py + 2, px + 1, 46);
      charAt(py + 1, px + 2, 46);
    } else if (levelMap[x][y][z].flag & SITEBLOCK_BLOODY != 0) {
      setColor(COLOR_RED, backcolor, false, blink != 0);
      charAt(py + 2, px + 1, 46);
      charAt(py + 1, px + 2, 46);
    }
    if (levelMap[x][y][z].flag & SITEBLOCK_EXIT != 0) {
      setColor(COLOR_WHITE, backcolor, false, blink != 0);
      textAt(py + 1, px + 1, "EXT");
    } else if (levelMap[x][y][z].flag & SITEBLOCK_LOOT != 0) {
      setColor(COLOR_MAGENTA, backcolor, true, blink != 0);
      textAt(py, px + 1, "~\$~");
    }
    if (levelMap[x][y][z].siegeflag & SIEGEFLAG_TRAP != 0) {
      setColor(COLOR_YELLOW, backcolor, true, blink != 0);
      textAt(py + 1, px, "TRAP!");
    } else if (levelMap[x][y][z].siegeflag & SIEGEFLAG_UNIT_DAMAGED != 0) {
      setColor(COLOR_RED, backcolor, false, blink != 0);
      textAt(py + 2, px, "enemy");
    } else if (levelMap[x][y][z].special != -1) {
      setColor(COLOR_YELLOW, backcolor, true, blink != 0);
      switch (levelMap[x][y][z].special) {
        case SPECIAL_NUCLEAR_ONOFF:
          textAt(py, px, "POWER");
        case SPECIAL_LAB_COSMETICS_CAGEDANIMALS:
        case SPECIAL_LAB_GENETIC_CAGEDANIMALS:
          textAt(py, px, "CAGES");
        case SPECIAL_POLICESTATION_LOCKUP:
        case SPECIAL_COURTHOUSE_LOCKUP:
          textAt(py, px, "CELLS");
        case SPECIAL_COURTHOUSE_JURYROOM:
          textAt(py, px, "JURY!");
        case SPECIAL_PRISON_CONTROL:
        case SPECIAL_PRISON_CONTROL_LOW:
        case SPECIAL_PRISON_CONTROL_MEDIUM:
        case SPECIAL_PRISON_CONTROL_HIGH:
          textAt(py, px, "CTROL");
        case SPECIAL_INTEL_SUPERCOMPUTER:
          textAt(py, px, "INTEL");
        case SPECIAL_SWEATSHOP_EQUIPMENT:
        case SPECIAL_POLLUTER_EQUIPMENT:
          textAt(py, px, "EQUIP");
        case SPECIAL_ARMORY:
          textAt(py, px, "ARMRY");
        case SPECIAL_HOUSE_CEO:
          textAt(py, px + 1, "CEO");
        case SPECIAL_HOUSE_PHOTOS:
        case SPECIAL_CORPORATE_FILES:
          textAt(py, px, "SAFE!");
        case SPECIAL_RADIO_BROADCASTSTUDIO:
          textAt(py, px + 1, "MIC");
        case SPECIAL_NEWS_BROADCASTSTUDIO:
          textAt(py, px, "STAGE");
        case SPECIAL_APARTMENT_LANDLORD:
          textAt(py, px, "RENT?");
        case SPECIAL_SIGN_ONE:
        case SPECIAL_SIGN_TWO:
        case SPECIAL_SIGN_THREE:
          textAt(py, px, "SIGN!");
        case SPECIAL_STAIRS_UP:
          textAt(py, px + 1, "UP\u0018");
        case SPECIAL_STAIRS_DOWN:
          textAt(py, px + 1, "DN\u0019");
        case SPECIAL_RESTAURANT_TABLE:
          textAt(py, px, "TABLE");
        case SPECIAL_CAFE_COMPUTER:
          textAt(py, px + 1, "CPU");
        case SPECIAL_PARK_BENCH:
          textAt(py, px, "BENCH");
        case SPECIAL_SECURITY_METALDETECTORS:
          textAt(py, px, "METAL");
        case SPECIAL_SECURITY_CHECKPOINT:
          textAt(py, px, "GUARD");
        case SPECIAL_DISPLAY_CASE:
          textAt(py, px, "CASE");
        case SPECIAL_BANK_VAULT:
          textAt(py, px, "VAULT");
        case SPECIAL_BANK_TELLER:
          textAt(py, px, "TELER");
        case SPECIAL_BANK_MONEY:
          textAt(py, px, "MONEY");
        case SPECIAL_CCS_BOSS:
          textAt(py, px, "BOSS!");
        case SPECIAL_OVAL_OFFICE_NW:
          textAt(py, px + 3, "OV");
        case SPECIAL_OVAL_OFFICE_NE:
          textAt(py, px, "AL");
        case SPECIAL_OVAL_OFFICE_SW:
          textAt(py, px + 2, "OFF");
        case SPECIAL_OVAL_OFFICE_SE:
          textAt(py, px, "ICE");
        case SPECIAL_TV_FOUNDER_OFFICE:
          textAt(py, px, "HERO");
        case SPECIAL_TV_FOUNDER_BEDROOM:
          textAt(py, px, "BED");
        case SPECIAL_WILDERNESS_TREE:
          textAt(py, px, "TREE");
        case SPECIAL_CHURCH_ALTAR:
          textAt(py, px, "ALTAR");
        case SPECIAL_MAFIA_FILES:
          textAt(py, px, "SAFE!");
        case SPECIAL_MAFIA_DON:
          textAt(py, px, "DON!!");
        case SPECIAL_EVIL_SUPERVILLAIN:
          textAt(py, px, "EVIL!");
        case SPECIAL_EVIL_TRAP:
          textAt(py, px, "");
        case SPECIAL_CHURCH_SAFE:
          textAt(py, px, "SAFE!");
        case SPECIAL_MOVIES_SCRIPT:
          textAt(py, px, "SCRPT");
        case SPECIAL_MOVIES_LEAD:
          textAt(py, px, "LEAD!");
        case SPECIAL_MOVIES_DIRECTOR:
          textAt(py, px, "DRCTR");
        case SPECIAL_MOVIES_FUNDS:
          textAt(py, px, "FUNDS");
      }
    }
    if (levelMap[x][y][z].siegeflag & SIEGEFLAG_HEAVYUNIT != 0) {
      setColor(COLOR_RED, backcolor, true, blink != 0);
      textAt(py + 2, px, "ARMOR");
    } else if (levelMap[x][y][z].siegeflag & SIEGEFLAG_UNIT != 0) {
      setColor(COLOR_RED, backcolor, true, blink != 0);
      textAt(py + 2, px, "ENEMY");
    }
  }

  void printencounter() {
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    for (int i = 19; i <= 24; i++) {
      textAt(i, 0, "                                                     ");
    }
    int px = 1;
    int py = 19;
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists) {
        if (!encounters[e].alive) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else if (encounters[e].align == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        } else if (encounters[e].align == 1) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        }
        textAt(py, px, encounters[e].name);
      }
      px += 18;
      if (px > 37) {
        px = 1;
        py++;
      }
    }
  }

  void printchaseencounter() {
    for (int i = 19; i <= 24; i++) {
      textAt(
        i,
        0,
        "                                                                                ",
      );
    }
    if (chase.enemycar.isNotEmpty) {
      final carsy = <int>[20, 20, 20, 20];
      for (int v = 0; v < chase.enemycar.length; v++) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        textAt(19, v * 20 + 1, chase.enemycar[v].fullname(true));
      }
      for (int e = 0; e < ENCMAX; e++) {
        if (encounters[e].exists) {
          for (int v = 0; v < chase.enemycar.length; v++) {
            if (chase.enemycar[v].id() == encounters[e].carId) {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              textAt(carsy[v], v * 20 + 1, encounters[e].name);
              if (encounters[e].isDriver != 0) {
                addText("-D");
              }
              carsy[v]++;
            }
          }
        }
      }
    } else {
      printencounter();
    }
  }

  void clearCommandArea() {
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    for (int y = 9; y < 16; y++) {
      textAt(y, 0, "                                                     ");
    }
    if (mode != GAMEMODE_SITE) {
      clearMapArea(false, true);
    }
  }

  void refreshMapArea() {
    if (mode == GAMEMODE_SITE) {
      printsitemap(locx, locy, locz);
    } else {
      clearMapArea(true, false);
    }
  }

  void clearMessageArea(bool redrawmaparea) {
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    if (redrawmaparea) {
      textAt(
        16,
        0,
        "                                                                                ",
      );
      textAt(
        17,
        0,
        "                                                                                ",
      );
      refreshMapArea();
      // Must reprint chasers when no map to the right
      if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
        printchaseencounter();
      }
    } else {
      textAt(16, 0, "                                                     ");
      textAt(17, 0, "                                                     ");
    }
  }

  void clearMapArea(bool lower, bool upper) {
    if (upper) {
      mapShowing = false;
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    for (int y = 8; y < 25; y++) {
      if (!upper && y < 15) {
        continue;
      }
      if (!lower && y >= 15) {
        continue;
      }
      if (y == 8) {
        textAt(
          y,
          53,
          "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
        );
      } else {
        textAt(y, 53, "                           ");
      }
    }
  }
}
