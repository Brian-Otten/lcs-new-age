// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension BaseActionsRules on TerraSimulation {
  Future<void> burnFlag() async {
    int flagparts = 126;
    final flag = List<List<List<int>>>.generate(
      18,
      (_) => List<List<int>>.generate(
        7,
        (_) => List<int>.filled(4, 0),
        growable: false,
      ),
      growable: false,
    );
    int x = 0;
    int y = 0;
    for (y = 0; y < 7; y++) {
      if (y < 6) {
        for (x = 0; x < 18; x++) {
          if (x < 9 && y < 4) {
            switch (y) {
              case 0:
                flag[x][y][0] = x.remainder(2) != 0 ? 46 : 58;
              case 3:
                flag[x][y][0] = 220;
              default:
                flag[x][y][0] = 58;
            }
            flag[x][y][2] = COLOR_BLUE;
          } else {
            flag[x][y][0] = 220;
            flag[x][y][2] = COLOR_RED;
          }
          flag[x][y][1] = COLOR_WHITE;
          flag[x][y][3] = 1;
        }
      } else {
        for (x = 0; x < 18; x++) {
          flag[x][y][0] = 223;
          flag[x][y][1] = COLOR_RED;
          flag[x][y][2] = COLOR_BLACK;
          flag[x][y][3] = 0;
        }
      }
    }
    x = rng.draw(18);
    y = rng.draw(7);
    flag[x][y][0] = 178;
    flag[x][y][1] = COLOR_YELLOW;
    flag[x][y][2] = COLOR_BLACK;
    flag[x][y][3] = 1;
    bool first = true;
    while (flagparts > 0) {
      if (!first) {
        for (x = 0; x < 18; x++) {
          for (y = 0; y < 7; y++) {
            if (flag[x][y][0] == 179) {
              flag[x][y][0] = 178;
            } else if (flag[x][y][0] == 178) {
              flag[x][y][0] = 177;
              flag[x][y][1] = COLOR_RED;
              flag[x][y][2] = COLOR_BLACK;
              flag[x][y][3] = 0;
            } else if (flag[x][y][0] == 177) {
              flag[x][y][0] = 176;
              flag[x][y][1] = COLOR_BLACK;
              flag[x][y][2] = COLOR_BLACK;
              flag[x][y][3] = 1;
            } else if (flag[x][y][0] == 176) {
              flagparts--;
              flag[x][y][0] = Key.space;
              flag[x][y][1] = COLOR_BLACK;
              flag[x][y][2] = COLOR_BLACK;
              flag[x][y][3] = 0;
            }
          }
        }
      } else {
        first = false;
      }
      for (x = 0; x < 18; x++) {
        for (y = 0; y < 7; y++) {
          setColor(flag[x][y][1], flag[x][y][2], flag[x][y][3] != 0, false);
          charAt(y + 10, x + 31, flag[x][y][0]);
        }
      }
      await pauseMs(10);
      bool gotnew = false;
      while (!gotnew && flagparts > 3) {
        x = rng.draw(18);
        y = rng.draw(7);
        bool conf = false;
        if (flag[x][y][0] == 58 ||
            flag[x][y][0] == 46 ||
            flag[x][y][0] == 223 ||
            flag[x][y][0] == 220) {
          if (x > 0) {
            if (flag[x - 1][y][0] != 58 &&
                flag[x - 1][y][0] != 46 &&
                flag[x - 1][y][0] != 223 &&
                flag[x - 1][y][0] != 220) {
              conf = true;
            }
          }
          if (x < 17) {
            if (flag[x + 1][y][0] != 58 &&
                flag[x + 1][y][0] != 46 &&
                flag[x + 1][y][0] != 223 &&
                flag[x + 1][y][0] != 220) {
              conf = true;
            }
          }
          if (y > 0) {
            if (flag[x][y - 1][0] != 58 &&
                flag[x][y - 1][0] != 46 &&
                flag[x][y - 1][0] != 223 &&
                flag[x][y - 1][0] != 220) {
              conf = true;
            }
          }
          if (y < 6) {
            if (flag[x][y + 1][0] != 58 &&
                flag[x][y + 1][0] != 46 &&
                flag[x][y + 1][0] != 223 &&
                flag[x][y + 1][0] != 220) {
              conf = true;
            }
          }
          if (conf) {
            flag[x][y][0] = 179;
            flag[x][y][1] = COLOR_YELLOW;
            flag[x][y][2] = COLOR_BLACK;
            flag[x][y][3] = 1;
            gotnew = true;
          }
        }
      }
    }
  }

  Future<void> getSlogan() async {
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    textAt(16, 0, "What is your new slogan?");
    textAt(
      17,
      0,
      "                                                                                          ",
    );
    await enterName(17, 0, slogan, SLOGAN_LEN, "We need a slogan!");
  }

  Future<void> orderParty() async {
    partyStatus = -1;
    final partysize = squadSize(activeSquad);
    if (partysize <= 1) {
      return;
    }
    while (true) {
      printParty();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(8, 26, "Choose squad member to move");
      final oldPos = await getKey();
      if (oldPos < Key.num1 || oldPos > partysize + Key.num1 - 1) {
        return;
      }
      makeDelimiter(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      String str = "Choose squad member to replace ";
      str += activeSquad!.squad[oldPos - Key.num1]!.name.toString();
      str += " in Spot ";
      str += String.fromCharCode(oldPos);
      int x = 39 - (str.length - 1 >> 1);
      if (x < 0) {
        x = 0;
      }
      textAt(8, x, str);
      final newPos = await getKey();
      if (newPos < Key.num1 || newPos > partysize + Key.num1 - 1) {
        return;
      }
      swapAt(activeSquad!.squad, oldPos - Key.num1, newPos - Key.num1);
    }
  }

  Future<void> stopEvil() async {
    int l = 0;
    int p = 0;
    if (activeSquad == null) {
      return;
    }
    bool havecar = false;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.prefCarid != -1) {
          havecar = true;
          break;
        }
      }
    }
    final Location squadLocation = locations[activeSquad!.squad[0]!.location];
    int page = 0;
    int loc = -1;
    // Start at the city level, rather than the absolute top
    if (multipleCityMode) {
      for (l = 0; l < locations.length; l++) {
        if (locations[l].type == squadLocation.city) {
          loc = l;
          break;
        }
      }
    }
    final temploc = <int>[];
    // Determine cost of tickets for travel
    final ticketprice = 100 * squadSize(activeSquad);
    while (true) {
      music.play(MUSIC_STOPEVIL);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(0, 0, "Where will the Squad go?");
      printParty();
      if (loc != -1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(8, 0, locations[loc].getName(-1, true));
      }
      temploc.clear();
      for (l = 0; l < locations.length; l++) {
        if (locations[l].parent == loc &&
            locations[l].lcsRenting() &&
            !locations[l].hidden) {
          temploc.add(l);
        }
      }
      for (l = 0; l < locations.length; l++) {
        if (locations[l].parent == loc &&
            locations[l].renting == RENTING_CCS &&
            !locations[l].hidden) {
          temploc.add(l);
        }
      }
      for (l = 0; l < locations.length; l++) {
        if (locations[l].parent == loc &&
            locations[l].renting == RENTING_NOCONTROL &&
            !locations[l].hidden) {
          temploc.add(l);
        }
      }
      for (l = 0; l < locations.length; l++) {
        if (locations[l].parent == loc &&
            locations[l].renting == RENTING_TERRAVITAE &&
            !locations[l].hidden &&
            !locations[l].lcsRenting()) {
          temploc.add(l);
        }
      }
      final showTravel =
          multipleCityMode &&
          loc != -1 &&
          locations[loc].type == locations[loc].city;
      if (showTravel) temploc.add(-1);
      int y = 10;
      for (p = page * 11; p < temploc.length && p < page * 11 + 11; p++) {
        if (temploc[p] == -1) {
          break;
        }
        final Location thisLocation = locations[temploc[p]];
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        charAt(y, 0, (y - 10 + upperA).toSigned(8));
        addText(" - ");
        addText(thisLocation.getName(0, false));
        if (thisLocation.closed == 0 &&
            (havecar ||
                thisLocation.area == squadLocation.area &&
                    thisLocation.city == squadLocation.city) &&
            (thisLocation.type != SITE_TRAVEL ||
                ledger.getFunds() >= ticketprice)) {
          markChoice(y, 0, math.min(50, screen.x), Key.a + p % 11);
        }
        bool showSafehouseInfo = false;
        if (thisLocation == squadLocation) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText(" (Current Location)");
          showSafehouseInfo = true;
        } else if (thisLocation.lcsRenting()) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText(" (Safe House)");
          showSafehouseInfo = true;
        } else if (thisLocation.renting == RENTING_CCS) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText(" (Enemy Safe House)");
        } else if (thisLocation.closed != 0) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText(" (Closed Down)");
        } else if (thisLocation.highsecurity != 0) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          addText(" (High Security)");
        } else if (multipleCityMode &&
            thisLocation.type == squadLocation.city) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText(" (Current Location)");
        } else if (thisLocation.area != squadLocation.area && !havecar) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText(" (Need Car)");
        } else if (thisLocation.type == SITE_TRAVEL) {
          if (ledger.getFunds() < ticketprice) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          }
          addText(" (\$$ticketprice)");
        }
        if (thisLocation.siege.siege > 0) {
          setColor(COLOR_RED, COLOR_BLACK, false, false);
          addText(" (Under Siege)");
        }
        if (showSafehouseInfo) {
          thisLocation.updateHeatProtection();
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          textAt(y, 54, "Heat: ");
          if (thisLocation.heat > thisLocation.heatProtection) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
          addText(thisLocation.heat);
          addText("%");
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(y, 66);
          addText("Secrecy: ");
          if (thisLocation.heat > thisLocation.heatProtection) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
          addText(thisLocation.heatProtection);
          addText("%");
        }
        if (multipleCityMode && thisLocation.city == thisLocation.type) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          textAt(y, 50, thisLocation.cityDescription());
        }
        y++;
      }
      if (showTravel &&
          p < temploc.length &&
          temploc[p] == -1 &&
          p < (page + 1) * 11) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        charAt(y + 1, 0, (y - 10 + upperA).toSigned(8));
        addText(" - Travel to a Different City");
        if (havecar && ledger.getFunds() >= ticketprice) {
          markChoice(y + 1, 0, screen.x, Key.a + p % 11);
        }
        if (!havecar) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText(" (Need Car)");
        } else {
          if (ledger.getFunds() < ticketprice) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          }
          addText(" (\$$ticketprice)");
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      // PAGE UP
      if (page > 0) {
        move(23, 1);
        addPrevPageStr();
      }
      // PAGE DOWN
      if ((page + 1) * 11 < temploc.length) {
        move(23, 60);
        addNextPageStr();
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(24, 1);
      if (loc == -1 ||
          multipleCityMode && locations[loc].type == squadLocation.city) {
        addText("Enter - The squad is not yet Liberal enough.");
      } else {
        addText("Enter - Back one step.");
      }
      markChoice(24, 1, screen.x - 1, ENTER);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 11 < temploc.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.k) {
        final sq = page * 11 + c - Key.a;
        if (sq < temploc.length && sq >= 0) {
          final oldloc = loc;
          final destination = temploc[sq];
          if ((destination == -1 ||
                  locations[destination].type == SITE_TRAVEL) &&
              ledger.getFunds() < ticketprice) {
            continue;
          }
          loc = destination;
          if ((loc == -1 ||
                  multipleCityMode &&
                      locations[loc].city != squadLocation.city) &&
              !havecar) {
            loc = oldloc;
            continue;
          }
          int subcount = 0;
          for (l = 0; l < locations.length; l++) {
            if (locations[l].parent == loc) {
              subcount++;
            }
          }
          if (loc != -1 && subcount == 0 ||
              multipleCityMode &&
                  loc >= 0 &&
                  locations[loc].city != squadLocation.city) {
            if (locations[loc].closed == 0 &&
                (locations[loc].area == squadLocation.area &&
                        locations[loc].city == squadLocation.city ||
                    havecar)) {
              activeSquad!.activity.type = ACTIVITY_VISIT;
              activeSquad!.activity.arg = loc;
              return;
            } else {
              loc = oldloc;
            }
          }
          if (loc != oldloc) page = 0;
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        if (loc != -1 &&
            (locations[loc].city != locations[loc].type ||
                locations[loc].city != squadLocation.city)) {
          loc = locations[loc].parent;
          page = 0;
        } else {
          activeSquad!.activity.type = ACTIVITY_NONE;
          break;
        }
      }
    }
  }

  Future<void> investLocation() async {
    final loc = selectedSiege;
    while (true) {
      erase();
      locationHeader();
      printLocation(loc);
      final site = locations[loc];
      final offers = <int, (int, int)>{};
      void offer(int row, int key, int price, int upgrade, String label) {
        if (site.compoundWalls & upgrade != 0) return;
        final affordable = ledger.getFunds() >= price;
        if (affordable) offers[key] = (price, upgrade);
        setColor(
          affordable ? COLOR_WHITE : COLOR_BLACK,
          COLOR_BLACK,
          !affordable,
          false,
        );
        final amount = price >= 10000 ? "${price ~/ 1000},000" : "$price";
        textAt(row, 1, "$label (\$$amount)");
        if (affordable) markChoice(row, 1, screen.x - 1, key);
      }

      if (site.canBeFortified()) {
        offer(8, Key.w, 2000, COMPOUND_BASIC, switch (site.type) {
          SITE_OUTDOOR_BUNKER => "W - Repair the Bunker Fortifications",
          SITE_RESIDENTIAL_BOMBSHELTER =>
            "W - Fortify the Bomb Shelter Entrances",
          _ => "W - Fortify the Compound for a Siege",
        });
      }
      offer(
        9,
        Key.c,
        2000,
        COMPOUND_CAMERAS,
        "C - Place Security Cameras around the Compound",
      );
      if (site.canBeTrapped()) {
        offer(
          10,
          Key.b,
          3000,
          COMPOUND_TRAPS,
          "B - Place Booby Traps throughout the Compound",
        );
      }
      if (site.canInstallTanktraps()) {
        offer(
          11,
          Key.t,
          3000,
          COMPOUND_TANKTRAPS,
          "T - Ring the Compound with Tank Traps",
        );
      }
      offer(
        12,
        Key.g,
        3000,
        COMPOUND_GENERATOR,
        "G - Buy a Generator for emergency electricity",
      );
      if (laws[LAW_GUNCONTROL] == ALIGN_ARCHCONSERVATIVE) {
        offer(
          13,
          Key.a,
          35000,
          COMPOUND_AAGUN,
          "A - Install a perfectly legal Anti-Aircraft gun on the roof",
        );
      } else {
        offer(
          13,
          Key.a,
          200000,
          COMPOUND_AAGUN,
          "A - Install and conceal an illegal Anti-Aircraft gun on the roof",
        );
      }
      offer(
        14,
        Key.p,
        3000,
        COMPOUND_PRINTINGPRESS,
        "P - Buy a Printing Press to start your own newspaper",
      );
      if (site.canHaveBusinessfront()) {
        offer(
          15,
          Key.f,
          3000,
          0,
          "F - Setup a Business Front to ward off suspicion",
        );
      }
      offer(16, Key.r, 150, 0, "R - Stockpile 20 daily rations of food");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      doneChoice(17, 1);
      final c = await getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      final purchase = offers[c];
      if (purchase == null) continue;
      ledger.subtractFunds(purchase.$1, EXPENSE_COMPOUND);
      site.compoundWalls |= purchase.$2;
      if (c == Key.r) site.compoundStores += 20;
      if (c == Key.f) {
        do {
          locations[loc].frontBusiness = rng.draw(BUSINESSFRONTNUM);
          lastName(locations[loc].frontName, true);
          locations[loc].frontName.append(" ");
          switch (locations[loc].frontBusiness) {
            case BUSINESSFRONT_INSURANCE:
              switch (rng.draw(7)) {
                case 0:
                  locations[loc].frontName.append("Auto");
                  locations[loc].frontShortname.setText("Auto");
                case 1:
                  locations[loc].frontName.append("Life");
                  locations[loc].frontShortname.setText("Life");
                case 2:
                  locations[loc].frontName.append("Health");
                  locations[loc].frontShortname.setText("Health");
                case 3:
                  locations[loc].frontName.append("Home");
                  locations[loc].frontShortname.setText("Home");
                case 4:
                  locations[loc].frontName.append("Boat");
                  locations[loc].frontShortname.setText("Boat");
                case 5:
                  locations[loc].frontName.append("Fire");
                  locations[loc].frontShortname.setText("Fire");
                case 6:
                  locations[loc].frontName.append("Flood");
                  locations[loc].frontShortname.setText("Flood");
              }
              locations[loc].frontName.append(" Insurance");
              locations[loc].frontShortname.append(" Ins.");
            case BUSINESSFRONT_TEMPAGENCY:
              switch (rng.draw(7)) {
                case 0:
                  locations[loc].frontName.append("Temp Agency");
                  locations[loc].frontShortname.setText("Agency");
                case 1:
                  locations[loc].frontName.append("Manpower, LLC");
                  locations[loc].frontShortname.setText("Manpower");
                case 2:
                  locations[loc].frontName.append("Staffing, Inc");
                  locations[loc].frontShortname.setText("Staff");
                case 3:
                  locations[loc].frontName.append("Labor Ready");
                  locations[loc].frontShortname.setText("Labor");
                case 4:
                  locations[loc].frontName.append("Employment");
                  locations[loc].frontShortname.setText("Employ");
                case 5:
                  locations[loc].frontName.append("Services");
                  locations[loc].frontShortname.setText("Services");
                case 6:
                  locations[loc].frontName.append("Solutions");
                  locations[loc].frontShortname.setText("Solutns");
              }
            case BUSINESSFRONT_RESTAURANT:
              switch (rng.draw(7)) {
                case 0:
                  locations[loc].frontName.append("Fried Chicken");
                  locations[loc].frontShortname.setText("Chicken");
                case 1:
                  locations[loc].frontName.append("Hamburgers");
                  locations[loc].frontShortname.setText("Burgers");
                case 2:
                  locations[loc].frontName.append("Steakhouse");
                  locations[loc].frontShortname.setText("Steak");
                case 3:
                  locations[loc].frontName.append("Wok Buffet");
                  locations[loc].frontShortname.setText("Wok");
                case 4:
                  locations[loc].frontName.append("Thai Cuisine");
                  locations[loc].frontShortname.setText("Thai");
                case 5:
                  locations[loc].frontName.append("Pizzeria");
                  locations[loc].frontShortname.setText("Pizza");
                case 6:
                  locations[loc].frontName.append("Fine Dining");
                  locations[loc].frontShortname.setText("Diner");
              }
            case BUSINESSFRONT_MISCELLANEOUS:
              switch (rng.draw(7)) {
                case 0:
                  locations[loc].frontName.append("Real Estate");
                  locations[loc].frontShortname.setText("Realty");
                case 1:
                  locations[loc].frontName.append("Imported Goods");
                  locations[loc].frontShortname.setText("Import");
                case 2:
                  locations[loc].frontName.append("Waste Disposal");
                  locations[loc].frontShortname.setText("Disposal");
                case 3:
                  locations[loc].frontName.append("Liquor Shop");
                  locations[loc].frontShortname.setText("Liquor");
                case 4:
                  locations[loc].frontName.append("Antiques");
                  locations[loc].frontShortname.setText("Antique");
                case 5:
                  locations[loc].frontName.append("Repair, Inc");
                  locations[loc].frontShortname.setText("Repair");
                case 6:
                  locations[loc].frontName.append("Pet Store");
                  locations[loc].frontShortname.setText("Pets");
              }
          }
        } while (locations[loc].duplicatelocation());
      }
    }
  }

  Future<void> setVehicles() async {
    int l = 0;
    if (activeSquad == null) {
      return;
    }
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(0, 0, "Choosing the Right Liberal Vehicle");
      printParty();
      int x = 1;
      int y = 10;
      final str = FixedText(200);
      final assignedHere = {
        for (final member in activeSquad!.squad)
          if (member != null && member.alive) member.prefCarid,
      };
      final assignedElsewhere = {
        for (final member in pool)
          if (member.alive &&
              member.squadId != -1 &&
              member.squadId != activeSquad!.id)
            member.prefCarid,
      };
      for (l = page * 18; l < vehicles.length && l < page * 18 + 18; l++) {
        final thisSquad = assignedHere.contains(vehicles[l].id());
        final anotherSquad = assignedElsewhere.contains(vehicles[l].id());
        if (thisSquad && anotherSquad) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else if (anotherSquad) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else if (thisSquad) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        str[0] = (l - page * 18 + upperA).toSigned(8);
        str[1] = 0;
        str.append(" - ");
        str.append(vehicles[l].fullname(true));
        textAt(y, x, str);
        markChoice(y, x, 1, upperA + l % 18);
        markChoice(y, x + 4, math.min(22, str.length - 4), Key.a + l % 18);
        x += 26;
        if (x > 53) {
          x = 1;
          y++;
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      // PAGE UP
      if (page > 0) {
        move(17, 1);
        addPrevPageStr();
      }
      // PAGE DOWN
      if ((page + 1) * 18 < vehicles.length) {
        move(17, 53);
        addNextPageStr();
      }
      textAt(
        18,
        1,
        "Press a letter or click a vehicle name to assign passengers.",
      );
      textAt(19, 1, "Capitalize or click its letter to designate a driver.");
      textAt(
        20,
        1,
        "Press a number to remove that squad member from a vehicle.",
      );
      textAt(
        21,
        1,
        "Note:  Vehicles in yellow have already been selected by another squad",
      );
      textAt(
        22,
        1,
        "       Vehicles in red have been selected by both this squad and another",
      );
      textAt(
        23,
        1,
        "       These cars may be used by both squads but not on the same day.",
      );
      doneChoice(24, 1);
      markPartyChoices();
      final c = await getKeyCaseSensitive();
      if (c >= upperA && c <= upperR) {
        final slot = c - upperA + page * 18;
        if (slot >= 0 && slot < vehicles.length) {
          bool choice = true;
          if (activeSquad!.squad[0] != null) {
            choice = false;
            for (int c = 1; c < 6; c++) {
              if (activeSquad!.squad[c] != null) {
                choice = true;
                break;
              }
            }
          }
          int c = Key.num1;
          if (choice) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            textAt(8, 20, "Choose a Liberal squad member to drive it.");
            markPartyChoices();
            c = await getKey();
          }
          if (c >= Key.num1 && c <= Key.num6) {
            if (activeSquad!.squad[c - Key.num1] != null) {
              activeSquad!.squad[c - Key.num1]!.prefCarid = vehicles[slot].id();
              if (activeSquad!.squad[c - Key.num1]!.canWalk()) {
                activeSquad!.squad[c - Key.num1]!.prefIsDriver = 1;
              } else {
                activeSquad!.squad[c - Key.num1]!.prefIsDriver = 0;
              }
            }
          }
        }
      }
      if (c >= Key.a && c <= Key.r) {
        final slot = c - Key.a + page * 18;
        if (slot >= 0 && slot < vehicles.length) {
          bool choice = true;
          if (activeSquad!.squad[0] != null) {
            choice = false;
            for (int c = 1; c < 6; c++) {
              if (activeSquad!.squad[c] != null) {
                choice = true;
                break;
              }
            }
          }
          int c = Key.num1;
          if (choice) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            textAt(8, 20, "Choose a Liberal squad member to be a passenger.");
            markPartyChoices();
            c = await getKey();
          }
          if (c >= Key.num1 && c <= Key.num6) {
            if (activeSquad!.squad[c - Key.num1] != null) {
              activeSquad!.squad[c - Key.num1]!.prefCarid = vehicles[slot].id();
              activeSquad!.squad[c - Key.num1]!.prefIsDriver = 0;
            }
          }
        }
      }
      // SAV - adding way to remove people from vehicles.
      if (c >= Key.num1 && c <= Key.num6) {
        // 1. Is there someone there?
        if (activeSquad!.squad[c - Key.num1] != null) {
          // 2. Are they in a vehicle? Someday we'll want to enforce car capacity
          final vin = activeSquad!.squad[c - Key.num1]!.prefCarid;
          if (vin > -1) {
            activeSquad!.squad[c - Key.num1]!.prefCarid = -1;
            activeSquad!.squad[c - Key.num1]!.prefIsDriver = 0;
          }
        }
      }
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 18 < vehicles.length) {
        page++;
      }
      if (c == Key.x ||
          c == upperX ||
          c == ENTER ||
          c == ESC ||
          c == SPACEBAR) {
        return;
      }
    }
  }
}
