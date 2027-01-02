// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension DailyRecruitRules on TerraSimulation {
  void getIssueEventString(FixedText str) {
    switch (rng.draw(VIEWNUM - 4)) {
      case VIEW_DRUGS:
        str.append(
          "a collection of studies on the health effects of marijuana",
        );
      case VIEW_MILITARY:
        str.append("a book on the history of military atrocities");
      case VIEW_UNITEDNATIONS:
        str.append("a documentary on a successful U.N. peackeeping effort");
      case VIEW_IMMIGRATION:
        str.append("a reality TV episode on the lives of immigrants");
      case VIEW_CIVILRIGHTS:
        str.append("a documentary on the civil rights struggle");
      case VIEW_WOMEN:
        str.append("a documentary on the women's rights struggle");
      case VIEW_SEXUALFREEDOM:
        str.append("a book on different kinds of sexual relationships");
      case VIEW_ATHLETICS:
        str.append("testimony of athletes on women's rights and sexuality");
      case VIEW_GAY:
        str.append("a documentary on the gay rights struggle");
      case VIEW_DEATHPENALTY:
        str.append("a research paper on abuses of the death penalty");
      case VIEW_TAXES:
        str.append("an economic paper on the flaws of trickle-down");
      case VIEW_NUCLEARPOWER:
        str.append("a video tour of the Chernobyl dead zone");
      case VIEW_ANIMALRESEARCH:
        str.append("a documentary on animal research");
      case VIEW_FOOD:
        str.append("a documentary on the food industry");
      case VIEW_POLICEBEHAVIOR:
        str.append("a hand-recorded video of police brutality");
      case VIEW_TORTURE:
        str.append("a government inquiry into military interrogations");
      case VIEW_PRISONS:
        str.append("a documentary on the prisoners' suffering");
      case VIEW_INTELLIGENCE:
        str.append("a documentary on privacy rights");
      case VIEW_FREESPEECH:
        str.append("a collection of banned books");
      case VIEW_PATRIOTISM:
        str.append("a documentary on patriotic American political activists");
      case VIEW_GENETICS:
        str.append("a video about genetic engineering accidents");
      case VIEW_JUSTICES:
        str.append("a Liberal policy paper inquiring into judicial decisions");
      case VIEW_GUNCONTROL:
        str.append("a book profiling school shootings");
      case VIEW_SWEATSHOPS:
        str.append("a hand-recorded video of unregulated sweatshops");
      case VIEW_POLLUTION:
        str.append("a leaked government paper on environmental conditions");
      case VIEW_CORPORATECULTURE:
        str.append("a documentary on life under corporate culture");
      case VIEW_CEOSALARY:
        str.append("a Liberal think-tank survey of top CEO salaries");
      case VIEW_ELECTIONS:
        str.append("a book on the history of election fraud");
      case VIEW_BIODIVERSITY:
        str.append("an old ");
        switch (rng.draw(5)) {
          case 0:
            str.append("wildlife ");
          case 1:
            str.append("flower ");
          case 2:
            str.append("butterfly ");
          case 3:
            str.append("bird ");
          case 4:
            str.append("plant ");
          default:
            str.append("bug ");
        }
        str.append("identification book with now-extinct species");
      case VIEW_RELIGION:
        str.append("a book about past forms of religious persecution");
      case VIEW_AMERINDIANS:
        str.append(
          "a novel about the struggle of ${amerindianName(false)}s to survive",
        );
      case VIEW_SUPERHUMANS:
        str.append("a leaked government document on controlling superhumans");
      case VIEW_AMRADIO:
        str.append("a collection of Conservative radio host rants");
      case VIEW_CABLENEWS:
        str.append("a collection of leaked Conservative cable news memos");
    }
  }

  Future<int> recruitmentActivity(Creature cr, Value<int> clearformess) async {
    clearformess.value = 1;
    final ocursite = curSite;
    curSite = cr.location;
    final type = cr.activity.arg;
    final difficulty = recruitFindDifficulty(type);
    final name = recruitName(type);
    if (type >= 0) {
      music.play(MUSIC_RECRUITING);
      cr.train(SKILL_STREETSENSE, 5, 99);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(0, 0, "Adventures in Liberal Recruitment");
      printCreatureInfo(cr, 255);
      makeDelimiter(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(10, 0, formatText("%s asks around for a %s...", [cr.name, name]));
      if (MonthWait.current == null) await getKey();
      int recruitCount = 0;
      if (difficulty < 10) {
        // Generate recruitment candidates
        for (recruitCount = 0; recruitCount < 5; recruitCount++) {
          if (recruitCount == 0 ||
              cr.skillRoll(SKILL_STREETSENSE) > difficulty + recruitCount * 2) {
            await makeCreature(encounters[recruitCount], type);
            encounters[recruitCount].nameCreature();
          } else {
            break;
          }
        }
      }
      if (recruitCount == 0) {
        textAt(
          11,
          0,
          formatText("%s was unable to track down a %s.", [cr.name, name]),
        );
        if (MonthWait.current == null) await getKey();
        curSite = ocursite;
        return 0;
      } else if (recruitCount == 1) {
        textAt(
          11,
          0,
          formatText("%s managed to set up a meeting with ", [cr.name]),
        );
        setAlignmentColor(encounters[0].align, false);
        addText(encounters[0].name);
        addAge(encounters[0]);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        addText(".");
        if (MonthWait.current == null) await getKey();
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        textAt(0, 0, "Adventures in Liberal Recruitment");
        printCreatureInfo(encounters[0], 255);
        makeDelimiter(8, 0);
        await talk(cr, 0);
      } else {
        while (true) {
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          textAt(0, 0, "Adventures in Liberal Recruitment");
          printCreatureInfo(cr, 255);
          makeDelimiter(8, 0);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          textAt(
            10,
            0,
            formatText("%s was able to get information on multiple people.", [
              cr.name,
            ]),
          );
          for (int i = 0; i < recruitCount; i++) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            textAt(12 + i, 0, formatText("%c - ", [Key.a + i]));
            setAlignmentColor(encounters[i].align, false);
            addText(encounters[i].name);
            addAge(encounters[i]);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          textAt(
            12 + recruitCount + 1,
            0,
            "Press enter or escape to call it a day.",
          );
          int c = await getKey();
          if (c == ENTER || c == ESC) {
            break;
          }
          c -= Key.a;
          if (c >= 0 && c < ENCMAX - 1 && encounters[c].exists) {
            final id = encounters[c].id;
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            textAt(0, 0, "Adventures in Liberal Recruitment");
            printCreatureInfo(encounters[c], 255);
            makeDelimiter(8, 0);
            await talk(cr, c);
            if (encounters[c].id == id) {
              deleteEncounter(c, 0);
            }
            recruitCount--;
            if (recruitCount <= 0) {
              break;
            }
          }
        }
      }
    }
    curSite = ocursite;
    return 1;
  }

  Future<int> completeRecruitMeeting(
    Recruitment r,
    int p,
    Value<int> clearformess,
  ) async {
    music.play(MUSIC_RECRUITING);
    clearformess.value = 1;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    if (pool[p].meetings++ > 5 && rng.draw(pool[p].meetings - 5) != 0) {
      addText(pool[p].name, gameLog);
      addText(" accidentally missed the meeting with ", gameLog);
      addText(r.recruit!.name, gameLog);
      move(1, 0);
      addText("due to multiple booking of recruitment sessions.", gameLog);
      gameLog.newline();
      move(3, 0);
      addText("Get it together, ", gameLog);
      addText(pool[p].name, gameLog);
      addText("!", gameLog);
      gameLog.nextMessage();
      await acknowledge(screen.text(0, 1));
      return 1;
    }
    addText("Meeting with ", gameLog);
    addText(r.recruit!.name, gameLog);
    addText(", ", gameLog);
    addText(r.recruit!.getTypeName(), gameLog);
    addText(", ", gameLog);
    addText(locations[r.recruit!.location].name, gameLog);
    gameLog.newline();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    printFunds(0, 1, "Money: ");
    printCreatureInfo(r.recruit, 255);
    makeDelimiter(8, 0);
    move(10, 0);
    addText(r.recruit!.name);
    switch (r.eagerness()) {
      case 1:
        addText(" will take a lot of persuading.");
      case 2:
        addText(" is interested in learning more.");
      case 3:
        addText(" feels something needs to be done.");
      default:
        if (r.eagerness() >= 4) {
          addText(" is ready to fight for the Liberal Cause.");
        } else {
          addText(" kind of regrets agreeing to this.");
        }
    }
    move(11, 0);
    addText("How should ");
    addText(pool[p].name);
    addText(" approach the situation?");
    move(13, 0);
    if (ledger.getFunds() < 50) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
    }
    addText("A - Spend \$50 on props and a book for them to keep afterward.");
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(14, 0);
    addText("B - Just casually chat with them and discuss politics.");
    move(15, 0);
    if (subordinatesLeft(pool[p]) != 0 && r.eagerness() >= 4) {
      addText("C - Offer to let ");
      addText(r.recruit!.name);
      addText(" join the LCS as a full member.");
    } else if (subordinatesLeft(pool[p]) == 0) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText("C - ");
      addText(pool[p].name);
      addText(" needs more Juice to recruit.");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    } else {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText("C - ");
      addText(r.recruit!.name);
      addText(" isn't ready to join the LCS.");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    }
    move(16, 0);
    addText("D - Break off the meetings.");
    int y = 18;
    while (true) {
      final run = MonthWait.current;
      if (run != null) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true);
        textAt(24, 0, 'Fast-forward paused');
        final label = run.stopAfterTurn
            ? 'Esc - Continue to next month'
            : 'Esc - Stop after this turn  ';
        setColor(COLOR_WHITE, COLOR_BLACK, false);
        textAt(24, 23, label);
        markChoice(24, 23, label.length, ESC);
      }
      final c = await getKey();
      if (run != null && c == ESC) {
        run.stopAfterTurn = !run.stopAfterTurn;
        continue;
      }
      if (c == Key.c && subordinatesLeft(pool[p]) != 0 && r.eagerness() >= 4) {
        move(y, 0);
        addText(pool[p].name, gameLog);
        addText(" offers to let ", gameLog);
        addText(r.recruit!.name, gameLog);
        addText(" join the Liberal Crime Squad.", gameLog);
        gameLog.newline();
        await acknowledge();
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(y += 2, 0);
        addText(r.recruit!.name, gameLog);
        addText(" accepts, and is eager to get started.", gameLog);
        gameLog.nextMessage();
        await liberalize(r.recruit!, false);
        await acknowledge(
          "${r.recruit!.name} accepted ${pool[p].name}'s recruitment offer.",
        );
        pool.add(r.recruit!);
        erase();
        await sleeperizePrompt(r.recruit!, pool[p], 6);
        r.recruit!.hireId = pool[p].id;
        pool[p].train(SKILL_PERSUASION, 25, 99);
        r.recruit = null;
        statRecruits++;
        return 1;
      }
      if (c == Key.b || c == Key.a && ledger.getFunds() >= 50) {
        if (c == Key.a) {
          ledger.subtractFunds(50, EXPENSE_RECRUITMENT);
        }
        pool[p].train(
          SKILL_PERSUASION,
          math.max(12 - pool[p].getSkill(SKILL_PERSUASION), 5),
          99,
        );
        pool[p].train(
          SKILL_SCIENCE,
          math.max(
            r.recruit!.getSkill(SKILL_SCIENCE) -
                pool[p].getSkill(SKILL_SCIENCE),
            0,
          ),
          99,
        );
        pool[p].train(
          SKILL_RELIGION,
          math.max(
            r.recruit!.getSkill(SKILL_RELIGION) -
                pool[p].getSkill(SKILL_RELIGION),
            0,
          ),
          99,
        );
        pool[p].train(
          SKILL_LAW,
          math.max(
            r.recruit!.getSkill(SKILL_LAW) - pool[p].getSkill(SKILL_LAW),
            0,
          ),
          99,
        );
        pool[p].train(
          SKILL_BUSINESS,
          math.max(
            r.recruit!.getSkill(SKILL_BUSINESS) -
                pool[p].getSkill(SKILL_BUSINESS),
            0,
          ),
          99,
        );
        final libPersuasiveness =
            pool[p].getSkill(SKILL_BUSINESS) +
            pool[p].getSkill(SKILL_SCIENCE) +
            pool[p].getSkill(SKILL_RELIGION) +
            pool[p].getSkill(SKILL_LAW) +
            pool[p].getAttribute(ATTRIBUTE_INTELLIGENCE, true);
        int recruitReluctance =
            5 +
            r.recruit!.getSkill(SKILL_BUSINESS) +
            r.recruit!.getSkill(SKILL_SCIENCE) +
            r.recruit!.getSkill(SKILL_RELIGION) +
            r.recruit!.getSkill(SKILL_LAW) +
            r.recruit!.getAttribute(ATTRIBUTE_WISDOM, true) +
            r.recruit!.getAttribute(ATTRIBUTE_INTELLIGENCE, true);
        if (libPersuasiveness > recruitReluctance) {
          recruitReluctance = 0;
        } else {
          recruitReluctance -= libPersuasiveness;
        }
        int difficulty = recruitReluctance;
        final str = FixedText(75);
        str.setText("");
        if (c == Key.a) {
          difficulty -= 5;
          move(y++, 0);
          addText(pool[p].name, gameLog);
          addText(" shares ", gameLog);
          getIssueEventString(str);
          addText(str, gameLog);
          addText(".", gameLog);
          gameLog.newline();
          await acknowledge();
        } else {
          move(y++, 0);
          addText(pool[p].name, gameLog);
          addText(" explains ", gameLog);
          addText(pool[p].hisher(), gameLog);
          addText(" views on ", gameLog);
          addText(getView(rng.draw(VIEWNUM - 4), true), gameLog);
          addText(".", gameLog);
          gameLog.newline();
          await acknowledge();
        }
        // Liberals with juice increase difficulty as if their Wisdom were increased by said juice
        final beforeJuice = difficulty;
        if (r.recruit!.juice >= 10) {
          if (r.recruit!.juice < 50) {
            difficulty += 1;
          } else if (r.recruit!.juice < 100) {
            difficulty =
                (difficulty +
                        (2.0 +
                            0.10000000000000001 *
                                r.recruit!
                                    .getAttribute(ATTRIBUTE_WISDOM, false)
                                    .toDouble()))
                    .truncate();
          } else if (r.recruit!.juice < 200) {
            difficulty =
                (difficulty +
                        (3.0 +
                            0.20000000000000001 *
                                r.recruit!
                                    .getAttribute(ATTRIBUTE_WISDOM, false)
                                    .toDouble()))
                    .truncate();
          } else if (r.recruit!.juice < 500) {
            difficulty =
                (difficulty +
                        (4.0 +
                            0.29999999999999999 *
                                r.recruit!
                                    .getAttribute(ATTRIBUTE_WISDOM, false)
                                    .toDouble()))
                    .truncate();
          } else if (r.recruit!.juice < 1000) {
            difficulty =
                (difficulty +
                        (5.0 +
                            0.40000000000000002 *
                                r.recruit!
                                    .getAttribute(ATTRIBUTE_WISDOM, false)
                                    .toDouble()))
                    .truncate();
          } else {
            difficulty =
                (difficulty +
                        (6.0 +
                            0.5 *
                                r.recruit!
                                    .getAttribute(ATTRIBUTE_WISDOM, false)
                                    .toDouble()))
                    .truncate();
          }
        }
        difficulty =
            beforeJuice +
            rules.scale(
              CampaignRule.juiceSocialPercent,
              difficulty - beforeJuice,
            );
        if (difficulty > 18) {
          difficulty = 18;
        }
        if (pool[p].skillCheck(SKILL_PERSUASION, difficulty)) {
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          if (r.level < 127) {
            r.level++;
          }
          if (r.eagerness1 < 127) {
            r.eagerness1++;
          }
          move(y++, 0);
          addText(r.recruit!.name, gameLog);
          addText(" found ", gameLog);
          addText(pool[p].name, gameLog);
          addText("'s views to be insightful.", gameLog);
          gameLog.newline();
          move(y++, 0);
          addText("They'll definitely meet again tomorrow.", gameLog);
          gameLog.nextMessage();
        } else if (pool[p].skillCheck(SKILL_PERSUASION, difficulty)) {
          if (r.level < 127) {
            r.level++;
          }
          if (r.eagerness1 > -128) {
            r.eagerness1--;
          }
          move(y++, 0);
          addText(r.recruit!.name, gameLog);
          addText(" is skeptical about some of ", gameLog);
          addText(pool[p].name, gameLog);
          addText("'s arguments.", gameLog);
          gameLog.newline();
          move(y++, 0);
          addText("They'll meet again tomorrow.", gameLog);
          gameLog.nextMessage();
        } else {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          move(y++, 0);
          if (r.recruit!.talkreceptive() && r.recruit!.align == ALIGN_LIBERAL) {
            addText(r.recruit!.name, gameLog);
            addText(" isn't convinced ", gameLog);
            addText(pool[p].name, gameLog);
            addText(" really understands the problem.", gameLog);
            gameLog.newline();
            move(y++, 0);
            addText("Maybe ", gameLog);
            addText(pool[p].name, gameLog);
            addText(" needs more experience.", gameLog);
            gameLog.nextMessage();
          } else {
            addText(pool[p].name, gameLog);
            addText(" comes off as slightly insane.", gameLog);
            gameLog.newline();
            move(y++, 0);
            addText(
              "This whole thing was a mistake. There won't be another meeting.",
              gameLog,
            );
            gameLog.nextMessage();
          }
          await acknowledge("${r.recruit!.name} ended recruitment talks.");
          return 1;
        }
        await acknowledge("${r.recruit!.name} agreed to meet again.");
        return 0;
      }
      if (c == Key.d) {
        return 1;
      }
    }
  }
}
