// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension BaseReviewRules on TerraSimulation {
  Future<void> review() async {
    int page = 0;
    bool inventoryChanged = true;
    while (true) {
      page = math.min(page, (squads.length + REVIEWMODENUM) ~/ 19);
      music.play(MUSIC_REVIEWMODE);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(0, 0, "Review your Liberals and Assemble Squads");
      textAt(
        1,
        0,
        "\u00c4\u00c4\u00c4\u00c4SQUAD NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4LOCATION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4ACTIVITY\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      final n = <int>[0, 0, 0, 0, 0, 0, 0, 0];
      int y = 2;
      for (int p = 0; p < pool.length; p++) {
        if (pool[p].isActiveLiberal()) {
          n[0]++;
        }
        if (pool[p].align != ALIGN_LIBERAL && pool[p].alive) {
          n[1]++;
        }
        if (pool[p].clinic != 0 && pool[p].alive) {
          n[2]++;
        }
        if (pool[p].isImprisoned()) {
          n[3]++;
        }
        if (pool[p].isLcsSleeper()) {
          n[4]++;
        }
        if (!pool[p].alive) {
          n[5]++;
        }
        if ((pool[p].dating != 0 || pool[p].hiding != 0) && pool[p].alive) {
          n[6]++;
        }
      }
      for (int l = 0; l < locations.length; l++) {
        if (inventoryChanged) consolidateLoot(locations[l].loot);
        if (locations[l].siege.siege == 0) {
          n[7] += locations[l].loot.length;
        }
      }
      inventoryChanged = false;
      for (
        int p = page * 19;
        p < squads.length + REVIEWMODENUM + 1 && p < page * 19 + 19;
        p++, y++
      ) {
        if (p < squads.length) {
          setColor(COLOR_WHITE, COLOR_BLACK, activeSquad == squads[p], false);
          charAt(y, 0, (y + upperA - 2).toSigned(8));
          addText(" - ");
          addText(squads[p].name);
          markChoice(y, 0, math.min(31, screen.x), Key.a + p % 19);
          if (squads[p].squad[0] != null &&
              squads[p].squad[0]!.location != -1) {
            final Location loc = locations[squads[p].squad[0]!.location];
            final Siege siege = loc.siege;
            if (siege.siege != 0) {
              setColor(
                (siege.underattack != 0 ? COLOR_RED : COLOR_YELLOW).toSigned(
                  16,
                ),
                COLOR_BLACK,
                activeSquad == squads[p],
                false,
              );
            }
            textAt(y, 31, loc.getName(1, true));
            setColor(COLOR_WHITE, COLOR_BLACK, activeSquad == squads[p], false);
          }
          if (squads[p].squad[0] != null) {
            String str = getActivity(squads[p].activity);
            setActivityColor(squads[p].activity.type);
            if (squads[p].activity.type == ACTIVITY_NONE) {
              bool haveact = false;
              bool multipleact = false;
              for (int p2 = 0; p2 < 6; p2++) {
                if (squads[p].squad[p2] == null) {
                  continue;
                }
                final str2 = getActivity(squads[p].squad[p2]!.activity);
                setActivityColor(squads[p].squad[p2]!.activity.type);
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
            textAt(y, 51, str);
          }
        } else if (p == squads.length) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          textAt(y, 0, "1 - Active Liberals (${n[0]})");
        } else if (p == squads.length + 1) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          textAt(y, 0, "2 - Hostages (${n[1]})");
        } else if (p == squads.length + 2) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          textAt(y, 0, "3 - Hospital (${n[2]})");
        } else if (p == squads.length + 3) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          textAt(y, 0, "4 - Justice System (${n[3]})");
        } else if (p == squads.length + 4) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          textAt(y, 0, "5 - Sleepers (${n[4]})");
        } else if (p == squads.length + 5) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          textAt(y, 0, "6 - The Dead (${n[5]})");
        } else if (p == squads.length + 6) {
          setColor(COLOR_BLUE, COLOR_BLACK, true, false);
          textAt(y, 0, "7 - Away (${n[6]})");
        } else if (p == squads.length + 7) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          textAt(y, 0, "8 - Review and Move Equipment (${n[7]})");
        }
        if (p >= squads.length && n[p - squads.length] > 0) {
          markChoice(y, 0, screen.x, Key.num1 + p - squads.length);
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(21, 0, "Press V to Inspect Liberal finances.");
      if (music.isEnabled()) {
        textAt(21, 38, "Press Y to turn off the Music.");
      } else {
        textAt(21, 38, "Press Y to turn on some Music.");
      }
      move(22, 0);
      addText(
        "Press a Letter to select a squad.  1-7 for groups, 8 for equipment.",
      );
      move(23, 0);
      addPageStr(
        previous: page > 0,
        next: (page + 1) * 19 < squads.length + REVIEWMODENUM + 1,
      );
      addText("  U - Promote Liberals");
      markChoice(23, screen.x - 20, 20, Key.u);
      doneChoice(23, 66);
      move(24, 0);
      addText("Press Z to Assemble a New Squad.");
      markChoice(24, 0, screen.x, Key.z);
      textAt(24, 34, "Press T to Assign New Bases to the Squadless.");
      markChoice(24, 34, screen.x - 34, Key.t);
      final c = await getKey();
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < squads.length + REVIEWMODENUM + 1) {
        page++;
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return;
      }
      if (c >= Key.a && c <= Key.s) {
        final sq = page * 19 + c - Key.a;
        if (sq < squads.length && sq >= 0) {
          if (squads[sq] == activeSquad) {
            await assembleSquad(squads[sq]);
            inventoryChanged = true;
          } else {
            activeSquad = squads[sq];
          }
        }
      }
      if (c >= Key.num1 && c <= Key.num7) {
        await reviewMode((c - Key.num1).toSigned(16));
        inventoryChanged = true;
      }
      if (c == Key.num8) {
        await equipmentBaseAssign();
        inventoryChanged = true;
      }
      if (c == Key.z) {
        await assembleSquad(null);
        inventoryChanged = true;
        if (activeSquad == null && squads.isNotEmpty) {
          activeSquad = squads[squads.length - 1];
        }
      }
      if (c == Key.t) {
        await squadlessBaseAssign();
      }
      if (c == Key.u) {
        await promoteLiberals();
      }
      if (c == Key.v) {
        final clearformess = Value<int>(0);
        await fundReport(clearformess);
        if (clearformess.value != 0) {
          erase();
        }
      }
      if (c == Key.y) {
        music.enableIf(!music.isEnabled());
      }
    }
  }

  Future<void> reviewMode(int mode) async {
    final temppool = <Creature>[];
    Creature? swap;
    for (int p = 0; p < pool.length; p++) {
      switch (mode) {
        case REVIEWMODE_LIBERALS:
          if (pool[p].isActiveLiberal()) {
            temppool.add(pool[p]);
          }
        case REVIEWMODE_HOSTAGES:
          if (pool[p].align != ALIGN_LIBERAL && pool[p].alive) {
            temppool.add(pool[p]);
          }
        case REVIEWMODE_CLINIC:
          if (pool[p].clinic != 0 && pool[p].alive) {
            temppool.add(pool[p]);
          }
        case REVIEWMODE_JUSTICE:
          if (pool[p].isImprisoned()) {
            temppool.add(pool[p]);
          }
        case REVIEWMODE_SLEEPERS:
          if (pool[p].isLcsSleeper()) {
            temppool.add(pool[p]);
          }
        case REVIEWMODE_DEAD:
          if (!pool[p].alive) {
            temppool.add(pool[p]);
          }
        case REVIEWMODE_AWAY:
          if ((pool[p].dating != 0 || pool[p].hiding != 0) && pool[p].alive) {
            temppool.add(pool[p]);
          }
      }
    }
    if (temppool.isEmpty) {
      return;
    }
    sortLiberals(
      temppool,
      activeSortingChoice[reviewmodeenumToSortingchoiceenum(mode)],
      false,
    );
    int page = 0;
    while (temppool.isNotEmpty) {
      page = math.min(page, (temppool.length - 1) ~/ 19);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      switch (mode) {
        case REVIEWMODE_LIBERALS:
          addText("Active Liberals");
        case REVIEWMODE_HOSTAGES:
          addText("Conservative Automatons in Captivity");
        case REVIEWMODE_CLINIC:
          addText("Liberals in CLINICS");
        case REVIEWMODE_JUSTICE:
          addText("Liberals and the Justice System");
        case REVIEWMODE_SLEEPERS:
          addText("Sleepers");
        case REVIEWMODE_DEAD:
          addText("Liberal Martyrs and Dead Bodies");
        case REVIEWMODE_AWAY:
          addText("Liberals that are Away");
      }
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4SKILL\u00c4\u00c4\u00c4HEALTH\u00c4\u00c4\u00c4LOCATION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 57);
      switch (mode) {
        case REVIEWMODE_LIBERALS:
          addText("SQUAD / ACTIVITY");
        case REVIEWMODE_HOSTAGES:
          addText("DAYS IN CAPTIVITY");
        case REVIEWMODE_JUSTICE:
          addText("MONTHS LEFT");
        case REVIEWMODE_CLINIC:
          addText("PROGNOSIS");
        case REVIEWMODE_SLEEPERS:
          addText("PROFESSION");
        case REVIEWMODE_DEAD:
          addText("DAYS SINCE PASSING");
        case REVIEWMODE_AWAY:
          addText("DAYS UNTIL RETURN");
      }
      int y = 2;
      for (int p = page * 19; p < temppool.length && p < page * 19 + 19; p++) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        markChoice(y, 0, math.min(25, screen.x), Key.a + p % 19);
        int bright = 0;
        int skill = 0;
        for (int sk = 0; sk < SKILLNUM; sk++) {
          skill += temppool[p].getSkill(sk);
          if (temppool[p].getSkillIp(sk) >=
                  100 + 10 * temppool[p].getSkill(sk) &&
              temppool[p].getSkill(sk) < temppool[p].skillCap(sk, true)) {
            bright = 1;
          }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, bright != 0, false);
        move(y, 25);
        addText(skill);
        printHealthStat(temppool[p], y, 33, TRUE);
        if (mode == REVIEWMODE_JUSTICE) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(y, 42);
        if (temppool[p].location == -1) {
          addText("Away");
        } else {
          addText(locations[temppool[p].location].getName(1, true));
        }
        move(y, 57);
        switch (mode) {
          case REVIEWMODE_LIBERALS:
            {
              int usepers = 1;
              if (temppool[p].squadId != -1) {
                final sq = getSquad(temppool[p].squadId);
                if (sq != -1) {
                  if (squads[sq].activity.type != ACTIVITY_NONE) {
                    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
                    addText("SQUAD");
                    usepers = 0;
                  }
                }
              }
              if (usepers != 0) {
                setActivityColor(temppool[p].activity.type);
                addText(getActivity(temppool[p].activity));
              }
              break;
            }
          case REVIEWMODE_HOSTAGES:
            {
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              addText(temppool[p].joinDays);
              addText(" ");
              if (temppool[p].joinDays > 1) {
                addText("Days");
              } else {
                addText("Day");
              }
              break;
            }
          case REVIEWMODE_JUSTICE:
            {
              if (temppool[p].deathPenalty != 0 &&
                  temppool[p].sentence != 0 &&
                  locations[temppool[p].location].type ==
                      SITE_GOVERNMENT_PRISON) {
                setColor(COLOR_RED, COLOR_BLACK, true, false);
                addText("DEATH ROW: ");
                addText(temppool[p].sentence);
                addText(" ");
                if (temppool[p].sentence > 1) {
                  addText("Months");
                } else {
                  addText("Month");
                }
              } else if (temppool[p].sentence <= -1 &&
                  locations[temppool[p].location].type ==
                      SITE_GOVERNMENT_PRISON) {
                setColor(COLOR_WHITE, COLOR_BLACK, false, false);
                if (temppool[p].sentence < -1) {
                  addText(-temppool[p].sentence);
                  addText(" Life Sentences");
                } else {
                  addText("Life Sentence");
                }
              } else if (temppool[p].sentence != 0 &&
                  locations[temppool[p].location].type ==
                      SITE_GOVERNMENT_PRISON) {
                setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
                addText(temppool[p].sentence);
                addText(" ");
                if (temppool[p].sentence > 1) {
                  addText("Months");
                } else {
                  addText("Month");
                }
              } else {
                setColor(COLOR_BLACK, COLOR_BLACK, true, false);
                addText("\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4");
              }
              break;
            }
          case REVIEWMODE_CLINIC:
            {
              setColor(COLOR_CYAN, COLOR_BLACK, true, false);
              addText("Out in ");
              addText(temppool[p].clinic);
              addText(" ");
              if (temppool[p].clinic > 1) {
                addText("Months");
              } else {
                addText("Month");
              }
              break;
            }
          case REVIEWMODE_SLEEPERS:
            {
              if (temppool[p].align == -1) {
                setColor(COLOR_RED, COLOR_BLACK, true, false);
              } else if (temppool[p].align == 0) {
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              } else {
                setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              }
              addText(temppool[p].getTypeName());
              break;
            }
          case REVIEWMODE_DEAD:
            {
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              addText(temppool[p].deathDays);
              addText(" ");
              if (temppool[p].deathDays > 1) {
                addText("Days");
              } else {
                addText("Day");
              }
              break;
            }
          case REVIEWMODE_AWAY:
            {
              setColor(COLOR_CYAN, COLOR_BLACK, true, false);
              if (temppool[p].hiding != -1) {
                addText(temppool[p].dating + temppool[p].hiding);
                addText(" ");
                if (temppool[p].dating + temppool[p].hiding > 1) {
                  addText("Days");
                } else {
                  addText("Day");
                }
              } else {
                addText("<No Contact>");
              }
              break;
            }
        }
        y++;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to View Status.        Z - ");
      if (swap != null) {
        addText("Place ");
        addText(swap.name);
      } else {
        addText("Reorder Liberals");
      }
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < temppool.length);
      addText(" T to sort people.");
      markChoice(23, screen.x - 17, 17, Key.t);
      doneChoice(24, 66);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < temppool.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        int p = page * 19 + (c - Key.a);
        if (p < temppool.length) {
          int page = 0;
          while (true) {
            erase();
            move(0, 0);
            if (temppool[p].align != 1) {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              addText("Profile of an Automaton");
            } else {
              setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              addText("Profile of a Liberal");
            }
            if (page == 0) {
              printLiberalStats(temppool[p]);
            } else if (page == 1) {
              printLiberalSkills(temppool[p]);
            } else if (page == 2) {
              printLiberalCrimes(temppool[p]);
            }
            // Add removal of squad members member
            move(22, 0);
            if (temppool[p].isActiveLiberal() && temppool[p].hireId != -1) {
              addText("R - Remove member");
              final boss = getPoolCreature(temppool[p].hireId);
              // A recruiter can leave the roster before their recruits.
              if (boss >= 0 && pool[boss].location == temppool[p].location) {
                addText("         K - Kill member");
              }
            }
            move(23, 0);
            if (temppool[p].align != 1) {
              addText("Press N to change this Automaton's Code Name");
            } else if (temppool[p].type == CREATURE_TERRAVITAE_LEADER &&
                terraVitaeHealth == 0 &&
                ledger.getFunds() >= 10000) {
              addText(
                "N-Change Code Name - G-Fix Gender Label - T-Rebuild Terra Vitae",
              );
            } else {
              addText("N - Change Code Name      G - Fix Gender Label");
            }
            if (temppool.length > 1) {
              addText("    LEFT/RIGHT - View Others");
            }
            move(24, 0);
            addText("Press any other key to continue the Struggle");
            addText("    UP/DOWN  - More Info");
            final c = await getKey();
            if (temppool.length > 1 && (c == KEY_LEFT || c == KEY_RIGHT)) {
              int sx = 1;
              if (c == KEY_LEFT) {
                sx = -1;
              }
              p = (p + temppool.length + sx).remainder(temppool.length);
              continue;
            }
            if (c == KEY_DOWN) {
              page++;
              if (page > 2) {
                page = 0;
              }
              continue;
            }
            if (c == KEY_UP) {
              page--;
              if (page < 0) {
                page = 2;
              }
              continue;
            }
            if (c == Key.n) {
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
                temppool[p].name,
                CREATURE_NAMELEN,
                temppool[p].properName.toString(),
              );
              if (temppool[p].name.contains("Cheat")) {
                await cheatCodeActivation(temppool[p]);
              }
            } else if (c == Key.g && temppool[p].align == 1) {
              temppool[p].genderLiberal++;
              if (temppool[p].genderLiberal > 2) {
                temppool[p].genderLiberal = 0;
              }
            } else if (c == Key.t &&
                temppool[p].align == 1 &&
                temppool[p].type == CREATURE_TERRAVITAE_LEADER &&
                terraVitaeHealth == 0 &&
                ledger.getFunds() >= 10000) {
              move(22, 0);
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              addText(
                "Do you want to spend \$10,000 to restore Terra Vitae holdings?                  ",
              );
              move(24, 0);
              addText(
                "  C - Confirm       Any other key to continue                                   ",
              );
              final c = await getKey();
              if (c == Key.c) {
                // Rebuild Terra Vitae
                move(22, 0);
                addText(temppool[p].name, gameLog);
                addText(
                  " Terra Vitae has been refounded!                                                       ",
                  gameLog,
                );
                move(23, 0);
                gameLog.newline();
                addText(
                  "                                                                                ",
                );
                move(24, 0);
                addText(
                  "                                                                                ",
                );
                terraVitaeHealth = 4;
                await getKey();
              }
            } else if (c == Key.r &&
                temppool[p].isActiveLiberal() &&
                temppool[p].hireId != -1) {
              final boss = getPoolCreature(temppool[p].hireId);
              move(22, 0);
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              addText(
                "Do you want to permanently release this squad member from the LCS?              ",
              );
              move(23, 0);
              addText(
                "If the member has low heart they may go to the police.                          ",
              );
              move(24, 0);
              addText(
                "  C - Confirm       Any other key to continue                                   ",
              );
              final c = await getKey();
              if (c == Key.c) {
                // Release squad member
                move(22, 0);
                addText(temppool[p].name, gameLog);
                addText(
                  " has been released.                                                             ",
                  gameLog,
                );
                move(23, 0);
                gameLog.newline();
                addText(
                  "                                                                                ",
                );
                move(24, 0);
                addText(
                  "                                                                                ",
                );
                await getKey();
                if (temppool[p].getAttribute(ATTRIBUTE_HEART, true) <
                        temppool[p].getAttribute(ATTRIBUTE_WISDOM, true) +
                            rng.draw(5) &&
                    boss >= 0 &&
                    isCriminal(pool[boss])) {
                  setColor(COLOR_CYAN, COLOR_BLACK, true, false);
                  move(22, 0);
                  addText("A Liberal friend tips you off on ", gameLog);
                  addText(temppool[p].name, gameLog);
                  addText("'s whereabouts.", gameLog);
                  move(23, 0);
                  gameLog.newline();
                  addText(
                    "The Conservative traitor has ratted you out to the police, and sworn",
                    gameLog,
                  );
                  move(24, 0);
                  gameLog.newline();
                  addText("to testify against ", gameLog);
                  addText(pool[boss].name, gameLog);
                  addText(" in court.", gameLog);
                  await getKey();
                  criminalize(pool[boss], LAWFLAG_RACKETEERING);
                  pool[boss].confessions++;
                  final home = pool[boss].base;
                  if (home >= 0 && home < locations.length) {
                    if (locations[home].heat > 20) {
                      locations[home].siege.timeuntillocated = 3;
                    } else {
                      locations[home].heat += 20;
                    }
                  }
                }
                gameLog.nextMessage();
                swap = null;
                // Remove squad member
                removeSquadInfo(temppool[p]);
                cleanGoneSquads();
                removeEntries(
                  temppool,
                  p,
                  pool,
                  getPoolCreature(temppool[p].id),
                );
                break;
              }
            } else if (c == Key.k &&
                temppool[p].isActiveLiberal() &&
                temppool[p].hireId != -1) {
              // Kill squad member
              final boss = getPoolCreature(temppool[p].hireId);
              if (boss < 0 || pool[boss].location != temppool[p].location) {
                break;
              }
              move(22, 0);
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              addText("Confirm you want to have ");
              addText(pool[boss].name);
              addText(
                " kill this squad member?                               ",
              );
              move(23, 0);
              addText(
                "Killing your squad members is Not a Liberal Act.                                ",
              );
              move(24, 0);
              addText(
                "C, B, or H - Confirm       Any other key to continue                            ",
              );
              final c = await getKey();
              if (c == Key.c || c == Key.b || c == Key.h) {
                await temppool[p].die();
                cleanGoneSquads();
                temppool[p].setLiberalDeath(LIBERALDEATH_EXECUTED_LCS);
                statKills++;
                int killtype = 0;
                move(22, 0);
                addText(pool[boss].name, gameLog);
                addText(" executes ", gameLog);
                addText(temppool[p].name, gameLog);
                addText(" by ", gameLog);
                if (pool[boss].isUnarmed()) {
                  switch (rng.draw(3)) {
                    case 0:
                      addText(
                        "strangling to death.                                              ",
                        gameLog,
                      );
                    case 1:
                      addText(
                        "beating to death.                                                 ",
                        gameLog,
                      );
                    case 2:
                      addText(
                        "cold execution.                                                   ",
                        gameLog,
                      );
                  }
                } else if (!pool[boss].isArmed()) {
                  if (pool[boss].getSkill(SKILL_MAGIC) > 0) {
                    addText(
                      "black magic.                                                      ",
                      gameLog,
                    );
                  } else if (pool[boss].getSkill(SKILL_POWERS) > 0) {
                    addText(
                      "deadly super powers.                                              ",
                      gameLog,
                    );
                  } else {
                    addText(
                      "an energy blast, cooking it alive.                                ",
                      gameLog,
                    );
                  }
                } else if (pool[boss].getWeapon().isRanged() &&
                    pool[boss].getWeapon().getAmmoamount() > 0) {
                  int aimheart = 0;
                  if (c == Key.b) {
                    aimheart -= 66536;
                  } else if (c == Key.h) {
                    aimheart += 66536;
                  }
                  aimheart -=
                      pool[boss].getAttribute(ATTRIBUTE_WISDOM, false) * 2;
                  aimheart +=
                      pool[boss].getAttribute(ATTRIBUTE_HEART, false) * 2;
                  aimheart -= temppool[p].getAttribute(ATTRIBUTE_HEALTH, false);
                  aimheart += temppool[p].getAttribute(
                    ATTRIBUTE_INTELLIGENCE,
                    false,
                  );
                  if (pool[boss].getAimPreference() == AIM_PREFERENCE_HEART) {
                    aimheart += 4;
                  } else if (pool[boss].getAimPreference() ==
                      AIM_PREFERENCE_HEAD) {
                    aimheart -= 4;
                  }
                  if (temppool[p].getAimPreference() == AIM_PREFERENCE_HEART) {
                    aimheart += 1;
                  } else if (temppool[p].getAimPreference() ==
                      AIM_PREFERENCE_HEAD) {
                    aimheart -= 1;
                  }
                  if (aimheart < 6) {
                    addText(
                      "a bullet to the head.                                             ",
                      gameLog,
                    );
                  } else {
                    addText(
                      "a bullet to the heart.                                            ",
                      gameLog,
                    );
                    killtype = 1;
                  }
                  pool[boss].getWeapon().decreaseAmmo(1);
                } else {
                  addText(
                    "cold execution.                                                   ",
                    gameLog,
                  );
                }
                move(23, 0);
                addText(
                  "                                                                                ",
                );
                move(24, 0);
                addText(
                  "                                                                                ",
                );
                await getKey();
                if (temppool[p].type == CREATURE_TERRAVITAE_LEADER) {
                  if (killtype != 0) {
                    newsStories.add(
                      tvLeaderDiesStory(temppool[p], TVDEATH_EXECUTED_ELEGANT)!,
                    );
                  } else {
                    newsStories.add(
                      tvLeaderDiesStory(temppool[p], TVDEATH_EXECUTED_LCS)!,
                    );
                  }
                }
                move(22, 0);
                if (boss != -1) {
                  if (rng.draw(
                        pool[boss].getAttribute(ATTRIBUTE_HEART, false),
                      ) >
                      rng.draw(3)) {
                    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
                    gameLog.newline();
                    addText(pool[boss].name, gameLog);
                    addText(
                      " feels sick to the stomach afterward and                                        ",
                      gameLog,
                    );
                    pool[boss].adjustAttribute(ATTRIBUTE_HEART, -1);
                    move(23, 0);
                    gameLog.newline();
                    switch (rng.draw(4)) {
                      case 0:
                        addText(
                          "throws up in a trash can.                                                       ",
                          gameLog,
                        );
                      case 1:
                        addText(
                          "gets drunk, eventually falling asleep.                                          ",
                          gameLog,
                        );
                      case 2:
                        addText(
                          "curls up in a ball, crying softly.                                              ",
                          gameLog,
                        );
                      case 3:
                        addText(
                          "shoots up and collapses in a heap on the floor.                                 ",
                          gameLog,
                        );
                    }
                    move(24, 0);
                    gameLog.newline();
                    addText(pool[boss].name, gameLog);
                    addText(
                      " has lost heart.                                                                ",
                      gameLog,
                    );
                    await getKey();
                  } else if (rng.draw(3) == 0) {
                    gameLog.newline();
                    setColor(COLOR_CYAN, COLOR_BLACK, true, false);
                    addText(pool[boss].name, gameLog);
                    addText(
                      " grows colder.                                                                  ",
                      gameLog,
                    );
                    pool[boss].adjustAttribute(ATTRIBUTE_WISDOM, 1);
                    move(24, 0);
                    gameLog.newline();
                    addText(pool[boss].name, gameLog);
                    addText(
                      " has gained wisdom.                                                             ",
                      gameLog,
                    );
                    await getKey();
                  }
                }
                gameLog.nextMessage();
                swap = null;
                temppool.removeAt(p);
                break;
              }
            } else {
              break;
            }
          }
        }
      }
      if (c == Key.t) {
        await sortingPrompt(reviewmodeenumToSortingchoiceenum(mode));
        sortLiberals(
          temppool,
          activeSortingChoice[reviewmodeenumToSortingchoiceenum(mode)],
          true,
        );
      }
      // Reorder squad
      if (c == Key.z) {
        if (temppool.length <= 1) {
          continue;
        }
        move(22, 0);
        addText(
          "                                                                                ",
        );
        move(23, 0);
        addText(
          "                                                                                ",
        );
        move(22, 8);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        addText("Choose squad member to replace ");
        if (swap == null) {
          final c = await getKey();
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            break;
          }
          if (c < Key.a || c > Key.s) {
            continue;
          }
          // Get first member to swap
          final p = page * 19 + c - Key.a;
          if (p < temppool.length) {
            swap = temppool[p];
          }
        } else {
          addText(swap.name);
          addText(" with");
          final c = await getKey();
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            break;
          }
          if (c < Key.a || c > Key.s) {
            continue;
          }
          Creature? swap2;
          final p = page * 19 + c - Key.a;
          if (p < temppool.length && temppool[p] != swap) {
            final swapPos = temppool.indexOf(swap);
            swap2 = temppool[p];
            for (int i = 0; i < pool.length; i++) {
              if (pool[i].id == swap.id) {
                pool.removeAt(i);
                break;
              }
            }
            for (int i = 0; i < pool.length; i++) {
              if (pool[i].id == swap2.id) {
                pool.insert(i + (swapPos < p ? 1 : 0), swap);
                break;
              }
            }
            temppool.removeAt(swapPos);
            temppool.insert(p, swap);
            swap = null;
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> assembleSquad(Squad? cursquad) async {
    int culloc = -1;
    int p = 0;
    if (cursquad != null) {
      culloc = cursquad.squad[0]!.location;
    }
    int newsquad = 0;
    if (cursquad == null) {
      cursquad = Squad();
      cursquad.id = nextSquadId;
      nextSquadId++;
      newsquad = 1;
    }
    final temppool = <Creature>[];
    for (p = 0; p < pool.length; p++) {
      if (pool[p].isActiveLiberal() &&
          (pool[p].location == culloc || culloc == -1)) {
        temppool.add(pool[p]);
      }
    }
    sortLiberals(
      temppool,
      activeSortingChoice[SORTINGCHOICE_ASSEMBLESQUAD],
      false,
    );
    // Returning a borrowed member in this menu must restore the source
    // squad in its original order, even after several transfers.
    final borrowed = <Creature, Squad>{};
    final originals = <Squad, List<Creature>>{};
    void release(Creature member) {
      final source = borrowed.remove(member);
      member.squadId = source?.id ?? -1;
      if (source == null) return;
      var slot = 0;
      for (final original in originals[source]!) {
        if (original.squadId == source.id) source.squad[slot++] = original;
      }
      source.squad.fillRange(slot, source.squad.length, null);
    }

    // BUILD LIST OF BASES FOR EACH SQUAD IN CASE IT ENDS UP EMPTY
    // THEN WILL DROP ITS LOOT THERE
    final squadloc = <int>[];
    resizeList(squadloc, squads.length, 0);
    for (int sl = 0; sl < squads.length; sl++) {
      squadloc[sl] = squads[sl].squad[0]!.location;
      if (squadloc[sl] != -1) {
        if (locations[squadloc[sl]].renting == RENTING_NOCONTROL) {
          squadloc[sl] = -1;
        }
      }
    }
    int page = 0;
    int partysize = 0;
    while (true) {
      partysize = squadSize(cursquad);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      if (partysize < 6) {
        addText("Assemble the squad!");
      } else {
        addText("The squad is full.");
      }
      if (newsquad != 0) {
        move(0, 71);
        addText("New Squad");
      } else {
        move(0, 73 - cursquad.name.length);
        addText("Squad: ");
        addText(cursquad.name);
      }
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4SKILL\u00c4\u00c4\u00c4HEALTH\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4PROFESSION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      int y = 2;
      for (p = page * 19; p < temppool.length && p < page * 19 + 19; p++) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        markChoice(y, 0, math.min(25, screen.x), Key.a + p % 19);
        int bright = 0;
        int skill = 0;
        for (int sk = 0; sk < SKILLNUM; sk++) {
          skill += temppool[p].getSkill(sk);
          if (temppool[p].getSkillIp(sk) >=
                  100 + 10 * temppool[p].getSkill(sk) &&
              temppool[p].getSkill(sk) < temppool[p].skillCap(sk, true)) {
            bright = 1;
          }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, bright != 0, false);
        move(y, 25);
        addText(skill);
        printHealthStat(temppool[p], y, 33, FALSE);
        if (temppool[p].squadId == cursquad.id) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(y, 75);
          addText("SQUAD");
        } else if (temppool[p].squadId != -1) {
          setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
          move(y, 75);
          addText("SQUAD");
        } else if (cursquad.squad[0] != null) {
          if (cursquad.squad[0]!.location != temppool[p].location) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            move(y, 75);
            addText("AWAY");
          }
        }
        if (temppool[p].align == -1) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else if (temppool[p].align == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        }
        move(y, 50);
        addText(temppool[p].getTypeName());
        y++;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to add or remove a Liberal from the squad.");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < temppool.length);
      textAt(23, 39, "T - Sort");
      markChoice(23, 39, 8, Key.t);
      move(23, 50);
      addText("V - View a Liberal");
      markChoice(23, 50, 18, Key.v);
      move(24, 0);
      if (partysize > 0) {
        addText("Enter - The squad is ready.");
      } else {
        addText("Enter - I need no squad!");
      }
      markChoice(24, 0, screen.x, ENTER);
      if (partysize > 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(24, 40);
      addText("9 - Dissolve the squad.");
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < temppool.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < temppool.length) {
          int conf = 1;
          if (cursquad.squad[0] != null) {
            if (cursquad.squad[0]!.location != temppool[p].location) {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(22, 0);
              addText(
                "                                                                                ",
              );
              move(23, 0);
              addText(
                "           Liberals must be in the same location to form a Squad.               ",
              );
              move(24, 0);
              addText(
                "                                                                                ",
              );
              await getKey();
              conf = 0;
            }
          }
          if (!temppool[p].canWalk() &&
              temppool[p].flag & CREATUREFLAG_WHEELCHAIR == 0) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            move(22, 0);
            addText(
              "                                                                                ",
            );
            move(23, 0);
            addText(
              "                Squad Liberals must be able to move around.                     ",
            );
            move(24, 0);
            addText(
              "                                                                                ",
            );
            await getKey();
            conf = 0;
          }
          if (conf != 0) {
            if (temppool[p].squadId == cursquad.id) {
              bool flipstart = false;
              for (int pt = 0; pt < 6; pt++) {
                if (cursquad.squad[pt] == temppool[p]) {
                  flipstart = true;
                  release(temppool[p]);
                }
                if (flipstart && pt < 5) {
                  cursquad.squad[pt] = cursquad.squad[pt + 1];
                }
              }
              if (flipstart) {
                cursquad.squad[5] = null;
              }
            } else if (partysize < 6) {
              for (int pt = 0; pt < 6; pt++) {
                if (cursquad.squad[pt] == null) {
                  final source = squadById(temppool[p].squadId);
                  if (source != null) {
                    borrowed[temppool[p]] = source;
                    originals.putIfAbsent(
                      source,
                      () => source.squad.whereType<Creature>().toList(),
                    );
                  }
                  removeSquadInfo(temppool[p]);
                  cursquad.squad[pt] = temppool[p];
                  temppool[p].squadId = cursquad.id;
                  break;
                }
              }
            }
          }
        }
      }
      if (c == Key.t) {
        await sortingPrompt(SORTINGCHOICE_ASSEMBLESQUAD);
        sortLiberals(
          temppool,
          activeSortingChoice[SORTINGCHOICE_ASSEMBLESQUAD],
          true,
        );
      }
      if (c == Key.v) {
        move(22, 0);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        addText(
          "Press a Letter to view Liberal details.                                         ",
        );
        move(23, 0);
        addText(
          "                                                                                ",
        );
        move(24, 0);
        addText(
          "                                                                                ",
        );
        for (
          int i = page * 19;
          i < temppool.length && i < (page + 1) * 19;
          i++
        ) {
          markChoice(
            2 + i % 19,
            0,
            math.min(25, temppool[i].name.length + 4),
            Key.a + i % 19,
          );
        }
        final c2 = await getKey();
        if (c2 >= Key.a && c2 <= Key.s) {
          final p = page * 19 + c2 - Key.a;
          if (p < temppool.length) {
            await fullStatus(0, candidate: temppool[p]);
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        // CHECK IF GOOD (either has at least one Liberal or is empty)
        bool good = true;
        for (int p = 0; p < 6; p++) {
          if (cursquad.squad[p] != null) {
            if (cursquad.squad[p]!.align == 1) {
              good = true;
              break;
            } else {
              good = false;
            }
          }
        }
        if (good) {
          break;
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(22, 0);
          addText(
            "                                                                                ",
          );
          move(23, 0);
          addText(
            "You cannot form a Squad with only Conservatives!                                ",
          );
          move(24, 0);
          addText(
            "                                                                                ",
          );
          await getKey();
        }
      }
      if (c == Key.num9) {
        for (int p = 0; p < 6; p++) {
          if (cursquad.squad[p] != null) {
            release(cursquad.squad[p]!);
            cursquad.squad[p] = null;
          }
        }
      }
    }
    // FINALIZE NEW SQUADS
    bool hasmembers = squadSize(cursquad) > 0;
    if (newsquad != 0) {
      if (hasmembers) {
        move(22, 0);
        addText(
          "                                                                                ",
        );
        move(23, 0);
        addText(
          "What shall we designate this Liberal squad?                                     ",
        );
        move(24, 0);
        addText(
          "                                                                                ",
        );
        await enterName(
          24,
          0,
          cursquad.name,
          SQUAD_NAMELEN,
          "The Liberal Crime Squad",
        );
        squads.add(cursquad);
      }
    }
    // NUKE ALL EMPTY SQUADS
    for (int sq = squads.length - 1; sq >= 0; sq--) {
      hasmembers = false;
      for (int p = 0; p < 6; p++) {
        if (squads[sq].squad[p] != null) {
          hasmembers = true;
          break;
        }
      }
      if (!hasmembers && mode == GAMEMODE_BASE) {
        if (squadloc[sq] != -1) {
          locations[squadloc[sq]].getloot(squads[sq].loot);
        }
        if (activeSquad == squads[sq]) {
          activeSquad = null;
        }
        removeEntry(squads, sq);
      }
    }
  }

  Future<void> squadlessBaseAssign() async {
    int p = 0;
    int l = 0;
    int pageLib = 0;
    int selectedbase = 0;
    final temppool = <Creature>[];
    for (p = 0; p < pool.length; p++) {
      if (pool[p].isActiveLiberal() && pool[p].squadId == -1) {
        temppool.add(pool[p]);
      }
    }
    if (temppool.isEmpty) {
      return;
    }
    sortLiberals(
      temppool,
      activeSortingChoice[SORTINGCHOICE_BASEASSIGN],
      false,
    );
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
      addText("New Bases for Squadless Liberals");
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4CURRENT BASE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 51);
      addText("NEW BASE");
      int y = 2;
      for (
        p = pageLib * 19;
        p < temppool.length && p < pageLib * 19 + 19;
        p++, y++
      ) {
        // Red name if location under siege
        if (temppool[p].base == temppool[p].location &&
            locations[temppool[p].base].siege.siege != 0) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else if (multipleCityMode &&
            locations[temppool[p].base].city !=
                locations[temploc[selectedbase]].city) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        if (screen.foreground == COLOR_WHITE) {
          markChoice(y, 0, math.min(25, screen.x), Key.a + p % 19);
        }
        textAt(y, 25, locations[temppool[p].base].getName(1, true));
        if (locations[temppool[p].base].siege.siege != 0) {
          addText(" <Under Siege>");
        }
      }
      y = 2;
      final pageLoc = selectedbase ~/ 9;
      for (
        p = pageLoc * 9;
        p < temploc.length && p < pageLoc * 9 + 9;
        p++, y++
      ) {
        const color = COLOR_WHITE;
        if (p == selectedbase) {
          setColor(color, COLOR_BLACK, true, false);
        } else {
          setColor(color, COLOR_BLACK, false, false);
        }
        charAt(y, 51, (y + Key.num1 - 2).toSigned(8));
        addText(" - ");
        final label = locations[temploc[p]].getName(1, true);
        addText(label);
        markChoice(y, 51, label.length + 4, Key.num1 + p % 9);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(
        21,
        0,
        "Press a Letter to assign a Base.  Press a Number to select a Base.",
      );
      textAt(
        22,
        0,
        "Liberals must be moved in squads to transfer between cities.",
      );
      if (temppool.length > 19) {
        move(23, 0);
        addPageStr(
          previous: pageLib > 0,
          next: (pageLib + 1) * 19 < temppool.length,
        );
      }
      if (temploc.length > 9) {
        move(24, 0);
        addBasePageChoices();
      }
      textAt(23, 40, "T to sort people.");
      markChoice(23, 40, 17, Key.t);
      doneChoice(23, 66);
      final c = await getKey();
      // PAGE UP (people)
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && pageLib > 0) {
        pageLib--;
      }
      // PAGE DOWN (people)
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (pageLib + 1) * 19 < temppool.length) {
        pageLib++;
      }
      selectedbase = nextBaseSelection(selectedbase, temploc.length, c);
      if (c >= Key.a && c <= Key.s) {
        final p = pageLib * 19 + c - Key.a;
        // Assign new base, IF the selected letter is a liberal, AND the Liberal is not under siege or in a different city
        if (p < temppool.length &&
            !(temppool[p].base == temppool[p].location &&
                locations[temppool[p].base].siege.siege != 0) &&
            !(multipleCityMode &&
                locations[temppool[p].base].city !=
                    locations[temploc[selectedbase]].city)) {
          temppool[p].base = temploc[selectedbase];
        }
      }
      if (c >= Key.num1 && c <= Key.num9) {
        final p = pageLoc * 9 + c - Key.num1;
        if (p < temploc.length) {
          selectedbase = p;
        }
      }
      if (c == Key.t) {
        await sortingPrompt(SORTINGCHOICE_BASEASSIGN);
        sortLiberals(
          temppool,
          activeSortingChoice[SORTINGCHOICE_BASEASSIGN],
          true,
        );
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  // prints a formatted name, used by promoteliberals
  void printName(Creature cr) {
    int bracketcolor = -1;
    int namecolor = 0;
    int brightness = 0;
    if (cr.hiding != 0) {
      bracketcolor = COLOR_BLACK;
    }
    // Determine bracket color, if any, based on location
    if (cr.location != -1) {
      switch (locations[cr.location].type) {
        case SITE_GOVERNMENT_POLICESTATION:
        case SITE_GOVERNMENT_COURTHOUSE:
          if (cr.flag & CREATUREFLAG_SLEEPER == 0) {
            bracketcolor = COLOR_YELLOW;
          }
        case SITE_GOVERNMENT_PRISON:
          if (cr.flag & CREATUREFLAG_SLEEPER == 0) {
            bracketcolor = COLOR_RED;
          }
        default:
          break;
      }
    }
    // Determine name color, based on recruitment style
    if (cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
      namecolor = COLOR_MAGENTA;
    } else if (cr.flag & CREATUREFLAG_BRAINWASHED != 0) {
      namecolor = COLOR_YELLOW;
    } else {
      namecolor = COLOR_WHITE;
    }
    brightness = 0;
    // add bracket (if used)
    if (bracketcolor != -1) {
      setColor(bracketcolor, COLOR_BLACK, true, false);
      addText("[");
    }
    if (cr.flag & CREATUREFLAG_SLEEPER != 0) {
      setColor(COLOR_BLUE, COLOR_BLACK, true, false);
      addText("[");
    }
    // add name
    setColor(namecolor, COLOR_BLACK, brightness != 0, false);
    addText(cr.name);
    // add close bracket (if used)
    if (cr.flag & CREATUREFLAG_SLEEPER != 0) {
      setColor(COLOR_BLUE, COLOR_BLACK, true, false);
      addText("]");
    }
    if (bracketcolor != -1) {
      setColor(bracketcolor, COLOR_BLACK, true, false);
      addText("]");
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
  }

  Future<void> promoteLiberals() async {
    final temppool = <Creature>[];
    final level = <int>[];
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].alive && pool[p].align == 1) {
        temppool.add(pool[p]);
      }
    }
    if (temppool.isEmpty) {
      return;
    }
    final contacts = <int, Creature>{};
    for (final person in pool) {
      if (person.alive) contacts.putIfAbsent(person.id, () => person);
    }
    sortByHire(temppool, level);
    // PROMOTE
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      addText("Promote the Elite Liberals");
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4CURRENT CONTACT\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 54);
      addText("CONTACT AFTER PROMOTION");
      int y = 2;
      for (
        int p = page * PAGELENGTH;
        p < temppool.length && p < page * PAGELENGTH + PAGELENGTH;
        p++
      ) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" - ");
        move(y, 27);
        final boss = contacts[temppool[p].hireId];
        if (boss == null) {
          addText("<LCS Leader>");
        } else {
          printName(boss);
          move(y, 54);
          final next = contacts[boss.hireId];
          if (next != null) {
            if (temppool[p].flag & CREATUREFLAG_LOVESLAVE != 0) {
              addText("<Refuses Promotion>");
            } else if (subordinatesLeft(next) == 0 &&
                temppool[p].flag & CREATUREFLAG_BRAINWASHED == 0) {
              addText("<Can't Lead More>");
            } else {
              printName(next);
            }
          }
        }
        move(y++, 4 + level[p]);
        printName(temppool[p]);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(21, 0);
      addText("Recruited/");
      setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
      addText("Seduced");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("/");
      setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
      addText("Enlightened");
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      addText("   [");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Arrested");
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      addText("]");
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText(" [");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("In Jail");
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText("]");
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText(" [");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("In Hiding");
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText("]");
      setColor(COLOR_BLUE, COLOR_BLACK, true, false);
      addText(" [");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Sleeper");
      setColor(COLOR_BLUE, COLOR_BLACK, true, false);
      addText("]");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText(
        "Press a letter to promote a Liberal. You cannot promote Liberals in hiding.",
      );
      move(23, 0);
      addText(
        "Enlightened Liberals follow anyone. Seduced Liberals follow only their lover.",
      );
      if (temppool.length > PAGELENGTH) {
        move(24, 0);
        addPageStr(
          previous: page > 0,
          next: (page + 1) * PAGELENGTH < temppool.length,
        );
      }
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * PAGELENGTH < temppool.length) {
        page++;
      }
      if (c >= Key.a && c < Key.a + PAGELENGTH) {
        final p = page * PAGELENGTH + (c - Key.a);
        if (p < temppool.length &&
            temppool[p].hiding == 0 &&
            temppool[p].flag & CREATUREFLAG_LOVESLAVE == 0) {
          final boss = contacts[temppool[p].hireId];
          final next = contacts[boss?.hireId];
          if (next != null &&
              (temppool[p].flag & CREATUREFLAG_BRAINWASHED != 0 ||
                  subordinatesLeft(next) != 0)) {
            temppool[p].hireId = next.id;
            sortByHire(temppool, level);
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  void sortByHire(List<Creature> temppool, List<int> level) {
    // Visit each leader's descendants in roster order. Orphaned contacts
    // are not promotable. Consume each ID once, including in legacy saves.
    final children = <int, List<Creature>>{};
    for (final member in temppool) {
      (children[member.hireId] ??= []).add(member);
    }
    final stack = <(Creature, int)>[];
    void enqueue(int id, int depth) {
      final members = children.remove(id);
      if (members == null) return;
      for (final member in members.reversed) {
        stack.add((member, depth));
      }
    }

    enqueue(-1, 0);
    temppool.clear();
    level.clear();
    while (stack.isNotEmpty) {
      final (member, depth) = stack.removeLast();
      temppool.add(member);
      level.add(depth);
      enqueue(member.id, depth + 1);
    }
  }

  Future<void> viewLobbies() async {
    int page = 0;
    if (lobbies.isEmpty) {
      return;
    }
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4LOBBY NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4ALIGNMENT\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4STRENGTH\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      int y = 2;
      for (int l = page * 19; l < lobbies.length && l < page * 19 + 19; l++) {
        if (lobbies[l].alignmentMaxLiberal == lobbies[l].alignmentCurrent &&
            lobbies[l].influence >= 75) {
          setAlignmentColor(ALIGN_ELITELIBERAL, true);
        } else {
          setAlignmentColor(lobbies[l].alignmentCurrent, true);
        }
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(lobbies[l].lobbyName);
        move(y, 25);
        addText(getAlign(lobbies[l].alignmentCurrent, false));
        move(y, 50);
        final lobbyhealth =
            (25 * lobbies[l].alignmentCurrent - lobbies[l].influence).abs();
        if (lobbyhealth < 20) {
          addText("failing");
        } else if (lobbyhealth < 40) {
          addText("weak");
        } else if (lobbyhealth < 60) {
          addText("moderate");
        } else if (lobbyhealth < 80) {
          addText("formidible");
        } else {
          addText("mighty");
        }
        y++;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to View Status.");
      int c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < lobbies.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        int l = page * 19 + (c - Key.a);
        if (l < lobbies.length) {
          int y = 1;
          int i = 0;
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(0, 0);
          addText(lobbies[l].lobbyName);
          move(1, 0);
          addText("Lobby alignment: ");
          setAlignmentColor(lobbies[l].alignmentCurrent, true);
          addText(getAlign(lobbies[l].alignmentCurrent, false));
          move(2, 0);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("Lobby influence: ");
          if (lobbies[l].influence < 20) {
            setColor(COLOR_RED, COLOR_BLACK, false, false);
            addText("Fascist");
          } else if (lobbies[l].influence < 35) {
            setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
            addText("very corrupt");
          } else if (lobbies[l].influence < 50) {
            setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
            addText("supported by moneyed interests");
          } else if (lobbies[l].influence < 65) {
            setColor(COLOR_BLUE, COLOR_BLACK, false, false);
            addText("bipartisan");
          } else if (lobbies[l].influence < 80) {
            setColor(COLOR_CYAN, COLOR_BLACK, false, false);
            addText("Liberal");
          } else {
            setColor(COLOR_GREEN, COLOR_BLACK, false, false);
            addText("Heroic");
          }
          move(4, 0);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("Laws lobbied:");
          y = 5;
          for (i = 0; i < LAWNUM; i++) {
            if (y > 18) {
              move(y, 0);
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              addText("and more");
              break;
            } else if (lobbies[l].lobbyLaws[i] != 0) {
              move(y, 0);
              setAlignmentColor(laws[i], true);
              addText(getLaw(i));
              y++;
            }
          }
          move(4, 40);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("Demographics represented:");
          y = 5;
          for (i = 0; i < CREATURENUM; i++) {
            if (y > 18) {
              move(y, 40);
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              addText("and more");
              break;
            } else if (lobbies[l].lobbyCreatures[i] != 0) {
              move(y, 40);
              addText(lookupCreatureTypeById(i)!.getEncounterName());
              y++;
            }
          }
        }
        c = await readKey();
        if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
          break;
        } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
          if (l > 0) {
            l--;
          } else {
            l = lobbies.length - 1;
          }
        } else if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
          l++;
          if (l >= lobbies.length) {
            l = 0;
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> viewMovieCharacters() async {
    int page = 0;
    if (movieActors.isEmpty) {
      return;
    }
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(
        "\u00c4\u00c4CHARACTER\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4ROLE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4ALIGNMENT\u00c4\u00c4GENRE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4ISSUE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4STATUS",
      );
      int y = 2;
      for (
        int a = page * 19;
        a < movieActors.length && a < page * 19 + 19;
        a++
      ) {
        // Color by alignment
        if (movieActors[a].alive == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
          setColor(COLOR_GREEN, COLOR_BLACK, false, false);
        } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
          setColor(COLOR_BLUE, COLOR_BLACK, false, false);
        } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
        } else if (movieActors[a].alignment == CHARACTERALIGN_VILLAIN) {
          setColor(COLOR_RED, COLOR_BLACK, false, false);
        }
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" ");
        move(y, 2);
        addText(movieActors[a].name);
        move(y, 20);
        switch (movieActors[a].preferredrole) {
          case CHARACTERROLE_PROTAGONIST_HENCHMAN:
            if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
              addText("Hero");
              if (movieActors[a].gender == GENDER_FEMALE) {
                addText("ine");
              }
            } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
              addText("Antihero");
              if (movieActors[a].gender == GENDER_FEMALE) {
                addText("ine");
              }
            } else if (movieActors[a].gender == GENDER_FEMALE) {
              addText("Henchwoman");
            } else {
              addText("Henchman");
            }
          case CHARACTERROLE_MAJORANTAGONIST:
            switch (movieActors[a].alignment) {
              case CHARACTERALIGN_ANTIVILLAIN:
                addText("Antivillain");
              case CHARACTERALIGN_VILLAIN:
                addText("Villain");
              default:
                addText("Antagonist");
            }
          case CHARACTERROLE_SIDEKICK:
            addText("Sidekick");
          case CHARACTERROLE_LOVEINTEREST:
            addText(loverTypeName(a));
          default:
            addText("Bug");
        }
        move(y, 33);
        if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
          addText("Heroic");
        } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
          addText("Imperfect");
        } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
          addText("Tragic");
        } else if (movieActors[a].alignment == CHARACTERALIGN_VILLAIN) {
          addText("Evil");
        }
        move(y, 44);
        switch (movieActors[a].genre) {
          case GENRE_ACTION:
            addText("Action");
          case GENRE_ADVENTURE:
            addText("Adventure");
          case GENRE_COMEDY:
            addText("Comedy");
          case GENRE_DRAMA:
            addText("Drama");
          case GENRE_DISASTER:
            addText("Disaster");
          case GENRE_FANTASY:
            addText("Fantasy");
          case GENRE_HORROR:
            addText("Horror");
          case GENRE_MARTIALARTS:
            addText("Martial Arts");
          case GENRE_MONSTER:
            addText("Monster");
          case GENRE_MYSTERY:
            addText("Mystery");
          case GENRE_NOIR:
            addText("Film Noir");
          case GENRE_PORNOGRAPHY:
            addText("Porno");
          case GENRE_ROMANCE:
            addText("Romance");
          case GENRE_SCIFI:
            addText("Sci-fi");
          case GENRE_SPACEOPERA:
            addText("Space Opera");
          case GENRE_SPY:
            addText("Spy-action");
          case GENRE_SUPERHERO:
            addText("Superhero");
          case GENRE_WAR:
            addText("War");
          case GENRE_WESTERN:
            addText("Western");
          default:
            addText("Bug-laden (");
            addText(movieActors[a].genre);
            addText(")");
        }
        move(y, 57);
        switch (movieActors[a].issue) {
          case VIEW_GAY:
            addText("LGBTQ Rights");
          case VIEW_DEATHPENALTY:
            addText("Death Penalty");
          case VIEW_TAXES:
            addText("Taxation");
          case VIEW_NUCLEARPOWER:
            addText("Nuclear Power");
          case VIEW_ANIMALRESEARCH:
            addText("Animal Rights");
          case VIEW_FOOD:
            addText("Food Ethics");
          case VIEW_POLICEBEHAVIOR:
            addText("Police");
          case VIEW_TORTURE:
            addText("Torture");
          case VIEW_PRISONS:
            addText("Prisons");
          case VIEW_INTELLIGENCE:
            addText("Privacy Rights");
          case VIEW_FREESPEECH:
            addText("Free Speech");
          case VIEW_PATRIOTISM:
            addText("Patriotism");
          case VIEW_GENETICS:
            addText("Genetics");
          case VIEW_JUSTICES:
            addText("Justice");
          case VIEW_GUNCONTROL:
            addText("Gun Ownership");
          case VIEW_SWEATSHOPS:
            addText("Labor Rights");
          case VIEW_POLLUTION:
            addText("Pollution");
          case VIEW_CORPORATECULTURE:
            addText("Corporatism");
          case VIEW_CEOSALARY:
            addText("CEO Salary");
          case VIEW_WOMEN:
            addText("Women's Rights");
          case VIEW_SEXUALFREEDOM:
            addText("Sexual Choice");
          case VIEW_ATHLETICS:
            addText("Athletics");
          case VIEW_CIVILRIGHTS:
            addText("Civil Rights");
          case VIEW_DRUGS:
            addText("Drugs");
          case VIEW_IMMIGRATION:
            addText("Immigration");
          case VIEW_MILITARY:
            addText("Military");
          case VIEW_UNITEDNATIONS:
            addText("United Nations");
          case VIEW_ELECTIONS:
            addText("Elections");
          case VIEW_AMRADIO:
            addText("AM Radio");
          case VIEW_CABLENEWS:
            addText("Cable News");
          case VIEW_LIBERALCRIMESQUAD:
            addText("LCS Fame");
          case VIEW_LIBERALCRIMESQUADPOS:
            addText("LCS Ideals");
          case VIEW_CONSERVATIVECRIMESQUAD:
            addText("CCS");
          case VIEW_BIODIVERSITY:
            addText("Biodiversity");
          case VIEW_RELIGION:
            addText("Religion");
          case VIEW_AMERINDIANS:
            addText("Amerindians");
          case VIEW_SUPERHUMANS:
            addText("Superhumans");
          case VIEW_TERRAVITAE:
            addText("Terra Vitae");
          default:
            addText("Software Bugs");
        }
        move(y, 74);
        if (movieActors[a].alive != 0) {
          addText("Alive");
        } else {
          addText("Dead");
        }
        y++;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to View Status.");
      int c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < movieActors.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        int a = page * 19 + (c - Key.a);
        if (a < movieActors.length) {
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(0, 0);
          addText("Character name:");
          move(2, 0);
          addText("Genre:");
          move(4, 0);
          addText("Role:");
          move(6, 0);
          addText("Issue:");
          move(8, 0);
          addText("Alignment:");
          move(10, 0);
          if (movieActors[a].lover < 0) {
            addText("single");
          } else {
            addText(loverTypeName(movieActors[a].lover));
          }
          addText(":");
          move(12, 0);
          addText("Status:");
          if (movieActors[a].alive == 0) {
            setColor(COLOR_BLACK, COLOR_BLACK, false, false);
          } else if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
            setColor(COLOR_GREEN, COLOR_BLACK, false, false);
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
            setColor(COLOR_BLUE, COLOR_BLACK, false, false);
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
            setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
          } else if (movieActors[a].alignment == CHARACTERALIGN_VILLAIN) {
            setColor(COLOR_RED, COLOR_BLACK, false, false);
          }
          move(0, 40);
          addText(movieActors[a].name);
          move(2, 40);
          switch (movieActors[a].genre) {
            case GENRE_ACTION:
              addText("Action");
            case GENRE_ADVENTURE:
              addText("Adventure");
            case GENRE_COMEDY:
              addText("Comedy");
            case GENRE_DRAMA:
              addText("Drama");
            case GENRE_DISASTER:
              addText("Disaster");
            case GENRE_FANTASY:
              addText("Fantasy");
            case GENRE_HORROR:
              addText("Horror");
            case GENRE_MARTIALARTS:
              addText("Martial Arts");
            case GENRE_MONSTER:
              addText("Monster");
            case GENRE_MYSTERY:
              addText("Mystery");
            case GENRE_NOIR:
              addText("Film Noir");
            case GENRE_PORNOGRAPHY:
              addText("Porno");
            case GENRE_ROMANCE:
              addText("Romance");
            case GENRE_SCIFI:
              addText("Sci-fi");
            case GENRE_SPACEOPERA:
              addText("Space Opera");
            case GENRE_SPY:
              addText("Spy-action");
            case GENRE_SUPERHERO:
              addText("Superhero");
            case GENRE_WAR:
              addText("War");
            case GENRE_WESTERN:
              addText("Western");
            default:
              addText("Bug-laden");
          }
          move(4, 40);
          switch (movieActors[a].preferredrole) {
            case CHARACTERROLE_PROTAGONIST_HENCHMAN:
              if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
                addText("Hero");
                if (movieActors[a].gender == GENDER_FEMALE) {
                  addText("ine");
                }
              } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
                addText("Antihero");
                if (movieActors[a].gender == GENDER_FEMALE) {
                  addText("ine");
                }
              } else if (movieActors[a].gender == GENDER_FEMALE) {
                addText("Henchwoman");
              } else {
                addText("Henchman");
              }
            case CHARACTERROLE_MAJORANTAGONIST:
              switch (movieActors[a].alignment) {
                case CHARACTERALIGN_ANTIVILLAIN:
                  addText("Antivillain");
                case CHARACTERALIGN_VILLAIN:
                  addText("Villain");
                default:
                  addText("Antagonist");
              }
            case CHARACTERROLE_SIDEKICK:
              addText("Sidekick");
            case CHARACTERROLE_LOVEINTEREST:
              loverTypeName(a);
            default:
              addText("Bug");
          }
          move(6, 40);
          switch (movieActors[a].issue) {
            case VIEW_GAY:
              addText("LGBTQ Rights");
            case VIEW_DEATHPENALTY:
              addText("Death Penalty");
            case VIEW_TAXES:
              addText("Taxation");
            case VIEW_NUCLEARPOWER:
              addText("Nuclear Power");
            case VIEW_ANIMALRESEARCH:
              addText("Animal Rights");
            case VIEW_FOOD:
              addText("Food Ethics");
            case VIEW_POLICEBEHAVIOR:
              addText("Police");
            case VIEW_TORTURE:
              addText("Torture");
            case VIEW_PRISONS:
              addText("Prisons");
            case VIEW_INTELLIGENCE:
              addText("Privacy Rights");
            case VIEW_FREESPEECH:
              addText("Free Speech");
            case VIEW_PATRIOTISM:
              addText("Patriotism");
            case VIEW_GENETICS:
              addText("Genetics");
            case VIEW_JUSTICES:
              addText("Justice");
            case VIEW_GUNCONTROL:
              addText("Gun Ownership");
            case VIEW_SWEATSHOPS:
              addText("Labor Rights");
            case VIEW_POLLUTION:
              addText("Pollution");
            case VIEW_CORPORATECULTURE:
              addText("Corporatism");
            case VIEW_CEOSALARY:
              addText("CEO Salary");
            case VIEW_WOMEN:
              addText("Women's Rights");
            case VIEW_SEXUALFREEDOM:
              addText("Sexual Choice");
            case VIEW_ATHLETICS:
              addText("Athletics");
            case VIEW_CIVILRIGHTS:
              addText("Civil Rights");
            case VIEW_DRUGS:
              addText("Drugs");
            case VIEW_IMMIGRATION:
              addText("Immigration");
            case VIEW_MILITARY:
              addText("Military");
            case VIEW_UNITEDNATIONS:
              addText("United Nations");
            case VIEW_ELECTIONS:
              addText("Elections");
            case VIEW_AMRADIO:
              addText("AM Radio");
            case VIEW_CABLENEWS:
              addText("Cable News");
            case VIEW_LIBERALCRIMESQUAD:
              addText("LCS Fame");
            case VIEW_LIBERALCRIMESQUADPOS:
              addText("LCS Ideals");
            case VIEW_CONSERVATIVECRIMESQUAD:
              addText("CCS");
            case VIEW_BIODIVERSITY:
              addText("Biodiversity");
            case VIEW_RELIGION:
              addText("Religion");
            case VIEW_AMERINDIANS:
              addText("Amerindians");
            case VIEW_SUPERHUMANS:
              addText("Superhumans");
            case VIEW_TERRAVITAE:
              addText("Terra Vitae");
            default:
              addText("Software Bugs");
          }
          move(8, 40);
          if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
            addText("Heroic");
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
            addText("Imperfect");
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
            addText("Tragic");
          } else if (movieActors[a].alignment == CHARACTERALIGN_VILLAIN) {
            addText("Evil");
          }
          move(10, 40);
          if (movieActors[a].lover >= 0) {
            addText(movieActors[movieActors[a].lover].name);
          }
          move(12, 40);
          if (movieActors[a].alive != 0) {
            addText("Alive");
          } else {
            addText("Dead");
          }
          c = await readKey();
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            break;
          } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
            if (a > 0) {
              a--;
            } else {
              a = movieActors.length - 1;
            }
          } else if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
            a++;
            if (a >= movieActors.length) {
              a = 0;
            }
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> viewArmies() async {
    int page = 0;
    if (revolutionaryArmies.isEmpty) {
      return;
    }
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4ARMY NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4RELATIONS\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4COVERAGE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      int y = 2;
      for (
        int a = page * 19;
        a < revolutionaryArmies.length && a < page * 19 + 19;
        a++
      ) {
        int aligncolor = COLOR_BLACK;
        aligncolor = await getArmyAlignmentColor(a);
        setColor(aligncolor, COLOR_BLACK, false, false);
        charAt(y, 0, (y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(revolutionaryArmies[a].name);
        move(y, 30);
        if (aligncolor == COLOR_GREEN) {
          addText("Friendly");
        } else if (aligncolor == COLOR_CYAN) {
          addText("Currently Friendly");
        } else if (aligncolor == COLOR_BLUE) {
          addText("Potentially Friendly");
        } else if (aligncolor == COLOR_WHITE) {
          addText("Neutral");
        } else if (aligncolor == COLOR_YELLOW) {
          addText("Potentially Hostile");
        } else if (aligncolor == COLOR_MAGENTA) {
          addText("Currently Hostile");
        } else if (aligncolor == COLOR_RED) {
          addText("Hostile");
        } else {
          addText("Buggy!");
        }
        move(y, 60);
        addText(revolutionaryArmies[a].mapcoverage);
        y++;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to View Status.");
      int c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < revolutionaryArmies.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        int a = page * 19 + (c - Key.a);
        if (a < revolutionaryArmies.length) {
          int i = 0;
          final factionList = FixedText(2000);
          final aligncolor = await getArmyAlignmentColor(a);
          for (i = 0; i < 2000; i++) {
            factionList[i] = 0;
          }
          erase();
          setColor(aligncolor, COLOR_BLACK, false, false);
          move(0, 0);
          addText(revolutionaryArmies[a].name);
          move(2, 0);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("Allies:");
          setColor(aligncolor, COLOR_BLACK, false, false);
          if (revolutionaryArmies[a].lcsAlignment == 1) {
            factionList.setText(" Liberal Crime Squad,");
          }
          if (revolutionaryArmies[a].ccsAlignment == 1) {
            factionList.setText(
              formatText("%s Conservative Crime Squad,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].churchAlignment == 1) {
            factionList.setText(formatText("%s Churches,", [factionList]));
          }
          if (revolutionaryArmies[a].ciaAlignment == 1) {
            factionList.setText(
              formatText("%s Central Intelligence Agency,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].corpAlignment == 1) {
            factionList.setText(formatText("%s Corporations,", [factionList]));
          }
          if (revolutionaryArmies[a].firemenAlignment == 1) {
            factionList.setText(formatText("%s Firemen,", [factionList]));
          }
          if (revolutionaryArmies[a].gangAlignment == 1) {
            factionList.setText(
              formatText("%s Disorganized Gangs,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].amradioAlignment == 1) {
            factionList.setText(formatText("%s AM Radio,", [factionList]));
          }
          if (revolutionaryArmies[a].cablenewsAlignment == 1) {
            factionList.setText(formatText("%s Cable News,", [factionList]));
          }
          if (revolutionaryArmies[a].icaAlignment == 1) {
            factionList.setText(
              formatText("%s International Assassins,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].mafiaAlignment == 1) {
            factionList.setText(
              formatText("%s Organized Mafia,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].policeAlignment == 1) {
            factionList.setText(
              formatText("%s Civilian Police,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].deathsquadAlignment == 1) {
            factionList.setText(formatText("%s Death Squads,", [factionList]));
          }
          if (revolutionaryArmies[a].superheroAlignment == 1) {
            factionList.setText(formatText("%s Superheroes,", [factionList]));
          }
          if (revolutionaryArmies[a].supercrookAlignment == 1) {
            factionList.setText(
              formatText("%s Superpowered Criminals,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].supervillainAlignment == 1) {
            factionList.setText(formatText("%s Supervillains,", [factionList]));
          }
          if (revolutionaryArmies[a].sportsteamAlignment == 1) {
            factionList.setText(
              formatText("%s Conservative Sports Teams,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].tvAlignment == 1) {
            factionList.setText(formatText("%s Terra Vitae,", [factionList]));
          }
          if (revolutionaryArmies[a].murdererAlignment == 1) {
            factionList.setText(formatText("%s Murderers,", [factionList]));
          }
          if (factionList.length > 0) {
            factionList[factionList.length - 1] = 0;
          }
          addText(factionList);
          factionList.setText("");
          move(12, 0);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("Enemies:");
          switch (aligncolor) {
            case COLOR_GREEN:
              setColor(COLOR_RED, COLOR_BLACK, false, false);
            case COLOR_CYAN:
              setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
            case COLOR_BLUE:
              setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
            case COLOR_WHITE:
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            case COLOR_YELLOW:
              setColor(COLOR_BLUE, COLOR_BLACK, false, false);
            case COLOR_MAGENTA:
              setColor(COLOR_CYAN, COLOR_BLACK, false, false);
            case COLOR_RED:
              setColor(COLOR_GREEN, COLOR_BLACK, false, false);
            default:
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          if (revolutionaryArmies[a].lcsAlignment == -1) {
            factionList.setText(" Liberal Crime Squad,");
          }
          if (revolutionaryArmies[a].ccsAlignment == -1) {
            factionList.setText(
              formatText("%s Conservative Crime Squad,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].churchAlignment == -1) {
            factionList.setText(formatText("%s Churches,", [factionList]));
          }
          if (revolutionaryArmies[a].ciaAlignment == -1) {
            factionList.setText(
              formatText("%s Central Intelligence Agency,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].corpAlignment == -1) {
            factionList.setText(formatText("%s Corporations,", [factionList]));
          }
          if (revolutionaryArmies[a].firemenAlignment == -1) {
            factionList.setText(formatText("%s Firemen,", [factionList]));
          }
          if (revolutionaryArmies[a].gangAlignment == -1) {
            factionList.setText(
              formatText("%s Disorganized Gangs,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].amradioAlignment == -1) {
            factionList.setText(formatText("%s AM Radio,", [factionList]));
          }
          if (revolutionaryArmies[a].cablenewsAlignment == -1) {
            factionList.setText(formatText("%s Cable News,", [factionList]));
          }
          if (revolutionaryArmies[a].icaAlignment == -1) {
            factionList.setText(
              formatText("%s International Assassins,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].mafiaAlignment == -1) {
            factionList.setText(
              formatText("%s Organized Mafia,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].policeAlignment == -1) {
            factionList.setText(
              formatText("%s Civilian Police,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].deathsquadAlignment == -1) {
            factionList.setText(formatText("%s Death Squads,", [factionList]));
          }
          if (revolutionaryArmies[a].superheroAlignment == -1) {
            factionList.setText(formatText("%s Superheroes,", [factionList]));
          }
          if (revolutionaryArmies[a].supercrookAlignment == -1) {
            factionList.setText(
              formatText("%s Superpowered Criminals,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].supervillainAlignment == -1) {
            factionList.setText(formatText("%s Supervillains,", [factionList]));
          }
          if (revolutionaryArmies[a].sportsteamAlignment == -1) {
            factionList.setText(
              formatText("%s Conservative Sports Teams,", [factionList]),
            );
          }
          if (revolutionaryArmies[a].tvAlignment == -1) {
            factionList.setText(formatText("%s Terra Vitae,", [factionList]));
          }
          if (revolutionaryArmies[a].murdererAlignment == -1) {
            factionList.setText(formatText("%s Murderers,", [factionList]));
          }
          if (factionList.length > 0) {
            factionList[factionList.length - 1] = 0;
          }
          addText(factionList);
          c = await readKey();
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            break;
          } else if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
            if (a > 0) {
              a--;
            } else {
              a = revolutionaryArmies.length - 1;
            }
          } else if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
            a++;
            if (a >= revolutionaryArmies.length) {
              a = 0;
            }
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }
}
