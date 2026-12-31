// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CombatHostagesRules on TerraSimulation {
  Future<void> kidnapAttempt() async {
    int kidnapper = -1;
    partyStatus = -1;
    int available = 0;
    final availslot = FixedText.fromBytes([0, 0, 0, 0, 0, 0], 6);
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive &&
            activeSquad!.squad[p]!.prisoner == null) {
          available++;
          availslot[p] = 1;
        }
      }
    }
    if (available == 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(16, 1, "No one can do the job.            ");
      textAt(17, 1, "                                  ");
      await getKey();
      return;
    }
    do {
      printParty();
      move(8, 20);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("Choose a Liberal squad member to do the job.");
      final c = await getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return;
      }
      if (c >= Key.num1 && c <= Key.num6) {
        if (availslot[c - Key.num1] != 0) {
          kidnapper = (c - Key.num1).toSigned(16);
        }
      }
    } while (kidnapper < 0);
    final target = <int>[];
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists &&
          encounters[e].alive &&
          encounters[e].align == -1 &&
          (encounters[e].animalGloss == ANIMALGLOSS_NONE ||
              laws[LAW_ANIMALRESEARCH] == 2) &&
          (!encounters[e].getWeapon().protectsAgainstKidnapping() ||
              encounters[e].blood <= 20) &&
          encounters[e].animalGloss != ANIMALGLOSS_TANK) {
        target.add(e);
      }
    }
    if (target.isNotEmpty) {
      int t = target[0];
      if (target.length > 1) {
        clearCommandArea();
        clearMessageArea(true);
        clearMapArea(true, true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(9, 1);
        addText("Kidnap whom?");
        int x = 1;
        int y = 11;
        for (int t2 = 0; t2 < target.length; t2++) {
          charAt(y++, x, (t2 + upperA).toSigned(8));
          addText(" - ");
          addText(encounters[target[t2]].name);
          if (y == 17) {
            y = 11;
            x += 30;
          }
        }
        do {
          final c = await getKey();
          if (c >= Key.a && c < Key.a + ENCMAX) {
            t = c - Key.a;
            if (t >= target.length) {
              t = -1;
            } else {
              t = target[t];
            }
          }
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            return;
          }
        } while (t < 0);
      }
      final amateur = Value<bool>(false);
      if (await kidnap(
        activeSquad!.squad[kidnapper]!,
        encounters[t],
        amateur,
      )) {
        deleteEncounter(t, 0);
        int time = 20 + rng.draw(10);
        if (time < 1) {
          time = 1;
        }
        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        }
      } else {
        siteAlarm = 1;
      }
      if (amateur.value) {
        bool present = false;
        for (int e = 0; e < ENCMAX; e++) {
          if (encounters[e].exists && encounters[e].alive) {
            present = true;
            break;
          }
        }
        if (present) {
          await alienationCheck(1);
          if (siteAlarm == 0) {
            siteAlarm = 1;
          }
          siteCrime += 5;
          criminalizeParty(LAWFLAG_KIDNAPPING);
          if (activeSquad!.squad[kidnapper]!.prisoner != null) {
            if (activeSquad!.squad[kidnapper]!.prisoner!.type ==
                CREATURE_RADIOPERSONALITY) {
              offendedAmradio = 1;
            }
            if (activeSquad!.squad[kidnapper]!.prisoner!.type ==
                CREATURE_NEWSANCHOR) {
              offendedCablenews = 1;
            }
          } else {
            if (encounters[t].type == CREATURE_RADIOPERSONALITY) {
              offendedAmradio = 1;
            }
            if (encounters[t].type == CREATURE_NEWSANCHOR) {
              offendedCablenews = 1;
            }
          }
        }
      }
      if (siteAlarm != 0) {
        await enemyAttack();
      }
      await creatureAdvance();
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(16, 1, "All of the targets are too dangerous.                ");
      textAt(17, 1, "                                                     ");
      await getKey();
    }
  }

  Future<void> releaseHostage() async {
    int kidnapper = -1;
    partyStatus = -1;
    int available = 0;
    final availslot = FixedText.fromBytes([0, 0, 0, 0, 0, 0], 6);
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive &&
            activeSquad!.squad[p]!.prisoner != null &&
            activeSquad!.squad[p]!.prisoner!.align != ALIGN_LIBERAL) {
          available++;
          availslot[p] = 1;
        }
      }
    }
    if (available == 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("No hostages are being held.       ");
      move(17, 1);
      addText("                                  ");
      await getKey();
      return;
    }
    do {
      printParty();
      move(8, 20);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("Choose a Liberal squad member to release their hostage.");
      final c = await getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return;
      }
      if (c >= Key.num1 && c <= Key.num6) {
        if (availslot[c - Key.num1] != 0) {
          kidnapper = (c - Key.num1).toSigned(16);
        }
      }
    } while (kidnapper < 0);
    activeSquad!.squad[kidnapper]!.prisoner!.cantBluff = 2;
    await freehostage(activeSquad!.squad[kidnapper]!, 2);
    if (siteAlarm == 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The hostage shouts for help!      ", gameLog);
      gameLog.nextMessage();
      move(17, 1);
      addText("                                  ");
      await getKey();
      siteAlarm = 1;
      await alienationCheck(1);
    }
  }

  Future<bool> kidnap(Creature a, Creature t, Value<bool> amateur) async {
    if (!a.getWeapon().canTakeHostages()) {
      amateur.value = true;
      // BASIC ROLL
      final aroll = a.skillRoll(SKILL_HANDTOHAND);
      final droll = t.attributeCheck(ATTRIBUTE_AGILITY, 1) ? 1 : 0;
      a.train(SKILL_HANDTOHAND, droll, 99);
      clearMessageArea(true);
      // HIT!
      if (aroll > droll) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(a.name, gameLog);
        addText(" snatches ", gameLog);
        addText(t.name, gameLog);
        addText("!", gameLog);
        gameLog.newline();
        a.prisoner = Creature(this);
        a.prisoner!.copyFrom(t);
        await getKey();
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(17, 1);
        addText(t.name, gameLog);
        addText(" is struggling and screaming!", gameLog);
        gameLog.newline();
        await getKey();
        gameLog.newline();
        return true;
      } else {
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        move(16, 1);
        addText(a.name, gameLog);
        addText(" grabs at ", gameLog);
        addText(t.name, gameLog);
        gameLog.newline();
        move(17, 1);
        addText("but ", gameLog);
        addText(t.name, gameLog);
        addText(" writhes away!", gameLog);
        gameLog.newline();
        await getKey();
        gameLog.newline();
        return false;
      }
    } else {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(a.name, gameLog);
      addText(" shows ", gameLog);
      addText(t.name, gameLog);
      addText(" the ", gameLog);
      addText(a.getWeapon().getNameVariant(2), gameLog);
      addText(" ", gameLog);
      move(17, 1);
      addText("and says, ", gameLog);
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      if (laws[LAW_FREESPEECH] == -2) {
        addText("\"[Please], be cool.\"", gameLog);
      } else {
        addText("\"Bitch, be cool.\"", gameLog);
      }
      a.prisoner = Creature(this);
      a.prisoner!.copyFrom(t);
      await getKey();
      gameLog.newline();
      return true;
    }
  }

  Future<void> freehostage(Creature cr, int situation) async {
    if (cr.prisoner == null) {
      return;
    }
    if (cr.prisoner!.alive) {
      if (situation == 0) {
        if (cr.prisoner!.squadId == -1) {
          addText(" and a hostage is freed", gameLog);
        } else {
          addText(" and ", gameLog);
          addText(cr.prisoner!.name, gameLog);
          if (cr.prisoner!.flag & CREATUREFLAG_JUSTESCAPED != 0) {
            addText(" is recaptured", gameLog);
          } else {
            addText(" is captured", gameLog);
          }
        }
        gameLog.newline();
      } else if (situation == 1) {
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        if (cr.prisoner!.squadId == -1) {
          addText("A hostage escapes!", gameLog);
        } else {
          addText(cr.prisoner!.name, gameLog);
          if (cr.prisoner!.flag & CREATUREFLAG_JUSTESCAPED != 0) {
            addText(" is recaptured.", gameLog);
          } else {
            addText(" is captured.", gameLog);
          }
        }
        gameLog.newline();
      }
      if (cr.prisoner!.squadId == -1) {
        for (int e = 0; e < ENCMAX; e++) {
          if (!encounters[e].exists) {
            encounters[e].copyFrom(cr.prisoner!);
            encounters[e].exists = true;
            conservatise(encounters[e]);
            break;
          }
        }
      } else {
        await captureCreature(cr.prisoner!);
      }
    } else {
      if (cr.prisoner!.squadId != -1) {
        removeSquadInfo(cr.prisoner!);
        await cr.prisoner!.die();
        if (cr.prisoner!.type == CREATURE_TERRAVITAE_LEADER &&
            cr.prisoner!.align == ALIGN_CONSERVATIVE) {
          newsStories.add(tvLeaderDiesStory(cr.prisoner, TVDEATH_RECAPTURED)!);
        } else {
          newsStories.add(tvLeaderDiesStory(cr.prisoner, TVDEATH_BLED_OUT)!);
        }
        cr.prisoner!.location = -1;
      }
    }
    cr.prisoner = null;
    if (situation == 1) {
      printParty();
      if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
        printchaseencounter();
      } else {
        printencounter();
      }
      await getKey();
    }
  }

  Future<void> squadgrabImmobile(int dead) async {
    int p = 0;
    int hostslots = 0;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive &&
            (activeSquad!.squad[p]!.canWalk() ||
                activeSquad!.squad[p]!.flag & CREATUREFLAG_WHEELCHAIR != 0) &&
            activeSquad!.squad[p]!.prisoner == null) {
          hostslots++;
        } else if ((!activeSquad!.squad[p]!.alive ||
                !activeSquad!.squad[p]!.canWalk() &&
                    activeSquad!.squad[p]!.flag & CREATUREFLAG_WHEELCHAIR ==
                        0) &&
            activeSquad!.squad[p]!.prisoner != null) {
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          addText(" can no longer handle ", gameLog);
          addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
          addText(".", gameLog);
          gameLog.newline();
          await getKey();
          await freehostage(activeSquad!.squad[p]!.prisoner!, 1);
        }
      }
    }
    for (p = 5; p >= 0; p--) {
      if (activeSquad!.squad[p] != null) {
        if (!activeSquad!.squad[p]!.alive && dead != 0 ||
            activeSquad!.squad[p]!.alive &&
                activeSquad!.squad[p]!.flag & CREATUREFLAG_WHEELCHAIR == 0 &&
                !activeSquad!.squad[p]!.canWalk() &&
                dead == 0) {
          if (hostslots == 0) {
            if (!activeSquad!.squad[p]!.alive) {
              clearMessageArea(true);
              setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
              move(16, 1);
              addText("Nobody can carry Martyr ", gameLog);
              addText(activeSquad!.squad[p]!.name, gameLog);
              addText(".", gameLog);
              gameLog.newline();
              // DROP LOOT
              makeLoot(activeSquad!.squad[p]!, groundLoot);
              await activeSquad!.squad[p]!.die();
              activeSquad!.squad[p]!.setLiberalDeath(
                LIBERALDEATH_COMBAT_GENERAL,
              );
              activeSquad!.squad[p]!.location = -1;
            } else {
              clearMessageArea(true);
              setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
              move(16, 1);
              addText(activeSquad!.squad[p]!.name, gameLog);
              addText(" is left to be captured.", gameLog);
              gameLog.newline();
              await captureCreature(activeSquad!.squad[p]!);
            }
          } else {
            for (int p2 = 0; p2 < 6; p2++) {
              if (p2 == p) {
                continue;
              }
              if (activeSquad!.squad[p2] != null) {
                if (activeSquad!.squad[p2]!.alive &&
                    (activeSquad!.squad[p2]!.canWalk() ||
                        activeSquad!.squad[p2]!.flag &
                                CREATUREFLAG_WHEELCHAIR !=
                            0) &&
                    activeSquad!.squad[p2]!.prisoner == null) {
                  activeSquad!.squad[p2]!.prisoner = activeSquad!.squad[p];
                  clearMessageArea(true);
                  setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText(activeSquad!.squad[p2]!.name, gameLog);
                  addText(" hauls ", gameLog);
                  addText(activeSquad!.squad[p]!.name, gameLog);
                  addText(".", gameLog);
                  gameLog.newline();
                  break;
                }
              }
            }
            hostslots--;
          }
          // SHUFFLE SQUAD
          bool flipstart = false;
          for (int pt = 0; pt < 6; pt++) {
            if (pt == p - 1) {
              continue;
            }
            if (pt == p) {
              flipstart = true;
            }
            if (flipstart && pt < 5) {
              activeSquad!.squad[pt] = activeSquad!.squad[pt + 1];
            }
          }
          if (flipstart) {
            activeSquad!.squad[5] = null;
          }
          printParty();
          await getKey();
        }
      }
    }
  }

  Future<void> kidnapTransfer(Creature cr) async {
    final newcr = Creature(this);
    newcr.copyFrom(cr);
    newcr.nameCreature();
    newcr.location = activeSquad!.squad[0]!.base;
    newcr.base = activeSquad!.squad[0]!.base;
    newcr.flag |= CREATUREFLAG_MISSING;
    // disarm them and stash their weapon back at the base
    newcr.dropWeaponsAndClips(locations[newcr.location].loot);
    // Create interrogation data
    newcr.activity.interrogation = Interrogation();
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText("The Education of ");
    addText(newcr.properName);
    move(2, 0);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("What name will you use for this ");
    addText(newcr.getTypeName());
    addText(" in its presence?");
    move(3, 0);
    addText("If you do not enter anything, their real name will be used.");
    await enterName(
      4,
      0,
      newcr.name,
      CREATURE_NAMELEN,
      newcr.properName.toString(),
    );
    pool.add(newcr);
    statKidnappings++;
  }
}
