// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonEquipmentRules on TerraSimulation {
  Future<int> promptAmount(int min, int max) async {
    printParty();
    move(8, 15);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addText("     How many?          ");
    final str = FixedText(100);
    await enterName(8, 30, str, 100, max.toString());
    int amount = parseInt(str.toString());
    amount = amount < min ? min : amount;
    amount = amount > max ? max : amount;
    return amount;
  }

  Future<void> equip(List<Item> loot, int loc) async {
    if (activeSquad == null) {
      return;
    }
    consolidateLoot(loot);
    if (loc != -1) {
      consolidateLoot(locations[loc].loot);
    }
    int page = 0;
    String? errmsg;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      addText("Equip the Squad");
      printParty();
      if (errmsg != null) {
        move(8, 20);
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        addText(errmsg);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        errmsg = null;
      }
      int x = 1;
      int y = 10;
      final str = FixedText(200);
      for (int l = page * 18; l < loot.length && l < page * 18 + 18; l++) {
        String s = loot[l].equipTitle();
        if (loot[l].getNumber() > 1) {
          s += " x${loot[l].getNumber()}";
        }
        str[0] = (l - page * 18 + upperA).toSigned(8);
        str[1] = 0;
        str.append(" - ");
        str.append(s);
        move(y, x);
        addText(str);
        x += 26;
        if (x > 53) {
          x = 1;
          y++;
        }
      }
      // PAGE UP
      if (page > 0) {
        move(17, 1);
        addPrevPageStr();
      }
      // PAGE DOWN
      if ((page + 1) * 18 < loot.length) {
        move(17, 53);
        addNextPageStr();
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(19, 1);
      addText("Press a letter to equip a Liberal item");
      move(20, 1);
      addText("Press a number to drop that Squad member's Conservative weapon");
      move(21, 1);
      addText("S - Liberally Strip a Squad member");
      move(22, 1);
      addText("Cursors - Increase or decrease ammo allocation");
      if (loc != -1) {
        if (locations[loc].loot.isNotEmpty) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(23, 1);
        addText("Y - Get things from ");
        addText(locations[loc].getName(1, false));
        if (loot.isNotEmpty) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(23, 40);
        addText("Z - Stash things at ");
        addText(locations[loc].getName(1, false));
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(24, 1);
      addText("Enter - Done");
      final command = await getKey();
      final c = command;
      final increaseammo = command == KEY_UP;
      final decreaseammo = command == KEY_DOWN;
      if (command >= Key.a && command <= Key.r ||
          increaseammo ||
          decreaseammo) {
        int slot = command - Key.a + page * 18;
        if (increaseammo || decreaseammo) {
          slot = -999;
        } else {
          if (slot < 0 || slot >= loot.length) {
            continue;
          } else if (!loot[slot].isWeapon() &&
              !loot[slot].isArmor() &&
              !loot[slot].isClip()) {
            errmsg = "You can't equip that.";
            continue;
          }
        }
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
          move(8, 20);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          if (increaseammo) {
            addText("Choose a Liberal squad member to receive a clip.");
          } else if (decreaseammo) {
            addText("Choose a Liberal squad member to drop a clip.");
          } else {
            addText("Choose a Liberal squad member to receive it.");
          }
          c = await getKey();
        }
        if (c >= Key.num1 && c <= Key.num6) {
          final Creature? squaddie = activeSquad!.squad[c - Key.num1];
          if (squaddie != null) {
            if (decreaseammo) {
              if (squaddie.clips.isNotEmpty) {
                loot.add(squaddie.clips.last.split(1)!);
                if (squaddie.clips.last.empty()) {
                  squaddie.clips.removeLast();
                }
              } else if (!squaddie.getWeapon().usesAmmo()) {
                errmsg = "No ammo to drop!";
                continue;
              } else {
                errmsg = "No spare clips!";
                continue;
              }
              consolidateLoot(loot);
              continue;
            }
            if (increaseammo) {
              if (!squaddie.getWeapon().usesAmmo()) {
                errmsg = "No ammo required!";
                continue;
              }
              slot = -1;
              for (int sl = 0; sl < loot.length; sl++) {
                if (loot[sl].isClip() &&
                    squaddie.getWeapon().acceptsItem(loot[sl])) {
                  slot = sl;
                  break;
                } else if (loot[sl].isWeapon() &&
                    loot[sl].isSameType(squaddie.getWeapon())) {
                  final Weapon? w = loot[sl] as Weapon?;
                  if (w!.isThrowable()) {
                    slot = sl;
                    break;
                  }
                }
              }
              if (slot == -1) {
                errmsg = "No ammo available!";
                continue;
              }
            }
            int armok = 2;
            if (squaddie.wound[BODYPART_ARM_RIGHT] & WOUND_NASTYOFF != 0 ||
                squaddie.wound[BODYPART_ARM_RIGHT] & WOUND_CLEANOFF != 0) {
              armok--;
            }
            if (squaddie.wound[BODYPART_ARM_LEFT] & WOUND_NASTYOFF != 0 ||
                squaddie.wound[BODYPART_ARM_LEFT] & WOUND_CLEANOFF != 0) {
              armok--;
            }
            if (squaddie.special[SPECIALWOUND_NECK] != 1) {
              armok = 0;
            }
            if (squaddie.special[SPECIALWOUND_UPPERSPINE] != 1) {
              armok = 0;
            }
            if (loot[slot].isWeapon() && armok != 0) {
              final Weapon? w = loot[slot] as Weapon?;
              squaddie.giveWeapon(w!, loot);
              if (loot[slot].empty()) {
                removeEntry(loot, slot);
              }
              if (page * 18 >= loot.length && page != 0) {
                page--;
              }
            } else if (loot[slot].isArmor()) {
              final Armor? a = loot[slot] as Armor?;
              squaddie.giveArmor(a!, loot);
              if (loot[slot].empty()) {
                removeEntry(loot, slot);
              }
              if (page * 18 >= loot.length && page != 0) {
                page--;
              }
            } else if (loot[slot].isClip() && armok != 0) {
              final space = 9 - squaddie.countClips();
              if (!squaddie.getWeapon().usesAmmo()) {
                errmsg = "Can't carry ammo without a gun.";
                continue;
              } else if (!squaddie.getWeapon().acceptsItem(loot[slot])) {
                errmsg = "That ammo doesn't fit.";
                continue;
              } else if (space < 1) {
                errmsg = "Can't carry any more ammo.";
                continue;
              } else {
                int amount = 1;
                if (loot[slot].getNumber() > 1 && !increaseammo) {
                  amount = await promptAmount(
                    0,
                    loot[slot].getNumber() > space
                        ? space
                        : loot[slot].getNumber(),
                  );
                }
                squaddie.takeClipsFromItem(loot[slot], amount);
                if (loot[slot].empty()) {
                  removeEntry(loot, slot);
                }
                if (page * 18 >= loot.length && page != 0) {
                  page--;
                }
              }
            }
            consolidateLoot(loot);
          }
        }
      }
      if (command == Key.s) {
        bool choice = true;
        if (activeSquad!.squad[0] != null) {
          choice = false;
          for (int command = 1; command < 6; command++) {
            if (activeSquad!.squad[command] != null) {
              choice = true;
              break;
            }
          }
        }
        int c = Key.num1;
        if (choice) {
          move(8, 20);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText("Choose a Liberal squad member to strip down.");
          c = await getKey();
        }
        if (c >= Key.num1 && c <= Key.num6) {
          if (activeSquad!.squad[c - Key.num1] != null) {
            activeSquad!.squad[c - Key.num1]!.strip(loot);
            consolidateLoot(loot);
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return;
      }
      if (loc != -1) {
        if (c == Key.y && locations[loc].loot.isNotEmpty) {
          await moveLoot(loot, locations[loc].loot);
        }
        if (c == Key.z && loot.isNotEmpty) {
          await moveLoot(locations[loc].loot, loot);
        }
      }
      if (c >= Key.num1 && c <= Key.num6) {
        final p = c - Key.num1;
        if (activeSquad!.squad[p] != null) {
          activeSquad!.squad[p]!.dropWeaponsAndClips(loot);
          consolidateLoot(loot);
        }
      }
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 18 < loot.length) {
        page++;
      }
    }
  }

  Future<void> moveLoot(List<Item> dest, List<Item> source) async {
    int page = 0;
    final selected = List<int>.filled(source.length, 0, growable: true);
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      addText("Select Objects");
      printParty();
      int x = 1;
      int y = 10;
      final str = FixedText(200);
      for (int l = page * 18; l < source.length && l < page * 18 + 18; l++) {
        if (selected[l] != 0) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        String s = source[l].equipTitle();
        if (source[l].getNumber() > 1) {
          s += " ";
          if (selected[l] > 0) {
            s += "${selected[l]}/";
          } else {
            s += "x";
          }
          s += source[l].getNumber().toString();
        }
        str[0] = (l - page * 18 + upperA).toSigned(8);
        str[1] = 0;
        str.append(" - ");
        str.append(s);
        move(y, x);
        addText(str);
        x += 26;
        if (x > 53) {
          x = 1;
          y++;
        }
      }
      // PAGE UP
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (page > 0) {
        move(17, 1);
        addPrevPageStr();
      }
      // PAGE DOWN
      if ((page + 1) * 18 < source.length) {
        move(17, 53);
        addNextPageStr();
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(23, 1);
      addText("Press a letter to select an item.");
      move(24, 1);
      addText("Enter - Done");
      final c = await getKey();
      if (c >= Key.a && c <= Key.r) {
        final slot = c - Key.a + page * 18;
        if (slot >= 0 && slot < source.length) {
          if (selected[slot] != 0) {
            selected[slot] = 0;
          } else if (source[slot].getNumber() > 1) {
            selected[slot] = await promptAmount(0, source[slot].getNumber());
          } else {
            selected[slot] = 1;
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 18 < source.length) {
        page++;
      }
    }
    for (int l = source.length - 1; l >= 0; l--) {
      if (selected[l] > 0) {
        if (source[l].getNumber() <= selected[l]) {
          dest.add(source[l]);
          source.removeAt(l);
        } else {
          final Item? newit = source[l].split(selected[l]);
          dest.add(newit!);
        }
      }
    }
    // Avoid stuff jumping around the next time you equip.
    consolidateLoot(dest);
  }

  Future<void> equipmentBaseAssign() async {
    int p = 0;
    int l = 0;
    int pageLoot = 0;
    int pageLoc = 0;
    int selectedbase = 0;
    bool sortbytype = false;
    final temploot = <Item>[];
    final temploot2 = <Item, Location>{};
    for (l = 0; l < locations.length; l++) {
      for (int l2 = 0; l2 < locations[l].loot.length; l2++) {
        if (locations[l].siege.siege == 0) {
          temploot.add(locations[l].loot[l2]);
          temploot2[locations[l].loot[l2]] = locations[l];
        }
      }
    }
    if (temploot.isEmpty) {
      return;
    }
    final temploc = <int>[];
    for (l = 0; l < locations.length; l++) {
      if (locations[l].lcsRenting() && locations[l].siege.siege == 0) {
        temploc.add(l);
      }
    }
    if (temploc.isEmpty) {
      return;
    }
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      addText("Moving Equipment");
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4ITEM\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4CURRENT LOCATION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 51);
      addText("NEW LOCATION");
      int y = 2;
      for (
        p = pageLoot * 19;
        p < temploot.length && p < pageLoot * 19 + 19;
        p++, y++
      ) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temploot[p].equipTitle());
        textAt(y, 25, temploot2[temploot[p]]!.getName(1, true));
      }
      y = 2;
      for (
        p = pageLoc * 9;
        p < temploc.length && p < pageLoc * 9 + 9;
        p++, y++
      ) {
        if (p == selectedbase) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(y, 51);
        addChar((y + Key.num1 - 2).toSigned(8));
        addText(" - ");
        addText(locations[temploc[p]].getName(1, true));
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText(
        "Press a Letter to assign a base.  Press a Number to select a base.",
      );
      move(23, 0);
      if (sortbytype) {
        addText("T to sort by location.");
      } else {
        addText("T to sort by type.");
      }
      addText("  Shift and a Number will move ALL items!");
      move(24, 0);
      if (temploc.length > 9) {
        addText(",. to view other base pages.");
        move(24, 34);
      }
      if (temploot.length > 19) {
        addPageStr();
      }
      final c = await getKey();
      // PAGE UP (items)
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && pageLoot > 0) {
        pageLoot--;
      }
      // PAGE DOWN (items)
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (pageLoot + 1) * 19 < temploot.length) {
        pageLoot++;
      }
      // PAGE UP (locations)
      if (c == 44 && pageLoc > 0) {
        pageLoc--;
      }
      // PAGE DOWN (locations)
      if (c == 46 && (pageLoc + 1) * 9 < temploc.length) {
        pageLoc++;
      }
      // Toggle sorting method
      if (c == Key.t) {
        sortbytype = !sortbytype;
        if (sortbytype) {
          sortByRule(temploot, Item.sortCompare);
        } else {
          temploot.clear();
          for (l = 0; l < locations.length; l++) {
            for (int l2 = 0; l2 < locations[l].loot.length; l2++) {
              if (locations[l].siege.siege == 0) {
                temploot.add(locations[l].loot[l2]);
              }
            }
          }
        }
      }
      if (c >= Key.a && c <= Key.s) {
        final p = pageLoot * 19 + c - Key.a;
        if (p < temploot.length) {
          // Search through the old base's stuff for this item
          for (int l2 = 0; l2 < temploot2[temploot[p]]!.loot.length; l2++) {
            // Remove it from that inventory and move it to the new one
            if (temploot2[temploot[p]]!.loot[l2] == temploot[p]) {
              temploot2[temploot[p]]!.loot.removeAt(l2);
              locations[temploc[selectedbase]].loot.add(temploot[p]);
              temploot2[temploot[p]] = locations[temploc[selectedbase]];
            }
          }
        }
      }
      if (c >= Key.num1 && c <= Key.num9) {
        final p = pageLoc * 9 + c - Key.num1;
        if (p < temploc.length) {
          selectedbase = p;
        }
      }
      // Check if the player wants to move all items to a new location,
      // using Shift + a number key.
      final upnums = FixedText.fromString("!@#\$%^&*(");
      for (int upnumi = 0; upnumi < upnums.length; upnumi++) {
        if (c == upnums[upnumi]) {
          // Set base location
          final basechoice = pageLoc * 9 + upnumi;
          if (basechoice < temploc.length) {
            selectedbase = basechoice;
            // Search through the old base's stuff for this item
            for (int p = 0; p < temploot.length; p++) {
              // Search through the old base's stuff for this item
              for (int l2 = 0; l2 < temploot2[temploot[p]]!.loot.length; l2++) {
                // Remove it from that inventory and move it to the new one
                if (temploot2[temploot[p]]!.loot[l2] == temploot[p]) {
                  temploot2[temploot[p]]!.loot.removeAt(l2);
                  locations[temploc[selectedbase]].loot.add(temploot[p]);
                  temploot2[temploot[p]] = locations[temploc[selectedbase]];
                }
              }
            }
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  void consolidateLoot(List<Item> loot) {
    int l = 0;
    int l2 = 0;
    // PUT THINGS TOGETHER
    for (l = loot.length - 1; l >= 1; l--) {
      for (l2 = l - 1; l2 >= 0; l2--) {
        loot[l2].merge(loot[l]);
        if (loot[l].empty()) {
          removeEntry(loot, l);
          break;
        }
      }
    }
    sortByRule(loot, Item.sortCompare);
  }

  int squadHasItem(Squad sq, String type) {
    if (weaponTypeIndex(type) == -1) {
      return 0;
    }
    for (int p = 0; p < 6; p++) {
      if (sq.squad[p] != null) {
        if (sq.squad[p]!.getWeapon().getItemtypename() == type) {
          return 1;
        }
      }
    }
    for (int l = 0; l < sq.loot.length; l++) {
      if (sq.loot[l].getItemtypename() != type) {
        continue;
      }
      if (sq.loot[l].isWeapon() && sq.loot[l].getItemtypename() == type) {
        return 1;
      }
    }
    return 0;
  }
}
