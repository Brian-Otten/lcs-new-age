// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonDisplayRules on TerraSimulation {
  // Sets the text color to the thematic color for the given alignment
  // extended_range forces colors to be set on a 5 point scale instead
  // of just basic liberal-moderate-conservative
  void setAlignmentColor(int alignment, bool extendedRange) {
    switch (alignment) {
      case ALIGN_ARCHCONSERVATIVE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      case ALIGN_CONSERVATIVE:
        if (extendedRange) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        }
      case ALIGN_MODERATE:
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      case ALIGN_LIBERAL:
        if (extendedRange) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        }
      case ALIGN_ELITELIBERAL:
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      case ALIGN_STALINIST:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      default:
        setColor(COLOR_YELLOW, COLOR_RED, true, true);
    }
  }

  // Sets the text color per activity type
  void setActivityColor(int activityType) {
    switch (activityType) {
      case ACTIVITY_SLEEPER_LIBERAL:
      case ACTIVITY_TROUBLE:
      case ACTIVITY_GRAFFITI:
      case ACTIVITY_DOS_ATTACKS:
      case ACTIVITY_HACKING:
      case ACTIVITY_WRITE_LETTERS:
      case ACTIVITY_WRITE_GUARDIAN:
      case ACTIVITY_ATHLETICS:
      case ACTIVITY_SECRETMISSION:
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      case ACTIVITY_RECRUITING:
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      case ACTIVITY_SLEEPER_SPY:
      case ACTIVITY_COMMUNITYSERVICE:
      case ACTIVITY_POLLS:
        setColor(COLOR_BLUE, COLOR_BLACK, true, false);
      case ACTIVITY_SLEEPER_STEAL:
      case ACTIVITY_WHEELCHAIR:
      case ACTIVITY_STEALCARS:
        setColor(COLOR_CYAN, COLOR_BLACK, false, false);
      case ACTIVITY_SLEEPER_EMBEZZLE:
      case ACTIVITY_SELL_DRUGS:
      case ACTIVITY_PROSTITUTION:
      case ACTIVITY_CCFRAUD:
      case ACTIVITY_DOS_RACKET:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      case ACTIVITY_DONATIONS:
      case ACTIVITY_SELL_TSHIRTS:
      case ACTIVITY_SELL_ART:
      case ACTIVITY_SELL_MUSIC:
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      case ACTIVITY_REPAIR_ARMOR:
      case ACTIVITY_MAKE_ARMOR:
        setColor(COLOR_CYAN, COLOR_BLACK, false, false);
      case ACTIVITY_TEACH_POLITICS:
      case ACTIVITY_TEACH_FIGHTING:
      case ACTIVITY_TEACH_COVERT:
      case ACTIVITY_STUDY_DEBATING:
      case ACTIVITY_STUDY_MARTIAL_ARTS:
      case ACTIVITY_STUDY_DRIVING:
      case ACTIVITY_STUDY_PSYCHOLOGY:
      case ACTIVITY_STUDY_FIRST_AID:
      case ACTIVITY_STUDY_LAW:
      case ACTIVITY_STUDY_DISGUISE:
      case ACTIVITY_STUDY_SCIENCE:
      case ACTIVITY_STUDY_BUSINESS:
      case ACTIVITY_STUDY_GYMNASTICS:
      case ACTIVITY_STUDY_ART:
      case ACTIVITY_STUDY_MUSIC:
      case ACTIVITY_STUDY_TEACHING:
      case ACTIVITY_STUDY_WRITING:
      case ACTIVITY_STUDY_LOCKSMITHING:
      case ACTIVITY_STUDY_COMPSCI:
      case ACTIVITY_STUDY_WEAVING:
      case ACTIVITY_STUDY_RELIGION:
      case ACTIVITY_STUDY_FENCING:
      case ACTIVITY_STUDY_MAGIC:
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
      case ACTIVITY_HOSTAGETENDING:
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      case ACTIVITY_CLINIC:
        setColor(COLOR_RED, COLOR_BLACK, false, false);
      case ACTIVITY_SLEEPER_CONSERVATIVE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      case ACTIVITY_BURY:
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      case ACTIVITY_HEAL:
      case ACTIVITY_NONE:
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      case ACTIVITY_VISIT:
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      case ACTIVITY_SLEEPER_JOINLCS:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      default:
        setColor(COLOR_YELLOW, COLOR_RED, true, false);
    }
  }

  void locationHeader() {
    final current = activeSquad?.squad.first?.location ?? -1;
    final site = current == -1 ? selectedSiege : current;
    final place = site >= 0 && site < locations.length ? locations[site] : null;
    if (place != null && place.siege.siege != 0) {
      final color = place.siege.underattack == 0 ? COLOR_YELLOW : COLOR_RED;
      setColor(color, COLOR_BLACK, true);
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK);
    }

    // The top row shares 80 cells between the date, activity and funds.
    // Use the site's own short label first. Only elide when it still overflows.
    const activityColumn = 41;
    const prefix = "Money: ";
    final fundsColumn =
        _Screen.width - 1 - prefix.length - ledger.getFunds().toString().length;
    final limit = activeSquad == null ? fundsColumn : activityColumn;
    final date = "${getMonth(month, true)} $day, $year";
    final room = limit - date.length - 3;
    var name = place?.getName(0, true) ?? "No Squad Selected";
    if (name.length > room && place != null) name = place.getName(1, true);
    textAt(0, 0, "${_headerText(name, room)}, $date");
    if (activeSquad == null && selectedSiege == -1) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      move(3, 6);
      addText("To form a new squad:");
      move(4, 6);
      addText("1) R - Review Assets and Form Squads");
      move(5, 6);
      addText("2) Press Z to Assemble a New Squad");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    }
    printFunds(0, 1, prefix);
    if (activeSquad != null) {
      String str = getActivity(activeSquad!.activity);
      setActivityColor(activeSquad!.activity.type);
      if (activeSquad!.activity.type == ACTIVITY_NONE) {
        bool haveact = false;
        bool multipleact = false;
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] == null) {
            continue;
          }
          final str2 = getActivity(activeSquad!.squad[p]!.activity);
          setActivityColor(activeSquad!.squad[p]!.activity.type);
          if (haveact && str != str2) {
            multipleact = true;
          }
          str = str2;
          haveact = true;
        }
        if (multipleact) {
          str = "Acting Individually";
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        }
      }
      textAt(
        0,
        activityColumn,
        _headerText(str, fundsColumn - activityColumn - 1),
      );
    }
  }

  String _headerText(String value, int width) =>
      value.length <= width ? value : "${value.substring(0, width - 3)}...";

  void markPartyChoices() {
    final squad = activeSquad;
    if (squad == null) return;
    if (partyStatus != -1) {
      markChoice(1, 0, 1, Key.num1 + partyStatus);
      return;
    }
    for (final (slot, member) in squad.squad.indexed) {
      if (member != null) {
        markChoice(
          slot + 2,
          0,
          math.min(22, member.name.length + 2),
          Key.num1 + slot,
        );
      }
    }
  }

  void doneChoice(int row, int column) {
    const label = "Enter - Done";
    textAt(row, column, label);
    markChoice(row, column, label.length, ENTER);
  }

  void printParty() {
    final party = <Creature?>[null, null, null, null, null, null];
    if (activeSquad != null) {
      for (int p = 0; p < 6; p++) {
        party[p] = activeSquad!.squad[p];
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    for (int i = 2; i < 8; i++) {
      move(i, 0);
      addText(
        "                                                                                ",
      );
    }
    if (partyStatus != -1 && party[partyStatus] == null) {
      partyStatus = -1;
    }
    if (partyStatus != -1) {
      printCreatureInfo(party[partyStatus], 255);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(1, 0);
      addText(partyStatus + 1);
    } else {
      final str = FixedText(200);
      move(1, 0);
      addText(
        "#\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4SKILL\u00c4\u00c4\u00c4WEAPON\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4ARMOR\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4HEALTH\u00c4\u00c4\u00c4TRANSPORT\u00c4",
      );
      for (int p = 0; p < 6; p++) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(p + 2, 0);
        addText(
          "                                                                                ",
        );
        charAt(p + 2, 0, (Key.num1 + p).toSigned(8));
        if (party[p] != null) {
          if (party[p]!.prisoner != null) {
            setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          move(p + 2, 2);
          addText(party[p]!.name);
          if (party[p]!.prisoner != null) {
            addText("+H");
          }
          int skill = 0;
          int bright = 0;
          for (int sk = 0; sk < SKILLNUM; sk++) {
            skill += party[p]!.getSkill(sk);
            if (party[p]!.getSkillIp(sk) >= 100 + 10 * party[p]!.getSkill(sk) &&
                party[p]!.getSkill(sk) < party[p]!.skillCap(sk, true)) {
              bright = 1;
            }
          }
          setColor(COLOR_WHITE, COLOR_BLACK, bright != 0, false);
          move(p + 2, 23);
          addText(skill);
          addText("/");
          int wsk = SKILL_HANDTOHAND;
          if (party[p]!.getWeapon().hasMusicalAttack()) {
            wsk = SKILL_MUSIC;
          } else if (party[p]!.hasThrownWeapon &&
              party[p]!.extraThrowingWeapons.isNotEmpty) {
            wsk = party[p]!.extraThrowingWeapons[0]
                .getAttack(false, false, false)!
                .skill;
          } else {
            wsk = party[p]!.getWeapon().getAttack(false, false, false)!.skill;
          }
          addText(party[p]!.getSkill(wsk));
          move(p + 2, 31);
          if (mode != GAMEMODE_SITE) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            switch (weaponCheck(party[p]!, false)) {
              case -1:
              case 0:
                setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              case 1:
                setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
              case 2:
                setColor(COLOR_RED, COLOR_BLACK, true, false);
            }
          }
          if (party[p]!.hasThrownWeapon &&
              party[p]!.extraThrowingWeapons.isNotEmpty) {
            addText(party[p]!.extraThrowingWeapons[0].getShortname(0));
          } else {
            addText(party[p]!.getWeapon().getShortname(0));
          }
          if (party[p]!.getWeapon().getAmmoamount() > 0) {
            addText(" (");
            addText(party[p]!.getWeapon().getAmmoamount());
            addText(")");
          } else if (party[p]!.getWeapon().usesAmmo()) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            if (party[p]!.clips.isNotEmpty) {
              addText(" (");
              addText(party[p]!.countClips());
              addText(")");
            } else {
              addText(" (XX)");
            }
          } else if (party[p]!.getWeapon().isThrowable() &&
              !party[p]!.hasThrownWeapon) {
            addText(" (1)");
          } else if (party[p]!.hasThrownWeapon &&
              party[p]!.extraThrowingWeapons.isNotEmpty) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            addText(" (");
            addText(party[p]!.countWeapons() - (party[p]!.isArmed() ? 1 : 0));
            addText(")");
          }
          if (mode != GAMEMODE_SITE) {
            int fg = COLOR_WHITE;
            int bg = COLOR_BLACK;
            int input = 1;
            if (party[p]!.getArmor().isBloody()) {
              bg = COLOR_RED;
              input = 1;
            }
            if (party[p]!.getArmor().getQuality() >
                party[p]!.getArmor().getQualityLevels()) {
              fg = COLOR_BLACK;
            } else if (party[p]!.getArmor().isDamaged()) {
              fg = COLOR_YELLOW;
              input = 1;
            } else if (party[p]!.getArmor().getQuality() > 1) {
              fg = COLOR_YELLOW;
              input = bg == COLOR_RED ? 1 : 0;
            }
            if (fg == COLOR_WHITE && bg == COLOR_BLACK) {
              input = 0;
            }
            setColor(fg, bg, input != 0, false);
          } else {
            switch (hasDisguise(party[p]!)) {
              case 1:
                setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              case 2:
                setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
              default:
                if (party[p]!.getArmor().getStealthValue() > 1) {
                  setColor(COLOR_BLACK, COLOR_BLACK, true, false);
                } else {
                  setColor(COLOR_RED, COLOR_BLACK, true, false);
                }
            }
            if (siteAlarmTimer >= 0 || siteAlarm == 1) {
              if (party[p]!.getArmor().getStealthValue() > 1) {
                setColor(COLOR_BLACK, COLOR_BLACK, true, false);
              }
            }
          }
          textAt(p + 2, 46, party[p]!.getArmor().getShortname());
          printHealthStat(party[p]!, p + 2, 61, TRUE);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(p + 2, 70);
          int v = -1;
          if (showCarPrefs == 1) {
            v = idGetcar(party[p]!.prefCarid);
          } else {
            v = idGetcar(party[p]!.carId);
          }
          if (v != -1 && showCarPrefs != -1) {
            str.setText(vehicles[v].shortname());
            if ((showCarPrefs == 1
                    ? party[p]!.prefIsDriver
                    : party[p]!.isDriver) !=
                0) {
              str.append("-D");
            }
          } else {
            int legok = 2;
            if (party[p]!.wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF != 0 ||
                party[p]!.wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF != 0) {
              legok--;
            }
            if (party[p]!.wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF != 0 ||
                party[p]!.wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF != 0) {
              legok--;
            }
            if (party[p]!.flag & CREATUREFLAG_WHEELCHAIR != 0) {
              str.setText("Wheelchair");
            } else if (legok >= 1) {
              str.setText("On Foot");
            } else {
              str.setText("On \"Foot\"");
            }
          }
          addText(str);
        }
      }
    }
    makeDelimiter(8, 0);
  }

  void printLocation(int loc) {
    if (locations[loc].siege.siege != 0) {
      if (locations[loc].siege.underattack == 0) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        textAt(2, 1, "The police have surrounded this location.");
      } else {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (locations[loc].siege.siegetype) {
          case SIEGE_POLICE:
            textAt(2, 1, "The police are raiding this location!");
          case SIEGE_CIA:
            textAt(2, 1, "The CIA is raiding this location!");
          case SIEGE_HICKS:
          case SIEGE_CHURCH:
            textAt(2, 1, "The masses are storming this location!");
          case SIEGE_CORPORATE:
            textAt(2, 1, "The Corporations are raiding this location!");
          case SIEGE_CCS:
            textAt(2, 1, "The CCS is raiding this location!");
          case SIEGE_FIREMEN:
            textAt(2, 1, "Firemen are raiding this location!");
          case SIEGE_ICA:
            textAt(2, 1, "Assassins are raiding this location!");
          case SIEGE_MAFIA:
            textAt(2, 1, "The Mafia are raiding this location!");
          case SIEGE_GANGS:
            textAt(2, 1, "Street gangs are raiding this location!");
          case SIEGE_SUPERHEROES:
            textAt(2, 1, "Superheroes are raiding this location!");
          case SIEGE_SUPERCRIMINALS:
            textAt(2, 1, "Supercriminals are raiding this location!");
          case SIEGE_SUPERVILLAIN:
            textAt(2, 1, "Supervillain minions are raiding this location!");
          case SIEGE_TERRAVITAE:
            textAt(2, 1, "Terra Vitae is raiding this location!");
          case SIEGE_MURDERERS:
            textAt(2, 1, "Murderers are raiding this location!");
          case SIEGE_REVOLUTIONARYARMY:
            textAt(2, 1, "The Rebel Militia is raiding this location!");
        }
      }
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(2, 1, "You are not under siege...  yet.");
    }
    if (locations[loc].canBeUpgraded()) {
      if (numberEating(loc) > 0) {
        if (foodDaysLeft(loc) != 0) {
          if (foodDaysLeft(loc) < 4) {
            if (locations[loc].siege.siege == 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            } else {
              setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            }
            textAt(3, 1, "This location has food for only a few days.");
          }
        } else {
          if (locations[loc].siege.siege == 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          }
          textAt(3, 1, "This location has insufficient food stores.");
        }
      }
      if (locations[loc].compoundWalls & COMPOUND_BASIC != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        textAt(4, 1, "FORTIFIED COMPOUND");
      }
      if (locations[loc].compoundWalls & COMPOUND_PRINTINGPRESS != 0) {
        setColor(COLOR_BLUE, COLOR_BLACK, true, false);
        textAt(4, 31, "PRINTING PRESS");
      }
      if (locations[loc].frontBusiness != -1) {
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        textAt(4, 54, "BUSINESS FRONT");
      }
      if (locations[loc].compoundWalls & COMPOUND_CAMERAS != 0) {
        if (locations[loc].siege.siege != 0 &&
            locations[loc].siege.camerasOff != 0) {
          setColor(COLOR_RED, COLOR_BLACK, false, false);
          textAt(5, 1, "CAMERAS OFF");
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          textAt(5, 1, "CAMERAS ON");
        }
      }
      if (locations[loc].compoundWalls & COMPOUND_TRAPS != 0) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        textAt(5, 16, "BOOBY TRAPS");
      }
      if (locations[loc].compoundWalls & COMPOUND_AAGUN != 0) {
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        textAt(5, 33, "AA GUN");
      }
      if (locations[loc].compoundWalls & COMPOUND_TANKTRAPS != 0) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        textAt(5, 46, "TANK TRAPS");
      }
      if (locations[loc].siege.siege != 0 &&
          locations[loc].siege.lightsOff != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(5, 60, "LIGHTS OUT");
      } else if (locations[loc].compoundWalls & COMPOUND_GENERATOR != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        textAt(5, 61, "GENERATOR");
      }
      final eaters = numberEating(loc);
      final days = foodDaysLeft(loc);
      if (eaters > 0) {
        if (days >= 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          textAt(6, 50, days);
          addText(" Day");
          if (days != 1) {
            addChar(Key.s);
          }
          addText(" of Food Left");
        } else if (days == 0) {
          setColor(COLOR_RED, COLOR_BLACK, false, false);
          textAt(6, 50, "Not Enough Food");
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(6, 1, locations[loc].compoundStores);
      addText(" Daily Ration");
      if (locations[loc].compoundStores != 1) {
        addText("s");
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(6, 30, eaters);
      addText(" Eating");
    }
  }

  void printCreatureInfo(Creature? cr, int knowledge) {
    final str = FixedText(200);
    makeDelimiter(1, 0);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    textAt(1, 2, cr!.name);
    addText(", ");
    addText(getTitle(cr));
    if (cr.prisoner != null) {
      addText(", holding ");
      switch (cr.prisoner!.type) {
        case CREATURE_POLITICIAN:
          addText("a cursing Politician");
        case CREATURE_CORPORATE_CEO:
          addText("a squirming CEO");
        case CREATURE_RADIOPERSONALITY:
          addText("a crying Radio Personality");
        case CREATURE_NEWSANCHOR:
          addText("a smarmy News Anchor");
        case CREATURE_SCIENTIST_EMINENT:
          addText("a frightened Eminent Scientist");
        case CREATURE_JUDGE_CONSERVATIVE:
          addText("an angry Hangin' Judge");
        default:
          addText(cr.prisoner!.name);
      }
    }
    textAt(2, 0, "Hrt:    ");
    if (knowledge > 0) {
      addText(cr.getAttribute(ATTRIBUTE_HEART, true));
    } else {
      addText("?");
    }
    textAt(3, 0, "Int:    ");
    if (knowledge > 0) {
      addText(cr.getAttribute(ATTRIBUTE_INTELLIGENCE, true));
    } else {
      addText("?");
    }
    textAt(4, 0, "Wis:    ");
    if (knowledge > 0) {
      addText(cr.getAttribute(ATTRIBUTE_WISDOM, true));
    } else {
      addText("?");
    }
    textAt(5, 0, "Hlth:   ");
    if (knowledge > 1) {
      addText(cr.getAttribute(ATTRIBUTE_HEALTH, true));
    } else {
      addText("?");
    }
    textAt(2, 11, "Agi:    ");
    if (knowledge > 1) {
      addText(cr.getAttribute(ATTRIBUTE_AGILITY, true));
    } else {
      addText("?");
    }
    textAt(3, 11, "Str:    ");
    if (knowledge > 1) {
      addText(cr.getAttribute(ATTRIBUTE_STRENGTH, true));
    } else {
      addText("?");
    }
    textAt(4, 11, "Char:   ");
    if (knowledge > 0) {
      addText(cr.getAttribute(ATTRIBUTE_CHARISMA, true));
    } else {
      addText("?");
    }
    textAt(5, 11, "Trans: ");
    int v = -1;
    if (showCarPrefs == 1) {
      v = idGetcar(cr.prefCarid);
    } else {
      v = idGetcar(cr.carId);
    }
    if (v != -1 && showCarPrefs != -1) {
      str.setText(vehicles[v].shortname());
      int d = 0;
      if (showCarPrefs == 1) {
        d = cr.prefIsDriver;
      } else {
        d = cr.isDriver;
      }
      if (d != 0) {
        str.append("-D");
      }
    } else {
      int legok = 2;
      if (cr.wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF != 0 ||
          cr.wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF != 0) {
        legok--;
      }
      if (cr.wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF != 0 ||
          cr.wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF != 0) {
        legok--;
      }
      if (cr.flag & CREATUREFLAG_WHEELCHAIR != 0) {
        str.setText("Wheelchair");
      } else if (legok >= 1) {
        str.setText("On Foot");
      } else {
        str.setText("On \"Foot\"");
      }
    }
    addText(str);
    move(6, 0);
    if (mode != GAMEMODE_SITE) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    } else {
      switch (weaponCheck(cr, false)) {
        case -1:
        case 0:
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        case 1:
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        case 2:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
      }
    }
    addText("Weapon: ");
    addText(cr.getWeaponString(1));
    move(7, 0);
    if (mode != GAMEMODE_SITE) {
      int fg = COLOR_WHITE;
      int bg = COLOR_BLACK;
      int input = 1;
      if (cr.getArmor().isBloody()) {
        bg = COLOR_RED;
        input = 0;
      }
      if (cr.getArmor().getQuality() > cr.getArmor().getQualityLevels()) {
        fg = COLOR_BLACK;
      } else if (cr.getArmor().isDamaged()) {
        fg = COLOR_YELLOW;
        input = 1;
      } else if (cr.getArmor().getQuality() > 1) {
        fg = COLOR_YELLOW;
        input = bg == COLOR_RED ? 1 : 0;
      }
      if (fg == COLOR_WHITE && bg == COLOR_BLACK) {
        input = 0;
      }
      setColor(fg, bg, input != 0, false);
    } else {
      switch (hasDisguise(cr)) {
        case 1:
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        case 2:
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        default:
          if (cr.getArmor().getStealthValue() > 1) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
          }
      }
      if (siteAlarmTimer >= 0 || siteAlarm == 1) {
        if (cr.getArmor().getStealthValue() > 1) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
      }
    }
    addText("Clothes: ");
    addText(cr.getArmorString(false));
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    final used = FixedText(34);
    clearValues(used);
    int snum = 5;
    int printed = 1;
    while (snum > 0 && printed != 0) {
      printed = 0;
      int max = 0;
      int maxs = -1;
      for (int s = 0; s < SKILLNUM; s++) {
        if (cr.getSkill(s) * 10000 + cr.getSkillIp(s) > max && used[s] == 0) {
          max = cr.getSkill(s) * 10000 + cr.getSkillIp(s);
          maxs = s;
        }
      }
      if (maxs != -1) {
        used[maxs] = 1;
        printed = 1;
        // Maxed skills are cyan
        if (cr.skillCap(maxs, true) != 0 &&
            cr.getSkill(maxs) >= cr.skillCap(maxs, true)) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        } else if (cr.getSkillIp(maxs) >= 100 + 10 * cr.getSkill(maxs) &&
            cr.getSkill(maxs) < cr.skillCap(maxs, true)) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        } else if (cr.getSkill(maxs) < 1) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(3 + 5 - snum, 31);
        if (knowledge > 5 - snum) {
          addText(Skill.getName(maxs));
        } else {
          addText("???????");
        }
        addText(": ");
        if (knowledge > 7 - snum) {
          addText(cr.getSkill(maxs));
        } else {
          addChar(Key.questionMark);
        }
        if (snum == 5 && printed != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(2, 31);
          addText("Top Skills:");
        }
      }
      snum--;
    }
    int woundsum = 0;
    for (int w = 0; w < BODYPARTNUM; w++) {
      if (cr.wound[w] != 0) {
        woundsum++;
      }
    }
    printHealthStat(cr, 1, 49, FALSE);
    if (woundsum > 0) {
      for (int w = 0; w < BODYPARTNUM; w++) {
        if (cr.wound[w] & WOUND_BLEEDING != 0) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(2 + w, 49);
        switch (w) {
          case BODYPART_HEAD:
            addText("Head:");
          case BODYPART_BODY:
            addText("Body:");
          case BODYPART_ARM_RIGHT:
            addText("Right Arm:");
          case BODYPART_ARM_LEFT:
            addText("Left Arm:");
          case BODYPART_LEG_RIGHT:
            addText("Right Leg:");
          case BODYPART_LEG_LEFT:
            addText("Left Leg:");
        }
        move(2 + w, 61);
        if (cr.wound[w] & WOUND_NASTYOFF != 0) {
          addText("Ripped off");
        } else if (cr.wound[w] & WOUND_CLEANOFF != 0) {
          addText("Clean sever");
        } else {
          int sum = 0;
          if (cr.wound[w] & WOUND_SHOT != 0) {
            sum++;
          }
          if (cr.wound[w] & WOUND_CUT != 0) {
            sum++;
          }
          if (cr.wound[w] & WOUND_BRUISED != 0) {
            sum++;
          }
          if (cr.wound[w] & WOUND_BURNED != 0) {
            sum++;
          }
          if (cr.wound[w] & WOUND_TORN != 0) {
            sum++;
          }
          if (sum == 0) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            if (cr.animalGloss == ANIMALGLOSS_ANIMAL) {
              addText("Animal");
            } else {
              addText("Liberal");
            }
          }
          if (cr.wound[w] & WOUND_SHOT != 0) {
            addText("Sht");
            sum--;
            if (sum > 0) {
              addText(",");
            }
          }
          if (cr.wound[w] & WOUND_BRUISED != 0) {
            addText("Brs");
            sum--;
            if (sum > 0) {
              addText(",");
            }
          }
          if (cr.wound[w] & WOUND_CUT != 0) {
            addText("Cut");
            sum--;
            if (sum > 0) {
              addText(",");
            }
          }
          if (cr.wound[w] & WOUND_TORN != 0) {
            addText("Trn");
            sum--;
            if (sum > 0) {
              addText(",");
            }
          }
          if (cr.wound[w] & WOUND_BURNED != 0) {
            addText("Brn");
            sum--;
            if (sum > 0) {
              addText(",");
            }
          }
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    }
  }

  Future<void> fullStatus(int p, {Creature? candidate}) async {
    final party = candidate == null
        ? activeSquad?.squad
        : <Creature?>[candidate];
    if (party == null || party[p] == null) return;
    final canCycle = party.length > 1 && party[1] != null;
    const pagenum = 3;
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Profile of a Liberal");
      if (page == 0) {
        printLiberalStats(party[p]!);
      } else if (page == 1) {
        printLiberalSkills(party[p]!);
      } else if (page == 2) {
        printLiberalCrimes(party[p]!);
      }
      move(23, 0);
      addText("N - Change Code Name      G - Fix Gender Label");
      if (canCycle) {
        addText("    LEFT/RIGHT - Other Liberals");
      }
      move(24, 0);
      addText("Press any other key to continue the Struggle");
      addText("    UP/DOWN  - More Info");
      final c = await getKey();
      if (canCycle && (c == KEY_LEFT || c == KEY_RIGHT)) {
        final sx = c == KEY_LEFT ? -1 : 1;
        do {
          p = (p + 6 + sx).remainder(6);
        } while (party[p] == null);
      } else if (c == KEY_DOWN) {
        page++;
        page = page.remainder(pagenum);
      } else if (c == KEY_UP) {
        page--;
        if (page < 0) {
          page = pagenum - 1;
        }
        page = page.remainder(pagenum);
      } else if (c == Key.n) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(
          23,
          0,
          "What is the new code name?                                                      ",
        );
        textAt(
          24,
          0,
          "                                                                                ",
        );
        await enterName(
          24,
          0,
          party[p]!.name,
          CREATURE_NAMELEN,
          party[p]!.properName.toString(),
        );
      } else if (c == Key.g) {
        party[p]!.genderLiberal++;
        if (party[p]!.genderLiberal > 2) {
          party[p]!.genderLiberal = 0;
        }
      } else {
        break;
      }
    }
  }

  void printLiberalSkills(Creature cr) {
    // Add name
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(2, 0);
    if (cr.properName.toString().compareTo(cr.name.toString()) != 0) {
      addText("Code name: ");
    } else {
      addText("Name: ");
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addText(cr.name);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText(", ");
    addText(getTitle(cr));
    addText(" (");
    addText(cr.getTypeName());
    addText(")");
    // Add all skills
    for (int s = 0; s < SKILLNUM; s++) {
      if (s.remainder(3) == 0 && s < 9) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(4, 27 * (s ~/ 3));
        addText("SKILL");
        move(4, 15 + 27 * (s ~/ 3));
        addText("NOW   MAX");
      }
      // Maxed skills are cyan
      if (cr.skillCap(s, true) != 0 && cr.getSkill(s) >= cr.skillCap(s, true)) {
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      } else if (cr.getSkillIp(s) >= 100 + 10 * cr.getSkill(s) &&
          cr.getSkill(s) < cr.skillCap(s, true)) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else if (cr.getSkill(s) < 1) {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(5 + s ~/ 3, 27 * s.remainder(3));
      addText(Skill.getName(s));
      addText(": ");
      move(5 + s ~/ 3, 14 + 27 * s.remainder(3));
      addText(formatText("%2d.", [cr.getSkill(s)]));
      if (cr.getSkillIp(s) < 100 + 10 * cr.getSkill(s)) {
        if (cr.getSkillIp(s) * 100 ~/ (100 + 10 * cr.getSkill(s)) != 0) {
          if (cr.getSkillIp(s) * 100 ~/ (100 + 10 * cr.getSkill(s)) < 10) {
            addText("0");
          }
          addText(cr.getSkillIp(s) * 100 ~/ (100 + 10 * cr.getSkill(s)));
        } else {
          addText("00");
        }
      } else {
        addText("99+");
      }
      if (cr.skillCap(s, true) == 0 || cr.getSkill(s) < cr.skillCap(s, true)) {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(5 + s ~/ 3, 20 + 27 * s.remainder(3));
      addText(formatText("%2d.00", [cr.skillCap(s, true)]));
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
  }

  void printLiberalStats(Creature cr) {
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    // Add name
    move(2, 0);
    addText("Name: ");
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addText(cr.name);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    if (cr.properName.toString().compareTo(cr.name.toString()) != 0) {
      // The names do not match, print real name as well
      addText(" (");
      addText(cr.properName);
      addText(")");
    }
    addText(", ");
    addText(getTitle(cr));
    addText(" (");
    addText(cr.getTypeName());
    addText(")");
    move(3, 0);
    // Add birthdate
    addText("Born ");
    addText(getMonth(cr.birthdayMonth, false));
    addText(" ");
    addText(cr.birthdayDay);
    addText(", ");
    if (cr.birthdayMonth < month ||
        cr.birthdayMonth == month && cr.birthdayDay <= day) {
      addText(year - cr.age);
    } else {
      addText(year - 1 - cr.age);
    }
    // Add age
    addText(" (Age ");
    addText(cr.age);
    // Assess their gender in an Elite Liberal way
    if (cr.genderLiberal == GENDER_MALE) {
      addText(", Male");
    } else if (cr.genderLiberal == GENDER_FEMALE) {
      addText(", Female");
    } else {
      addText(", Genderqueer");
    }
    addText(")");
    move(3, 46);
    stateBrokenLaws(cr);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    // Add juice
    move(10, 16);
    addText("Juice: ");
    addText(cr.juice);
    if (cr.juice < 1000) {
      move(11, 16);
      addText("Next:  ");
      if (cr.juice < 0) {
        addText("0");
      } else if (cr.juice < 10) {
        addText("10");
      } else if (cr.juice < 50) {
        addText("50");
      } else if (cr.juice < 100) {
        addText("100");
      } else if (cr.juice < 200) {
        addText("200");
      } else if (cr.juice < 500) {
        addText("500");
      } else {
        addText("1000");
      }
    }
    // Add attributes
    move(5, 0);
    addText("Heart: ");
    addText(cr.getAttribute(ATTRIBUTE_HEART, true));
    move(6, 0);
    addText("Intelligence: ");
    addText(cr.getAttribute(ATTRIBUTE_INTELLIGENCE, true));
    move(7, 0);
    addText("Wisdom: ");
    addText(cr.getAttribute(ATTRIBUTE_WISDOM, true));
    move(8, 0);
    addText("Health: ");
    addText(cr.getAttribute(ATTRIBUTE_HEALTH, true));
    move(9, 0);
    addText("Agility: ");
    addText(cr.getAttribute(ATTRIBUTE_AGILITY, true));
    move(10, 0);
    addText("Strength: ");
    addText(cr.getAttribute(ATTRIBUTE_STRENGTH, true));
    move(11, 0);
    addText("Charisma: ");
    addText(cr.getAttribute(ATTRIBUTE_CHARISMA, true));
    // Add highest skills
    final used = FixedText(34);
    clearValues(used);
    const skillsMax = 16;
    int printed = 1;
    move(5, 28);
    addText("SKILL");
    move(5, 43);
    addText("NOW   MAX");
    for (
      int skillsShown = 0;
      skillsShown < skillsMax && printed != 0;
      skillsShown++
    ) {
      printed = 0;
      int max = 0;
      int maxs = -1;
      for (int s = 0; s < SKILLNUM; s++) {
        if (cr.getSkill(s) * 10000 + cr.getSkillIp(s) > max && used[s] == 0) {
          max = cr.getSkill(s) * 10000 + cr.getSkillIp(s);
          maxs = s;
        }
      }
      if (maxs != -1) {
        used[maxs] = 1;
        printed = 1;
        // Maxed skills are cyan
        if (cr.skillCap(maxs, true) != 0 &&
            cr.getSkill(maxs) >= cr.skillCap(maxs, true)) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        } else if (cr.getSkillIp(maxs) >= 100 + 10 * cr.getSkill(maxs) &&
            cr.getSkill(maxs) < cr.skillCap(maxs, true)) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        } else if (cr.getSkill(maxs) < 1) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(6 + skillsShown, 28);
        addText(Skill.getName(maxs));
        addText(": ");
        move(6 + skillsShown, 42);
        addText(formatText("%2d.", [cr.getSkill(maxs)]));
        if (cr.getSkillIp(maxs) < 100 + 10 * cr.getSkill(maxs)) {
          if (cr.getSkillIp(maxs) * 100 ~/ (100 + 10 * cr.getSkill(maxs)) !=
              0) {
            if (cr.getSkillIp(maxs) * 100 ~/ (100 + 10 * cr.getSkill(maxs)) <
                10) {
              addChar(Key.num0);
            }
            addText(
              cr.getSkillIp(maxs) * 100 ~/ (100 + 10 * cr.getSkill(maxs)),
            );
          } else {
            addText("00");
          }
        } else {
          addText("99+");
        }
        if (cr.skillCap(maxs, true) == 0 ||
            cr.getSkill(maxs) < cr.skillCap(maxs, true)) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(6 + skillsShown, 48);
        addText(formatText("%2d.00", [cr.skillCap(maxs, true)]));
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    // Add weapon
    move(13, 0);
    addText("Weapon: ");
    addText(cr.getWeaponString(0));
    // Add clothing
    move(14, 0);
    addText("Clothes: ");
    addText(cr.getArmorString(true));
    // Add vehicle
    move(15, 0);
    addText("Car: ");
    int v = -1;
    if (showCarPrefs == 1) {
      v = idGetcar(cr.prefCarid);
    } else {
      v = idGetcar(cr.carId);
    }
    if (v != -1 && showCarPrefs != -1) {
      addText(vehicles[v].shortname());
      int d = 0;
      if (showCarPrefs == 1) {
        d = cr.prefIsDriver;
      } else {
        d = cr.isDriver;
      }
      if (d != 0) {
        addText("-D");
      }
    } else {
      int legok = 2;
      if (cr.wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF != 0 ||
          cr.wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF != 0) {
        legok--;
      }
      if (cr.wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF != 0 ||
          cr.wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF != 0) {
        legok--;
      }
      if (cr.flag & CREATUREFLAG_WHEELCHAIR != 0) {
        addText("Wheelchair");
      } else if (legok >= 1) {
        addText("On Foot");
      } else {
        addText("On \"Foot\"");
      }
    }
    // Add recruit stats
    if (cr.flag != CREATUREFLAG_BRAINWASHED) {
      move(18, 0);
      addText(maxSubordinates(cr) - subordinatesLeft(cr));
      addText(" Recruits / ");
      addText(maxSubordinates(cr));
      addText(" Max");
    } else {
      move(18, 0);
      addText("Enlightened ");
      addText("Can't Recruit");
    }
    // Any meetings with potential recruits scheduled?
    if (scheduledMeetings(cr) != 0) {
      move(18, 55);
      addText("Scheduled Meetings: ");
      addText(scheduledMeetings(cr));
    }
    // Add seduction stats
    move(19, 0);
    int lovers = loveSlaves(cr);
    if (cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
      lovers++;
    }
    if (lovers != 0) {
      addText(lovers);
      addText(" Romantic Interest");
      if (lovers > 1) {
        addText("s");
      }
    }
    // Any dates with potential love interests scheduled?
    if (scheduledDates(cr) != 0) {
      move(19, 55);
      addText("Scheduled Dates:    ");
      addText(scheduledDates(cr));
    }
    // Add wound status
    for (int w = 0; w < BODYPARTNUM; w++) {
      if (cr.wound[w] & WOUND_BLEEDING != 0) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(5 + w, 55);
      switch (w) {
        case BODYPART_HEAD:
          addText("Head:");
        case BODYPART_BODY:
          addText("Body:");
        case BODYPART_ARM_RIGHT:
          addText("Right Arm:");
        case BODYPART_ARM_LEFT:
          addText("Left Arm:");
        case BODYPART_LEG_RIGHT:
          addText("Right Leg:");
        case BODYPART_LEG_LEFT:
          addText("Left Leg:");
      }
      move(5 + w, 66);
      if (cr.wound[w] & WOUND_NASTYOFF != 0) {
        addText("Ripped off");
      } else if (cr.wound[w] & WOUND_CLEANOFF != 0) {
        addText("Severed");
      } else {
        int sum = 0;
        if (cr.wound[w] & WOUND_SHOT != 0) {
          sum++;
        }
        if (cr.wound[w] & WOUND_CUT != 0) {
          sum++;
        }
        if (cr.wound[w] & WOUND_BRUISED != 0) {
          sum++;
        }
        if (cr.wound[w] & WOUND_BURNED != 0) {
          sum++;
        }
        if (cr.wound[w] & WOUND_TORN != 0) {
          sum++;
        }
        if (sum == 0) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          if (cr.animalGloss == ANIMALGLOSS_ANIMAL) {
            addText("Animal");
          } else {
            addText("Liberal");
          }
        }
        if (cr.wound[w] & WOUND_SHOT != 0) {
          addText("Shot");
          sum--;
          if (sum > 0) {
            addText(",");
          }
        }
        if (cr.wound[w] & WOUND_BRUISED != 0) {
          addText("Bruised");
          sum--;
          if (sum > 0) {
            addText(",");
          }
        }
        if (cr.wound[w] & WOUND_CUT != 0) {
          addText("Cut");
          sum--;
          if (sum > 0) {
            addText(",");
          }
        }
        if (cr.wound[w] & WOUND_TORN != 0) {
          addText("Torn");
          sum--;
          if (sum > 0) {
            addText(",");
          }
        }
        if (cr.wound[w] & WOUND_BURNED != 0) {
          addText("Burned");
          sum--;
          if (sum > 0) {
            addText(",");
          }
        }
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    // SPECIAL WOUNDS
    setColor(COLOR_RED, COLOR_BLACK, false, false);
    int y = 12;
    const x = 55;
    if (cr.special[SPECIALWOUND_HEART] != 1) {
      move(y++, x);
      addText("Heart Punctured");
    }
    if (cr.special[SPECIALWOUND_RIGHTLUNG] != 1) {
      move(y++, x);
      addText("R. Lung Collapsed");
    }
    if (cr.special[SPECIALWOUND_LEFTLUNG] != 1) {
      move(y++, x);
      addText("L. Lung Collapsed");
    }
    if (cr.special[SPECIALWOUND_NECK] != 1) {
      move(y++, x);
      addText("Broken Neck");
    }
    if (cr.special[SPECIALWOUND_UPPERSPINE] != 1) {
      move(y++, x);
      addText("Broken Up Spine");
    }
    if (cr.special[SPECIALWOUND_LOWERSPINE] != 1) {
      move(y++, x);
      addText("Broken Lw Spine");
    }
    if (cr.special[SPECIALWOUND_RIGHTEYE] != 1) {
      move(y++, x);
      addText("No Right Eye");
    }
    if (cr.special[SPECIALWOUND_LEFTEYE] != 1) {
      move(y++, x);
      addText("No Left Eye");
    }
    if (cr.special[SPECIALWOUND_NOSE] != 1) {
      move(y++, x);
      addText("No Nose");
    }
    if (cr.special[SPECIALWOUND_TONGUE] != 1) {
      move(y++, x);
      addText("No Tongue");
    }
    if (cr.special[SPECIALWOUND_TEETH] != TOOTHNUM) {
      move(y++, x);
      if (cr.special[SPECIALWOUND_TEETH] == 0) {
        addText("No Teeth");
      } else if (cr.special[SPECIALWOUND_TEETH] == TOOTHNUM - 1) {
        addText("Missing a Tooth");
      } else if (cr.special[SPECIALWOUND_TEETH] < TOOTHNUM) {
        addText("Missing Teeth");
      }
    }
    if (cr.special[SPECIALWOUND_LIVER] != 1) {
      move(y++, x);
      addText("Liver Damaged");
    }
    if (cr.special[SPECIALWOUND_RIGHTKIDNEY] != 1) {
      move(y++, x);
      addText("R. Kidney Damaged");
    }
    if (cr.special[SPECIALWOUND_LEFTKIDNEY] != 1) {
      move(y++, x);
      addText("L. Kidney Damaged");
    }
    if (cr.special[SPECIALWOUND_STOMACH] != 1) {
      move(y++, x);
      addText("Stomach Injured");
    }
    if (cr.special[SPECIALWOUND_SPLEEN] != 1) {
      move(y++, x);
      addText("Busted Spleen");
    }
    if (cr.special[SPECIALWOUND_RIBS] != RIBNUM) {
      move(y++, x);
      if (cr.special[SPECIALWOUND_RIBS] == 0) {
        addText("All Ribs Broken");
      } else if (cr.special[SPECIALWOUND_RIBS] == RIBNUM - 1) {
        addText("Broken Rib");
      } else if (cr.special[SPECIALWOUND_RIBS] < RIBNUM) {
        addText("Broken Ribs");
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
  }

  void printLiberalCrimes(Creature cr) {
    // Add name
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    if (cr.properName.toString().compareTo(cr.name.toString()) != 0) {
      textAt(2, 0, "Code name: ");
    } else {
      textAt(2, 0, "Name: ");
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addText(cr.name);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText(", ");
    addText(getTitle(cr));
    addText(" (");
    addText(cr.getTypeName());
    addText(")");
    // Show outstanding convictions in addition to untried crimes
    if (cr.deathPenalty != 0) {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      if (locations[cr.location].type == SITE_GOVERNMENT_PRISON) {
        textAt(3, 0, "On DEATH ROW");
      } else {
        textAt(3, 0, "Sentenced to DEATH");
      }
    } else if (cr.sentence < 0) {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      if (locations[cr.location].type == SITE_GOVERNMENT_PRISON) {
        textAt(3, 0, "Serving life in prison");
      } else {
        textAt(3, 0, "Sentenced to life in prison");
      }
    } else if (cr.sentence > 0) {
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      if (locations[cr.location].type == SITE_GOVERNMENT_PRISON) {
        textAt(3, 0, "Serving ");
      } else {
        textAt(3, 0, "Sentenced to ");
      }
      addText(cr.sentence);
      addText(" months in prison.");
    }
    // Add all crimes
    for (int i = 0; i < LAWFLAGNUM; i++) {
      if (i.remainder(2) == 0 && i < 4) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(4, 40 * (i ~/ 2), "CRIME");
        textAt(4, 30 + 40 * (i ~/ 2), "NUM");
      }
      // Commited crimes are yellow
      if (cr.crimesSuspected[i] > 0) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      textAt(5 + i ~/ 2, 40 * i.remainder(2), "${getLawFlag(i)}: ");
      textAt(
        5 + i ~/ 2,
        30 + 40 * i.remainder(2),
        formatText("%2d", [cr.crimesSuspected[i]]),
      );
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
  }

  void makeDelimiter(int y, int x) {
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    if (mode == GAMEMODE_SITE && y == 8 && x == 0 && mapShowing) {
      textAt(
        y,
        x,
        "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c2\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c2",
      );
    } else {
      textAt(
        y,
        x,
        "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
    }
  }

  void printHealthStat(Creature g, int y, int x, int smll) {
    bool bleeding = false;
    for (int w = 0; w < BODYPARTNUM; w++) {
      if (g.wound[w] & WOUND_BLEEDING != 0) {
        bleeding = true;
      }
    }
    int armok = 2;
    int legok = 2;
    if (g.wound[BODYPART_ARM_RIGHT] & WOUND_NASTYOFF != 0 ||
        g.wound[BODYPART_ARM_RIGHT] & WOUND_CLEANOFF != 0) {
      armok--;
    }
    if (g.wound[BODYPART_ARM_LEFT] & WOUND_NASTYOFF != 0 ||
        g.wound[BODYPART_ARM_LEFT] & WOUND_CLEANOFF != 0) {
      armok--;
    }
    if (g.wound[BODYPART_LEG_RIGHT] & WOUND_NASTYOFF != 0 ||
        g.wound[BODYPART_LEG_RIGHT] & WOUND_CLEANOFF != 0) {
      legok--;
    }
    if (g.wound[BODYPART_LEG_LEFT] & WOUND_NASTYOFF != 0 ||
        g.wound[BODYPART_LEG_LEFT] & WOUND_CLEANOFF != 0) {
      legok--;
    }
    move(y, x);
    if (bleeding) {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    }
    if (!g.alive) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText("Deceased");
    } else if (g.blood <= 20) {
      if (smll != 0) {
        addText("NearDETH");
      } else {
        addText("Near Death");
      }
    } else if (g.blood <= 50) {
      if (smll != 0) {
        addText("BadWound");
      } else {
        addText("Badly Wounded");
      }
    } else if (g.blood <= 75) {
      addText("Wounded");
    } else if (g.blood < 100) {
      if (smll != 0) {
        addText("LtWound");
      } else {
        addText("Lightly Wounded");
      }
    } else if (g.special[SPECIALWOUND_NECK] == 2) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("NckBroke");
      } else {
        addText("Neck Broken");
      }
    } else if (g.special[SPECIALWOUND_UPPERSPINE] == 2) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("Quadpleg");
      } else {
        addText("Quadraplegic");
      }
    } else if (g.special[SPECIALWOUND_LOWERSPINE] == 2) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("Parapleg");
      } else {
        addText("Paraplegic");
      }
    } else if (g.special[SPECIALWOUND_RIGHTEYE] == 0 &&
        g.special[SPECIALWOUND_LEFTEYE] == 0 &&
        g.special[SPECIALWOUND_NOSE] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("FaceGone");
      } else {
        addText("Face Gone");
      }
    } else if (legok == 0 && armok == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("No Limbs");
    } else if (legok == 1 && armok == 0 || armok == 1 && legok == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("One Limb");
    } else if (legok == 2 && armok == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("No Arms");
    } else if (legok == 0 && armok == 2) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("No Legs");
    } else if (legok == 1 && armok == 1) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("1Arm1Leg");
      } else {
        addText("One Arm, One Leg");
      }
    } else if (armok == 1) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("One Arm");
    } else if (legok == 1) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("One Leg");
    } else if (g.special[SPECIALWOUND_RIGHTEYE] == 0 &&
        g.special[SPECIALWOUND_LEFTEYE] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("Blind");
    } else if ((g.special[SPECIALWOUND_RIGHTEYE] == 0 ||
            g.special[SPECIALWOUND_LEFTEYE] == 0) &&
        g.special[SPECIALWOUND_NOSE] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("FaceMutl");
      } else {
        addText("Face Mutilated");
      }
    } else if (g.special[SPECIALWOUND_NOSE] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("NoseGone");
      } else {
        addText("Missing Nose");
      }
    } else if (g.special[SPECIALWOUND_RIGHTEYE] == 0 ||
        g.special[SPECIALWOUND_LEFTEYE] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("One Eye");
      } else {
        addText("Missing Eye");
      }
    } else if (g.special[SPECIALWOUND_TONGUE] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("NoTongue");
      } else {
        addText("No Tongue");
      }
    } else if (g.special[SPECIALWOUND_TEETH] == 0) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      addText("No Teeth");
    } else if (g.special[SPECIALWOUND_TEETH] < TOOTHNUM) {
      if (!bleeding) {
        setColor(COLOR_GREEN, COLOR_BLACK, false, false);
      }
      if (smll != 0) {
        addText("MisTeeth");
      } else {
        addText("Missing Teeth");
      }
    } else {
      if (g.align == -1) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        if (smll != 0) {
          addText("Consrvtv");
        } else {
          addText("Conservative");
        }
      } else if (g.align == 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        addText("Moderate");
      } else {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        if (g.animalGloss == ANIMALGLOSS_ANIMAL) {
          addText("Animal");
        } else {
          addText("Liberal");
        }
      }
    }
  }

  void printFunds(int y, int offsetx, String prefix) {
    final funds = ledger.getFunds().toString();
    final label = prefix.length > 50 ? prefix.substring(0, 50) : prefix;
    final yBefore = screen.y;
    final xBefore = screen.x;
    move(y, 80 - funds.length - label.length - offsetx);
    addText(label);
    addText(funds);
    move(yBefore, xBefore);
  }

  void addNextPageStr() {
    final start = screen.x;
    if (pageUp == 91) {
      addText("] - Next");
    } else if (pageUp == 46) {
      addText(": - Next");
    } else {
      addText("PGDN - Next");
    }
    markChoice(screen.y, start, screen.x - start, pageDown);
  }

  void addPrevPageStr() {
    final start = screen.x;
    if (pageUp == 91) {
      addText("[ - Previous");
    } else if (pageUp == 46) {
      addText("; - Previous");
    } else {
      addText("PGUP - Previous");
    }
    markChoice(screen.y, start, screen.x - start, pageUp);
  }

  void addPageStr({bool previous = false, bool next = false}) {
    final start = screen.x;
    if (pageUp == 91) {
      addText("[] to view other Liberal pages.");
    } else if (pageUp == 46) {
      addText("; and : to view other Liberal pages.");
    } else {
      addText("PGUP/PGDN to view other Liberal pages.");
    }
    final size = pageUp == 91 || pageUp == 46 ? 1 : 4;
    if (previous) markChoice(screen.y, start, size, pageUp);
    if (next) {
      markChoice(
        screen.y,
        start +
            (pageUp == 91
                ? 1
                : pageUp == 46
                ? 6
                : 5),
        size,
        pageDown,
      );
    }
  }

  Future<int> getArmyAlignmentColor(int armyindex) async {
    int hastvleader = 0;
    int ledbytv = 0;
    // Step 1: get player relation to LCS and Terra Vitae
    for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
      if (pool[p].type == CREATURE_TERRAVITAE_LEADER) {
        hastvleader = 1;
      }
      if (pool[p].hireId == -1) {
        if (pool[p].type == CREATURE_TERRAVITAE_LEADER ||
            pool[p].type == CREATURE_TERRAVITAE_AGENT ||
            pool[p].type == CREATURE_TERRAVITAE_SPOUSE ||
            pool[p].type == CREATURE_TERRAVITAE_STUDENT) {
          ledbytv = 1;
        }
      }
    }
    // Step 2: find color relative to TV
    if (revolutionaryArmies[armyindex].lcsAlignment == 1) {
      if (revolutionaryArmies[armyindex].tvAlignment == 1) {
        return COLOR_GREEN;
      } else if (revolutionaryArmies[armyindex].tvAlignment == -1) {
        if (hastvleader != 0 && ledbytv != 0) {
          return COLOR_MAGENTA;
        } else if (hastvleader != 0 || ledbytv != 0) {
          return COLOR_WHITE;
        } else {
          return COLOR_CYAN;
        }
      } else {
        if (hastvleader != 0 && ledbytv != 0) {
          return COLOR_BLUE;
        } else if (hastvleader != 0 || ledbytv != 0) {
          return COLOR_BLUE;
        } else {
          return COLOR_CYAN;
        }
      }
    } else if (revolutionaryArmies[armyindex].lcsAlignment == -1) {
      if (revolutionaryArmies[armyindex].tvAlignment == 1) {
        if (hastvleader != 0 && ledbytv != 0) {
          return COLOR_CYAN;
        } else if (hastvleader != 0 || ledbytv != 0) {
          return COLOR_WHITE;
        } else {
          return COLOR_MAGENTA;
        }
      } else if (revolutionaryArmies[armyindex].tvAlignment == -1) {
        return COLOR_RED;
      } else {
        if (hastvleader != 0 && ledbytv != 0) {
          return COLOR_YELLOW;
        } else if (hastvleader != 0 || ledbytv != 0) {
          return COLOR_YELLOW;
        } else {
          return COLOR_MAGENTA;
        }
      }
    } else {
      if (revolutionaryArmies[armyindex].tvAlignment == 1) {
        if (hastvleader != 0 && ledbytv != 0) {
          return COLOR_CYAN;
        } else if (hastvleader != 0 || ledbytv != 0) {
          return COLOR_BLUE;
        } else {
          return COLOR_BLUE;
        }
      } else if (revolutionaryArmies[armyindex].tvAlignment == -1) {
        if (hastvleader != 0 && ledbytv != 0) {
          return COLOR_MAGENTA;
        } else if (hastvleader != 0 || ledbytv != 0) {
          return COLOR_YELLOW;
        } else {
          return COLOR_YELLOW;
        }
      } else {
        return COLOR_WHITE;
      }
    }
  }
}
