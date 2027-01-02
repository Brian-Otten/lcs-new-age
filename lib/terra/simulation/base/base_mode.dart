// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension HeadquartersRules on TerraSimulation {
  Future<bool> showDisbandingScreen(Value<int> oldforcemonth) async {
    if (oldforcemonth.value == month) {
      return true;
    }
    music.play(MUSIC_DISBANDED);
    // The first prompt after confirming is a preview, not a month of attrition.
    if (oldforcemonth.value != -1) {
      for (int p = pool.length - 1; p >= 0; p--) {
        int targetjuice = rng.draw(100 * (year - disbandtime + 1));
        if (targetjuice > 1000) {
          targetjuice = 1000;
        }
        if (rules.scale(CampaignRule.juiceLoyaltyPercent, pool[p].juice) <
                targetjuice &&
            pool[p].hireId != -1 &&
            pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
          pool[p].alive = false;
        }
      }
    }
    oldforcemonth.value = month;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    textAt(0, 0, "${getMonth(month, false)} ");
    addText(year);
    int align = executive[EXEC_PRESIDENT];
    setAlignmentColor(align, true);
    textAt(1, 0, "President: ");
    addText(execName[EXEC_PRESIDENT]);
    addText(", ");
    addText(getAlign(align, false));
    if (execTerm == 1) {
      addText(", 1st Term");
    } else {
      addText(", 2nd Term");
    }
    final housemake = <int>[0, 0, 0, 0, 0, 0];
    for (int h = 0; h < HOUSENUM; h++) {
      housemake[house[h] + 2]++;
    }
    if (housemake[5] +
            (housemake[0] > housemake[4] ? housemake[4] : housemake[0]) >=
        HOUSEMAJORITY) {
      align = ALIGN_STALINIST;
    } else if (housemake[0] >= HOUSEMAJORITY) {
      align = ALIGN_ARCHCONSERVATIVE;
    } else if (housemake[4] >= HOUSEMAJORITY) {
      align = ALIGN_ELITELIBERAL;
    } else if (housemake[0] + housemake[1] >= HOUSEMAJORITY) {
      align = ALIGN_CONSERVATIVE;
    } else if (housemake[3] + housemake[4] >= HOUSEMAJORITY) {
      align = ALIGN_LIBERAL;
    } else {
      align = ALIGN_MODERATE;
    }
    setAlignmentColor(align, true);
    textAt(2, 0, "House: ");
    if (stalinMode) {
      addText("${housemake[5]}Sta, ");
    }
    addText("${housemake[4]}Lib+, ");
    addText("${housemake[3]}Lib, ");
    addText("${housemake[2]}Mod, ");
    addText("${housemake[1]}Cons, ");
    addText("${housemake[0]}Cons+");
    final senatemake = <int>[0, 0, 0, 0, 0, 0];
    for (int s = 0; s < SENATENUM; s++) {
      senatemake[senate[s] + 2]++;
    }
    senatemake[executive[EXEC_VP] + 2]++;
    if (senatemake[5] +
            (senatemake[0] > senatemake[4] ? senatemake[4] : senatemake[0]) >=
        SENATEMAJORITY) {
      align = ALIGN_STALINIST;
    } else if (senatemake[0] >= SENATEMAJORITY) {
      align = ALIGN_ARCHCONSERVATIVE;
    } else if (senatemake[4] >= SENATEMAJORITY) {
      align = ALIGN_ELITELIBERAL;
    } else if (senatemake[0] + senatemake[1] >= SENATEMAJORITY) {
      align = ALIGN_CONSERVATIVE;
    } else if (senatemake[3] + senatemake[4] >= SENATEMAJORITY) {
      align = ALIGN_LIBERAL;
    } else {
      align = ALIGN_MODERATE;
    }
    setAlignmentColor(align, true);
    senatemake[executive[EXEC_VP] + 2]--;
    textAt(3, 0, "Senate: ");
    if (stalinMode) {
      addText("${senatemake[5]}Sta, ");
    }
    addText("${senatemake[4]}Lib+, ");
    addText("${senatemake[3]}Lib, ");
    addText("${senatemake[2]}Mod, ");
    addText("${senatemake[1]}Cons, ");
    addText("${senatemake[0]}Cons+");
    final courtmake = <int>[0, 0, 0, 0, 0, 0];
    for (int s = 0; s < COURTNUM; s++) {
      courtmake[court[s] + 2]++;
    }
    if (courtmake[5] +
            (courtmake[0] > courtmake[4] ? courtmake[4] : courtmake[0]) >=
        COURTMAJORITY) {
      align = ALIGN_STALINIST;
    } else if (courtmake[0] >= COURTMAJORITY) {
      align = ALIGN_ARCHCONSERVATIVE;
    } else if (courtmake[4] >= COURTMAJORITY) {
      align = ALIGN_ELITELIBERAL;
    } else if (courtmake[0] + courtmake[1] >= COURTMAJORITY) {
      align = ALIGN_CONSERVATIVE;
    } else if (courtmake[3] + courtmake[4] >= COURTMAJORITY) {
      align = ALIGN_LIBERAL;
    } else {
      align = ALIGN_MODERATE;
    }
    setAlignmentColor(align, true);
    textAt(4, 0, "Supreme Court: ");
    if (stalinMode) {
      addText("${courtmake[5]}Sta, ");
    }
    addText("${courtmake[4]}Lib+, ");
    addText("${courtmake[3]}Lib, ");
    addText("${courtmake[2]}Mod, ");
    addText("${courtmake[1]}Cons, ");
    addText("${courtmake[0]}Cons+");
    for (int l = 0; l < LAWNUM; l++) {
      align = laws[l];
      setAlignmentColor(align, true);
      textAt(6 + l ~/ 3, l.remainder(3) * 30, getLaw(l));
    }
    if (stalinMode) {
      int stalin = 0;
      for (int v = 0; v < VIEWNUM - 3; v++) {
        stalin += stalinView(v, false) ? attitude[v] : 100 - attitude[v];
      }
      stalin = 78 - stalin * 77 ~/ ((VIEWNUM - 3) * 100);
      if (stalin >= 64) {
        align = ALIGN_ELITELIBERAL;
      } else if (stalin >= 48) {
        align = ALIGN_LIBERAL;
      } else if (stalin >= 32) {
        align = ALIGN_MODERATE;
      } else if (stalin >= 16) {
        align = ALIGN_CONSERVATIVE;
      } else {
        align = ALIGN_ARCHCONSERVATIVE;
      }
      setAlignmentColor(align, true);
      textAt(17, 33, "Public Mood");
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      textAt(17, 1, "Stalinist");
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      textAt(17, 68, "Libertarian");
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      textAt(
        18,
        0,
        "\u0011\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
      textAt(
        18,
        16,
        "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      textAt(
        18,
        32,
        "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      textAt(
        18,
        48,
        "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      textAt(
        18,
        64,
        "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u0010",
      );
      setAlignmentColor(align, true);
      charAt(18, stalin, upperO);
    }
    final mood = 78 - publicMood(LAW_MOOD) * 77 ~/ 100;
    if (mood >= 64) {
      align = ALIGN_ARCHCONSERVATIVE;
    } else if (mood >= 48) {
      align = ALIGN_CONSERVATIVE;
    } else if (mood >= 32) {
      align = ALIGN_MODERATE;
    } else if (mood >= 16) {
      align = ALIGN_LIBERAL;
    } else {
      align = ALIGN_ELITELIBERAL;
    }
    setAlignmentColor(align, true);
    textAt(stalinMode ? 21 : 20, 33, "Public Mood");
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    textAt(21, 1, "Liberal");
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    textAt(21, 67, "Conservative");
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    textAt(
      22,
      0,
      "\u0011\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
    );
    setColor(COLOR_CYAN, COLOR_BLACK, true, false);
    textAt(
      22,
      16,
      "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
    );
    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
    textAt(
      22,
      32,
      "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
    );
    setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
    textAt(
      22,
      48,
      "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
    );
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    textAt(
      22,
      64,
      "\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u0010",
    );
    setAlignmentColor(align, true);
    charAt(22, mood, upperO);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    textAt(
      24,
      0,
      "R - Recreate the Liberal Crime Squad                  Any Other Key - Next Month",
    );
    return await getKey() != Key.r;
  }

  Iterable<WaitMember> _waitRoster() => pool.map(
    (p) => (
      person: p,
      name: p.name.toString(),
      order: p.activity.type == ACTIVITY_NONE ? '' : getActivity(p.activity),
      alive: p.alive,
      inCustody: p.location >= 0 && p.isImprisoned(),
    ),
  );

  void _drawWait(MonthWait run, {int? page}) {
    erase();
    run.draw(
      write: (y, x, label) {
        setColor(
          y == 2 ? COLOR_GREEN : COLOR_WHITE,
          COLOR_BLACK,
          y == 0 || y == 2,
        );
        textAt(y, x, label);
      },
      date: '${getMonth(month, true)} $day, $year',
      target: '${getMonth(run.goal.month, false)} 1, ${run.goal.year}',
      funds: ledger.funds,
      income: ledger.totalIncome,
      expense: ledger.totalExpense,
      page: page,
    );
    void option(int x, String label, int key) {
      setColor(COLOR_WHITE, COLOR_BLACK, false);
      textAt(23, x, label);
      markChoice(23, x, label.length, key);
    }

    if (page == null) {
      option(1, 'Esc - Stop at headquarters', ESC);
    } else {
      option(1, 'Enter - Headquarters', ENTER);
      if (run.pages > 1) {
        option(30, 'P - Previous', Key.p);
        option(47, 'N - Next', Key.n);
      }
      if (run.canRepeat) option(60, 'T - To next month', Key.t);
    }
  }

  Future<bool> _monthReport(MonthWait run) async {
    int page = 0;
    while (true) {
      _drawWait(run, page: page);
      final key = await getKey();
      if (key == ENTER || key == Key.enter || key == ESC || key == SPACEBAR) {
        return false;
      }
      if (key == Key.t && run.canRepeat) return true;
      if (run.pages > 1) {
        if (key == Key.n || key == Key.rightArrow) {
          page = (page + 1) % run.pages;
        }
        if (key == Key.p || key == Key.leftArrow) page = (page - 1) % run.pages;
      }
    }
  }

  MonthWait _newWait() => MonthWait(
    DateTime.utc(year, month, day),
    ledger.funds,
    ledger.totalIncome,
    ledger.totalExpense,
  );

  Future<void> baseMode() async {
    MonthWait? wait;
    int forcewait = 0;
    int canseethings = 0;
    int nonsighttime = 0;
    final oldforcemonth = Value<int>(month);
    int l = 0;
    while (true) {
      forcewait = 1;
      canseethings = 0;
      cantseereason = CANTSEE_OTHER;
      if (disbanding != 0) {
        cantseereason = CANTSEE_DISBANDING;
        disbanding = await showDisbandingScreen(oldforcemonth) ? 1 : 0;
      } else {
        for (int p = 0; p < pool.length; p++) {
          final member = pool[p];
          if (!member.alive ||
              member.align != ALIGN_LIBERAL ||
              member.flag & CREATUREFLAG_SLEEPER != 0) {
            continue;
          }
          if (member.dating != 0) {
            cantseereason = CANTSEE_DATING;
          } else if (member.hiding != 0 || member.secretMission != 0) {
            cantseereason = math.min(cantseereason, CANTSEE_HIDING);
          } else if (member.location >= 0 &&
              !locations[member.location].partOfJusticeSystem()) {
            canseethings = 1;
            if (member.clinic == 0) {
              forcewait = 0;
              break;
            }
          }
        }
      }
      if (forcewait == 0) {
        if (nonsighttime >= 365 * 4) {
          music.play(MUSIC_BASEMODE);
          erase();
          final str = FixedText(100);
          if (nonsighttime >= 365 * 16) {
            str.setText(
              "How long since you've heard these sounds...  times have changed.",
            );
          } else if (nonsighttime >= 365 * 8) {
            str.setText("It has been a long time.  A lot must have changed...");
          } else {
            str.setText(
              "It sure has been a while.  Things might have changed a bit.",
            );
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          textAt(12, 39 - (str.length - 1 >> 1), str, gameLog);
          gameLog.nextMessage();
          await getKey();
        }
        nonsighttime = 0;
      }
      final partysize = squadSize(activeSquad);
      if (activeSquad != null && partysize == 0) {
        removeEntry(squads, getSquad(activeSquad!.id));
        activeSquad = null;
      }
      int safenumber = 0;
      for (l = 0; l < locations.length; l++) {
        if (locations[l].isLcsSafehouse()) {
          safenumber++;
        }
      }
      if (activeSquad == null && selectedSiege == -1) {
        selectedSiege = locations.indexWhere((site) => site.isLcsSafehouse());
      }
      Location? loc;
      if (selectedSiege != -1) {
        loc = locations[selectedSiege];
      }
      if (activeSquad != null) {
        if (activeSquad!.squad[0]!.location != -1) {
          loc = locations[activeSquad!.squad[0]!.location];
        }
      }
      Siege? siege;
      if (loc != null) {
        siege = loc.siege;
      }
      int sieged = 0;
      int underattack = 0;
      if (siege != null) {
        sieged = siege.siege;
      }
      if (sieged != 0) {
        underattack = siege!.underattack;
        if (forcewait == 0) {
          music.play(MUSIC_SIEGE);
        } else {
          music.play(MUSIC_DISBANDED);
        }
      } else if (forcewait == 0) {
        music.play(MUSIC_BASEMODE);
      } else {
        music.play(MUSIC_DISBANDED);
      }
      int haveflag = 0;
      if (loc != null) {
        haveflag = loc.haveflag ? 1 : 0;
      }
      // Count people at each location
      final numPresent = List<int>.filled(locations.length, 0);
      for (int i = 0; i < locations.length; i++) {
        numPresent[i] = 0;
      }
      for (int p = 0; p < pool.length; p++) {
        if (!pool[p].alive ||
            pool[p].align != 1 ||
            pool[p].location == -1 ||
            pool[p].flag & CREATUREFLAG_SLEEPER != 0) {
          continue;
        }
        numPresent[pool[p].location]++;
      }
      int attacked = -1;
      bool occupiedSiege = false;
      for (l = 0; l < locations.length; l++) {
        if (numPresent[l] != 0 && locations[l].siege.siege != 0) {
          occupiedSiege = true;
        }
        if (locations[l].siege.siege != 0 &&
            locations[l].siege.underattack != 0 &&
            numPresent[l] != 0) {
          attacked = l;
          break;
        }
      }
      final blocked =
          sieged != 0 ||
          occupiedSiege ||
          squads.any((s) => s.activity.type == ACTIVITY_VISIT);
      final run = wait;
      if (run != null) {
        run.update(_waitRoster());
        if (forcewait != 0) run.stop('No members available at headquarters.');
        if (blocked) run.stop('A siege or a planned outing needs attention.');
        if (run.days >= run.duration || run.reason != null) {
          wait = null;
          if (await _monthReport(run)) wait = _newWait();
          continue;
        }
        _drawWait(run);
        refresh();
        await host.sleep(const Duration(milliseconds: 80));
        if (checkKey() == ESC) {
          run.stop('Stopped at headquarters.');
          continue;
        }
      } else if (forcewait == 0) {
        erase();
        if (activeSquad != null) {
          selectedSiege = -1;
        }
        locationHeader();
        // Keep the keyboard and pointer in sync with the menu's existing
        // disabled (dark gray) styling. Never parse a user-supplied label.
        void action(int row, int column, String label, int key) {
          textAt(row, column, label);
          if (screen.foreground != COLOR_BLACK + 8) {
            markChoice(row, column, label.length, key);
          }
        }

        if (selectedSiege != -1) {
          printLocation(selectedSiege);
          if (locations[selectedSiege].canBeUpgraded() &&
              locations[selectedSiege].siege.siege == 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            action(8, 15, "I - Invest in this location", Key.i);
          }
        } else if (activeSquad != null) {
          printParty();
          markPartyChoices();
        } else {
          makeDelimiter(8, 0);
        }
        if (sieged != 0) {
          if (underattack != 0) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            textAt(8, 1, "Under Attack");
          } else {
            setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
            textAt(8, 1, "Under Siege");
            int stock = 1;
            if (loc != null) {
              stock = loc.compoundStores;
            }
            if (stock == 0) {
              addText(" (No Food)");
            }
          }
        } else {
          if (loc != null && loc.heat > loc.heatProtection) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            textAt(8, 1, "Heat ");
            addText(loc.heat);
            addText("/");
            addText(loc.heatProtection);
          } else if (loc != null) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            textAt(8, 1, "Heat ");
            addText(loc.heat);
            addText("/");
            addText(loc.heatProtection);
          }
        }
        if (haveflag != 0) {
          for (int y = 0; y < 7; y++) {
            move(y + 10, 31);
            if (y < 6) {
              setColor(
                COLOR_WHITE,
                (y < 4 ? COLOR_BLUE : COLOR_RED).toSigned(16),
                true,
                false,
              );
              if (y == 0) {
                addText(":.:.:.:.:");
              } else if (y < 3) {
                addText(":::::::::");
              } else {
                for (int x = 0; x < 9; x++) {
                  addChar(220);
                }
              }
              setColor(COLOR_WHITE, COLOR_RED, true, false);
              for (int x = 9; x < 18; x++) {
                addChar(220);
              }
            } else {
              setColor(COLOR_RED, COLOR_BLACK, false, false);
              for (int x = 0; x < 18; x++) {
                addChar(223);
              }
            }
          }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(18, 10, "\u00c4\u00c4\u00c4 ACTIVISM \u00c4\u00c4\u00c4");
        textAt(18, 51, "\u00c4\u00c4\u00c4 PLANNING \u00c4\u00c4\u00c4");
        if (partysize != 0 && underattack == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        action(19, 40, "E - Equip Squad", Key.e);
        if (vehicles.isNotEmpty && partysize != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        action(19, 60, "V - Vehicles", Key.v);
        if (pool.isNotEmpty) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        action(20, 40, "R - Review Assets and Form Squads", Key.r);
        if (partysize > 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        if (partysize != 0 && sieged == 0) {
          action(8, 30, "O - Reorder", Key.o);
        }
        if (activeSquad != null && sieged == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          textAt(8, 1, activeSquad!.name);
          addChar(196);
        }
        if (squads.length > 1 || activeSquad == null && squads.isNotEmpty) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        action(8, 43, "TAB - Next Squad", TAB);
        if (safenumber > 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        action(8, 62, "Z - Next Location", Key.z);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        action(21, 40, "L - The Status of the Liberal Agenda", Key.l);
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        for (int p = 0; p < pool.length; p++) {
          if (pool[p].isActiveLiberal()) {
            if (pool[p].squadId != -1) {
              final sq = getSquad(pool[p].squadId);
              if (sq != -1) {
                if (squads[sq].activity.type != ACTIVITY_NONE) {
                  continue;
                }
              }
            }
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            break;
          }
        }
        action(21, 1, "A - Activate Liberals", Key.a);
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        for (int p = 0; p < pool.length; p++) {
          if (pool[p].isLcsSleeper()) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            break;
          }
        }
        action(21, 25, "B - Sleepers", Key.b);
        if (partysize != 0) {
          if (activeSquad!.activity.type != ACTIVITY_NONE) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        action(20, 1, "C - Cancel this Squad's Departure", Key.c);
        if (sieged != 0) {
          if (partysize != 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            for (int p = 0; p < pool.length; p++) {
              if (pool[p].location == selectedSiege) {
                setColor(COLOR_WHITE, COLOR_BLACK, false, false);
                break;
              }
            }
          }
          action(19, 1, "F - Escape/Engage", Key.f);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          action(19, 23, "G - Give Up", Key.g);
        } else {
          if (partysize != 0) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
          action(19, 1, "F - Go forth to stop EVIL", Key.f);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        action(23, 40, "X - Live to fight EVIL another day", Key.x);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        if (attacked != -1) {
          if (loc == locations[attacked]) {
            textAt(23, 1, "Cannot Wait until Siege Resolved");
          } else {
            action(23, 1, "W - Go to the base under attack", Key.w);
          }
        } else {
          if (sieged != 0) {
            action(23, 1, "W - Wait out the siege", Key.w);
          } else {
            action(23, 1, "W - Wait a day", Key.w);
          }
          if (!blocked) {
            action(23, 19, "T - To next month", Key.t);
            if (haveflag == 0) {
              final days = monthDay() - day + 1;
              setColor(COLOR_BLACK, COLOR_BLACK, true);
              textAt(
                11,
                23,
                'Fast-forward to ${getMonth(month % 12 + 1, false)} 1 ($days ${days == 1 ? "day" : "days"})',
              );
            }
          } else if (day == monthDay()) {
            addText(" (next month)");
          }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        action(22, 40, "S - FREE SPEECH: the Liberal Slogan", Key.s);
        if (haveflag != 0) {
          if (sieged != 0) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          }
          action(22, 1, "P - PROTEST: burn the flag", Key.p);
        } else {
          if (ledger.getFunds() >= 20 &&
              sieged == 0 &&
              (selectedSiege != -1 || activeSquad != null)) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
          action(22, 1, "P - PATRIOTISM: fly a flag here (\$20)", Key.p);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        if (haveflag != 0) {
          textAt(17, 39 - (slogan.length - 1 >> 1), slogan);
        } else {
          textAt(13, 39 - (slogan.length - 1 >> 1), slogan);
        }
      }
      final c = forcewait != 0 || run != null ? Key.w : await getKey();
      switch (c) {
        case Key.x:
          return;
        case Key.i:
          if (selectedSiege != -1) {
            if (locations[selectedSiege].canBeUpgraded() &&
                locations[selectedSiege].siege.siege == 0) {
              await investLocation();
            }
          }
        case Key.l:
          disbanding = await liberalAgenda(0) ? 1 : 0;
          if (disbanding != 0) oldforcemonth.value = -1;
        case Key.g:
          if (sieged != 0) {
            await giveUp();
            cleanGoneSquads();
          }
        case Key.f:
          if (sieged == 0 && partysize > 0) {
            await stopEvil();
          } else if (underattack != 0) {
            await escapeEngage();
            cleanGoneSquads();
          } else if (sieged != 0) {
            await sallyForth();
            cleanGoneSquads();
          }
        case Key.o:
          if (partysize > 1) {
            await orderParty();
          }
        case Key.c:
          if (partysize != 0) {
            activeSquad!.activity.type = ACTIVITY_NONE;
          }
        case Key.a:
          await activate();
        case Key.b:
          await activateSleepers();
        case TAB:
          if (squads.isNotEmpty) {
            if (activeSquad == null) {
              partyStatus = -1;
              activeSquad = squads[0];
            } else {
              for (int sq = 0; sq < squads.length; sq++) {
                if (squads[sq] == activeSquad) {
                  if (squads.length > 1) partyStatus = -1;
                  if (sq == squads.length - 1) {
                    activeSquad = squads[0];
                  } else {
                    activeSquad = squads[sq + 1];
                  }
                  break;
                }
              }
            }
          }
        case Key.z:
          if (safenumber != 0) {
            activeSquad = null;
            partyStatus = -1;
            for (
              int l =
                  selectedSiege == -1 || selectedSiege + 1 >= locations.length
                  ? 0
                  : selectedSiege + 1;
              l < locations.length;
              l++
            ) {
              if (locations[l].isLcsSafehouse()) {
                selectedSiege = l;
                break;
              } else if (l == locations.length - 1) {
                l = -1;
              }
            }
          }
        case Key.e:
          if (partysize != 0 &&
              underattack == 0 &&
              activeSquad!.squad[0]!.location != -1) {
            final ops = partyStatus;
            partyStatus = -1;
            await equip(locations[activeSquad!.squad[0]!.location].loot, -1);
            partyStatus = ops;
          }
        case Key.r:
          if (pool.isNotEmpty) {
            final selected = partyStatus < 0
                ? null
                : activeSquad?.squad[partyStatus];
            final oldSquad = activeSquad;
            await review();
            if (oldSquad != activeSquad || selected == null) {
              partyStatus = -1;
            } else {
              partyStatus = activeSquad!.squad.indexOf(selected);
            }
          }
        case Key.t:
          if (!blocked) wait = _newWait();
        case Key.w:
          if (forcewait == 0 && attacked != -1) {
            if (loc != locations[attacked]) {
              activeSquad = null;
              selectedSiege = attacked;
              partyStatus = -1;
            }
          } else {
            final clearformess = Value<int>(forcewait);
            if (canseethings == 0) {
              nonsighttime++;
            }
            Future<void> waitOneDay() async {
              await advanceDay(clearformess, canseethings);
              if (day > monthDay()) {
                await passMonth(clearformess, canseethings);
              }
              advanceLocations();
            }

            if (run == null) {
              await waitOneDay();
            } else {
              await run.runDay(waitOneDay);
              run.days++;
              if (checkKey() == ESC) run.stop('Stopped at headquarters.');
            }
            if (forcewait != 0) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              textAt(7, 5, "Time passes...", gameLog);
              textAt(9, 12, "${getMonth(month, true)} ", gameLog);
              textAt(9, 17, "$day, ", gameLog);
              textAt(9, 21, year, gameLog);
              gameLog.nextMessage();
              refresh();
            }
          }
        case Key.v:
          if (vehicles.isNotEmpty && partysize != 0) {
            final ops = partyStatus;
            partyStatus = -1;
            await setVehicles();
            partyStatus = ops;
          }
        case Key.p:
          if (haveflag != 0) {
            await burnFlag();
            statBurns++;
            if (selectedSiege != -1) {
              locations[selectedSiege].haveflag = false;
              if (laws[LAW_FLAGBURNING] < 1) {
                criminalizePool(LAWFLAG_BURNFLAG, -1, selectedSiege);
              }
            }
            if (activeSquad != null) {
              locations[activeSquad!.squad[0]!.base].haveflag = false;
              if (laws[LAW_FLAGBURNING] < 1) {
                criminalizePool(
                  LAWFLAG_BURNFLAG,
                  -1,
                  activeSquad!.squad[0]!.base,
                );
              }
            }
            if (sieged != 0) {
              changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 1, 1, 100);
              changePublicOpinion(VIEW_FREESPEECH, 1, 1, 30);
              if (laws[LAW_FLAGBURNING] <= 0) {
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 1, 1, 100);
                changePublicOpinion(VIEW_FREESPEECH, 1, 1, 50);
              }
              if (laws[LAW_FLAGBURNING] <= -1) {
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 5, 1, 100);
                changePublicOpinion(VIEW_FREESPEECH, 2, 1, 70);
              }
              if (laws[LAW_FLAGBURNING] == -2) {
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 15, 1, 100);
                changePublicOpinion(VIEW_FREESPEECH, 5, 1, 90);
              }
            }
          } else if (ledger.getFunds() >= 20 && sieged == 0 && loc != null) {
            ledger.subtractFunds(20, EXPENSE_COMPOUND);
            loc.haveflag = true;
            statBuys++;
          }
        case Key.s:
          await getSlogan();
        case Key.num0:
          partyStatus = -1;
        case Key.num1:
        case Key.num2:
        case Key.num3:
        case Key.num4:
        case Key.num5:
        case Key.num6:
          if (activeSquad != null) {
            if (activeSquad!.squad[c - Key.num1] != null) {
              if (partyStatus == c - Key.num1) {
                await fullStatus(partyStatus);
              } else {
                partyStatus = (c - Key.num1).toSigned(16);
              }
            }
          }
      }
    }
  }
}
