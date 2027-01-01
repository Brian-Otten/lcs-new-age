// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SiteModeRules on TerraSimulation {
  Future<void> fightSubdued() async {
    int p = 0;
    removeCommon(chase.friendcar, vehicles);
    const hostagefreed = 0;
    int stolen = 0;
    // Police assess stolen goods in inventory
    for (int l = 0; l < activeSquad!.loot.length; l++) {
      if (activeSquad!.loot[l].isLoot()) {
        stolen += activeSquad!.loot[l].getNumber();
      }
    }
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      activeSquad!.squad[p]!.crimesSuspected[LAWFLAG_THEFT] += stolen;
      await captureCreature(activeSquad!.squad[p]!);
      activeSquad!.squad[p] = null;
    }
    for (p = 0; p < pool.length; p++) {
      for (int w = 0; w < BODYPARTNUM; w++) {
        pool[p].wound[w] &= ~WOUND_BLEEDING;
      }
    }
    clearMessageArea(true);
    clearCommandArea();
    setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
    move(16, 1);
    addText("The police subdue and arrest the squad.", gameLog);
    gameLog.newline();
    if (hostagefreed > 0) {
      move(17, 1);
      addText("Your hostage", gameLog);
      if (hostagefreed > 1) {
        addText("s are free.", gameLog);
      } else {
        addText(" is free.", gameLog);
      }
    }
    gameLog.newline();
    await getKey();
  }

  Future<void> enterSite(int loc) async {
    siteType = locations[loc].type;
    curSite = loc;
    siteAlarm = 0;
    siteAlarmTimer = -1;
    postAlarmTimer = 0;
    swatCounter = 0;
    siteOnFire = 0;
    siteAlienate = 0;
    siteCrime = 0;
    initSite(locations[loc]);
    siteStory = newsStories[newsStories.length - 1];
    mode = GAMEMODE_SITE;
    if (locations[loc].siege.siege == 0) {
      music.play(MUSIC_SITEMODE);
      ccsSiegeKills = 0;
      ccsBossKills = 0;
      // Low profile site action?
      if (activeSquad!.stance == SQUADSTANCE_ANONYMOUS) {
        siteStory!.claimed = 0;
      }
      // Start at entrance to map
      locx = MAPX >> 1;
      locy = 1;
      locz = 0;
      // Second floor start of White House
      if (locations[loc].type == SITE_GOVERNMENT_WHITE_HOUSE &&
          levelMap[locx][locy][locz].flag & SITEBLOCK_BLOCK != 0) {
        locz++;
      }
      // check for sleeper infiltration or map knowledge
      for (int p = 0; p < pool.length; p++) {
        if (pool[p].base == loc || locations[loc].mapped) {
          // make entire site known
          for (int x = 0; x < MAPX; x++) {
            for (int y = 0; y < MAPY; y++) {
              for (int z = 0; z < MAPZ; z++) {
                levelMap[x][y][z].flag |= SITEBLOCK_KNOWN;
              }
            }
          }
          break;
        }
      }
    } else {
      music.play(MUSIC_DEFENSE);
      siteAlarm = 1;
      locations[loc].siege.attacktime = 0;
      locations[loc].siege.kills = 0;
      locations[loc].siege.tanks = 0;
      for (int x = 0; x < MAPX; x++) {
        for (int y = 0; y < MAPY; y++) {
          for (int z = 0; z < MAPZ; z++) {
            if (locations[loc].siege.lightsOff == 0) {
              levelMap[x][y][z].flag |= SITEBLOCK_KNOWN;
            }
            levelMap[x][y][z].flag &= ~SITEBLOCK_LOCKED;
            levelMap[x][y][z].flag &= ~SITEBLOCK_LOOT;
          }
        }
      }
      if (locations[loc].siege.siegetype == SIEGE_FIREMEN) {
        int firesstarted = 0;
        int firex = 0;
        int firey = 0;
        do {
          firex = rng.draw(MAPX);
          firey = rng.draw(MAPY);
          firesstarted++;
          levelMap[firex][firey][0].flag |= SITEBLOCK_FIRE_START;
        } while (levelMap[firex][firey][0].flag &
                    (SITEBLOCK_BLOCK | SITEBLOCK_DOOR | SITEBLOCK_EXIT) ==
                0 &&
            firesstarted < 4);
      }
      chooseSiegeStart();
      // PLACE LOOT
      int lootnum = locations[loc].loot.length;
      if (lootnum > 10) {
        lootnum = 10;
      }
      placeSiegeSupplies(
        lootnum,
        locations[loc].compoundWalls & COMPOUND_TRAPS != 0,
      );
      final siege = locations[loc].siege;
      final tank =
          locations[loc].compoundWalls & COMPOUND_TANKTRAPS == 0 &&
          siege.siegetype == SIEGE_POLICE &&
          siege.escalationstate >= 2;
      if (placeSiegeForces(tank)) siege.tanks = 1;
    }
    await modeSite();
  }

  // Keep the stock random stream on ordinary maps. Bound retries on
  // cramped maps and never erase the level to make room.
  void chooseSiegeStart() {
    const blocked =
        SITEBLOCK_BLOCK |
        SITEBLOCK_DOOR |
        SITEBLOCK_FIRE_START |
        SITEBLOCK_FIRE_PEAK |
        SITEBLOCK_FIRE_END |
        SITEBLOCK_EXIT;
    locz = 0;
    for (int attempt = 0; attempt < 1000; attempt++) {
      locx = MAPX ~/ 2 + rng.draw(25) - 12;
      locy = 15 - rng.draw(3);
      if (levelMap[locx][locy][0].flag & blocked == 0) return;
    }
    for (int y = MAPY - 1; y >= 0; y--) {
      for (int x = 0; x < MAPX; x++) {
        if (levelMap[x][y][0].flag & blocked == 0) {
          locx = x;
          locy = y;
          return;
        }
      }
    }
    // A completely sealed custom floor needs just one playable tile.
    locx = MAPX ~/ 2;
    locy = 15;
    levelMap[locx][locy][0].flag &= ~blocked;
  }

  void placeSiegeSupplies(int loot, bool traps) {
    const blocked = SITEBLOCK_BLOCK | SITEBLOCK_DOOR | SITEBLOCK_EXIT;
    final available = <SiteBlock>{
      for (final column in levelMap)
        for (final stack in column)
          if (stack[0].flag & blocked == 0) stack[0],
    };
    void place(int count, bool trap) {
      // Rejection sampling retains Terra Vitae's placement order, including
      // repeated hits on a pile. A sparse floor has a bounded fallback.
      for (int i = 0; i < count && available.isNotEmpty; i++) {
        SiteBlock? tile;
        for (int attempt = 0; attempt < 1000; attempt++) {
          final candidate = levelMap[rng.draw(MAPX)][rng.draw(MAPY)][0];
          if (available.contains(candidate)) {
            tile = candidate;
            break;
          }
        }
        final chosen = tile ?? rng.pick<SiteBlock>(available.toList());
        if (trap) {
          chosen.siegeflag |= SIEGEFLAG_TRAP;
        } else {
          chosen.flag |= SITEBLOCK_LOOT;
        }
      }
    }

    place(loot, false);
    if (traps) {
      available.removeWhere((tile) => tile.flag & SITEBLOCK_LOOT != 0);
      place(30, true);
    }
  }

  bool placeSiegeForces(bool tank) {
    const center = MAPX ~/ 2;
    bool available(int x, int y) {
      final tile = levelMap[x][y][0];
      return (x != locx || y != locy) &&
          tile.flag & (SITEBLOCK_BLOCK | SITEBLOCK_DOOR | SITEBLOCK_EXIT) ==
              0 &&
          tile.siegeflag &
                  (SIEGEFLAG_UNIT | SIEGEFLAG_HEAVYUNIT | SIEGEFLAG_TRAP) ==
              0;
    }

    final slots = <(int, int)>{
      for (int y = 0; y < 8; y++)
        for (int x = center - 5; x <= center + 5; x++)
          if (available(x, y)) (x, y),
    };
    final tankPlaced = tank && slots.isNotEmpty;
    if (tankPlaced) {
      final (x, y) = slots.contains((center, 1)) ? (center, 1) : slots.first;
      slots.remove((x, y));
      levelMap[x][y][0].siegeflag |= SIEGEFLAG_HEAVYUNIT;
    }
    for (int i = 0; i < 6 && slots.isNotEmpty; i++) {
      var pick = slots.first;
      for (int attempt = 0; attempt < 1000; attempt++) {
        final candidate = (rng.draw(11) + center - 5, rng.draw(8));
        if (slots.contains(candidate)) {
          pick = candidate;
          break;
        }
      }
      slots.remove(pick);
      levelMap[pick.$1][pick.$2][0].siegeflag |= SIEGEFLAG_UNIT;
    }
    return tankPlaced;
  }

  Future<void> modeSite() async {
    int p = 0;
    int u = 0;
    int x = 0;
    if (activeSquad == null) {
      return;
    }
    reloadparty(false);
    showCarPrefs = -1;
    final startingBase = activeSquad!.squad[0]!.base;
    int bailOnBase = 1;
    if (curSite == activeSquad!.squad[0]!.base) {
      bailOnBase = 0;
    }
    knowMap(locx, locy, locz);
    int hostcheck = 0;
    int encounterTimer = 0;
    while (true) {
      int partysize = squadSize(activeSquad);
      int partyalive = squadAlive(activeSquad);
      int hostages = 0;
      int encsize = 0;
      int freeable = 0;
      final enemy = encounters
          .where((e) => e.exists && e.alive && e.enemy())
          .length;
      bool canAddress(Creature target) =>
          target.exists &&
          target.alive &&
          target.type != CREATURE_WORKER_SERVANT &&
          target.type != CREATURE_WORKER_SWEATSHOP;
      String? refusal(Creature target) {
        if (target.cantBluff == 1 &&
            (siteAlarm == 0 ||
                !target.enemy() ||
                target.animalGloss == ANIMALGLOSS_ANIMAL)) {
          return "${target.name} won't talk to you.";
        }
        if (!target.enemy() && siteAlarm != 0 && enemy != 0) {
          return "You have to deal with the enemies first.";
        }
        return null;
      }

      int talkers = 0;
      for (p = 0; p < 6; p++) {
        if (activeSquad!.squad[p] != null) {
          if (activeSquad!.squad[p]!.prisoner != null &&
              activeSquad!.squad[p]!.prisoner!.align != ALIGN_LIBERAL) {
            hostages++;
          }
        }
      }
      for (int e = 0; e < ENCMAX; e++) {
        if (encounters[e].exists && encounters[e].alive) {
          encsize++;
          if (encounters[e].type == CREATURE_WORKER_SERVANT ||
              encounters[e].type == CREATURE_WORKER_FACTORY_CHILD ||
              encounters[e].type == CREATURE_WORKER_SWEATSHOP ||
              encounters[e].name.toString().compareTo("Prisoner") == 0 &&
                  encounters[e].align == 1) {
            freeable++;
          } else if (canAddress(encounters[e]) &&
              refusal(encounters[e]) == null) {
            talkers++;
          }
        }
      }
      int libnum = 0;
      for (p = 0; p < pool.length; p++) {
        if (pool[p].align == 1 &&
            pool[p].alive &&
            pool[p].location == curSite &&
            pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
          libnum++;
        }
      }
      // Let the squad stop stressing out over the encounter if there are no enemies this round
      if (enemy == 0) {
        encounterTimer = 0;
      }
      erase();
      if (locations[curSite].siege.siege != 0) {
        music.play(MUSIC_DEFENSE);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(0, 0);
        addText(locations[curSite].getName(-1, true));
        addText(", Level ");
        addText(locz + 1);
        addText(": Escape or Engage");
      } else {
        if (postAlarmTimer > 80) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else if (postAlarmTimer > 60) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(0, 0);
        addText(locations[curSite].getName(-1, true));
        addText(", Level ");
        addText(locz + 1);
        if (postAlarmTimer > 80) {
          if (siteStory!.godeeplong < 2) {
            siteStory!.godeeplong += 2;
          }
          switch (locations[curSite].type) {
            case SITE_GOVERNMENT_ARMYBASE:
              addText(": SOLDIERS AND TANKS RESPONDING");
            case SITE_GOVERNMENT_WHITE_HOUSE:
              addText(": SECRET SERVICE RESPONDING");
            case SITE_GOVERNMENT_INTELLIGENCEHQ:
            case SITE_RESIDENTIAL_TERRAVITAE:
            case SITE_BUSINESS_TERRAVITAE:
              addText(": AGENTS RESPONDING");
            case SITE_CORPORATE_HEADQUARTERS:
            case SITE_CORPORATE_HOUSE:
            case SITE_OUTDOOR_WILDERNESS:
              addText(": MERCENARIES RESPONDING");
            case SITE_MEDIA_AMRADIO:
            case SITE_MEDIA_CABLENEWS:
            case SITE_BUSINESS_CHURCH:
              addText(": ANGRY MOB RESPONDING");
            case SITE_BUSINESS_CRACKHOUSE:
              addText(": GANG MEMBERS RESPONDING");
            case SITE_RESIDENTIAL_RESERVATION:
              addText(": RESERVATION POLICE RESPONDING");
            case SITE_OUTDOOR_PLAZA:
              if (laws[LAW_SUPERHUMANS].abs() == 2) {
                addText(": SUPERHEROES RESPONDING");
              } else if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                addText(": DEATH SQUADS RESPONDING");
              } else {
                addText(": POLICE RESPONDING");
              }
            case SITE_RESIDENTIAL_MAFIA:
              addText(": MOBSTERS RESPONDING");
              continue fallThrough0To9;
            fallThrough0To9:
            case SITE_EVIL_SUPERVILLAIN:
              addText(": MINIONS RESPONDING");
              continue fallThrough0To10;
            fallThrough0To10:
            case SITE_GOVERNMENT_POLICESTATION:
            default:
              if (locations[curSite].renting == RENTING_CCS) {
                addText(": CCS VIGILANTIES RESPONDING");
              } else if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                addText(": DEATH SQUADS RESPONDING");
              } else {
                addText(": POLICE RESPONDING");
              }
          }
          music.play(MUSIC_HEAVYCOMBAT);
        } else if (postAlarmTimer > 60) {
          addText(": CONSERVATIVE REINFORCEMENTS INCOMING");
          music.play(MUSIC_ALARMED);
        } else if (siteAlienate == 1) {
          addText(": ALIENATED MASSES");
          music.play(MUSIC_ALARMED);
        } else if (siteAlienate == 2) {
          addText(": ALIENATED EVERYONE");
          music.play(MUSIC_ALARMED);
        } else if (siteAlarm != 0) {
          addText(": CONSERVATIVES ALARMED");
          music.play(MUSIC_ALARMED);
        } else if (siteAlarmTimer == 0) {
          addText(": CONSERVATIVES SUSPICIOUS");
          music.play(MUSIC_SUSPICIOUS);
        } else {
          music.play(MUSIC_SITEMODE);
        }
      }
      // PRINT PARTY
      if (partyalive == 0) {
        partyStatus = -1;
      }
      printParty();
      // PRINT SITE INSTRUCTIONS
      if (partyalive > 0) {
        if (enemy == 0 || siteAlarm == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(9, 1);
        addText("W,A,D,X - Move");
        if (partysize > 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(11, 1);
        addText("O - Change the squad's Liberal order");
        if (partysize > 0 && (partyStatus == -1 || partysize > 1)) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(12, 1);
        addText("# - Check the status of a squad Liberal");
        if (partyStatus != -1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(13, 1);
        addText("0 - Show the squad's Liberal status");
        if (groundLoot.isNotEmpty ||
            levelMap[locx][locy][locz].flag & SITEBLOCK_LOOT != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(9, 17);
        addText("G - Get Loot");
        if (groundLoot.isNotEmpty ||
            levelMap[locx][locy][locz].flag & SITEBLOCK_LOOT != 0) {
          markChoice(9, 17, 12, Key.g);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(10, 17);
        addText("N - Options");
        markChoice(10, 17, 11, Key.n);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(9, 32);
        addText("M - Map");
        markChoice(9, 32, 7, Key.m);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(10, 32);
        addText("S - Wait");
        markChoice(10, 32, 8, Key.s);
        if (enemy == 0 || siteAlarm == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(10, 42);
        addText("L - Reload");
        if (enemy == 0 || siteAlarm == 0) {
          markChoice(10, 42, 10, Key.l);
        }
        if (enemy != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(13, 42);
        addText("K - Kidnap");
        if (enemy != 0) {
          markChoice(13, 42, 10, Key.k);
        }
        if (talkers != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(14, 17);
        addText("T - Talk");
        if (talkers != 0) {
          markChoice(14, 17, 8, Key.t);
        }
        bool graffiti = false;
        if (levelMap[locx][locy][locz].special != -1 &&
            levelMap[locx][locy][locz].special !=
                SPECIAL_CLUB_BOUNCER_SECONDVISIT) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else if (levelMap[locx][locy][locz].flag &
                (SITEBLOCK_GRAFFITI | SITEBLOCK_BLOODY2) ==
            0) {
          if (levelMap[locx + 1][locy][locz].flag & SITEBLOCK_BLOCK != 0 ||
              levelMap[locx - 1][locy][locz].flag & SITEBLOCK_BLOCK != 0 ||
              levelMap[locx][locy + 1][locz].flag & SITEBLOCK_BLOCK != 0 ||
              levelMap[locx][locy - 1][locz].flag & SITEBLOCK_BLOCK != 0) {
            int i = 0;
            for (i = 0; i < 6; i++) {
              if (activeSquad!.squad[i] == null) {
                i = 6;
              } else if (activeSquad!.squad[i]!.getWeapon().canGraffiti()) {
                setColor(COLOR_WHITE, COLOR_BLACK, false, false);
                graffiti = true;
                break;
              }
            }
            if (i == 6) {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            }
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(11, 42);
        if (graffiti) {
          addText("U - Graffiti");
        } else {
          addText("U - Use");
        }
        move(12, 42);
        if (enemy != 0 && siteAlarm != 0) {
          bool evade = false;
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          for (int e = 0; e < ENCMAX; e++) {
            if (encounters[e].exists &&
                encounters[e].alive &&
                encounters[e].cantBluff == 2) {
              evade = true;
              break;
            }
          }
          if (!evade) {
            addText("V - Sneak");
          } else {
            addText("V - Run");
          }
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          addText("V - Evade");
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(9, 42);
        addText("E - Equip");
        markChoice(9, 42, 9, Key.e);
        if (enemy != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(14, 1);
        addText("F - Fight!");
        if (enemy != 0) {
          markChoice(14, 1, 10, Key.f);
        }
        if (enemy != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(15, 1);
        addText("H - Aim head!");
        if (enemy != 0) {
          markChoice(15, 1, 13, Key.h);
        }
        if (enemy != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(15, 17);
        addText("B - Aim legs!");
        if (enemy != 0) {
          markChoice(15, 17, 13, Key.b);
        }
        if (locations[curSite].siege.siege == 0) {
          if (freeable != 0 && (enemy == 0 || siteAlarm == 0)) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            move(14, 32);
            addText("R - Release oppressed");
          } else {
            if (hostages != 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            } else {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            }
            move(14, 32);
            addText("R - Release hostage");
          }
        } else {
          if (libnum > 6) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
          move(14, 32);
          addText("R - Reorganize");
        }
      } else {
        // DESTROY ALL CARS BROUGHT ALONG WITH PARTY
        if (locations[curSite].siege.siege == 0) {
          for (int p = 0; p < 6; p++) {
            if (activeSquad!.squad[p] == null) {
              continue;
            }
            if (activeSquad!.squad[p]!.carId != -1) {
              removeEntry(vehicles, idGetcar(activeSquad!.squad[p]!.carId));
            }
          }
        }
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] == null) {
            continue;
          }
          activeSquad!.squad[p]!.squadId = -1;
          activeSquad!.squad[p]!.location = -1;
          activeSquad!.squad[p] = null;
        }
        await endCheck(-2);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(9, 1);
        addText("C - Reflect on your Conservative ineptitude");
      }
      // PRINT SITE MAP
      printsitemap(locx, locy, locz);
      // CHECK IF YOU HAVE A SQUIRMING AMATEUR HOSTAGE
      // hostcheck SHOULD ONLY BE 1 WHEN A NEWENC IS CREATED
      if (hostcheck != 0) {
        int havehostage = 0;
        // Check your whole squad
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] != null) {
            // If they're unarmed and dragging someone
            if (activeSquad!.squad[p]!.prisoner != null &&
                !activeSquad!.squad[p]!.getWeapon().canThreatenHostages()) {
              // And that someone is not an LCS member
              if (activeSquad!.squad[p]!.prisoner!.squadId == -1) {
                // They scream for help -- flag them kidnapped, cause alarm
                activeSquad!.squad[p]!.prisoner!.flag |= CREATUREFLAG_KIDNAPPED;
                if (activeSquad!.squad[p]!.prisoner!.type ==
                    CREATURE_RADIOPERSONALITY) {
                  offendedAmradio++;
                }
                if (activeSquad!.squad[p]!.prisoner!.type ==
                    CREATURE_NEWSANCHOR) {
                  offendedCablenews++;
                }
                havehostage = 1;
              }
            }
          }
        }
        if (havehostage != 0) {
          await alienationCheck(1);
          siteCrime += 5;
          criminalizeParty(LAWFLAG_KIDNAPPING);
        }
        hostcheck = 0;
        clearMessageArea(true);
      }
      if (foughtThisRound != 0) {
        gameLog.newline();
      }
      foughtThisRound = 0;
      int c = 0;
      if (levelMap[locx][locy][locz].special == SPECIAL_CLUB_BOUNCER) {
        if (locations[curSite].renting == RENTING_PERMANENT) {
          levelMap[locx][locy][locz].special = SPECIAL_NONE;
          c = await getKey();
        } else {
          c = Key.s;
        }
      } else {
        c = await getKey();
      }
      if (partyalive == 0 && c == Key.c) {
        // END OF GAME CHECK
        if (await endCheck(-1) == 0) {
          if (locations[curSite].siege.siege != 0) {
            if (locations[curSite].siege.underattack != 0) {
              siteStory!.type = NEWSSTORY_SQUAD_KILLED_SIEGEATTACK;
            } else {
              siteStory!.type = NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE;
            }
          } else if (locations[curSite].siege.siege == 0) {
            siteStory!.type = NEWSSTORY_SQUAD_KILLED_SITE;
            await resolvesite(startingBase);
          }
          mode = GAMEMODE_BASE;
          showCarPrefs = 0;
          return;
        }
      }
      if (partyalive > 0) {
        final olocx = locx;
        final olocy = locy;
        final olocz = locz;
        int override = 0;
        if (c == Key.v && enemy != 0 && siteAlarm != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("Which way?  (W,A,D, and X to move, ENTER to abort)");
          while (true) {
            final c2 = await getKey();
            if (c2 == Key.w ||
                c2 == Key.a ||
                c2 == Key.d ||
                c2 == Key.x ||
                c2 == KEY_LEFT ||
                c2 == KEY_RIGHT ||
                c2 == KEY_UP ||
                c2 == KEY_DOWN) {
              c = c2;
              override = 1;
              break;
            }
            if (c2 == ENTER || c2 == ESC || c2 == SPACEBAR) {
              break;
            }
          }
        }
        if ((c == Key.w || c == KEY_UP) &&
            locy > 0 &&
            (enemy == 0 || siteAlarm == 0 || override != 0)) {
          if (levelMap[locx][locy - 1][locz].flag & SITEBLOCK_BLOCK == 0) {
            locy--;
          }
        }
        if ((c == Key.a || c == KEY_LEFT) &&
            locx > 0 &&
            (enemy == 0 || siteAlarm == 0 || override != 0)) {
          if (levelMap[locx - 1][locy][locz].flag & SITEBLOCK_BLOCK == 0) {
            locx--;
          }
        }
        if ((c == Key.d || c == KEY_RIGHT) &&
            locx < MAPX - 1 &&
            (enemy == 0 || siteAlarm == 0 || override != 0)) {
          if (levelMap[locx + 1][locy][locz].flag & SITEBLOCK_BLOCK == 0) {
            locx++;
          }
        }
        if ((c == Key.x || c == KEY_DOWN) &&
            locy < MAPY - 1 &&
            (enemy == 0 || siteAlarm == 0 || override != 0)) {
          if (levelMap[locx][locy + 1][locz].flag & SITEBLOCK_BLOCK == 0) {
            locy++;
          }
        }
        if (c == Key.k && enemy != 0) {
          await kidnapAttempt();
        }
        if (c == Key.u) {
          if (levelMap[locx][locy][locz].special != -1) {
            switch (levelMap[locx][locy][locz].special) {
              case SPECIAL_LAB_COSMETICS_CAGEDANIMALS:
                await specialLabCosmeticsCagedanimals();
              case SPECIAL_NUCLEAR_ONOFF:
                await specialNuclearOnoff();
              case SPECIAL_LAB_GENETIC_CAGEDANIMALS:
                await specialLabGeneticCagedanimals();
              case SPECIAL_POLICESTATION_LOCKUP:
                await specialPolicestationLockup();
              case SPECIAL_COURTHOUSE_LOCKUP:
                await specialCourthouseLockup();
              case SPECIAL_COURTHOUSE_JURYROOM:
                await specialCourthouseJury();
              case SPECIAL_PRISON_CONTROL:
              case SPECIAL_PRISON_CONTROL_LOW:
              case SPECIAL_PRISON_CONTROL_MEDIUM:
              case SPECIAL_PRISON_CONTROL_HIGH:
                await specialPrisonControl(levelMap[locx][locy][locz].special);
              case SPECIAL_INTEL_SUPERCOMPUTER:
                await specialIntelSupercomputer();
              case SPECIAL_SWEATSHOP_EQUIPMENT:
                await specialSweatshopEquipment();
              case SPECIAL_POLLUTER_EQUIPMENT:
                await specialPolluterEquipment();
              case SPECIAL_HOUSE_PHOTOS:
                await specialHousePhotos();
              case SPECIAL_ARMORY:
                await specialArmory();
              case SPECIAL_CORPORATE_FILES:
                await specialCorporateFiles();
              case SPECIAL_RADIO_BROADCASTSTUDIO:
                await specialRadioBroadcaststudio();
              case SPECIAL_NEWS_BROADCASTSTUDIO:
                await specialNewsBroadcaststudio();
              case SPECIAL_SIGN_ONE:
                await specialReadsign(SPECIAL_SIGN_ONE);
              case SPECIAL_SIGN_TWO:
                await specialReadsign(SPECIAL_SIGN_TWO);
              case SPECIAL_SIGN_THREE:
                await specialReadsign(SPECIAL_SIGN_THREE);
              case SPECIAL_STAIRS_UP:
                locz++;
              case SPECIAL_STAIRS_DOWN:
                locz--;
              case SPECIAL_DISPLAY_CASE:
                await specialDisplayCase();
              case SPECIAL_SECURITY_CHECKPOINT:
                await specialSecurityCheckpoint();
              case SPECIAL_SECURITY_METALDETECTORS:
                await specialSecurityMetaldetectors();
              case SPECIAL_SECURITY_SECONDVISIT:
                await specialSecuritySecondvisit();
              case SPECIAL_BANK_VAULT:
                await specialBankVault();
              case SPECIAL_BANK_TELLER:
                await specialBankTeller();
              case SPECIAL_BANK_MONEY:
                await specialBankMoney();
              case SPECIAL_CCS_BOSS:
                await specialCcsBoss();
              case SPECIAL_OVAL_OFFICE_NW:
              case SPECIAL_OVAL_OFFICE_NE:
              case SPECIAL_OVAL_OFFICE_SW:
              case SPECIAL_OVAL_OFFICE_SE:
                await specialOvalOffice();
              case SPECIAL_TV_FOUNDER_OFFICE:
                await specialTerraVitaeOffice();
              case SPECIAL_TV_FOUNDER_BEDROOM:
                await specialTerraVitaeBed();
              case SPECIAL_WILDERNESS_TREE:
                await specialWildernessTree();
              case SPECIAL_CHURCH_ALTAR:
                await specialChurchAltar();
              case SPECIAL_MAFIA_FILES:
                await specialMafiaFiles();
              case SPECIAL_MAFIA_DON:
                await specialMafiaDon();
              case SPECIAL_CHURCH_SAFE:
                await specialChurchSafe();
              case SPECIAL_MOVIES_SCRIPT:
                await specialMoviesScript();
              case SPECIAL_MOVIES_FUNDS:
                await specialMoviesFunds();
              case SPECIAL_MOVIES_LEAD:
                await specialMoviesLead();
              case SPECIAL_MOVIES_DIRECTOR:
                await specialMoviesDirector();
            }
          } else if (levelMap[locx][locy][locz].flag &
                      (SITEBLOCK_GRAFFITI | SITEBLOCK_BLOODY2) ==
                  0 &&
              (levelMap[locx + 1][locy][locz].flag & SITEBLOCK_BLOCK != 0 ||
                  levelMap[locx - 1][locy][locz].flag & SITEBLOCK_BLOCK != 0 ||
                  levelMap[locx][locy + 1][locz].flag & SITEBLOCK_BLOCK != 0 ||
                  levelMap[locx][locy - 1][locz].flag & SITEBLOCK_BLOCK != 0)) {
            int spray = 0;
            for (int i = 0; i < 6; i++) {
              if (activeSquad!.squad[i] == null) {
                break;
              }
              if (activeSquad!.squad[i]!.getWeapon().canGraffiti()) {
                spray = 1;
                break;
              }
            }
            if (spray != 0) {
              await specialGraffiti();
              if (enemy != 0 && siteAlarm != 0) {
                await enemyAttack();
              }
            }
          }
        }
        if (c == Key.t && talkers != 0) {
          int forcesp = -1;
          int forcetk = -1;
          for (int p = 0; p < 6; p++) {
            if (activeSquad!.squad[p] != null) {
              if (activeSquad!.squad[p]!.alive) {
                if (forcesp == -1) {
                  forcesp = p;
                } else {
                  forcesp = -2;
                }
              }
            }
          }
          for (int e = 0; e < ENCMAX; e++) {
            if (canAddress(encounters[e]) && refusal(encounters[e]) == null) {
              forcetk = forcetk == -1 ? e : -2;
            }
          }
          if (forcetk != -1 && forcesp != -1) {
            int tk = -1;
            int sp = -1;
            if (forcesp == -2) {
              clearCommandArea();
              clearMessageArea(true);
              clearMapArea(true, true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(9, 1);
              addText("Which Liberal will speak?");
              move(9, 50);
              addText("Issues");
              move(9, 60);
              addText("Dating");
              move(9, 70);
              addText("Bluff");
              while (true) {
                int y = 11;
                for (int p = 0; p < 6; p++) {
                  if (activeSquad!.squad[p] != null) {
                    if (activeSquad!.squad[p]!.alive) {
                      move(y, 1);
                      addChar((p + Key.num1).toSigned(8));
                      addText(" - ");
                      addText(activeSquad!.squad[p]!.name);
                      markChoice(
                        y,
                        1,
                        math.min(49, 4 + activeSquad!.squad[p]!.name.length),
                        Key.num1 + p,
                      );
                      move(y, 50);
                      addText(
                        activeSquad!.squad[p]!.getAttribute(
                                  ATTRIBUTE_CHARISMA,
                                  true,
                                ) ~/
                                2 +
                            activeSquad!.squad[p]!.getSkill(SKILL_PERSUASION),
                      );
                      move(y, 60);
                      addText(
                        activeSquad!.squad[p]!.getAttribute(
                                  ATTRIBUTE_CHARISMA,
                                  true,
                                ) ~/
                                2 +
                            activeSquad!.squad[p]!.getSkill(SKILL_SEDUCTION),
                      );
                      move(y++, 70);
                      addText(
                        activeSquad!.squad[p]!.getAttribute(
                                  ATTRIBUTE_CHARISMA,
                                  true,
                                ) ~/
                                2 +
                            activeSquad!.squad[p]!.getSkill(SKILL_DISGUISE),
                      );
                    }
                  }
                }

                final c = await getKey();
                if (c >= Key.num1 && c <= Key.num6) {
                  sp = c - Key.num1;
                  if (activeSquad!.squad[sp] != null) {
                    if (activeSquad!.squad[sp]!.alive) {
                      break;
                    }
                  }
                }
                if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
                  sp = -1;
                  break;
                }
              }
            } else {
              sp = forcesp;
            }
            if (sp != -1) {
              if (forcetk == -2) {
                while (true) {
                  clearCommandArea();
                  clearMessageArea(true);
                  clearMapArea(true, true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(9, 1);
                  addText("To whom?");
                  int x = 1;
                  int y = 11;
                  for (int t = 0; t < ENCMAX; t++) {
                    if (encounters[t].exists) {
                      if (canAddress(encounters[t]) &&
                          refusal(encounters[t]) == null) {
                        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                        move(y, x);
                        addChar((t + upperA).toSigned(8));
                        addText(" - ");
                        switch (encounters[t].align) {
                          case ALIGN_CONSERVATIVE:
                            setColor(COLOR_RED, COLOR_BLACK, true, false);
                          case ALIGN_LIBERAL:
                            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
                          case ALIGN_MODERATE:
                            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                        }
                        addText(encounters[t].name);
                        addAge(encounters[t]);
                        markChoice(
                          y,
                          x,
                          math.min(30, 4 + encounters[t].name.length),
                          Key.a + t,
                        );
                        y++;
                        if (y == 17) {
                          y = 11;
                          x += 30;
                        }
                      } else {
                        y++;
                        if (y == 17) {
                          y = 11;
                          x += 30;
                        }
                      }
                    }
                  }
                  final c = await getKey();
                  if (c >= Key.a && c <= Key.z) {
                    tk = c - Key.a;
                    if (tk < ENCMAX && canAddress(encounters[tk])) {
                      final why = refusal(encounters[tk]);
                      if (why == null) break;
                      clearCommandArea();
                      clearMessageArea(true);
                      clearMapArea(true, true);
                      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                      move(9, 1);
                      addText(why);
                      await getKey();
                    }
                  }
                  if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
                    tk = -1;
                    break;
                  }
                }
              } else {
                tk = forcetk;
              }
              if (tk != -1) {
                if (await talk(activeSquad!.squad[sp]!, tk) != 0) {
                  if (enemy != 0 && siteAlarm != 0) {
                    await enemyAttack();
                  } else if (enemy != 0) {
                    await disguiseCheck(encounterTimer);
                  }
                  await creatureAdvance();
                  encounterTimer++;
                }
              }
            }
          }
        }
        if (c == Key.l && (enemy == 0 || siteAlarm == 0)) {
          reloadparty(true);
          printParty();
          refresh();
          await creatureAdvance();
          encounterTimer++;
        }
        if (c == Key.o && partysize > 1) {
          await orderParty();
        }
        if (c == Key.num0) {
          partyStatus = -1;
        }
        if (c == Key.m) {
          for (int x = 0; x < MAPX; x++) {
            for (int y = 0; y < MAPY; y++) {
              if (levelMap[x][y][locz].flag & SITEBLOCK_KNOWN != 0) {
                move(y + 1, x + 5);
                if (x == locx && y == locy) {
                  setColor(COLOR_GREEN, COLOR_BLACK, true, false);
                  addChar(1);
                } else {
                  setColor(COLOR_WHITE, COLOR_BLACK, false, false);
                  if (levelMap[x][y][locz].flag & SITEBLOCK_BLOCK != 0) {
                    setColor(COLOR_WHITE, COLOR_WHITE, false, false);
                    addChar(Key.space);
                  } else if (levelMap[x][y][locz].flag & SITEBLOCK_DOOR != 0) {
                    if (levelMap[x][y][locz].flag & SITEBLOCK_METAL != 0) {
                      setColor(COLOR_WHITE, COLOR_WHITE, true, false);
                    } else if (levelMap[x][y][locz].flag & SITEBLOCK_CLOCK !=
                            0 &&
                        levelMap[x][y][locz].flag & SITEBLOCK_LOCKED != 0) {
                      setColor(COLOR_RED, COLOR_BLACK, false, false);
                    } else if (levelMap[x][y][locz].flag & SITEBLOCK_KLOCK !=
                            0 &&
                        levelMap[x][y][locz].flag & SITEBLOCK_LOCKED != 0) {
                      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
                    } else {
                      setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
                    }
                    if (x < MAPX - 1 &&
                            levelMap[x + 1][y][locz].flag & SITEBLOCK_BLOCK !=
                                0 ||
                        x > 0 &&
                            levelMap[x - 1][y][locz].flag & SITEBLOCK_BLOCK !=
                                0) {
                      addChar(205);
                    } else {
                      addChar(186);
                    }
                  } else if (levelMap[x][y][locz].siegeflag &
                              SIEGEFLAG_HEAVYUNIT !=
                          0 &&
                      locations[curSite].compoundWalls & COMPOUND_CAMERAS !=
                          0 &&
                      locations[curSite].siege.camerasOff == 0) {
                    setColor(COLOR_RED, COLOR_BLACK, true, false);
                    addChar(157);
                  } else if (levelMap[x][y][locz].siegeflag & SIEGEFLAG_UNIT !=
                          0 &&
                      locations[curSite].compoundWalls & COMPOUND_CAMERAS !=
                          0 &&
                      locations[curSite].siege.camerasOff == 0) {
                    setColor(COLOR_RED, COLOR_BLACK, true, false);
                    addChar(2);
                  } else if (levelMap[x][y][locz].siegeflag &
                              SIEGEFLAG_UNIT_DAMAGED !=
                          0 &&
                      locations[curSite].compoundWalls & COMPOUND_CAMERAS !=
                          0 &&
                      locations[curSite].siege.camerasOff == 0) {
                    setColor(COLOR_RED, COLOR_BLACK, false, false);
                    addChar(2);
                  } else if (levelMap[x][y][locz].special ==
                      SPECIAL_STAIRS_UP) {
                    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                    addChar(24);
                  } else if (levelMap[x][y][locz].special ==
                      SPECIAL_STAIRS_DOWN) {
                    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                    addChar(25);
                  } else if (levelMap[x][y][locz].special != -1) {
                    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                    addChar(33);
                  } else if (levelMap[x][y][locz].siegeflag & SIEGEFLAG_TRAP !=
                      0) {
                    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                    addChar(33);
                  } else if (levelMap[x][y][locz].flag & SITEBLOCK_LOOT != 0) {
                    setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
                    addChar(36);
                  } else {
                    addChar(Key.space);
                  }
                }
              } else {
                setColor(COLOR_BLACK, COLOR_BLACK, true, false);
                move(y + 1, x + 5);
                addChar(219);
              }
            }
          }
          await getKey();
        }
        if (enemy != 0 && (c == Key.f || c == Key.h || c == Key.b)) {
          // Cops can subdue and arrest the squad.
          bool subdue = false;
          for (int i = 0; i < ENCMAX; i++) {
            if (encounters[i].exists &&
                encounters[i].alive &&
                encounters[i].enemy() &&
                encounters[i].blood > 60 &&
                encounters[i].type == CREATURE_COP) {
              subdue = true;
              // Don't subdue squad if someone is still in good condition.
              for (int j = 0; j < 6; j++) {
                if (activeSquad!.squad[j] != null &&
                    activeSquad!.squad[j]!.alive &&
                    activeSquad!.squad[j]!.blood > 40) {
                  subdue = false;
                  break;
                }
              }
              break;
            }
          }
          if (subdue) {
            await fightSubdued();
          } else {
            await youAttack(c);
            await enemyAttack();
            await creatureAdvance();
            encounterTimer++;
          }
        }
        if (c == Key.r && locations[curSite].siege.siege != 0 && libnum > 6) {
          await assembleSquad(activeSquad);
          autoPromote(curSite);
        } else if (freeable != 0 &&
            (enemy == 0 || siteAlarm == 0) &&
            c == Key.r &&
            locations[curSite].siege.siege == 0) {
          int followers = 0;
          int actgot = 0;
          if (enemy != 0) {
            siteAlarm = 1;
          }
          bool flipstart = false;
          bool freed = false;
          do {
            flipstart = false;
            freed = false;
            for (int e = 0; e < ENCMAX; e++) {
              if (!encounters[e].exists) {
                break;
              }
              if ((encounters[e].type == CREATURE_WORKER_SERVANT ||
                      encounters[e].type == CREATURE_WORKER_FACTORY_CHILD ||
                      encounters[e].type == CREATURE_WORKER_SWEATSHOP ||
                      encounters[e].name.toString().compareTo("Prisoner") ==
                              0 &&
                          encounters[e].align == 1) &&
                  !flipstart) {
                if (encounters[e].name.toString().compareTo("Prisoner") == 0) {
                  siteAlarm = 1;
                  criminalize(encounters[e], LAWFLAG_ESCAPED);
                }
                followers++;
                flipstart = true;
                freed = true;
                if (partysize < 6) {
                  int i = 0;
                  // Check for people who can recruit followers
                  for (i = 0; i < 6; i++) {
                    if (activeSquad!.squad[i] != null) {
                      if (subordinatesLeft(activeSquad!.squad[i]!) != 0) {
                        break;
                      }
                    }
                  }
                  // If someone can, add this person as a newly recruited Liberal!
                  if (i != 6) {
                    final newcr = Creature(this);
                    newcr.copyFrom(encounters[e]);
                    newcr.nameCreature();
                    newcr.location = activeSquad!.squad[i]!.location;
                    newcr.base = activeSquad!.squad[i]!.base;
                    newcr.hireId = activeSquad!.squad[i]!.id;
                    pool.add(newcr);
                    statRecruits++;
                    for (int p = 0; p < 6; p++) {
                      if (activeSquad!.squad[p] == null) {
                        activeSquad!.squad[p] = newcr;
                        newcr.squadId = activeSquad!.id;
                        break;
                      }
                    }
                    actgot++;
                    partysize++;
                  }
                }
              }
              if (flipstart) {
                if (e < ENCMAX - 1) {
                  encounters[e].copyFrom(encounters[e + 1]);
                }
              }
            }
            if (flipstart) {
              encounters[ENCMAX - 1].exists = false;
            }
            if (freed) {
              int time = 20 + rng.draw(10);
              if (time < 1) {
                time = 1;
              }
              if (siteAlarmTimer > time || siteAlarmTimer == -1) {
                siteAlarmTimer = time;
              }
            }
          } while (freed);
          if (followers > 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("You free ", gameLog);
            if (followers > 1) {
              addText("some Oppressed Liberals", gameLog);
            } else {
              addText("an Oppressed Liberal", gameLog);
            }
            addText(" from the Conservatives.", gameLog);
            gameLog.newline();
            if (actgot < followers) {
              await getKey();
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              if (actgot == 0 && followers > 1) {
                addText("They all leave", gameLog);
              } else if (followers - actgot > 1) {
                addText("Some leave", gameLog);
              } else if (actgot == 0) {
                addText("The Liberal leaves", gameLog);
              } else {
                addText("One Liberal leaves", gameLog);
              }
              addText(" you, feeling safer getting out alone.", gameLog);
              gameLog.newline();
            }
            await getKey();
          }
        } else if (c == Key.r && hostages != 0) {
          await releaseHostage();
        }
        if (c >= Key.num1 && c <= Key.num6) {
          if (activeSquad!.squad[c - Key.num1] != null) {
            if (partyStatus == c - Key.num1) {
              await fullStatus(partyStatus);
            } else {
              partyStatus = (c - Key.num1).toSigned(16);
            }
          }
        }
        if (c == Key.e) {
          mapShowing = false;
          await equip(activeSquad!.loot, -1);
          if (enemy != 0 && siteAlarm != 0) {
            await enemyAttack();
          } else if (enemy != 0) {
            await disguiseCheck(encounterTimer);
          }
          await creatureAdvance();
          encounterTimer++;
          mapShowing = true;
        }
        if (c == Key.g &&
            (groundLoot.isNotEmpty ||
                levelMap[locx][locy][locz].flag & SITEBLOCK_LOOT != 0)) {
          bool tookground = false;
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_LOOT != 0) {
            levelMap[locx][locy][locz].flag &= ~SITEBLOCK_LOOT;
            if (locations[curSite].siege.siege != 0) {
              // GRAB SOME OF THE BASE LOOT
              int lcount = 1;
              for (int x = 0; x < MAPX; x++) {
                for (int y = 0; y < MAPY; y++) {
                  for (int z = 0; z < MAPZ; z++) {
                    if (levelMap[x][y][z].flag & SITEBLOCK_LOOT != 0) {
                      lcount++;
                    }
                  }
                }
              }
              int lplus = locations[curSite].loot.length ~/ lcount;
              if (lcount == 1) {
                lplus = locations[curSite].loot.length;
              }
              Item? it;
              int b = 0;
              for (; lplus > 0; lplus--) {
                b = rng.draw(locations[curSite].loot.length);
                it = locations[curSite].loot[b];
                activeSquad!.loot.add(it);
                locations[curSite].loot.removeAt(b);
              }
            } else {
              int time = 20 + rng.draw(10);
              if (time < 1) {
                time = 1;
              }
              if (siteAlarmTimer > time || siteAlarmTimer == -1) {
                siteAlarmTimer = time;
              }
              Item? item;
              String newLootType = '';
              String newWeaponType = '';
              String newArmorType = '';
              switch (siteType) {
                case SITE_RESIDENTIAL_TENEMENT:
                case SITE_RESIDENTIAL_RESERVATION:
                  if (rng.draw(25) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_BASEBALLBAT",
                      "WEAPON_CROWBAR",
                      "WEAPON_SHANK",
                      "WEAPON_SYRINGE",
                      "WEAPON_CHAIN",
                      "WEAPON_GUITAR",
                      "WEAPON_SPRAYCAN",
                    ];
                    newWeaponType = rng.pick(rndWeps);
                  } else if (rng.draw(20) == 0) {
                    final rndArmors = <String>[
                      "ARMOR_CHEAPDRESS",
                      "ARMOR_CHEAPSUIT",
                      "ARMOR_CLOTHES",
                      "ARMOR_TRENCHCOAT",
                      "ARMOR_WORKCLOTHES",
                      "ARMOR_TOGA",
                      "ARMOR_PRISONER",
                    ];
                    newArmorType = rng.pick(rndArmors);
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_KIDART";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_DIRTYSOCK";
                  } else {
                    newLootType = "LOOT_FAMILYPHOTO";
                  }
                case SITE_BUSINESS_BANK:
                  if (rng.draw(4) == 0) {
                    newLootType = "LOOT_WATCH";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_RESIDENTIAL_APARTMENT:
                  if (rng.draw(25) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_BASEBALLBAT",
                      "WEAPON_REVOLVER_38",
                      "WEAPON_REVOLVER_44",
                      "WEAPON_NIGHTSTICK",
                      "WEAPON_GUITAR",
                    ];
                    newWeaponType = rng.pick(rndWeps);
                  } else if (rng.draw(20) == 0) {
                    final rndArmors = <String>[
                      "ARMOR_CHEAPDRESS",
                      "ARMOR_CHEAPSUIT",
                      "ARMOR_CLOTHES",
                      "ARMOR_TRENCHCOAT",
                      "ARMOR_WORKCLOTHES",
                      "ARMOR_CLOWNSUIT",
                      "ARMOR_ELEPHANTSUIT",
                      "ARMOR_DONKEYSUIT",
                    ];
                    newArmorType = rng.pick(rndArmors);
                  } else if (rng.draw(5) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(4) == 0) {
                    newLootType = "LOOT_SILVERWARE";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_TRINKET";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_CHEAPJEWELERY";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
                  if (rng.draw(30) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_BASEBALLBAT",
                      "WEAPON_COMBATKNIFE",
                      "WEAPON_DAISHO",
                      "WEAPON_SHOTGUN_PUMP",
                      "WEAPON_REVOLVER_44",
                      "WEAPON_SEMIPISTOL_45",
                      "WEAPON_SEMIRIFLE_AR15",
                      "WEAPON_AUTORIFLE_M16",
                    ];
                    // make sure the number of types matches the random range...
                    newWeaponType = rndWeps[rng.draw(6 - laws[LAW_GUNCONTROL])];
                  } else if (rng.draw(20) == 0) {
                    final rndArmors = <String>[
                      "ARMOR_EXPENSIVEDRESS",
                      "ARMOR_BLACKDRESS",
                      "ARMOR_EXPENSIVESUIT",
                      "ARMOR_BLACKSUIT",
                      "ARMOR_BONDAGEGEAR",
                      "ARMOR_CIVILLIANARMOR",
                      "ARMOR_BLACKROBE",
                      "ARMOR_LABCOAT",
                    ];
                    newArmorType = rng.pick(rndArmors);
                  } else if (rng.draw(10) == 0) {
                    newLootType = "LOOT_EXPENSIVEJEWELERY";
                  } else if (rng.draw(5) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(4) == 0) {
                    newLootType = "LOOT_SILVERWARE";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_PDA";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_CHEAPJEWELERY";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_LABORATORY_COSMETICS:
                case SITE_INDUSTRY_NUCLEAR:
                case SITE_LABORATORY_GENETIC:
                  if (rng.draw(20) == 0) {
                    newLootType = "LOOT_RESEARCHFILES";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_LABEQUIPMENT";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_COMPUTER";
                  } else if (rng.draw(5) == 0) {
                    newLootType = "LOOT_PDA";
                  } else if (rng.draw(5) == 0) {
                    newLootType = "LOOT_CHEMICAL";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_GOVERNMENT_POLICESTATION:
                  if (rng.draw(25) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_NIGHTSTICK",
                      "WEAPON_NIGHTSTICK",
                      "WEAPON_SHOTGUN_PUMP",
                      "WEAPON_SEMIPISTOL_9MM",
                      "WEAPON_SMG_MP5",
                      "WEAPON_CARBINE_M4",
                      "WEAPON_AUTORIFLE_M16",
                      "WEAPON_AUTORIFLE_M16",
                    ];
                    // make sure the number of types matches the random range...
                    newWeaponType =
                        rndWeps[rng.draw(4) + 2 - laws[LAW_GUNCONTROL]];
                  } else if (rng.draw(25) == 0) {
                    final rndArmors = <String>[
                      "ARMOR_POLICEUNIFORM",
                      "ARMOR_POLICEUNIFORM",
                      "ARMOR_POLICEARMOR",
                      "ARMOR_POLICEUNIFORM",
                      "ARMOR_SWATARMOR",
                      "ARMOR_POLICEUNIFORM",
                      "ARMOR_POLICEARMOR",
                      "ARMOR_DEATHSQUADUNIFORM",
                      "ARMOR_DEATHSQUADBODYARMOR",
                    ];
                    // make sure the number of types matches the random range...
                    newArmorType =
                        rndArmors[rng.draw(4) + 2 - laws[LAW_GUNCONTROL]];
                  } else if (rng.draw(20) == 0) {
                    newLootType = "LOOT_POLICERECORDS";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_GOVERNMENT_COURTHOUSE:
                  if (rng.draw(20) == 0) {
                    newLootType = "LOOT_JUDGEFILES";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_GOVERNMENT_PRISON:
                  if (rng.draw(5) == 0) {
                    newArmorType = "ARMOR_PRISONER";
                  } else {
                    newWeaponType = "WEAPON_SHANK";
                  }
                case SITE_GOVERNMENT_WHITE_HOUSE:
                  if (rng.draw(20) == 0) {
                    newLootType = "LOOT_SECRETDOCUMENTS";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_GOVERNMENT_ARMYBASE:
                  if (rng.draw(3) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_SEMIPISTOL_9MM",
                      "WEAPON_CARBINE_M4",
                      "WEAPON_AUTORIFLE_M16",
                    ];
                    newWeaponType = rng.pick(rndWeps);
                  } else if (rng.draw(2) == 0) {
                    final rndArmors = <String>["ARMOR_ARMYARMOR"];
                    newArmorType = rng.pick(rndArmors);
                  } else if (rng.draw(20) == 0) {
                    newLootType = "LOOT_SECRETDOCUMENTS";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_WATCH";
                  } else {
                    newLootType = "LOOT_TRINKET";
                  }
                case SITE_GOVERNMENT_INTELLIGENCEHQ:
                  if (rng.draw(24) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_FLAMETHROWER",
                      "WEAPON_SEMIPISTOL_45",
                      "WEAPON_SMG_MP5",
                      "WEAPON_CARBINE_M4",
                      "WEAPON_AUTORIFLE_M16",
                    ];
                    newWeaponType = rng.pick(rndWeps);
                  } else if (rng.draw(30) == 0) {
                    final rndArmors = <String>["ARMOR_HEAVYARMOR"];
                    newArmorType = rng.pick(rndArmors);
                  } else if (rng.draw(20) == 0) {
                    newLootType = "LOOT_SECRETDOCUMENTS";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_GOVERNMENT_FIRESTATION:
                  if (rng.draw(25) == 0) {
                    newArmorType = "ARMOR_BUNKERGEAR";
                  } else if (rng.draw(2) != 0) {
                    newLootType = "LOOT_TRINKET";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_INDUSTRY_SWEATSHOP:
                  newLootType = "LOOT_FINECLOTH";
                case SITE_INDUSTRY_POLLUTER:
                  newLootType = "LOOT_CHEMICAL";
                case SITE_CORPORATE_HEADQUARTERS:
                  if (rng.draw(50) == 0) {
                    newLootType = "LOOT_CORPFILES";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_CORPORATE_HOUSE:
                case SITE_RESIDENTIAL_MAFIA:
                  if (rng.draw(50) == 0) {
                    final rndArmors = <String>[
                      "ARMOR_EXPENSIVEDRESS",
                      "ARMOR_EXPENSIVESUIT",
                      "ARMOR_EXPENSIVESUIT",
                      "ARMOR_EXPENSIVESUIT",
                      "ARMOR_BONDAGEGEAR",
                    ];
                    newArmorType = rng.pick(rndArmors);
                  }
                  if (rng.draw(8) == 0) {
                    newLootType = "LOOT_TRINKET";
                  } else if (rng.draw(7) == 0) {
                    newLootType = "LOOT_WATCH";
                  } else if (rng.draw(6) == 0) {
                    newLootType = "LOOT_PDA";
                  } else if (rng.draw(5) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(4) == 0) {
                    newLootType = "LOOT_SILVERWARE";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CHEAPJEWELERY";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_FAMILYPHOTO";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_MEDIA_AMRADIO:
                  if (rng.draw(20) == 0) {
                    newLootType = "LOOT_AMRADIOFILES";
                  } else if (rng.draw(4) == 0) {
                    newLootType = "LOOT_MICROPHONE";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_PDA";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_MEDIA_CABLENEWS:
                  if (rng.draw(20) == 0) {
                    newLootType = "LOOT_CABLENEWSFILES";
                  } else if (rng.draw(4) == 0) {
                    newLootType = "LOOT_MICROPHONE";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_PDA";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_BUSINESS_TERRAVITAE:
                case SITE_RESIDENTIAL_TERRAVITAE:
                  if (rng.draw(200) == 0) {
                    newLootType = "LOOT_TERRAVITAESECRETS";
                  } else if (rng.draw(200) == 0) {
                    newLootType = "LOOT_SECRETDOCUMENTS";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_LABORATORY_SUPERHERO:
                  if (rng.draw(40) == 0) {
                    newLootType = "LOOT_RESEARCHFILES";
                  } else if (rng.draw(39) == 0) {
                    newLootType = "LOOT_SECRETDOCUMENTS";
                  } else if (rng.draw(20) == 0) {
                    newArmorType = "ARMOR_BATTLESUIT";
                  } else if (rng.draw(4) == 0) {
                    newArmorType = "ARMOR_COSTUME";
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_PDA";
                  } else {
                    newLootType = "LOOT_COMPUTER";
                  }
                case SITE_BUSINESS_CHURCH:
                  if (rng.draw(20) == 0) {
                    newLootType = "LOOT_CHURCHFILES";
                  } else if (rng.draw(19) == 0) {
                    final rndWeps = <String>[
                      "WEAPON_SEMIPISTOL_9MM",
                      "WEAPON_SEMIPISTOL_45",
                      "WEAPON_REVOLVER_38",
                      "WEAPON_REVOLVER_44",
                    ];
                    newWeaponType = rng.pick(rndWeps);
                  } else if (rng.draw(18) == 0) {
                    final rndArmors = <String>[
                      "ARMOR_CHEAPSUIT",
                      "ARMOR_EXPENSIVESUIT",
                      "ARMOR_CHEAPDRESS",
                      "ARMOR_EXPENSIVEDRESS",
                      "ARMOR_CLOTHES",
                      "ARMOR_TRENCHCOAT",
                      "ARMOR_WORKCLOTHES",
                    ];
                    newArmorType = rng.pick(rndArmors);
                  } else if (rng.draw(3) == 0) {
                    newLootType = "LOOT_CELLPHONE";
                  } else if (rng.draw(2) == 0) {
                    newLootType = "LOOT_TRINKET";
                  } else {
                    newLootType = "LOOT_CHEAPJEWELERY";
                  }
                case SITE_MEDIA_MOVIES:
                  switch (rng.draw(5)) {
                    case 0:
                      newLootType = "LOOT_MICROPHONE";
                    case 1:
                      newLootType = "LOOT_PDA";
                    case 2:
                      newLootType = "LOOT_CELLPHONE";
                    case 3:
                      newLootType = "LOOT_COMPUTER";
                    case 4:
                      newLootType = "LOOT_WATCH";
                  }
                  continue fallThrough3To22;
                fallThrough3To22:
                case SITE_BUSINESS_BARANDGRILL:
                case SITE_OUTDOOR_BUNKER:
                case SITE_RESIDENTIAL_BOMBSHELTER:
                case SITE_EVIL_SUPERVILLAIN:
                  // storming a CCS stronghold. Logically you ought to get all the leftover stuff if you win...
                  final rndWeps = <String>[
                    "WEAPON_SEMIPISTOL_9MM",
                    "WEAPON_SEMIPISTOL_45",
                    "WEAPON_REVOLVER_38",
                    "WEAPON_REVOLVER_44",
                    "WEAPON_SMG_MP5",
                    "WEAPON_CARBINE_M4",
                    "WEAPON_AUTORIFLE_M16",
                  ];
                  final rndArmors = <String>[
                    "ARMOR_CHEAPSUIT",
                    "ARMOR_CLOTHES",
                    "ARMOR_TRENCHCOAT",
                    "ARMOR_WORKCLOTHES",
                    "ARMOR_SECURITYUNIFORM",
                    "ARMOR_CIVILLIANARMOR",
                    "ARMOR_ARMYARMOR",
                    "ARMOR_HEAVYARMOR",
                  ];
                  switch (rng.draw(3)) {
                    case 0:
                      newWeaponType = rng.pick(rndWeps);
                    case 1:
                      newArmorType = rng.pick(rndArmors);
                    default:
                      if (rng.draw(5) == 0) {
                        newLootType = "LOOT_CELLPHONE";
                      } else if (rng.draw(4) == 0) {
                        newLootType = "LOOT_SILVERWARE";
                      } else if (rng.draw(3) == 0) {
                        newLootType = "LOOT_TRINKET";
                      } else if (rng.draw(2) == 0) {
                        newLootType = "LOOT_CHEAPJEWELERY";
                      } else {
                        newLootType = "LOOT_COMPUTER";
                      }
                  }
              }
              item = null;
              if (newLootType.isNotEmpty) {
                item = Loot(this, lootTypes[lootTypeIndex(newLootType)], 1);
                activeSquad!.loot.add(item);
              }
              if (newArmorType.isNotEmpty) {
                int quality = 1;
                if (rng.draw(3) == 0) {
                  quality = 2;
                }
                final a = Armor(
                  this,
                  armorTypes[armorTypeIndex(newArmorType)],
                  quality,
                  1,
                );
                if (rng.draw(3) == 0) {
                  a.setDamaged(true);
                }
                item = a;
                activeSquad!.loot.add(item);
              }
              if (newWeaponType.isNotEmpty) {
                final w = Weapon(
                  this,
                  weaponTypes[weaponTypeIndex(newWeaponType)],
                  1,
                );
                if (w.usesAmmo()) {
                  if (rng.draw(2) != 0 ||
                      w.getItemtypename() == "WEAPON_DESERT_EAGLE" ||
                      w.getItemtypename() == "WEAPON_FLAMETHROWER") {
                    final cti = <int>[];
                    for (int ct = 0; ct < clipTypes.length; ct++) {
                      if (w.acceptsClipType(clipTypes[ct])) {
                        cti.add(ct);
                      }
                    }
                    final c = Clip(this, clipTypes[rng.pick(cti)], 1);
                    w.reload(c);
                  }
                }
                item = w;
                activeSquad!.loot.add(item);
              }
              if (item != null) {
                final s = item.equipTitle();
                clearMessageArea(true);
                setColor(COLOR_WHITE, COLOR_BLACK, false, false);
                move(16, 1);
                addText("You find: ", gameLog);
                move(17, 1);
                addText(s, gameLog);
                gameLog.newline();
                await getKey();
              }
            }
            tookground = true;
          }
          // MAKE GROUND LOOT INTO MISSION LOOT
          for (int l = 0; l < groundLoot.length; l++) {
            activeSquad!.loot.add(groundLoot[l]);
          }
          groundLoot.clear();
          if (enemy != 0 && siteAlarm != 0) {
            await enemyAttack();
          } else if (enemy != 0) {
            await disguiseCheck(encounterTimer);
          }
          if (tookground) {
            const beststealer = 0;
            juiceParty(1, 200);
            await alienationCheck(0);
            await noticeCheck(-1, DIFFICULTY_EASY);
            siteCrime++;
            siteStory!.crime.add(CRIME_STOLEGROUND);
            if (enemy != 0) {
              criminalize(activeSquad!.squad[beststealer]!, LAWFLAG_THEFT);
            }
          }
          await creatureAdvance();
          encounterTimer++;
        }
        if (c == Key.n) {
          mapShowing = false;
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(0, 0);
          addText("Site mode options");
          printParty();
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(10, 1);
          addText("[ ] E - Encounter warnings");
          move(11, 1);
          addText("[ ] M - Music");
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(24, 1);
          addText("Enter - Done");
          int c = 0;
          while (true) {
            if (c == Key.e) {
              encounterWarnings = !encounterWarnings;
            }
            if (c == Key.m) {
              music.enableIf(!music.isEnabled());
            }
            if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
              break;
            }
            move(10, 2);
            if (encounterWarnings) {
              addText("X");
            } else {
              addText(" ");
            }
            move(11, 2);
            if (music.isEnabled()) {
              addText("X");
            } else {
              addText(" ");
            }
            c = await getKey();
          }
          mapShowing = true;
        }
        int cbase = -1;
        if (activeSquad!.squad[0] != null) {
          cbase = activeSquad!.squad[0]!.base;
        }
        if (locx != olocx || locy != olocy || locz != olocz || c == Key.s) {
          // NEED TO GO BACK TO OLD LOCATION IN CASE COMBAT
          // REFRESHES THE SCREEN
          final nlocx = locx;
          final nlocy = locy;
          final nlocz = locz;
          locx = olocx;
          locy = olocy;
          locz = olocz;
          // ENEMIES SHOULD GET FREE SHOTS NOW
          if (enemy != 0 && siteAlarm != 0) {
            int e = 0;
            // Try to sneak past
            for (e = 0; e < ENCMAX; e++) {
              if (encounters[e].exists &&
                  encounters[e].alive &&
                  encounters[e].cantBluff == 2) {
                break;
              }
            }
            // If you can sneak past all enemies
            if (e == ENCMAX) {
              int breakout = 0;
              for (e = 0; e < ENCMAX; e++) {
                if (!encounters[e].exists) {
                  continue;
                }
                for (int i = 0; i < 6; i++) {
                  if (activeSquad!.squad[i] != null) {
                    final roll = activeSquad!.squad[i]!.skillRoll(
                      SKILL_STEALTH,
                    );
                    if (roll + 1 == DIFFICULTY_HARD &&
                        fieldSkillRate == FIELDSKILLRATE_HARD) {
                      activeSquad!.squad[i]!.train(SKILL_STEALTH, 10, 99);
                    }
                    if (roll < DIFFICULTY_HARD) {
                      breakout = 1;
                      break;
                    }
                  }
                }
                if (breakout != 0) {
                  break;
                }
              }
            }
            // If snuck past everyone
            if (e == ENCMAX) {
              for (int i = 0; i < 6; i++) {
                if (activeSquad!.squad[i] != null) {
                  switch (fieldSkillRate) {
                    case FIELDSKILLRATE_FAST:
                      activeSquad!.squad[i]!.train(SKILL_STEALTH, 40, 99);
                    case FIELDSKILLRATE_CLASSIC:
                      activeSquad!.squad[i]!.train(SKILL_STEALTH, 10, 99);
                    case FIELDSKILLRATE_HARD:
                      activeSquad!.squad[i]!.train(SKILL_STEALTH, 0, 99);
                  }
                }
              }
              clearMessageArea(true);
              setColor(COLOR_CYAN, COLOR_BLACK, true, false);
              move(16, 1);
              addText("The squad sneaks past the conservatives!", gameLog);
              gameLog.newline();
              await getKey();
            } else {
              await enemyAttack();
            }
          } else if (enemy != 0) {
            await disguiseCheck(encounterTimer);
          }
          await creatureAdvance();
          encounterTimer++;
          partyalive = 0;
          for (p = 0; p < 6; p++) {
            if (activeSquad!.squad[p] == null) {
              continue;
            }
            if (activeSquad!.squad[p]!.alive) {
              partyalive++;
            }
          }
          if (partyalive == 0) {
            continue;
          }
          // AFTER DEATH CHECK CAN MOVE BACK TO NEW LOCATION
          locx = nlocx;
          locy = nlocy;
          locz = nlocz;
          // CHECK FOR EXIT
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_EXIT != 0 ||
              cbase == curSite &&
                  locations[curSite].siege.siege == 0 &&
                  bailOnBase != 0) {
            // Seperate logging message.
            gameLog.record(activeSquad!.name);
            gameLog.record(" has left ");
            if (locations[curSite].frontBusiness != -1) {
              gameLog.record(locations[curSite].frontName);
            } else {
              gameLog.record(locations[curSite].name);
            }
            gameLog.record(".");
            gameLog.nextMessage();
            // RESET MODE PRIOR TO CHASE
            showCarPrefs = 0;
            // CHASE SEQUENCE OR FOOT CHASE
            chase.clean();
            chase.location = curSite;
            int level = siteCrime;
            if (siteAlarm == 0) {
              level = 0;
            }
            if (rng.draw(3) != 0 && level < 4) {
              level = 0;
            }
            if (rng.draw(2) != 0 && level < 8) {
              level = 0;
            }
            if (postAlarmTimer < 10 + rng.draw(20)) {
              level = 0;
            } else if (postAlarmTimer < 20 + rng.draw(20) && rng.draw(3) != 0) {
              level = 0;
            } else if (postAlarmTimer < 40 + rng.draw(20) && rng.draw(3) == 0) {
              level = 0;
            }
            if (locations[curSite].siege.siege != 0) {
              level = 1000;
            }
            // MAKE SURE YOU ARE GUILTY OF SOMETHING
            bool guilty = false;
            for (p = 0; p < 6; p++) {
              if (activeSquad!.squad[p] != null) {
                if (isCriminal(activeSquad!.squad[p]!)) {
                  guilty = true;
                }
              }
            }
            if (!guilty) {
              level = 0;
            }
            await makeChasers(siteType, level);
            bool havecar = false;
            for (p = 0; p < 6; p++) {
              if (activeSquad!.squad[p] != null) {
                if (activeSquad!.squad[p]!.carId != -1) {
                  havecar = true;
                  for (int i = 0; i < 6; i++) {
                    if (activeSquad!.squad[i] != null &&
                        activeSquad!.squad[i]!.carId == -1) {
                      activeSquad!.squad[i]!.carId =
                          activeSquad!.squad[p]!.carId;
                    }
                  }
                  break;
                }
              }
            }
            final bool gotout;
            escapingSite = true;
            try {
              gotout = havecar ? await chaseSequence() : await footChase();
            } finally {
              escapingSite = false;
            }
            // If you survived
            if (gotout) {
              // Check for hauled prisoners/corpses
              for (p = 0; p < 6; p++) {
                if (activeSquad!.squad[p] == null) {
                  continue;
                }
                if (activeSquad!.squad[p]!.prisoner != null) {
                  // If this is an LCS member or corpse being hauled (marked as in the squad)
                  if (activeSquad!.squad[p]!.prisoner!.squadId != -1) {
                    // Take them out of the squad
                    activeSquad!.squad[p]!.prisoner!.squadId = -1;
                    // Set base and current location to squad's safehouse
                    activeSquad!.squad[p]!.prisoner!.location =
                        activeSquad!.squad[p]!.base;
                    activeSquad!.squad[p]!.prisoner!.base =
                        activeSquad!.squad[p]!.base;
                  } else {
                    // Convert them into a prisoner
                    await kidnapTransfer(activeSquad!.squad[p]!.prisoner!);
                  }
                  activeSquad!.squad[p]!.prisoner = null;
                }
              }
              // Clear all bleeding and prison escape flags
              for (p = 0; p < pool.length; p++) {
                pool[p].flag &= ~CREATUREFLAG_JUSTESCAPED;
                for (int w = 0; w < BODYPARTNUM; w++) {
                  pool[p].wound[w] &= ~WOUND_BLEEDING;
                }
              }
              // END SITE MODE
              if (locations[curSite].siege.siege != 0) {
                // Special handling for escaping siege
                await escapeSiege(0);
              } else {
                await resolvesite(startingBase);
              }
            } else if (await endCheck(-1) == 0) {
              if (locations[curSite].siege.siege != 0) {
                // Report on squad killed during siege
                if (locations[curSite].siege.underattack != 0) {
                  siteStory!.type = NEWSSTORY_SQUAD_KILLED_SIEGEATTACK;
                } else {
                  siteStory!.type = NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE;
                }
                locations[curSite].siege.siege = 0;
              } else {
                // Or report on your failed raid
                siteStory!.type = NEWSSTORY_SQUAD_KILLED_SITE;
                // Would juice the party here, but you're all dead, so...
                await resolvesite(startingBase);
              }
            }
            siteAlarm = 0;
            mode = GAMEMODE_BASE;
            return;
          }
          // SEE IF THERE IS AN ENCOUNTER
          int newenc = 0;
          // 10% chance of encounter normally (100% if waiting)
          // 20% chance of encounter after massive response
          // 0% chance of encounter during sieges
          if (locations[curSite].siege.siege == 0) {
            if (postAlarmTimer > 80) {
              if (rng.draw(5) == 0) {
                newenc = 1;
              }
            } else if (rng.draw(10) == 0 || c == Key.s) {
              newenc = 1;
            }
          }
          for (int e = 0; e < ENCMAX; e++) {
            if (encounters[e].exists) {
              newenc = 0;
            }
          }
          // Handle special tiles that activate when you step on them
          // (rather than those that must be manually activated)
          int makespecial = -1;
          switch (levelMap[locx][locy][locz].special) {
            case SPECIAL_SECURITY_CHECKPOINT:
            case SPECIAL_SECURITY_METALDETECTORS:
            case SPECIAL_SECURITY_SECONDVISIT:
            case SPECIAL_CLUB_BOUNCER:
            case SPECIAL_CLUB_BOUNCER_SECONDVISIT:
            case SPECIAL_APARTMENT_LANDLORD:
            case SPECIAL_HOUSE_CEO:
            case SPECIAL_RESTAURANT_TABLE:
            case SPECIAL_CAFE_COMPUTER:
            case SPECIAL_PARK_BENCH:
            case SPECIAL_BANK_TELLER:
            case SPECIAL_CCS_BOSS:
            case SPECIAL_OVAL_OFFICE_NW:
            case SPECIAL_OVAL_OFFICE_NE:
            case SPECIAL_OVAL_OFFICE_SW:
            case SPECIAL_OVAL_OFFICE_SE:
            case SPECIAL_TV_FOUNDER_OFFICE:
            case SPECIAL_TV_FOUNDER_BEDROOM:
            case SPECIAL_CHURCH_ALTAR:
            case SPECIAL_MAFIA_DON:
            case SPECIAL_EVIL_SUPERVILLAIN:
            case SPECIAL_EVIL_TRAP:
            case SPECIAL_MOVIES_LEAD:
            case SPECIAL_MOVIES_DIRECTOR:
              makespecial = levelMap[locx][locy][locz].special;
              newenc = 1;
          }
          // DO DOORS
          if (levelMap[locx][locy][locz].flag & SITEBLOCK_DOOR != 0) {
            await openDoor(
              levelMap[olocx][olocy][olocz].flag & SITEBLOCK_RESTRICTED != 0,
            );
            locx = olocx;
            locy = olocy;
            locz = olocz;
            if (encsize > 0) {
              newenc = 0;
            }
          }
          // BAIL UPON VICTORY (version 2 -- defeated CCS safehouse)
          if (ccsBossKills >= 1 &&
              locations[curSite].siege.siege == 0 &&
              locations[curSite].renting == RENTING_CCS) {
            music.play(MUSIC_CONQUER);
            // DEAL WITH PRISONERS AND STOP BLEEDING
            for (p = 0; p < 6; p++) {
              if (activeSquad!.squad[p] == null) {
                continue;
              }
              if (activeSquad!.squad[p]!.prisoner != null) {
                if (activeSquad!.squad[p]!.prisoner!.squadId != -1) {
                  // RESTORE POOL MEMBER
                  activeSquad!.squad[p]!.prisoner!.squadId = -1;
                  // MUST LOCATE THE MEMBER
                  activeSquad!.squad[p]!.prisoner!.location =
                      activeSquad!.squad[p]!.base;
                  activeSquad!.squad[p]!.prisoner!.base =
                      activeSquad!.squad[p]!.base;
                } else {
                  // CONVERT KIDNAP VICTIM
                  await kidnapTransfer(activeSquad!.squad[p]!.prisoner!);
                }
                activeSquad!.squad[p]!.prisoner = null;
              }
            }
            for (p = 0; p < pool.length; p++) {
              pool[p].flag &= ~CREATUREFLAG_JUSTESCAPED;
              for (int w = 0; w < BODYPARTNUM; w++) {
                pool[p].wound[w] &= ~WOUND_BLEEDING;
              }
            }
            // INFORM
            clearMessageArea(true);
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The CCS has been broken!", gameLog);
            gameLog.newline();
            await getKey();
            locations[curSite].renting = RENTING_PERMANENT;
            locations[curSite].closed = 0;
            locations[curSite].heat = 100;
            // CCS Safehouse killed?
            if (locations[curSite].type == SITE_RESIDENTIAL_BOMBSHELTER ||
                locations[curSite].type == SITE_BUSINESS_BARANDGRILL ||
                locations[curSite].type == SITE_OUTDOOR_BUNKER) {
              ccsKills++;
              if (ccsKills < 3) {
                endGameState--;
              } else {
                endGameState = ENDGAME_CCS_DEFEATED;
              }
            }
            await conquertextccs();
            // RESET MODE
            mode = GAMEMODE_BASE;
            showCarPrefs = 0;
            return;
          } else if (supervillainKills > 0 &&
              locations[curSite].siege.siege == 0 &&
              locations[curSite].type == SITE_EVIL_SUPERVILLAIN) {
            music.play(MUSIC_CONQUER);
            // DEAL WITH PRISONERS AND STOP BLEEDING
            for (p = 0; p < 6; p++) {
              if (activeSquad!.squad[p] == null) {
                continue;
              }
              if (activeSquad!.squad[p]!.prisoner != null) {
                if (activeSquad!.squad[p]!.prisoner!.squadId != -1) {
                  // RESTORE POOL MEMBER
                  activeSquad!.squad[p]!.prisoner!.squadId = -1;
                  // MUST LOCATE THE MEMBER
                  activeSquad!.squad[p]!.prisoner!.location =
                      activeSquad!.squad[p]!.base;
                  activeSquad!.squad[p]!.prisoner!.base =
                      activeSquad!.squad[p]!.base;
                } else {
                  // CONVERT KIDNAP VICTIM
                  await kidnapTransfer(activeSquad!.squad[p]!.prisoner!);
                }
                activeSquad!.squad[p]!.prisoner = null;
              }
            }
            for (p = 0; p < pool.length; p++) {
              pool[p].flag &= ~CREATUREFLAG_JUSTESCAPED;
              for (int w = 0; w < BODYPARTNUM; w++) {
                pool[p].wound[w] &= ~WOUND_BLEEDING;
              }
            }
            // INFORM
            clearMessageArea(true);
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The supervillain has been defeated!", gameLog);
            gameLog.newline();
            move(16, 4);
            await getKey();
            await conquertextsupervillain(
              await uniqueCreatures.getSupervillainIndex(curSite, true),
            );
            supervillainKills = 0;
            // RESET MODE
            mode = GAMEMODE_BASE;
            showCarPrefs = 0;
            return;
          }
          if (locations[curSite].siege.siege != 0) {
            if (locx != olocx || locy != olocy || locz != olocz) {
              for (int e = 0; e < ENCMAX; e++) {
                encounters[e].exists = false;
              }
            }
            // MOVE SIEGE UNITS AROUND
            // MOVE UNITS
            final unitx = <int>[];
            final unity = <int>[];
            final unitz = <int>[];
            for (x = 0; x < MAPX; x++) {
              for (int y = 0; y < MAPY; y++) {
                for (int z = 0; z < MAPZ; z++) {
                  if (levelMap[x][y][z].siegeflag & SIEGEFLAG_UNIT != 0) {
                    unitx.add(x);
                    unity.add(y);
                    unitz.add(z);
                  }
                }
              }
            }
            int sx = 0;
            int sy = 0;
            int sz = 0;
            for (u = 0; u < unitx.length; u++) {
              // don't leave tile if player is here
              if (unitx[u] == locx && unity[u] == locy && unitz[u] == locz) {
                continue;
              }
              // move into player's tile if possible
              if (((unitx[u] == locx - 1 || unitx[u] == locx + 1) &&
                          unity[u] == locy ||
                      (unity[u] == locy - 1 || unity[u] == locy + 1) &&
                          unitx[u] == locx) &&
                  unitz[u] == locz) {
                levelMap[unitx[u]][unity[u]][unitz[u]].siegeflag &=
                    ~SIEGEFLAG_UNIT;
                // Get torched
                if (levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_PEAK !=
                    0) {
                  levelMap[locx][locy][locz].siegeflag |=
                      SIEGEFLAG_UNIT_DAMAGED;
                }
                // BLOW TRAPS
                if (levelMap[locx][locy][locz].siegeflag & SIEGEFLAG_TRAP !=
                    0) {
                  levelMap[locx][locy][locz].siegeflag &= ~SIEGEFLAG_TRAP;
                  levelMap[locx][locy][locz].siegeflag |=
                      SIEGEFLAG_UNIT_DAMAGED;
                } else {
                  levelMap[locx][locy][locz].siegeflag |= SIEGEFLAG_UNIT;
                }
                continue;
              }
              sz = 0;
              switch (rng.draw(4)) {
                case 0:
                  sx = -1;
                  sy = 0;
                case 1:
                  sx = 1;
                  sy = 0;
                case 2:
                  sx = 0;
                  sy = 1;
                case 3:
                  sx = 0;
                  sy = -1;
              }
              sx += unitx[u];
              sy += unity[u];
              sz += unitz[u];
              if (sx >= 0 &&
                  sx < MAPX &&
                  sy >= 0 &&
                  sy < MAPY &&
                  sz >= 0 &&
                  sz < MAPZ) {
                if (levelMap[sx][sy][sz].flag & SITEBLOCK_BLOCK == 0) {
                  if (levelMap[sx][sy][sz].flag & SITEBLOCK_DOOR != 0) {
                    levelMap[sx][sy][sz].flag &=
                        ~(SITEBLOCK_DOOR |
                            SITEBLOCK_LOCKED |
                            SITEBLOCK_KLOCK |
                            SITEBLOCK_CLOCK);
                  } else {
                    if (levelMap[sx][sy][sz].siegeflag &
                            (SIEGEFLAG_UNIT | SIEGEFLAG_HEAVYUNIT) ==
                        0) {
                      levelMap[unitx[u]][unity[u]][unitz[u]].siegeflag &=
                          ~SIEGEFLAG_UNIT;
                      // BLOW TRAPS
                      if (levelMap[sx][sy][sz].siegeflag & SIEGEFLAG_TRAP !=
                          0) {
                        levelMap[sx][sy][sz].siegeflag &= ~SIEGEFLAG_TRAP;
                        levelMap[sx][sy][sz].siegeflag |=
                            SIEGEFLAG_UNIT_DAMAGED;
                      } else {
                        levelMap[sx][sy][sz].siegeflag |= SIEGEFLAG_UNIT;
                      }
                    }
                  }
                }
              }
            }
            unitx.clear();
            unity.clear();
            unitz.clear();
            for (u = 0; u < unitx.length; u++) {
              sz = 0;
              switch (rng.draw(4)) {
                case 0:
                  sx = -1;
                  sy = 0;
                case 1:
                  sx = 1;
                  sy = 0;
                case 2:
                  sx = 0;
                  sy = 1;
                case 3:
                  sx = 0;
                  sy = -1;
              }
              sx += unitx[u];
              sy += unity[u];
              sz += unitz[u];
              if (sx >= 0 &&
                  sx < MAPX &&
                  sy >= 0 &&
                  sy < MAPY &&
                  sz >= 0 &&
                  sz < MAPZ) {
                if (levelMap[sx][sy][sz].flag & SITEBLOCK_BLOCK == 0 &&
                    levelMap[sx][sy][sz].flag & SITEBLOCK_DOOR != 0) {
                  levelMap[sx][sy][sz].flag &=
                      ~(SITEBLOCK_DOOR |
                          SITEBLOCK_LOCKED |
                          SITEBLOCK_KLOCK |
                          SITEBLOCK_CLOCK);
                }
              }
            }
            unitx.clear();
            unity.clear();
            unitz.clear();
            // AND THEY HAVEN'T BEEN SCARED OFF
            // MORE WAVES WILL ATTACK
            // AND IT GETS WORSE AND WORSE
            // but not as bad as it used to get,
            // since the extra waves are small
            locations[curSite].siege.attacktime++;
            if (locations[curSite].siege.attacktime >= 100 + rng.draw(10) &&
                (locz != 0 ||
                    locx < MAPX ~/ 2 - 3 ||
                    locx > MAPX ~/ 2 + 3 ||
                    locy > 5)) {
              locations[curSite].siege.attacktime = 0;
              int existingUnits = 0;
              for (int x = 0; x < MAPX; x++) {
                for (int y = 0; y < MAPY; y++) {
                  for (int z = 0; z < MAPZ; z++) {
                    if (levelMap[x][y][z].siegeflag &
                            (SIEGEFLAG_UNIT | SIEGEFLAG_HEAVYUNIT) !=
                        0) {
                      existingUnits++;
                    }
                  }
                }
              }
              // PLACE UNITS
              int lx = 0;
              int ly = 0;
              int lz = 0;
              int unitnum = 7 - existingUnits;
              int count = 10000;
              if (unitnum < 0) {
                unitnum = 0;
              }
              for (int t = 0; t < unitnum; t++) {
                count = 10000;
                do {
                  lx = rng.draw(7) + MAPX ~/ 2 - 3;
                  ly = rng.draw(5);
                  lz = 0;
                  count--;
                  if (count == 0) {
                    break;
                  }
                } while (levelMap[lx][ly][lz].flag &
                            (SITEBLOCK_BLOCK |
                                SITEBLOCK_DOOR |
                                SITEBLOCK_EXIT) !=
                        0 ||
                    levelMap[lx][ly][lz].siegeflag &
                            (SIEGEFLAG_UNIT |
                                SIEGEFLAG_HEAVYUNIT |
                                SIEGEFLAG_TRAP) !=
                        0);
                levelMap[lx][ly][lz].siegeflag |= SIEGEFLAG_UNIT;
              }
              if (locations[curSite].compoundWalls & COMPOUND_TANKTRAPS == 0 &&
                  locations[curSite].siege.siegetype == SIEGE_POLICE &&
                  locations[curSite].siege.escalationstate >= 2) {
                count = 10000;
                const hunitnum = 1;
                for (int t = 0; t < hunitnum; t++) {
                  do {
                    lx = rng.draw(7) + MAPX ~/ 2 - 3;
                    ly = rng.draw(5);
                    lz = 0;
                    count--;
                    if (count == 0) {
                      break;
                    }
                  } while (levelMap[lx][ly][lz].flag &
                              (SITEBLOCK_BLOCK |
                                  SITEBLOCK_DOOR |
                                  SITEBLOCK_EXIT) !=
                          0 ||
                      levelMap[lx][ly][lz].siegeflag &
                              (SIEGEFLAG_UNIT |
                                  SIEGEFLAG_HEAVYUNIT |
                                  SIEGEFLAG_TRAP) !=
                          0);
                  levelMap[lx][ly][lz].siegeflag |= SIEGEFLAG_HEAVYUNIT;
                }
              }
            }
            // CHECK FOR SIEGE UNITS
            // INCLUDING DAMAGED ONES
            if (levelMap[locx][locy][locz].siegeflag & SIEGEFLAG_UNIT != 0) {
              if (await addsiegeencounter(SIEGEFLAG_UNIT) != 0) {
                levelMap[locx][locy][locz].siegeflag &= ~SIEGEFLAG_UNIT;
              }
            }
            if (levelMap[locx][locy][locz].siegeflag & SIEGEFLAG_HEAVYUNIT !=
                0) {
              if (await addsiegeencounter(SIEGEFLAG_HEAVYUNIT) != 0) {
                levelMap[locx][locy][locz].siegeflag &= ~SIEGEFLAG_HEAVYUNIT;
              }
            }
            if (levelMap[locx][locy][locz].siegeflag & SIEGEFLAG_UNIT_DAMAGED !=
                0) {
              if (await addsiegeencounter(SIEGEFLAG_UNIT_DAMAGED) != 0) {
                levelMap[locx][locy][locz].siegeflag &= ~SIEGEFLAG_UNIT_DAMAGED;
              }
            }
            // BAIL UPON VICTORY
            if (locations[curSite].siege.kills >= 10 &&
                locations[curSite].siege.tanks <= 0 &&
                locations[curSite].siege.siege != 0) {
              music.play(MUSIC_CONQUER);
              if (locations[curSite].siege.underattack != 0) {
                siteStory!.type = NEWSSTORY_SQUAD_DEFENDED;
              } else {
                siteStory!.type = NEWSSTORY_SQUAD_BROKESIEGE;
              }
              if (locations[curSite].siege.siegetype == SIEGE_CCS) {
                // CCS DOES NOT capture the warehouse -- reverse earlier assumption of your defeat!
                if (locations[curSite].type == SITE_INDUSTRY_WAREHOUSE ||
                    SITE_BUSINESS_CRACKHOUSE != 0) {
                  locations[curSite].renting = RENTING_PERMANENT;
                }
              }
              // DEAL WITH PRISONERS AND STOP BLEEDING
              for (p = 0; p < 6; p++) {
                if (activeSquad!.squad[p] == null) {
                  continue;
                }
                if (activeSquad!.squad[p]!.prisoner != null) {
                  if (activeSquad!.squad[p]!.prisoner!.squadId != -1) {
                    // RESTORE POOL MEMBER
                    activeSquad!.squad[p]!.prisoner!.squadId = -1;
                    // MUST LOCATE THE MEMBER
                    activeSquad!.squad[p]!.prisoner!.location =
                        activeSquad!.squad[p]!.base;
                    activeSquad!.squad[p]!.prisoner!.base =
                        activeSquad!.squad[p]!.base;
                  } else {
                    // CONVERT KIDNAP VICTIM
                    await kidnapTransfer(activeSquad!.squad[p]!.prisoner!);
                  }
                  activeSquad!.squad[p]!.prisoner = null;
                }
              }
              for (p = 0; p < pool.length; p++) {
                pool[p].flag &= ~CREATUREFLAG_JUSTESCAPED;
                for (int w = 0; w < BODYPARTNUM; w++) {
                  pool[p].wound[w] &= ~WOUND_BLEEDING;
                }
              }
              // INFORM
              clearMessageArea(true);
              setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              move(16, 1);
              addText("The Conservatives have shrunk back under ", gameLog);
              move(17, 1);
              addText("the power of your Liberal Convictions!", gameLog);
              gameLog.newline();
              factionArmyWeakening(locations[curSite].siege.siegetype, 1);
              await getKey();
              if (locations[curSite].siege.siegetype == SIEGE_POLICE) {
                // If superheroes are in line with the cops (either both arch-conservative or both elite liberal), offend the superheroes
                if (laws[LAW_SUPERHUMANS].abs() == 2) {
                  if (laws[LAW_SUPERHUMANS] == laws[LAW_POLICEBEHAVIOR]) {
                    if (locations[curSite].siege.timeuntilsuperheroes < 0) {
                      offendedSuperheroes++;
                      locations[curSite].siege.timeuntilsuperheroes = rng.draw(
                        5,
                      );
                      move(8, 1);
                      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                      addText(
                        "You know that the superheroes are going to be after you now, too!",
                        gameLog,
                      );
                      await getKey();
                    }
                  }
                }
              }
              await conquerText();
              await escapeSiege(1);
              // Movie check
              int liberalspresent = 0;
              final localgenre = await movieGenreByLocationType(
                locations[curSite].type,
              );
              final localvillain = movieViewBySiegeType(
                locations[curSite].siege.siegetype,
                locations[curSite].siege.escalationstate,
              );
              for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
                if (pool[p].location == curSite &&
                    pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
                  liberalspresent++;
                }
              }
              await checkMovieInspiration(
                20 + 3 * liberalspresent,
                localgenre,
                VIEW_LIBERALCRIMESQUAD,
                localvillain,
                ALIGN_ELITELIBERAL,
                INSPIRATION_SIEGE,
                -1,
                1,
              );
              // If you just defended the wilderness and are popular enough, Terra Vitae will like you now!
              if (attitude[VIEW_LIBERALCRIMESQUADPOS] >= 90 &&
                  terraVitaeHealth > 0 &&
                  offendedTerravitae == 0) {
                engenderedTerravitae = 1;
              }
              // RESET MODE
              mode = GAMEMODE_BASE;
              showCarPrefs = 0;
              return;
            }
          }
          if (locations[curSite].siege.siege == 0 && newenc != 0) {
            switch (makespecial) {
              case SPECIAL_CAFE_COMPUTER:
                if (siteAlarm != 0 || siteAlienate != 0) {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The computer has been unplugged.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                } else {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The computer is occupied.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                  await prepareencounter(siteType, 0);
                  for (int e = 1; e < ENCMAX; e++) {
                    encounters[e].exists = false;
                  }
                }
              case SPECIAL_RESTAURANT_TABLE:
                if (siteAlarm != 0 || siteAlienate != 0) {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("Some people are hiding under the table.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                  await prepareencounter(siteType, 0);
                } else {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The table is occupied.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                  await prepareencounter(siteType, 0);
                }
              case SPECIAL_PARK_BENCH:
                if (siteAlarm != 0 || siteAlienate != 0) {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The bench is empty.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                } else {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("There are people sitting here.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                  await prepareencounter(siteType, 0);
                }
              case SPECIAL_SECURITY_CHECKPOINT:
                await specialSecurityCheckpoint();
              case SPECIAL_SECURITY_METALDETECTORS:
                await specialSecurityMetaldetectors();
              case SPECIAL_SECURITY_SECONDVISIT:
                await specialSecuritySecondvisit();
              case SPECIAL_CLUB_BOUNCER:
                await specialBouncerAssessSquad();
              case SPECIAL_CLUB_BOUNCER_SECONDVISIT:
                await specialBouncerGreetSquad();
              case SPECIAL_HOUSE_CEO:
                if ((siteAlarm != 0 ||
                        siteAlienate != 0 ||
                        locations[curSite].siege.siege != 0) &&
                    uniqueCreatures.ceoState == UNIQUECREATURE_ALIVE) {
                  clearMessageArea(false);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  if (laws[LAW_FREESPEECH] != ALIGN_ARCHCONSERVATIVE) {
                    addText("Damn! ", gameLog);
                  } else {
                    addText("[Rats!] ", gameLog);
                  }
                  addText("The CEO must have fled to a panic room.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                } else {
                  switch (uniqueCreatures.ceoState) {
                    case UNIQUECREATURE_ALIVE:
                      clearMessageArea(false);
                      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                      move(16, 1);
                      addText("The CEO is in his study.", gameLog);
                      gameLog.newline();
                      levelMap[locx][locy][locz].special = -1;
                      await getKey();
                      for (int e = 0; e < ENCMAX; e++) {
                        encounters[e].exists = false;
                      }
                      encounters[0].copyFrom(await uniqueCreatures.ceo());
                      encounters[0].exists = true;
                    case UNIQUECREATURE_DEAD:
                    case UNIQUECREATURE_LIBERAL:
                      clearMessageArea(false);
                      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                      move(16, 1);
                      addText("The CEO's study lies empty.", gameLog);
                      gameLog.newline();
                      levelMap[locx][locy][locz].special = -1;
                      await getKey();
                  }
                }
              case SPECIAL_APARTMENT_LANDLORD:
                if (siteAlarm != 0 ||
                    siteAlienate != 0 ||
                    locations[curSite].siege.siege != 0) {
                  clearMessageArea(false);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The landlord is out of the office.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                } else {
                  clearMessageArea(false);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The landlord is in.", gameLog);
                  gameLog.newline();
                  levelMap[locx][locy][locz].special = -1;
                  await getKey();
                  for (int e = 0; e < ENCMAX; e++) {
                    encounters[e].exists = false;
                  }
                  await makeCreature(encounters[0], CREATURE_LANDLORD);
                }
              case SPECIAL_BANK_TELLER:
                await specialBankTeller();
              case SPECIAL_CCS_BOSS:
                await specialCcsBoss();
              case SPECIAL_OVAL_OFFICE_NW:
              case SPECIAL_OVAL_OFFICE_NE:
              case SPECIAL_OVAL_OFFICE_SW:
              case SPECIAL_OVAL_OFFICE_SE:
                await specialOvalOffice();
              case SPECIAL_TV_FOUNDER_OFFICE:
                await specialTerraVitaeOffice();
              case SPECIAL_TV_FOUNDER_BEDROOM:
                await specialTerraVitaeBed();
              case SPECIAL_WILDERNESS_TREE:
                await specialWildernessTree();
              case SPECIAL_CHURCH_ALTAR:
                await specialChurchAltar();
              case SPECIAL_CHURCH_SAFE:
                await specialChurchSafe();
              case SPECIAL_MAFIA_FILES:
                await specialMafiaFiles();
              case SPECIAL_MAFIA_DON:
                await specialMafiaDon();
              case SPECIAL_EVIL_SUPERVILLAIN:
                await specialEvilSupervillain();
              case SPECIAL_EVIL_TRAP:
                await specialEvilTrap();
              case SPECIAL_MOVIES_LEAD:
                await specialMoviesLead();
              case SPECIAL_MOVIES_DIRECTOR:
                await specialMoviesDirector();
              default:
                final squadmoved =
                    olocx != locx || olocy != locy || olocz != locz;
                if (squadmoved &&
                    (locations[curSite].type == SITE_RESIDENTIAL_APARTMENT ||
                        locations[curSite].type == SITE_RESIDENTIAL_TENEMENT ||
                        locations[curSite].type ==
                            SITE_RESIDENTIAL_APARTMENT_UPSCALE)) {
                  if (rng.draw(3) != 0) {
                    break;
                  }
                }
                await prepareencounter(
                  siteType,
                  locations[curSite].highsecurity,
                );
                int numenc = 0;
                for (int e = 0; e < ENCMAX; e++) {
                  if (encounters[e].exists) {
                    numenc++;
                  } else {
                    break;
                  }
                }
                if (encounterWarnings && numenc > 0) {
                  clearMessageArea(false);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  if (numenc == 1) {
                    if (squadmoved) {
                      addText("There is someone up ahead.", gameLog);
                    } else {
                      addText("There is someone passing by.", gameLog);
                    }
                  } else if (numenc <= 3) {
                    if (squadmoved) {
                      addText("There are a few people up ahead.", gameLog);
                    } else {
                      addText("There are a few people passing by.", gameLog);
                    }
                  } else if (numenc <= 6) {
                    if (squadmoved) {
                      addText("There is a group of people up ahead.", gameLog);
                    } else {
                      addText(
                        "There is a group of people passing by.",
                        gameLog,
                      );
                    }
                  } else {
                    if (squadmoved) {
                      addText("There is a crowd of people up ahead.", gameLog);
                    } else {
                      addText(
                        "There is a crowd of people passing by.",
                        gameLog,
                      );
                    }
                  }
                  gameLog.newline();
                  await getKey();
                }
            }
            hostcheck = 1;
          }
          if (locations[curSite].siege.siege == 0) {
            if ((locx != olocx || locy != olocy || locz != olocz) &&
                newenc == 0) {
              // PUT BACK SPECIALS
              for (int e = 0; e < ENCMAX; e++) {
                if (encounters[e].exists) {
                  if (encounters[e].cantBluff == 0 &&
                      encounters[e].type == CREATURE_LANDLORD) {
                    levelMap[olocx][olocy][olocz].special =
                        SPECIAL_APARTMENT_LANDLORD;
                  }
                  if (encounters[e].cantBluff == 0 &&
                      encounters[e].type == CREATURE_BANK_TELLER) {
                    levelMap[olocx][olocy][olocz].special = SPECIAL_BANK_TELLER;
                  }
                  encounters[e].exists = false;
                }
              }
            }
          }
          if (locx != olocx || locy != olocy || locz != olocz) {
            // NUKE GROUND LOOT
            groundLoot.clear();
            // MOVE BLOOD
            if (levelMap[olocx][olocy][olocz].flag & SITEBLOCK_BLOODY2 != 0) {
              levelMap[locx][locy][locz].flag |= SITEBLOCK_BLOODY;
            }
          }
          knowMap(locx, locy, locz);
        }
      }
    }
  }

  Future<void> resolvesite(int startingBase) async {
    if (siteAlienate != 0) {
      siteStory!.positive = 0;
    }
    // removed the 'alarmed' requirement for high security buildings, on the principle that even if they didn't see you, they will presumably
    // notice later on that all their stuff has been stolen or whatever.
    if (siteCrime > 5 + rng.draw(95)) {
      if (locations[curSite].renting == RENTING_NOCONTROL) {
        // Capture a warehouse or crack den?
        if (locations[curSite].type == SITE_INDUSTRY_WAREHOUSE ||
            locations[curSite].type == SITE_BUSINESS_CRACKHOUSE) {
          locations[curSite].renting = RENTING_PERMANENT;
          locations[curSite].closed = 0;
          locations[curSite].heat = 100;
          offendedGangs++;
        } else {
          locations[curSite].closed = siteCrime ~/ 10;
        }
      }
      // Out sleepers
      if (locations[curSite].renting == RENTING_CCS) {
        for (int p = 0; p < pool.length; p++) {
          if (pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
              pool[p].location == curSite) {
            pool[p].flag &= ~CREATUREFLAG_SLEEPER;
            erase();
            move(8, 1);
            addText("Sleeper ", gameLog);
            addText(pool[p].name, gameLog);
            addText(" has been outed by your bold attack!", gameLog);
            gameLog.newline();
            move(10, 1);
            addText(
              "The Liberal is now at your command as a normal squad member.",
              gameLog,
            );
            gameLog.newline();
            pool[p].base = startingBase;
            pool[p].location = pool[p].base;
            await getKey();
          }
        }
      }
    } else if (siteCrime > 10 &&
        (locations[curSite].renting == RENTING_NOCONTROL ||
            locations[curSite].renting > 500)) {
      if (locations[curSite].type != SITE_RESIDENTIAL_BOMBSHELTER &&
          locations[curSite].type != SITE_BUSINESS_BARANDGRILL &&
          locations[curSite].type != SITE_OUTDOOR_BUNKER &&
          locations[curSite].type != SITE_INDUSTRY_WAREHOUSE &&
          locations[curSite].type != SITE_BUSINESS_CRACKHOUSE) {
        if (securityAble(locations[curSite].type) != 0) {
          locations[curSite].highsecurity = siteCrime;
        } else {
          locations[curSite].closed = 7;
        }
      }
    }
  }

  Future<void> openDoor(bool restricted) async {
    final locked = levelMap[locx][locy][locz].flag & SITEBLOCK_LOCKED != 0;
    final alarmed = levelMap[locx][locy][locz].flag & SITEBLOCK_ALARMED != 0;
    final vaultDoor = levelMap[locx][locy][locz].flag & SITEBLOCK_METAL != 0;
    final cantUnlock = levelMap[locx][locy][locz].flag & SITEBLOCK_CLOCK != 0;
    if (vaultDoor) {
      // Vault door, not usable by bumping
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The vault door is impenetrable.", gameLog);
      gameLog.newline();
      await getKey();
      return;
    }
    bool hasSecurity = false;
    for (int i = 0; i < 6; i++) {
      if (activeSquad!.squad[i] != null &&
          activeSquad!.squad[i]!.getSkill(SKILL_SECURITY) != 0) {
        hasSecurity = true;
        break;
      }
    }
    if (alarmed) {
      // Unlocked but alarmed door, clearly marked as such
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      if (locked) {
        addText("This door appears to be wired up to an alarm.", gameLog);
      } else {
        addText("EMERGENCY EXIT ONLY. ALARM WILL SOUND.", gameLog);
      }
      gameLog.newline();
      move(17, 1);
      addText("Try the door anyway? (Yes or No)");
      while (true) {
        final c = await getKey();
        if (c == Key.y) {
          break;
        } else if (c == Key.n) {
          return;
        }
      }
    }
    if (locked && !cantUnlock && hasSecurity) {
      levelMap[locx][locy][locz].flag |= SITEBLOCK_KLOCK;
      while (true) {
        clearMessageArea(false);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText("You try the door, but it is locked.", gameLog);
        gameLog.newline();
        move(17, 1);
        addText("Try to pick the lock? (Yes or No)");
        final c = await getKey();
        clearMessageArea(false);
        if (c == Key.y) {
          final actual = Value<int>(0);
          // If the unlock was successful
          if (await unlock(UNLOCK_DOOR, actual) != 0) {
            // Unlock the door
            levelMap[locx][locy][locz].flag &=
                ~(SITEBLOCK_LOCKED | SITEBLOCK_ALARMED);
            siteStory!.crime.add(CRIME_UNLOCKEDDOOR);
            if (siteAlarmTimer < 0 || siteAlarmTimer > 50) {
              siteAlarmTimer = 50;
            }
          } else if (actual.value != 0) {
            levelMap[locx][locy][locz].flag |= SITEBLOCK_CLOCK;
            if (levelMap[locx][locy][locz].flag & SITEBLOCK_ALARMED != 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(17, 1);
              addText("Your tampering sets off the alarm!", gameLog);
              gameLog.newline();
              siteAlarm = 1;
              await getKey();
            }
          }
          // Check for people noticing you fiddling with the lock
          if (actual.value != 0) {
            await alienationCheck(0);
            await noticeCheck(-1, DIFFICULTY_EASY);
          }
          return;
        } else if (c == Key.n) {
          return;
        }
      }
    } else if (locked || !restricted && alarmed) {
      while (true) {
        clearMessageArea(false);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        if (locked) {
          addText("You shake the handle but it is ", gameLog);
          if (hasSecurity) {
            addText("still ", gameLog);
          }
          addText("locked.", gameLog);
        } else {
          addText("It's locked from the other side.", gameLog);
        }
        gameLog.newline();
        move(17, 1);
        addText("Force it open? (Yes or No)");
        final c = await getKey();
        if (c == Key.y) {
          final actual = Value<int>(0);
          if (await bash(BASH_DOOR, actual) != 0) {
            levelMap[locx][locy][locz].flag &= ~SITEBLOCK_DOOR;
            const time = 0;
            if (siteAlarmTimer > time || siteAlarmTimer == -1) {
              siteAlarmTimer = time;
            }
            if (levelMap[locx][locy][locz].flag & SITEBLOCK_ALARMED != 0) {
              clearMessageArea(false);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              addText("The alarm goes off!", gameLog);
              gameLog.newline();
              siteAlarm = 1;
              await getKey();
            }
            siteCrime++;
            siteStory!.crime.add(CRIME_BROKEDOWNDOOR);
            criminalizeParty(LAWFLAG_BREAKING);
          }
          if (actual.value != 0) {
            await alienationCheck(1);
            await noticeCheck(-1, DIFFICULTY_HEROIC);
          }
          break;
        } else if (c == Key.n) {
          break;
        }
      }
    } else {
      levelMap[locx][locy][locz].flag &= ~SITEBLOCK_DOOR;
      if (alarmed) {
        // Opened an unlocked but clearly marked emergency exit door
        clearMessageArea(false);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText("It opens easily. The alarm goes off!", gameLog);
        gameLog.newline();
        siteAlarm = 1;
        await getKey();
      }
    }
  }
}
