// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MonthRules on TerraSimulation {
  Future<void> passMonth(Value<int> clearformess, int canseethings) async {
    final oldlaw = List<int>.filled(27, 0);
    oldlaw.setAll(0, laws);
    int l = 0;
    int v = 0;
    int p = 0;
    // TIME ADVANCE
    day = 1;
    month++;
    if (month == 13) {
      month = 1;
      year++;
    }
    switch (endGameState) {
      case ENDGAME_NONE:
        if (publicMood(-1) > 60) {
          endGameState = ENDGAME_CCS_APPEARANCE;
          attitude[VIEW_CONSERVATIVECRIMESQUAD] = 0;
        }
      case ENDGAME_CCS_APPEARANCE:
        if (publicMood(-1) > 80) {
          endGameState = ENDGAME_CCS_ATTACKS;
        }
      case ENDGAME_CCS_ATTACKS:
        if (publicMood(-1) > 90) {
          endGameState = ENDGAME_CCS_SIEGES;
        }
      case ENDGAME_CCS_SIEGES:
      case ENDGAME_CCS_DEFEATED:
        break;
    }
    // NEC becomes more desperate if it figures it can't stop the LCS and Terra Vitae, so switches to its other plan (namely supervillains).
    switch (necState) {
      case NEC_DORMANT:
        break;
      case NEC_AWAKE:
        if (publicMood(-1) > 80 ||
            wildernessHealth >=
                WILDERNESS_HEALTH_MAXIMUM -
                    2 * WILDERNESS_HEALTH_MAXIMUM ~/ 12) {
          necState++;
        }
      case NEC_ACTIVE:
        if (publicMood(-1) > 90 ||
            wildernessHealth >= WILDERNESS_HEALTH_MAXIMUM) {
          necState++;
        }
      default:
        break;
    }
    // CLEAR RENT EXEMPTIONS
    for (l = 0; l < locations.length; l++) {
      locations[l].newrental = 0;
    }
    // YOUR PAPER AND PUBLIC OPINION AND STUFF
    final nploc = <int>[];
    for (l = 0; l < locations.length; l++) {
      if (locations[l].compoundWalls & COMPOUND_PRINTINGPRESS != 0 &&
          locations[l].siege.siege == 0 &&
          locations[l].renting != RENTING_CCS) {
        nploc.add(l);
      }
    }
    // Check for game over
    await endCheck(END_DEAD);
    await dispersalCheck(clearformess);
    if (nploc.isNotEmpty && disbanding == 0) {
      // DO SPECIAL EDITIONS
      final loottypeindex = await chooseSpecialEdition(clearformess);
      if (loottypeindex != -1) {
        await printNews(loottypeindex, nploc.length);
        if (lootTypes[loottypeindex].getIdname() == "LOOT_INTHQDISK" ||
            lootTypes[loottypeindex].getIdname() == "LOOT_SECRETDOCUMENTS") {
          for (final writer in pool.where(isGuardianWriter)) {
            if (nploc.contains(writer.location)) {
              criminalize(writer, LAWFLAG_TREASON);
            }
          }
        }
      }
    }
    final libpower = <int>[0, ...List<int>.filled(37, 0)];
    // STORIES STALE EVEN IF NOT PRINTED
    for (v = 0; v < VIEWNUM; v++) {
      publicInterest[v] ~/= 2;
    }
    final conspower = 200 - attitude[VIEW_AMRADIO] - attitude[VIEW_CABLENEWS];
    // HAVING SLEEPERS
    for (int pl = pool.length - 1; pl >= 0; pl--) {
      if (pool[pl].alive && pool[pl].flag & CREATUREFLAG_SLEEPER != 0) {
        await sleeperEffect(pool[pl], clearformess, canseethings, libpower);
      }
    }
    // Manage graffiti
    for (int l = 0; l < locations.length; l++) {
      for (int c = locations[l].changes.length - 1; c >= 0; c--) {
        if (locations[l].changes[c].flag == SITEBLOCK_GRAFFITI ||
            locations[l].changes[c].flag == SITEBLOCK_GRAFFITI_CCS ||
            locations[l].changes[c].flag == SITEBLOCK_GRAFFITI_OTHER) {
          int power = 0;
          int align = 0;
          if (locations[l].changes[c].flag == SITEBLOCK_GRAFFITI) {
            align = 1;
          }
          if (locations[l].changes[c].flag == SITEBLOCK_GRAFFITI_CCS) {
            align = -1;
          }
          // Purge graffiti from more secure sites (or from non-secure
          // sites about once every five years), but these will
          // influence people more for the current month
          if (securityAble(locations[l].type) != 0) {
            locations[l].changes.removeAt(c);
            power = 5;
          } else {
            if (locations[l].renting == RENTING_CCS) {
              locations[l].changes[c].flag = SITEBLOCK_GRAFFITI_CCS;
            } else if (locations[l].renting == RENTING_PERMANENT) {
              locations[l].changes[c].flag = SITEBLOCK_GRAFFITI;
            } else {
              power = 1;
              if (rng.draw(10) == 0) {
                locations[l].changes[c].flag = SITEBLOCK_GRAFFITI_OTHER;
              }
              if (rng.draw(10) == 0 &&
                  endGameState < ENDGAME_CCS_DEFEATED &&
                  endGameState > 0) {
                locations[l].changes[c].flag = SITEBLOCK_GRAFFITI_CCS;
              }
              if (rng.draw(30) == 0) {
                locations[l].changes.removeAt(c);
              }
            }
          }
          if (align == 1) {
            backgroundLiberalInfluence[VIEW_LIBERALCRIMESQUAD] += power;
            backgroundLiberalInfluence[VIEW_CONSERVATIVECRIMESQUAD] += power;
          } else if (align == -1) {
            backgroundLiberalInfluence[VIEW_LIBERALCRIMESQUAD] -= power;
            backgroundLiberalInfluence[VIEW_CONSERVATIVECRIMESQUAD] -= power;
          }
        }
      }
    }
    // PUBLIC OPINION NATURAL MOVES
    for (v = 0; v < VIEWNUM; v++) {
      // Liberal essays add their power to the effect of sleepers
      libpower[v] += backgroundLiberalInfluence[v];
      backgroundLiberalInfluence[v] =
          (backgroundLiberalInfluence[v].toDouble() * 0.66000000000000003)
              .truncate();
      if (v == VIEW_LIBERALCRIMESQUADPOS) {
        continue;
      }
      if (v == VIEW_LIBERALCRIMESQUAD) {
        continue;
      }
      if (v == VIEW_CONSERVATIVECRIMESQUAD) {
        continue;
      }
      if (v != VIEW_AMRADIO && v != VIEW_CABLENEWS) {
        final issuebalance = libpower[v] - conspower;
        // Heavy randomization -- balance of power just biases the roll
        int roll = issuebalance + rng.draw(400) - 200;
        // If +/-50 to either side, that side wins the tug-of-war
        // Terra Vitae: adjusted to account for strength of other factors
        while (roll.abs() >= 100) {
          roll ~/= 2;
          if (roll < 0) {
            changePublicOpinion(v, -1, 0, 100);
          } else if (roll > 0) {
            changePublicOpinion(v, 1, 0, 100);
          }
        }
        // Random movement after loop
        changePublicOpinion(v, rng.draw(2) * 2 - 1, 0, 100);
      } else if (v == VIEW_AMRADIO || v == VIEW_CABLENEWS) {
        if (publicMood(-1) < attitude[v]) {
          changePublicOpinion(v, -1, 1, 100);
        } else {
          changePublicOpinion(v, 1, 1, 100);
        }
      }
    }
    // Temporary Stalinizing Code (TODO: Implement the Stalinist Comrade Squad for changing public opinion, then remove this)
    if (stalinMode) {
      for (int v = 0; v < VIEWNUM - 3; v++) {
        if (stalinView(v, false)) {
          if ((attitude[v] += 3) > 100) {
            attitude[v] = 100;
          }
        } else {
          if (--attitude[v] < 0) {
            attitude[v] = 0;
          }
        }
      }
    }
    // Movies from AM Radio, Cable News, and Terra Vitae
    int amradiogenre = 0;
    int cablenewsgenre = 0;
    int terravitaegenre = 0;
    int necgenre = 0;
    int stalingenre = 0;
    int necStrength = 0;
    int i = 0;
    switch (rng.draw(10)) {
      case 0:
        amradiogenre = GENRE_ADVENTURE;
      case 1:
        amradiogenre = GENRE_COMEDY;
      case 2:
        amradiogenre = GENRE_MARTIALARTS;
      case 3:
        amradiogenre = GENRE_MONSTER;
      case 4:
        amradiogenre = GENRE_MYSTERY;
      case 5:
        amradiogenre = GENRE_NOIR;
      case 6:
        amradiogenre = GENRE_ROMANCE;
      case 7:
        amradiogenre = GENRE_SCIFI;
      case 8:
        amradiogenre = GENRE_SUPERHERO;
      case 9:
        amradiogenre = GENRE_WESTERN;
    }
    switch (rng.draw(9)) {
      case 0:
        cablenewsgenre = GENRE_ACTION;
      case 1:
        cablenewsgenre = GENRE_DISASTER;
      case 2:
        cablenewsgenre = GENRE_DRAMA;
      case 3:
        cablenewsgenre = GENRE_FANTASY;
      case 4:
        cablenewsgenre = GENRE_HORROR;
      case 5:
        cablenewsgenre = GENRE_PORNOGRAPHY;
      case 6:
        cablenewsgenre = GENRE_SPACEOPERA;
      case 7:
        cablenewsgenre = GENRE_SPY;
      case 8:
        cablenewsgenre = GENRE_WAR;
    }
    // Note that AM Radio and Cable News split the genres evenly.
    switch (rng.draw(11)) {
      case 0:
        terravitaegenre = GENRE_ACTION;
      case 1:
        terravitaegenre = GENRE_ADVENTURE;
      case 2:
        terravitaegenre = GENRE_DISASTER;
      case 3:
        terravitaegenre = GENRE_FANTASY;
      case 4:
        terravitaegenre = GENRE_MARTIALARTS;
      case 5:
        terravitaegenre = GENRE_PORNOGRAPHY;
      case 6:
        terravitaegenre = GENRE_SCIFI;
      case 7:
        terravitaegenre = GENRE_SPACEOPERA;
      case 8:
        terravitaegenre = GENRE_SPY;
      case 9:
        terravitaegenre = GENRE_SUPERHERO;
      case 10:
        terravitaegenre = GENRE_WESTERN;
    }
    // The original selects a CCS genre even though it never uses the result.
    rng.draw(7);
    switch (rng.draw(9)) {
      case 0:
        necgenre = GENRE_DISASTER;
      case 1:
        necgenre = GENRE_FANTASY;
      case 2:
        necgenre = GENRE_ROMANCE;
      case 3:
        necgenre = GENRE_PORNOGRAPHY;
      case 4:
        necgenre = GENRE_SCIFI;
      case 5:
        necgenre = GENRE_SPACEOPERA;
      case 6:
        necgenre = GENRE_SPY;
      case 7:
        necgenre = GENRE_SUPERHERO;
      case 8:
        necgenre = GENRE_WAR;
    }
    if (stalinMode) {
      switch (rng.draw(6)) {
        case 0:
          stalingenre = GENRE_COMEDY;
        case 1:
          stalingenre = GENRE_NOIR;
        case 2:
          stalingenre = GENRE_ROMANCE;
        case 3:
          stalingenre = GENRE_SPY;
        case 4:
          stalingenre = GENRE_WAR;
        case 5:
          stalingenre = GENRE_WESTERN;
      }
    }
    i = 0;
    necStrength = 0;
    for (; i < SKILLNUM; i++) {
      necStrength += necDefeats[i];
    }
    necStrength = (-math.sqrt(necStrength)).truncate();
    necStrength =
        0 <
            (24 > globalDifficultyCounter ~/ 60 - necStrength
                ? globalDifficultyCounter ~/ 60 - necStrength
                : 24)
        ? 24 > globalDifficultyCounter ~/ 60 - necStrength
              ? globalDifficultyCounter ~/ 60 - necStrength
              : 24
        : 0;
    await checkMovieInspiration(
      (100 - attitude[VIEW_AMRADIO]) ~/ 4,
      amradiogenre,
      -1,
      -1,
      ALIGN_ARCHCONSERVATIVE,
      INSPIRATION_MONTHLY,
      VIEW_AMRADIO,
      canseethings,
    );
    await checkMovieInspiration(
      (100 - attitude[VIEW_CABLENEWS]) ~/ 4,
      cablenewsgenre,
      -1,
      -1,
      ALIGN_ARCHCONSERVATIVE,
      INSPIRATION_MONTHLY,
      VIEW_CABLENEWS,
      canseethings,
    );
    await checkMovieInspiration(
      terraVitaeHealth,
      terravitaegenre,
      -1,
      -1,
      ALIGN_ELITELIBERAL,
      INSPIRATION_MONTHLY,
      VIEW_TERRAVITAE,
      canseethings,
    );
    if (stalinMode) {
      await checkMovieInspiration(
        publicMood(VIEW_MOOD) ~/ 4,
        stalingenre,
        -1,
        -1,
        ALIGN_STALINIST,
        INSPIRATION_MONTHLY,
        VIEW_STALIN,
        canseethings,
      );
    }
    await checkMovieInspiration(
      2 * necStrength,
      necgenre,
      -1,
      -1,
      ALIGN_ARCHCONSERVATIVE,
      INSPIRATION_MONTHLY,
      VIEW_CONSERVATIVECRIMESQUAD,
      canseethings,
    );
    // Seduction monthly experience stipends for those liberals
    // who have been getting it on with their love slaves/masters
    // in the background
    final partners = <int, int>{};
    for (final member in pool) {
      if (member.alive && member.flag & CREATUREFLAG_LOVESLAVE != 0) {
        partners.update(member.hireId, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    for (int s = 0; s < pool.length; s++) {
      int stipendsize = 0;
      int localgenre = -1;
      stipendsize =
          (partners[pool[s].id] ?? 0) *
          pool[s].getAttribute(ATTRIBUTE_HEALTH, true);
      if (pool[s].flag & CREATUREFLAG_LOVESLAVE != 0) {
        stipendsize += pool[s].getAttribute(ATTRIBUTE_HEALTH, true);
        localgenre = await getDatingMovieGenre(
          4,
          1,
          true,
          true,
          pool[s],
          pool[s],
        );
      } else {
        localgenre = localgenre = await getDatingMovieGenre(
          1,
          4,
          false,
          true,
          pool[s],
          pool[s],
        );
      }
      pool[s].train(SKILL_SEDUCTION, stipendsize, 99);
      await checkMovieInspiration(
        stipendsize ~/ 10,
        localgenre,
        await getMovieViewForCreature(pool[s]),
        VIEW_LIBERALCRIMESQUAD,
        ALIGN_ELITELIBERAL,
        INSPIRATION_REGULARLOVE,
        pool[s].id,
        1,
      );
    }
    if (canseethings != 0 && cheatShowPools) {
      music.play(MUSIC_ELECTIONS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(0, 23, "LCS MONTHLY INTELLIGENCE REPORT");
      textAt(1, 27, "CURRENT POLITICAL TRENDS");
      final numviews =
          endGameState >= ENDGAME_CCS_DEFEATED || ccsCherryBusted == 0
          ? VIEWNUM - 1
          : VIEWNUM;
      for (
        int v = -1 - (stalinMode ? 1 : 0), y = 3, x = 0, pip = 0;
        v < numviews;
        v++
      ) {
        if ((y - 3) * 2 >= numviews + 1 + (stalinMode ? 1 : 0)) {
          y = 3;
          x = 40;
        }
        for (pip = 2; pip >= -2; pip--) {
          setAlignmentColor(pip, true);
          if (pip == 2) {
            charAt(y, x + 22, 17);
          }
          addText("\u00c4\u00c4\u00c4");
          if (pip == -2) {
            addChar(16);
          }
        }
        if (v >= 0) {
          pip = 14 - attitude[v] * 14 ~/ 100;
        } else {
          pip = 14 - publicMood(v) * 14 ~/ 100;
        }
        setAlignmentColor(((14 - pip) ~/ 3 - 2).toSigned(8), true);
        textAt(y, x, getView(v, false));
        charAt(y++, x + 23 + pip, upperO);
      }
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      textAt(23, 0, "Elite Liberal ");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("-  ");
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      addText("Liberal  ");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("-  ");
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      addText("moderate  ");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("-  ");
      setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
      addText("Conservative  ");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("-  ");
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText("Arch-Conservative");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(24, 0, "Press any key to reflect on these poll numbers.");
      clearformess.value = 1;
      await acknowledge("Monthly opinion poll results were updated.");
    }
    // Regular legislation does not happen if constitution has been repealed.
    if (!reaganified && !stalinized) {
      // SUPREME COURT
      if (month == 6 || autoCourt != 0) {
        await supremeCourt(clearformess.value, canseethings);
        clearformess.value = 1;
      }
      // CONGRESS
      await congress(clearformess.value, canseethings);
      clearformess.value = 1;
      // ELECTIONS
      if (month == 11 || autoElection != 0) {
        await elections(clearformess.value, canseethings);
        clearformess.value = 1;
      }
      // LOBBIES
      monthlyAdjustLobbyInfluenceByLaws();
      for (int l = 0; l.toUnsigned(32) < lobbies.length; l++) {
        await monthlyUpdateLobby(lobbies[l], canseethings);
      }
      // DID YOU WIN?
      if (winCheck() != 0) {
        await liberalAgenda(1);
        saveHighScore(END_WON);
        await resetGame();
        await viewHighScores(MUSIC_OFF);
        endGame(0);
      }
    }
    // CONTROL LONG DISBANDS
    if (disbanding != 0 && year - disbandtime >= 50) {
      music.play(MUSIC_DEFEAT);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      erase();
      move(12, 10);
      addText("The Liberal Crime Squad is now just a memory.", gameLog);
      gameLog.newline();
      await getKey();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      erase();
      move(12, 12);
      addText("The last LCS members have all been hunted down.", gameLog);
      gameLog.newline();
      await getKey();
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      erase();
      move(12, 14);
      addText("They will never see the utopia they dreamed of...", gameLog);
      gameLog.newline();
      gameLog.nextMessage();
      await getKey();
      saveHighScore(END_DISBANDLOSS);
      await resetGame();
      await viewHighScores(MUSIC_OFF);
      endGame(0);
    }
    // UPDATE THE WORLD IN CASE THE LAWS HAVE CHANGED
    updateworldLaws(laws, oldlaw);
    // THE SYSTEM!
    int custodyEnding = END_EXECUTED;
    for (p = pool.length - 1; p >= 0; p--) {
      if (disbanding != 0) {
        break;
      }
      if (!pool[p].alive) {
        continue;
      }
      if (pool[p].flag & CREATUREFLAG_SLEEPER != 0) {
        continue;
      }
      if (pool[p].location == -1) {
        continue;
      }
      if (locations[pool[p].location].type == SITE_GOVERNMENT_POLICESTATION) {
        if (clearformess.value != 0) {
          erase();
        } else {
          makeDelimiter(8, 0);
        }
        if (pool[p].flag & CREATUREFLAG_MISSING != 0) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          move(8, 1);
          addText("Cops re-polluted ", gameLog);
          addText(pool[p].name, gameLog);
          addText("'s mind with Conservatism!", gameLog);
          gameLog.nextMessage();
          await getKey();
          removeSquadInfo(pool[p]);
          removeEntry(pool, p);
          continue;
        } else if (pool[p].flag & CREATUREFLAG_ILLEGALALIEN != 0 &&
            laws[LAW_IMMIGRATION] != 2) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          move(8, 1);
          addText(pool[p].name, gameLog);
          addText(" has been shipped out to the INS to face ", gameLog);
          if (laws[LAW_IMMIGRATION] == -2 && laws[LAW_DEATHPENALTY] == -2) {
            addText("execution.", gameLog);
          } else {
            addText("deportation.", gameLog);
          }
          gameLog.newline();
          await getKey();
          removeSquadInfo(pool[p]);
          removeEntry(pool, p);
          continue;
        } else {
          // TRY TO GET RACKETEERING CHARGE
          int copstrength = 100;
          int libstrength = 100;
          if (laws[LAW_POLICEBEHAVIOR] == -2) {
            copstrength = 200;
          }
          if (laws[LAW_POLICEBEHAVIOR] == -1) {
            copstrength = 150;
          }
          if (laws[LAW_POLICEBEHAVIOR] == 1) {
            copstrength = 75;
          }
          if (laws[LAW_POLICEBEHAVIOR] == 2) {
            copstrength = 50;
          }
          copstrength = copstrength * pool[p].heat ~/ 4;
          for (int i = 0; i < LAWFLAGNUM; i++) {
            copstrength += pool[p].crimesSuspected[i] * 5;
          }
          if (laws[LAW_DEATHPENALTY] == -2) {
            copstrength += 200;
          }
          if (copstrength > 200) {
            copstrength = 200;
          }
          libstrength =
              rules.scale(CampaignRule.juiceLoyaltyPercent, pool[p].juice) +
              pool[p].getAttribute(ATTRIBUTE_HEART, true) * 5 -
              pool[p].getAttribute(ATTRIBUTE_WISDOM, true) * 5 +
              pool[p].getSkill(SKILL_PSYCHOLOGY) * 5;
          if (libstrength < 0) {
            libstrength = 0;
          }
          // Confession check
          if (rng.draw(copstrength) > libstrength &&
              pool[p].hireId != -1 &&
              !pool[p].name.contains("Autoexecut")) {
            const nullify = 0;
            final p2 = getPoolCreature(pool[p].hireId);
            if (p2 >= 0 &&
                pool[p2].alive &&
                (pool[p2].location == -1 ||
                    locations[pool[p2].location].type !=
                        SITE_GOVERNMENT_PRISON)) {
              criminalize(pool[p2], LAWFLAG_RACKETEERING);
              // Rack up testimonies against the boss in court!
              pool[p2].confessions++;
            }
            if (nullify == 0) {
              if (pool[p].base >= 0) {
                locations[pool[p].base].heat += 300;
              }
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(pool[p].name, gameLog);
              addText(
                " has broken under the pressure and ratted you out!",
                gameLog,
              );
              gameLog.newline();
              await getKey();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(9, 1);
              addText(
                "The traitor will testify in court, and safehouses may be compromised.",
                gameLog,
              );
              gameLog.nextMessage();
              await getKey();
              removeSquadInfo(pool[p]);
              removeEntry(pool, p);
              continue;
            }
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          if (pool[p].name.contains("Autoexecut")) {
            addText(pool[p].properName, gameLog);
          } else {
            addText(pool[p].name, gameLog);
          }
          addText(" is moved to the courthouse for trial.", gameLog);
          gameLog.nextMessage();
          await acknowledge(
            "${pool[p].name} was moved to the courthouse for trial.",
          );
          pool[p].location = findCourthouseFor(pool[p]);
          final prisoner = Armor(
            this,
            armorTypes[armorTypeIndex("ARMOR_PRISONER")],
            1,
            1,
          );
          pool[p].giveArmor(prisoner, null);
        }
      } else if (locations[pool[p].location].type ==
          SITE_GOVERNMENT_COURTHOUSE) {
        await trial(pool[p]);
        clearformess.value = 1;
      } else if (locations[pool[p].location].type == SITE_GOVERNMENT_PRISON) {
        final prisoner = pool[p];
        final scheduled =
            prisoner.deathPenalty != 0 || prisoner.name.contains("Autoexecut");
        if (await prison(prisoner) != 0) {
          clearformess.value = 1;
        }
        if (!prisoner.alive) {
          custodyEnding = scheduled ? END_EXECUTED : END_DEAD;
        }
      }
    }
    // NUKE EXECUTION VICTIMS
    for (p = pool.length - 1; p >= 0; p--) {
      if (pool[p].location == -1) {
        continue;
      }
      if (locations[pool[p].location].type == SITE_GOVERNMENT_PRISON &&
          !pool[p].alive) {
        removeSquadInfo(pool[p]);
        // prison() already applied death, lobby and army effects.
        pool[p].location = -1;
      }
    }
    // MUST DO AN END OF GAME CHECK HERE BECAUSE OF EXECUTIONS
    await endCheck(custodyEnding);
    // DISPERSAL CHECK
    await dispersalCheck(clearformess);
    // FUND REPORTS
    if (canseethings != 0 && MonthWait.current == null) {
      await fundReport(clearformess);
    }
    ledger.resetMonthlyAmounts();
    if (clearformess.value != 0) {
      erase();
    }
    // HEAL CLINIC PEOPLE
    for (p = 0; p < pool.length; p++) {
      if (disbanding != 0) {
        break;
      }
      if (!pool[p].alive) {
        continue;
      }
      if (pool[p].clinic > 0) {
        pool[p].medicalBills += rules.scale(
          CampaignRule.hospitalBillPercent,
          100,
        );
      }
      if (pool[p].medicalBills > 0) await settleMedicalBill(pool[p]);
      if (pool[p].clinic > 0) {
        pool[p].clinic--;
        for (int w = 0; w < BODYPARTNUM; w++) {
          if (pool[p].wound[w] & WOUND_NASTYOFF != 0 ||
              pool[p].wound[w] & WOUND_CLEANOFF != 0) {
            pool[p].wound[w] = WOUND_CLEANOFF;
          } else {
            pool[p].wound[w] = 0;
          }
        }
        int healthdamage = 0;
        if (pool[p].special[SPECIALWOUND_RIGHTLUNG] != 1) {
          pool[p].special[SPECIALWOUND_RIGHTLUNG] = 1;
          if (rng.draw(2) != 0) {
            healthdamage++;
          }
        }
        if (pool[p].special[SPECIALWOUND_LEFTLUNG] != 1) {
          pool[p].special[SPECIALWOUND_LEFTLUNG] = 1;
          if (rng.draw(2) != 0) {
            healthdamage++;
          }
        }
        if (pool[p].special[SPECIALWOUND_HEART] != 1) {
          pool[p].special[SPECIALWOUND_HEART] = 1;
          if (rng.draw(3) != 0) {
            healthdamage++;
          }
        }
        pool[p].special[SPECIALWOUND_LIVER] = 1;
        pool[p].special[SPECIALWOUND_STOMACH] = 1;
        pool[p].special[SPECIALWOUND_RIGHTKIDNEY] = 1;
        pool[p].special[SPECIALWOUND_LEFTKIDNEY] = 1;
        pool[p].special[SPECIALWOUND_SPLEEN] = 1;
        pool[p].special[SPECIALWOUND_RIBS] = RIBNUM;
        if (pool[p].special[SPECIALWOUND_NECK] == 0) {
          pool[p].special[SPECIALWOUND_NECK] = 2;
        }
        if (pool[p].special[SPECIALWOUND_UPPERSPINE] == 0) {
          pool[p].special[SPECIALWOUND_UPPERSPINE] = 2;
        }
        if (pool[p].special[SPECIALWOUND_LOWERSPINE] == 0) {
          pool[p].special[SPECIALWOUND_LOWERSPINE] = 2;
        }
        // Inflict permanent health damage
        pool[p].setAttribute(
          ATTRIBUTE_HEALTH,
          pool[p].getAttribute(ATTRIBUTE_HEALTH, false) - healthdamage,
        );
        if (pool[p].getAttribute(ATTRIBUTE_HEALTH, false) <= 0) {
          pool[p].setAttribute(ATTRIBUTE_HEALTH, 1);
        }
        if (pool[p].blood <= 20 && pool[p].clinic <= 2) {
          pool[p].blood = 50;
        }
        if (pool[p].blood <= 50 && pool[p].clinic <= 1) {
          pool[p].blood = 75;
        }
        // If at clinic and in critical condition, transfer to university hospital
        if (pool[p].clinic > 2 &&
            pool[p].location > -1 &&
            locations[pool[p].location].type == SITE_HOSPITAL_CLINIC) {
          final hospital = findHospitalFor(pool[p]);
          if (hospital != -1) {
            pool[p].location = hospital;
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(pool[p].name, gameLog);
            addText(" has been transferred to ", gameLog);
            addText(locations[hospital].name, gameLog);
            addText(".", gameLog);
            gameLog.nextMessage();
            await acknowledge(screen.text(8, 8));
          }
        }
        // End treatment
        if (pool[p].clinic == 0) {
          pool[p].blood = 100;
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(pool[p].name, gameLog);
          addText(" has left ", gameLog);
          addText(locations[pool[p].location].name, gameLog);
          addText(".", gameLog);
          gameLog.nextMessage();
          int hs = findHomelessShelterFor(pool[p]);
          if (hs == -1) {
            hs = 0;
          }
          if (locations[pool[p].base].siege.siege != 0 ||
              locations[pool[p].base].renting == RENTING_NOCONTROL) {
            pool[p].base = hs;
          }
          pool[p].location = pool[p].base;
          await acknowledge(screen.text(8, 8));
        }
      }
    }
    // Evil secret NEC stuff!
    await secretNecBehavior(canseethings);
    // Supervillains and evil plans
    for (int i = 0; i < 3; i++) {
      switch (necState) {
        case NEC_DORMANT:
          break;
        case NEC_AWAKE:
          if (rng.draw(4) == 0) {
            await uniqueCreatures.advanceEvilPlan(i, canseethings);
          }
        case NEC_ACTIVE:
          if (rng.draw(2) == 0) {
            await uniqueCreatures.advanceEvilPlan(i, canseethings);
          }
        case NEC_EMPOWERED:
          await uniqueCreatures.advanceEvilPlan(i, canseethings);
        default:
          break;
      }
    }
    // Wilderness recovery
    if (rng.draw(8 + laws[LAW_BIODIVERSITY]) >= 4) {
      wildernessHealth++;
    }
    // Terra Vitae recovery
    final tvmaximum = 12 + (laws[LAW_BIODIVERSITY] + laws[LAW_RELIGION]);
    if (terraVitaeHealth > 0 && terraVitaeHealth < tvmaximum) {
      if (attitude[VIEW_TERRAVITAE] > rng.draw(100)) {
        terraVitaeHealth++;
      }
    } else if (terraVitaeHealth > tvmaximum) {
      terraVitaeHealth--;
    }
    // Release movies
    for (int f = 0; f.toUnsigned(32) < films.length; f++) {
      await advanceMovie(films[f], canseethings);
    }
    // Nuke movies that have been forgotten
    for (int f = films.length - 1; f >= 0; f--) {
      if (films[f].releasestage == MOVIERELEASE_FORGOTTEN) {
        removeEntry(films, f);
      }
    }
    final wait = MonthWait.current;
    if (wait != null) {
      for (int i = 0; i < laws.length; i++) {
        if (oldlaw[i] != laws[i]) {
          wait.note('${getLaw(i)} law changed to ${getAlign(laws[i], true)}.');
        }
      }
    }
    await advanceCivilWar();
    await recordMonth();
  }

  Future<void> advanceCivilWar() async {
    // Older campaigns could initialize armies without marking the war active.
    if (civilwarcherry == 0 && revolutionaryArmies.isNotEmpty) {
      civilwarcherry = 1;
    }
    if (civilwarcherry == 0) {
      if (globalViolenceCounter >= globalViolenceThreshold) {
        newsStories.add(NewsStory()..type = NEWSSTORY_CIVILWAR_STARTED);
        civilwarcherry = 1;
        await initializeRevolutionaryArmies("Revolutionary_Armies.txt");
      } else {
        globalViolenceCounter = globalViolenceCounter * 944 ~/ 1000;
      }
      return;
    }
    if (civilwarcherry != 1) return;

    final fought = List<bool>.filled(revolutionaryArmies.length, false);
    for (int a = 0; a < revolutionaryArmies.length; a++) {
      final army = revolutionaryArmies[a];
      if (fought[a] || army.mapcoverage <= 0 || army.strength <= 0) continue;
      if (!revolutionaryArmies.any(
        (other) => other != army && other.mapcoverage > 0,
      )) {
        break;
      }
      int target;
      do {
        target = rng.draw(revolutionaryArmies.length);
      } while (target == a || revolutionaryArmies[target].mapcoverage <= 0);
      await armyCombat(a, target);
      fought[a] = fought[target] = true;
    }

    // Battle reports retain names. Retire defeated armies even if the player
    // skips the newspaper, keeping every city's index tied to its owner.
    final previousCount = revolutionaryArmies.length;
    final newIndex = List<int>.filled(previousCount, -1);
    int survivors = 0;
    for (int i = 0; i < previousCount; i++) {
      if (revolutionaryArmies[i].mapcoverage > 0) newIndex[i] = survivors++;
    }
    for (final site in locations) {
      final owner = site.armyController;
      site.armyController = owner >= 0 && owner < previousCount
          ? newIndex[owner]
          : -1;
    }
    revolutionaryArmies.removeWhere((army) => army.mapcoverage <= 0);
    if (survivors == 0) {
      civilwarcherry = -1;
      return;
    }
    if (survivors == 1 || survivors < previousCount) await armyEndCheck(false);

    for (final army in revolutionaryArmies) {
      army.strength = army.strength * 944 ~/ 1000;
    }
  }

  void updateworldLaws(List<int> law, List<int> oldlaw) {
    // Use the ordinary naming rules and random draws, but never regenerate a
    // visited map or erase heat, security, upgrades and damage on a rename.
    void refreshLabel(Location site) {
      final label = Location(this)
        ..type = site.type
        ..hidden = site.hidden;
      initLocation(label);
      site.rename(label.name.toString(), label.shortname.toString());
      site.hidden = label.hidden;
    }

    if ((law[LAW_POLICEBEHAVIOR] == -2 && law[LAW_DEATHPENALTY] == -2 ||
            oldlaw[LAW_POLICEBEHAVIOR] == -2 &&
                oldlaw[LAW_DEATHPENALTY] == -2) &&
        (law[LAW_POLICEBEHAVIOR] != oldlaw[LAW_POLICEBEHAVIOR] ||
            law[LAW_DEATHPENALTY] != oldlaw[LAW_DEATHPENALTY])) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_GOVERNMENT_POLICESTATION) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_DEATHPENALTY] == -2 || oldlaw[LAW_DEATHPENALTY] == -2) &&
        law[LAW_DEATHPENALTY] != oldlaw[LAW_DEATHPENALTY]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_GOVERNMENT_COURTHOUSE) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_FREESPEECH] == -2 || oldlaw[LAW_FREESPEECH] == -2) &&
        law[LAW_FREESPEECH] != oldlaw[LAW_FREESPEECH]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_GOVERNMENT_FIRESTATION) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_PRISONS] == -2 || oldlaw[LAW_PRISONS] == -2) &&
        law[LAW_PRISONS] != oldlaw[LAW_PRISONS]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_GOVERNMENT_PRISON) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_NUCLEARPOWER] == 2 || oldlaw[LAW_NUCLEARPOWER] == 2) &&
        law[LAW_NUCLEARPOWER] != oldlaw[LAW_NUCLEARPOWER]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_INDUSTRY_NUCLEAR) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_PRIVACY] == -2 && law[LAW_POLICEBEHAVIOR] == -2 ||
            oldlaw[LAW_PRIVACY] == -2 && oldlaw[LAW_POLICEBEHAVIOR] == -2) &&
        (law[LAW_PRIVACY] != oldlaw[LAW_PRIVACY] ||
            law[LAW_POLICEBEHAVIOR] != oldlaw[LAW_POLICEBEHAVIOR])) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_GOVERNMENT_INTELLIGENCEHQ) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_MILITARY] == -2 || oldlaw[LAW_MILITARY] == -2) &&
        law[LAW_MILITARY] != oldlaw[LAW_MILITARY]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_GOVERNMENT_ARMYBASE) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_GUNCONTROL] == 2 || oldlaw[LAW_GUNCONTROL] == 2) &&
        law[LAW_GUNCONTROL] != oldlaw[LAW_GUNCONTROL]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_BUSINESS_PAWNSHOP) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_CORPORATE] == -2 && law[LAW_TAX] == -2 ||
            oldlaw[LAW_CORPORATE] == -2 && oldlaw[LAW_TAX] == -2) &&
        (law[LAW_CORPORATE] != oldlaw[LAW_CORPORATE] ||
            law[LAW_TAX] != oldlaw[LAW_TAX])) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_CORPORATE_HOUSE) {
          refreshLabel(locations[l]);
        }
      }
    }
    if ((law[LAW_DRUGS] == 2 || oldlaw[LAW_DRUGS] == 2) &&
        law[LAW_DRUGS] != oldlaw[LAW_DRUGS]) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].type == SITE_BUSINESS_CRACKHOUSE &&
            !locations[l].lcsRenting()) {
          refreshLabel(locations[l]);
        }
      }
    }
  }

  Future<void> settleMedicalBill(Creature patient) async {
    final payment = math.min(patient.medicalBills, ledger.getFunds());
    if (payment <= 0) return;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true);
      textAt(
        6,
        4,
        "${patient.name} owes \$${patient.medicalBills} in medical bills.",
      );
      textAt(8, 4, "Available funds   \$${ledger.getFunds()}");
      _option(12, 4, 'A', 'Pay \$$payment');
      _option(13, 4, 'B', 'Defer until next month');
      final key = await getKey();
      if (key == Key.b || key == ESC) return;
      if (key == Key.a) {
        ledger.subtractFunds(payment, EXPENSE_SHOPPING);
        patient.medicalBills -= payment;
        return;
      }
    }
  }

  void monthlyAdjustLobbyInfluenceByLaws() {
    int i = 0;
    for (i = 0; i < CREATURENUM; i++) {
      adjustLobbyInfluence(i, -1);
    }
    // Creatures that can't appear don't force the laws back to make them appear
    if (laws[LAW_LABOR] == 2) {
      adjustLobbyInfluence(CREATURE_WORKER_FACTORY_NONUNION, 4);
    }
    if (laws[LAW_LABOR] > -1) {
      adjustLobbyInfluence(CREATURE_WORKER_FACTORY_CHILD, 4);
    }
    if (laws[LAW_LABOR] < 0) {
      adjustLobbyInfluence(CREATURE_WORKER_FACTORY_UNION, -4);
    }
    if (laws[LAW_POLICEBEHAVIOR] > -2 || laws[LAW_DEATHPENALTY] > -2) {
      adjustLobbyInfluence(CREATURE_DEATHSQUAD, 4);
    }
    if (laws[LAW_PRISONS] > -2) {
      adjustLobbyInfluence(CREATURE_EDUCATOR, 4);
    }
    if (laws[LAW_POLICEBEHAVIOR] > 1) {
      adjustLobbyInfluence(CREATURE_GANGUNIT, 4);
    }
    if (laws[LAW_POLLUTION] > -2 && laws[LAW_NUCLEARPOWER] > -2) {
      adjustLobbyInfluence(CREATURE_MUTANT, 4);
    }
    if (endGameState == ENDGAME_CCS_DEFEATED) {
      adjustLobbyInfluence(CREATURE_CCS_VIGILANTE, 4);
      adjustLobbyInfluence(CREATURE_CCS_ARCHCONSERVATIVE, 4);
      adjustLobbyInfluence(CREATURE_CCS_MOLOTOV, 4);
      adjustLobbyInfluence(CREATURE_CCS_SNIPER, 4);
    }
    if (laws[LAW_AMERINDIANS] == -2 && laws[LAW_DEATHPENALTY] == -2) {
      adjustLobbyInfluence(CREATURE_AMERINDIAN_CITIZEN, -4);
    }
    if (laws[LAW_AMERINDIANS] == -2) {
      adjustLobbyInfluence(CREATURE_AMERINDIAN_POLICE, -4);
    }
    if (laws[LAW_AMERINDIANS] == -2 && laws[LAW_RELIGION] == -2) {
      adjustLobbyInfluence(CREATURE_AMERINDIAN_SHAMAN, -4);
    }
    if (laws[LAW_NUCLEARPOWER] > -2) {
      adjustLobbyInfluence(CREATURE_POWERSOLDIER, 3);
    }
    if (laws[LAW_SUPERHUMANS] < 2) {
      adjustLobbyInfluence(CREATURE_POWERSOLDIER, -3);
    }
    if (terraVitaeHealth <= 0) {
      adjustLobbyInfluence(CREATURE_TERRAVITAE_AGENT, -4);
      adjustLobbyInfluence(CREATURE_TERRAVITAE_LEADER, -4);
      adjustLobbyInfluence(CREATURE_TERRAVITAE_SPOUSE, -4);
      adjustLobbyInfluence(CREATURE_TERRAVITAE_STUDENT, -4);
    }
    // Superheroes and supercriminals don't get any because their appearance is when laws are extreme on both sides!
    if (necState <= NEC_DORMANT) {
      adjustLobbyInfluence(CREATURE_SUPERMINION, 4);
      adjustLobbyInfluence(CREATURE_SUPERVILLAIN, 4);
    }
  }

  Future<void> armyCombat(int attacker, int defender) async {
    final astrength = await findArmyStrength(attacker);
    final dstrength = await findArmyStrength(defender);
    final combatroll =
        astrength +
        rng.draw(20) +
        rng.draw(20) -
        (dstrength + rng.draw(20) + rng.draw(20));
    int territorychange = 0;
    final civilWarStory = NewsStory();
    civilWarStory.type = NEWSSTORY_CIVILWAR_BATTLE;
    civilWarStory.attackerArmyName.setText(
      revolutionaryArmies[attacker].name.toString(),
    );
    civilWarStory.defenderArmyName.setText(
      revolutionaryArmies[defender].name.toString(),
    );
    if (combatroll > 30) {
      civilWarStory.positive = 2;
      if (dstrength > 0) {
        revolutionaryArmies[defender].strength -= rng.draw(12) + rng.draw(12);
        revolutionaryArmies[attacker].strength += rng.draw(4) + rng.draw(4);
        civilWarStory.politicsLevel = 0;
      } else {
        territorychange = minInt(
          rng.draw(8) + rng.draw(8),
          revolutionaryArmies[defender].mapcoverage,
        );
        civilWarStory.politicsLevel = 1;
        civilWarStory.violenceLevel = territorychange;
      }
    } else if (combatroll > 10) {
      civilWarStory.positive = 1;
      if (dstrength > 0) {
        revolutionaryArmies[defender].strength -= rng.draw(6) + rng.draw(6);
        revolutionaryArmies[attacker].strength += rng.draw(2) + rng.draw(2);
        civilWarStory.politicsLevel = 0;
      } else {
        territorychange = minInt(
          rng.draw(4) + rng.draw(4),
          revolutionaryArmies[defender].mapcoverage,
        );
        civilWarStory.politicsLevel = 1;
        civilWarStory.violenceLevel = territorychange;
      }
    } else if (combatroll < -30) {
      civilWarStory.positive = -2;
      if (astrength > 0) {
        revolutionaryArmies[attacker].strength -= rng.draw(12) + rng.draw(12);
        revolutionaryArmies[defender].strength += rng.draw(4) + rng.draw(4);
        civilWarStory.politicsLevel = 0;
      } else {
        territorychange = minInt(
          rng.draw(8) + rng.draw(8),
          revolutionaryArmies[attacker].mapcoverage,
        );
        civilWarStory.politicsLevel = 1;
        civilWarStory.violenceLevel = territorychange;
      }
    } else if (combatroll < -10) {
      civilWarStory.positive = -1;
      if (astrength > 0) {
        revolutionaryArmies[attacker].strength -= rng.draw(6) + rng.draw(6);
        revolutionaryArmies[defender].strength += rng.draw(2) + rng.draw(2);
        civilWarStory.politicsLevel = 0;
      } else {
        territorychange = minInt(
          rng.draw(8) + rng.draw(8),
          revolutionaryArmies[attacker].mapcoverage,
        );
        civilWarStory.politicsLevel = 1;
        civilWarStory.violenceLevel = territorychange;
      }
    } else {
      civilWarStory.positive = 0;
      civilWarStory.politicsLevel = 0;
      revolutionaryArmies[attacker].strength -= rng.draw(6) + rng.draw(6);
      revolutionaryArmies[defender].strength -= rng.draw(6) + rng.draw(6);
    }
    newsStories.add(civilWarStory);
    if (combatroll > 0) {
      for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
        if (locations[l].armyController == defender) {
          if (rng.draw(revolutionaryArmies[defender].mapcoverage) <
              territorychange) {
            final cityCaptureStory = NewsStory();
            cityCaptureStory.type = NEWSSTORY_CIVILWAR_CITYCAPTURED;
            cityCaptureStory.attackerArmyName.setText(
              revolutionaryArmies[attacker].name.toString(),
            );
            cityCaptureStory.defenderArmyName.setText(
              revolutionaryArmies[defender].name.toString(),
            );
            cityCaptureStory.loc = l;
            newsStories.add(cityCaptureStory);
            locations[l].armyController = attacker;
          }
        }
      }
      // Territory changes hands now, now that cities have been marked.
      revolutionaryArmies[attacker].mapcoverage += territorychange;
      revolutionaryArmies[defender].mapcoverage -= territorychange;
      if (revolutionaryArmies[defender].mapcoverage == 0) {
        final armyDefeatedStory = NewsStory();
        armyDefeatedStory.type = NEWSSTORY_CIVILWAR_ARMYVANQUISHED;
        armyDefeatedStory.attackerArmyName.setText(
          revolutionaryArmies[attacker].name.toString(),
        );
        armyDefeatedStory.defenderArmyName.setText(
          revolutionaryArmies[defender].name.toString(),
        );
        newsStories.add(armyDefeatedStory);
      }
    } else {
      for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
        if (locations[l].armyController == attacker) {
          if (rng.draw(revolutionaryArmies[attacker].mapcoverage) <
              territorychange) {
            final cityCaptureStory = NewsStory();
            cityCaptureStory.type = NEWSSTORY_CIVILWAR_CITYCAPTURED;
            cityCaptureStory.attackerArmyName.setText(
              revolutionaryArmies[defender].name.toString(),
            );
            cityCaptureStory.defenderArmyName.setText(
              revolutionaryArmies[attacker].name.toString(),
            );
            cityCaptureStory.loc = l;
            newsStories.add(cityCaptureStory);
            locations[l].armyController = defender;
          }
        }
      }
      // Territory changes hands now, now that cities have been marked.
      revolutionaryArmies[defender].mapcoverage += territorychange;
      revolutionaryArmies[attacker].mapcoverage -= territorychange;
      if (revolutionaryArmies[attacker].mapcoverage == 0) {
        final armyDefeatedStory = NewsStory();
        armyDefeatedStory.type = NEWSSTORY_CIVILWAR_ARMYVANQUISHED;
        armyDefeatedStory.attackerArmyName.setText(
          revolutionaryArmies[defender].name.toString(),
        );
        armyDefeatedStory.defenderArmyName.setText(
          revolutionaryArmies[attacker].name.toString(),
        );
        armyDefeatedStory.siegetype = attacker;
        newsStories.add(armyDefeatedStory);
      }
    }
  }
}
