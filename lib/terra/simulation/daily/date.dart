// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension DailyDateRules on TerraSimulation {
  // Render the evening outfit without unequipping the real companion.
  Creature datePreview(Creature person) {
    final preview = Creature.copy(this, person);
    preview.dropWeaponsAndClips(null);
    final athletic =
        person.type == CREATURE_TERRAVITAE_STUDENT ||
        person.type == CREATURE_TERRAVITAE_SPOUSE ||
        person.type == CREATURE_TERRAVITAE_AGENT ||
        person.type == CREATURE_TERRAVITAE_LEADER;
    final outfit = armorTypeIndex(athletic ? "ARMOR_SWIM" : "ARMOR_CLOTHES");
    preview.giveArmor(Armor(this, armorTypes[outfit], 1, 1), null);
    return preview;
  }

  void startVacation(DatingSession session, int index) {
    final companion = session.date[index];
    session.date
      ..clear()
      ..add(companion);
    session.timeleft = 7;
  }

  // Handles the result of a date or vacation
  Future<int> dateResult(
    int aroll,
    int troll,
    DatingSession d,
    int e,
    int p,
    int y,
  ) async {
    music.play(MUSIC_DATING);
    const s = "";
    if (aroll > troll) {
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(y, 0);
      y++;
      addText(d.date[e].name, gameLog);
      addText(" is quite taken with ", gameLog);
      addText(pool[p].name, gameLog);
      addText("'s unique life philosophy...", gameLog);
      gameLog.newline();
      await acknowledge();
      if (loveSlavesLeft(pool[p]) <= 0) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        move(y++, 0);
        addText("But ", gameLog);
        addText(pool[p].name, gameLog);
        addText(" is already dating ", gameLog);
        int numRelationships = loveSlaves(pool[p]);
        if (pool[p].flag & CREATUREFLAG_LOVESLAVE != 0) {
          numRelationships++;
        }
        if (numRelationships == 1) {
          addText("someone!", gameLog);
        } else {
          addText("$numRelationships people!", gameLog);
        }
        gameLog.newline();
        move(y++, 0);
        addText(pool[p].name, gameLog);
        addText(" isn't seductive enough to juggle ", gameLog);
        if (numRelationships == 1) {
          addText("another", gameLog);
        } else {
          addText("yet another", gameLog);
        }
        addText(" relationship.", gameLog);
        gameLog.newline();
        await acknowledge();
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y++, 0);
        addText(
          "It was fun though. They agree to part ways amicably.",
          gameLog,
        );
        gameLog.nextMessage();
        await acknowledge(
          "${pool[p].name} and ${d.date[e].name} parted amicably.",
        );
        removeEntry(d.date, e);
        return DATERESULT_BREAKUP;
      }
      if (rng.draw((aroll - troll) ~/ 2) >
          d.date[e].getAttribute(ATTRIBUTE_WISDOM, true)) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(y, 0);
        y++;
        addText("In fact, ", gameLog);
        addText(d.date[e].name, gameLog);
        addText(" is ", gameLog);
        addText(pool[p].name, gameLog);
        addText("'s totally unconditional love-slave!", gameLog);
        gameLog.nextMessage();
        // Get map of their workplace
        locations[d.date[e].workLocation].mapped = true;
        locations[d.date[e].workLocation].hidden = false;
        await acknowledge("${d.date[e].name} agreed to join ${pool[p].name}.");
        d.date[e].flag |= CREATUREFLAG_LOVESLAVE;
        d.date[e].hireId = pool[p].id;
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("The Self-Nullifying Infatuation of ");
        addText(d.date[e].properName);
        move(2, 0);
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        addText("What name will you use for this ");
        addText(d.date[e].getTypeName());
        addText(" in its presence?");
        move(3, 0);
        addText("If you do not enter anything, their real name will be used.");
        await enterName(
          4,
          0,
          d.date[e].name,
          CREATURE_NAMELEN,
          d.date[e].properName.toString(),
        );
        pool.add(d.date[e]);
        await sleeperizePrompt(d.date[e], pool[p], 8);
        await checkForSexualCrimes(pool[p], d.date[e], upperL);
        await checkMovieInspiration(
          checkDateForMovieProbability(pool[p], d.date[e], 1),
          await getDatingMovieGenre(1, 2, true, true, pool[p], d.date[e]),
          await getMovieViewForCreature(pool[p]),
          await getMovieViewForCreature(d.date[e]),
          checkDateMovieAlignment(pool[p], d.date[e]),
          INSPIRATION_DATING,
          -1,
          1,
        );
        statRecruits++;
        d.date.removeAt(e);
        // Check to determine if murderers are offended
        await checkMurdererOffense(LAWFLAG_ADULTERY);
        return DATERESULT_JOINED;
      } else {
        if (d.date[e].align == ALIGN_CONSERVATIVE &&
            d.date[e].getAttribute(ATTRIBUTE_WISDOM, false) > 3) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          y++;
          move(y++, 0);
          addText(
            "$s${pool[p].name} is slowly warming ${d.date[e].name}'s frozen Conservative heart.",

            gameLog,
          );
          gameLog.newline();
          move(y++, 0);
          d.date[e].adjustAttribute(ATTRIBUTE_WISDOM, -1);
          d.date[e].adjustAttribute(ATTRIBUTE_HEART, 1);
        } else if (d.date[e].getAttribute(ATTRIBUTE_WISDOM, false) > 3) {
          d.date[e].adjustAttribute(ATTRIBUTE_WISDOM, -1);
        } else if (!locations[d.date[e].workLocation].mapped &&
            rng.draw(d.date[e].getAttribute(ATTRIBUTE_WISDOM, false)) == 0) {
          y++;
          move(y++, 0);
          addText(
            "$s${d.date[e].name} turns the topic of discussion to the ${locations[d.date[e].workLocation].name}.",

            gameLog,
          );
          gameLog.newline();
          move(y++, 0);
          if (!(locations[d.date[e].workLocation].type <=
              SITE_RESIDENTIAL_SHELTER)) {
            addText(pool[p].name, gameLog);
            addText(
              " was able to create a map of the site with this information.",
              gameLog,
            );
            gameLog.newline();
            y++;
          } else {
            addText(pool[p].name, gameLog);
            addText(" knows all about that already.", gameLog);
            gameLog.newline();
            y++;
          }
          locations[d.date[e].workLocation].mapped = true;
          locations[d.date[e].workLocation].hidden = false;
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y++, 0);
        addText("They'll meet again tomorrow.", gameLog);
        gameLog.nextMessage();
        await acknowledge("${pool[p].name} will meet ${d.date[e].name} again.");
        return DATERESULT_MEETTOMORROW;
      }
    } else if (aroll == troll) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(y++, 0);
      addText(d.date[e].name, gameLog);
      addText(" seemed to have fun, but left early", gameLog);
      move(y++, 0);
      switch (rng.draw(4)) {
        case 0:
          addText("$s to wash ${d.date[e].hisher()} hair.", gameLog);
        case 1:
          addText(" due to an allergy attack.", gameLog);
        case 2:
          addText(" due to an early meeting tomorrow.", gameLog);
        case 3:
          addText(
            "$s to catch ${d.date[e].hisher()} favourite TV show.",
            gameLog,
          );
        case 4:
          addText("$s to take care of ${d.date[e].hisher()} pet", gameLog);
          switch (rng.draw(3 + (laws[LAW_ANIMALRESEARCH] == -2 ? 1 : 0))) {
            case 0:
              addText(" cat.", gameLog);
            case 1:
              addText(" dog.", gameLog);
            case 2:
              addText(" fish.", gameLog);
            case 3:
              addText(" six-legged pig.", gameLog);
          }
        case 5:
          addText(" to go to a birthday party.", gameLog);
        case 6:
          addText("$s to recharge ${d.date[e].hisher()} cell phone.", gameLog);
      }
      move(y++, 0);
      addText("They'll meet again tomorrow.", gameLog);
      gameLog.nextMessage();
      await acknowledge("${pool[p].name} will meet ${d.date[e].name} again.");
      return DATERESULT_MEETTOMORROW;
    } else {
      // WISDOM POSSIBLE INCREASE
      if (d.date[e].align == -1 && aroll < troll ~/ 2) {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(y++, 0);
        addText("Talking with ", gameLog);
        addText(d.date[e].name, gameLog);
        addText(" actually curses ", gameLog);
        addText(pool[p].name, gameLog);
        addText("'s mind with wisdom!!!", gameLog);
        gameLog.newline();
        pool[p].adjustAttribute(ATTRIBUTE_WISDOM, 1);
        if (d.date[e].getSkill(SKILL_RELIGION) >
            pool[p].getSkill(SKILL_RELIGION)) {
          pool[p].train(
            SKILL_RELIGION,
            20 *
                (d.date[e].getSkill(SKILL_RELIGION) -
                    pool[p].getSkill(SKILL_RELIGION)),
            99,
          );
        }
        if (d.date[e].getSkill(SKILL_SCIENCE) >
            pool[p].getSkill(SKILL_SCIENCE)) {
          pool[p].train(
            SKILL_SCIENCE,
            20 *
                (d.date[e].getSkill(SKILL_SCIENCE) -
                    pool[p].getSkill(SKILL_SCIENCE)),
            99,
          );
        }
        if (d.date[e].getSkill(SKILL_BUSINESS) >
            pool[p].getSkill(SKILL_BUSINESS)) {
          pool[p].train(
            SKILL_BUSINESS,
            20 *
                (d.date[e].getSkill(SKILL_BUSINESS) -
                    pool[p].getSkill(SKILL_BUSINESS)),
            99,
          );
        }
        await acknowledge("${pool[p].name} learned from ${d.date[e].name}.");
      }
      // If your squad member is wanted by the police, a conservative who breaks up with
      // them has a 1 in 50 chance of ratting them out, unless the person being dated is law
      // enforcement, prison guard, or agent, in which case there is a 1 in 4 chance. -Fox
      if (isCriminal(pool[p]) &&
          (rng.draw(50) == 0 ||
              rng.draw(2) != 0 && d.date[e].kidnapResistant())) {
        move(y++, 0);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText(d.date[e].name, gameLog);
        addText(
          " was leaking information to the police the whole time!",
          gameLog,
        );
        await getKey();
        move(y++, 0);
        // 3/4 chance of being arrested if less than 50 juice,
        // 1/2 chance of being arrested if more than 50 juice
        if (pool[p].juice < 50 && rng.draw(2) != 0 || rng.draw(2) != 0) {
          // Find the police station
          final ps = findPoliceStationFor(pool[p]);
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          addText(pool[p].name, gameLog);
          addText(" has been arrested.", gameLog);
          gameLog.nextMessage();
          removeSquadInfo(pool[p]);
          pool[p].carId = -1;
          pool[p].location = ps;
          pool[p].dropWeaponsAndClips(null);
          pool[p].activity.type = ACTIVITY_NONE;
          await getKey();
          removeEntry(d.date, e);
          return DATERESULT_ARRESTED;
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText("But ", gameLog);
          addText(pool[p].name, gameLog);
          addText(" escapes the police ambush!", gameLog);
          gameLog.nextMessage();
        }
      } else {
        final ls = loveSlaves(pool[p]);
        if (ls > 0 && rng.draw(2) != 0) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          move(y++, 0);
          addText(
            "${s}The date starts well, but goes horribly wrong when ${d.date[e].name}",
            gameLog,
          );
          move(y++, 0);
          addText("${s}notices ${pool[p].name}'s ", gameLog);
          switch (ls) {
            case 5:
              addText("awe-inspiring ", gameLog);
            case 4:
              addText("intricate ", gameLog);
            case 3:
              addText("complicated ", gameLog);
            case 2:
              addText("detailed ", gameLog);
            case 1:
              break;
            default:
              addText("mind-bending ", gameLog);
          }
          addText("${s}schedule for keeping ${d.date[e].himher()}", gameLog);
          addText("$s from meeting ", gameLog);
          move(y++, 0);
          int lsfound = 0;
          for (int q = 0; q < pool.length; q++) {
            if (pool[q].hireId == pool[p].id &&
                pool[q].alive &&
                pool[q].flag & CREATUREFLAG_LOVESLAVE != 0) {
              lsfound++;
              if (lsfound == 1) {
                addText(pool[q].name, gameLog);
              } else if (lsfound < ls) {
                addText("$s, ${pool[q].name}", gameLog);
              } else {
                addText("$s and ${pool[q].name}", gameLog);
              }
            }
          }
          addText(".", gameLog);
          gameLog.newline();
          move(y++, 0);
        } else {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
          move(y++, 0);
          addText(d.date[e].name, gameLog);
          addText(" can sense that things just aren't working out.", gameLog);
          gameLog.newline();
          move(y++, 0);
        }
        addText("This relationship is over.", gameLog);
        gameLog.nextMessage();
      }
      await acknowledge(
        "${pool[p].name} and ${d.date[e].name} stopped dating.",
      );
      removeEntry(d.date, e);
      return DATERESULT_BREAKUP;
    }
  }

  Future<int> completeVacation(
    DatingSession d,
    int p,
    Value<int> clearformess,
  ) async {
    music.play(MUSIC_DATING);
    const e = 0;
    clearformess.value = 1;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText(pool[p].name, gameLog);
    addText(" is back from vacation.", gameLog);
    gameLog.nextMessage();
    // Temporarily make the date Conservative so that high-juice liberals aren't trivial to seduce
    final datealignment = d.date[e].align;
    d.date[e].align = -1;
    int aroll = (pool[p].skillRoll(SKILL_SEDUCTION) * 2).toSigned(16);
    int troll = d.date[e].attributeRoll(ATTRIBUTE_WISDOM);
    d.date[e].align = datealignment;
    pool[p].train(SKILL_SEDUCTION, rng.draw(11) + 15, 99);
    int thingsincommon = 0;
    for (int s = 0; s < SKILLNUM; s++) {
      if (d.date[e].getSkill(s) >= 1 && pool[p].getSkill(s) >= 1) {
        // Has a skill that is at least half the same skill of the other person on the date.
        if (d.date[e].getSkill(s) <= pool[p].getSkill(s) * 2) {
          thingsincommon++;
        }
      }
    }
    aroll += thingsincommon * 3;
    pool[p].train(
      SKILL_SCIENCE,
      math.max(
        d.date[e].getSkill(SKILL_SCIENCE) - pool[p].getSkill(SKILL_SCIENCE),
        0,
      ),
      99,
    );
    pool[p].train(
      SKILL_RELIGION,
      math.max(
        d.date[e].getSkill(SKILL_RELIGION) - pool[p].getSkill(SKILL_RELIGION),
        0,
      ),
      99,
    );
    pool[p].train(
      SKILL_BUSINESS,
      math.max(
        d.date[e].getSkill(SKILL_BUSINESS) - pool[p].getSkill(SKILL_BUSINESS),
        0,
      ),
      99,
    );
    if (d.date[e].skillRoll(SKILL_BUSINESS) != 0) {
      troll += d.date[e].skillRoll(SKILL_BUSINESS);
      aroll += pool[p].skillRoll(SKILL_BUSINESS);
    }
    if (d.date[e].skillRoll(SKILL_RELIGION) != 0) {
      troll += d.date[e].skillRoll(SKILL_RELIGION);
      aroll += pool[p].skillRoll(SKILL_RELIGION);
    }
    if (d.date[e].skillRoll(SKILL_SCIENCE) != 0) {
      troll += d.date[e].skillRoll(SKILL_SCIENCE);
      aroll += pool[p].skillRoll(SKILL_SCIENCE);
    }
    switch (await dateResult(aroll, troll, d, e, p, 2)) {
      case DATERESULT_BREAKUP:
        await checkMovieInspiration(
          checkDateForMovieProbability(pool[p], d.date[e], 8),
          await getDatingMovieGenre(3, 1, true, false, pool[p], d.date[e]),
          await getMovieViewForCreature(pool[p]),
          await getMovieViewForCreature(d.date[e]),
          ALIGN_CONSERVATIVE,
          INSPIRATION_DATING,
          -1,
          1,
        );
        return 1;
      case DATERESULT_JOINED:
        await checkMovieInspiration(
          checkDateForMovieProbability(pool[p], d.date[e], 8),
          await getDatingMovieGenre(1, 3, true, false, pool[p], d.date[e]),
          await getMovieViewForCreature(pool[p]),
          await getMovieViewForCreature(d.date[e]),
          ALIGN_ELITELIBERAL,
          INSPIRATION_DATING,
          -1,
          1,
        );
        return 1;
      case DATERESULT_ARRESTED:
        await checkMovieInspiration(
          checkDateForMovieProbability(pool[p], d.date[e], 8),
          await getDatingMovieGenre(3, 1, true, false, pool[p], d.date[e]),
          await getMovieViewForCreature(pool[p]),
          await getMovieViewForCreature(d.date[e]),
          ALIGN_ARCHCONSERVATIVE,
          INSPIRATION_DATING,
          -1,
          1,
        );
        return 1;
      case DATERESULT_MEETTOMORROW:
      default:
        await checkForSexualCrimes(pool[p], d.date[e], Key.v);
        await checkMovieInspiration(
          checkDateForMovieProbability(pool[p], d.date[e], 4),
          await getDatingMovieGenre(3, 1, true, false, pool[p], d.date[e]),
          await getMovieViewForCreature(pool[p]),
          await getMovieViewForCreature(d.date[e]),
          ALIGN_MODERATE,
          INSPIRATION_DATING,
          -1,
          1,
        );
        return 0;
    }
  }

  Future<int> completeDate(
    DatingSession d,
    int p,
    Value<int> clearformess,
  ) async {
    music.play(MUSIC_DATING);
    int e = 0;
    clearformess.value = 1;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText(pool[p].name, gameLog);
    addText(" has ", gameLog);
    if (d.date.length == 1) {
      if (pool[p].clinic != 0) {
        addText("a \"hot\" date with ", gameLog);
      } else {
        addText("a hot date with ", gameLog);
      }
    } else {
      addText("dates to manage with ", gameLog);
    }
    for (e = 0; e < d.date.length; e++) {
      addText(d.date[e].name, gameLog);
      if (e <= d.date.length - 3) {
        addText(", ", gameLog);
      } else if (e == d.date.length - 2) {
        addText(" and ", gameLog);
      } else {
        if (pool[p].clinic > 0) {
          addText(" at ", gameLog);
          addText(locations[pool[p].location].name, gameLog);
        }
        addText(".", gameLog);
      }
    }
    gameLog.newline();
    await acknowledge();
    if (d.date.length > 1 && rng.draw(d.date.length > 2 ? 4 : 6) == 0) {
      switch (rng.draw(3)) {
        case 0:
          move(2, 0);
          if (d.date.length > 2) {
            addText(
              "Unfortunately, they all know each other and had been discussing",
              gameLog,
            );
          } else {
            addText(
              "Unfortunately, they know each other and had been discussing",
              gameLog,
            );
          }
          move(3, 0);
          addText(pool[p].name, gameLog);
          addText(".  An ambush was set for the lying dog...", gameLog);
          gameLog.newline();
          await acknowledge();
        case 1:
          move(2, 0);
          if (d.date.length > 2) {
            addText(
              "Unfortunately, they all turn up at the same time.",
              gameLog,
            );
          } else {
            addText("Unfortunately, they turn up at the same time.", gameLog);
          }
          gameLog.newline();
          move(3, 0);
          addText("Ruh roh...", gameLog);
          gameLog.newline();
          await acknowledge();
        default:
          move(2, 0);
          addText(pool[p].name, gameLog);
          if (d.date.length > 2) {
            addText(
              formatText(
                " realizes %s has committed to eating %d meals at once.",
                [pool[p].heshe(), d.date.length],
              ),
              gameLog,
            );
          } else {
            addText(" mixes up the names of ", gameLog);
            addText(d.date[0].name, gameLog);
            addText(" and ", gameLog);
            addText(d.date[1].name, gameLog);
            gameLog.newline();
          }
          move(3, 0);
          addText("Things go downhill fast.", gameLog);
          gameLog.newline();
          await acknowledge();
      }
      const List<String> dateFail = <String>[
        " is publicly humiliated. runs away.",
        " escapes through the bathroom window.",
        " spends the night getting drunk alone.",
        " gets chased out by an angry mob.",
        " gets stuck washing dishes all night.",
        " is rescued by a passing Elite Liberal.",
        " makes like a tree and leaves.",
      ];
      move(5, 0);
      addText(pool[p].name, gameLog);
      addText(rng.pick(dateFail), gameLog);
      addJuice(pool[p], -5, -50);
      gameLog.nextMessage();
      await acknowledge("${pool[p].name}'s overlapping dates went badly.");
      await checkMovieInspiration(
        checkDateForMovieProbability(pool[p], d.date[0], 4),
        await getDatingMovieGenre(1, 3, false, false, pool[p], d.date[e]),
        await getMovieViewForCreature(pool[p]),
        await getMovieViewForCreature(d.date[0]),
        ALIGN_CONSERVATIVE,
        INSPIRATION_DATING,
        -1,
        1,
      );
      return 1;
    }
    for (e = d.date.length - 1; e >= 0; e--) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Seeing ");
      addText(d.date[e].name, gameLog);
      addText(", ", gameLog);
      addText(d.date[e].getTypeName(), gameLog);
      addText(", ", gameLog);
      addText(locations[d.date[e].workLocation].getName(0, true), gameLog);
      gameLog.newline();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      printCreatureInfo(datePreview(d.date[e]), 255);
      makeDelimiter(8, 0);
      move(10, 0);
      addText("How should ");
      addText(pool[p].name);
      addText(" approach the situation?");
      if (ledger.getFunds() >= 100 && pool[p].clinic == 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(11, 0);
      addText("A - Spend a hundred bucks tonight to get the ball rolling.");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(12, 0);
      addText("B - Try to get through the evening without spending a penny.");
      if (pool[p].clinic == 0 && pool[p].blood == 100) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(13, 0);
      if (pool[p].blood == 100) {
        addText(
          "C - Spend a week on a cheap vacation (stands up any other dates).",
        );
      } else {
        addText("C - Spend a week on a cheap vacation (must be uninjured).");
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(14, 0);
      addText("D - Break it off.");
      if (d.date[e].align == -1 && pool[p].clinic == 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(15, 0);
        addText("E - Just kidnap the Conservative bitch.");
      }
      int thingsincommon = 0;
      for (int s = 0; s < SKILLNUM; s++) {
        if (d.date[e].getSkill(s) >= 1 && pool[p].getSkill(s) >= 1) {
          // Has a skill that is at least half the same skill of the other person on the date.
          if (d.date[e].getSkill(s) <= pool[p].getSkill(s) * 2) {
            thingsincommon++;
          }
        }
      }
      while (true) {
        final c = await getKey();
        int aroll = pool[p].skillRoll(SKILL_SEDUCTION);
        int troll = d.date[e].attributeRoll(ATTRIBUTE_WISDOM);
        if (d.date[e].align == ALIGN_CONSERVATIVE) {
          troll += rules.scale(
            CampaignRule.juiceSocialPercent,
            troll * (d.date[e].juice ~/ 100),
          );
        } else if (d.date[e].align == ALIGN_MODERATE) {
          troll += rules.scale(
            CampaignRule.juiceSocialPercent,
            troll * (d.date[e].juice ~/ 150),
          );
        } else {
          troll += rules.scale(
            CampaignRule.juiceSocialPercent,
            troll * (d.date[e].juice ~/ 200),
          );
        }
        int test = 0;
        aroll += thingsincommon * 3;
        if (c == Key.a && ledger.getFunds() >= 100 && pool[p].clinic == 0) {
          ledger.subtractFunds(100, EXPENSE_DATING);
          aroll += rng.draw(10);
          test = 1;
        } else if (c == Key.b) {
          test = 1;
        }
        if (test != 0) {
          pool[p].train(SKILL_SEDUCTION, rng.draw(4) + 5, 99);
          pool[p].train(
            SKILL_SCIENCE,
            math.max(
              d.date[e].getSkill(SKILL_SCIENCE) -
                  pool[p].getSkill(SKILL_SCIENCE),
              0,
            ),
            99,
          );
          pool[p].train(
            SKILL_RELIGION,
            math.max(
              d.date[e].getSkill(SKILL_RELIGION) -
                  pool[p].getSkill(SKILL_RELIGION),
              0,
            ),
            99,
          );
          pool[p].train(
            SKILL_BUSINESS,
            math.max(
              d.date[e].getSkill(SKILL_BUSINESS) -
                  pool[p].getSkill(SKILL_BUSINESS),
              0,
            ),
            99,
          );
          if (d.date[e].getSkill(SKILL_BUSINESS) != 0) {
            troll += d.date[e].skillRoll(SKILL_BUSINESS);
            aroll += pool[p].skillRoll(SKILL_BUSINESS);
          }
          if (d.date[e].getSkill(SKILL_RELIGION) != 0) {
            troll += d.date[e].skillRoll(SKILL_RELIGION);
            aroll += pool[p].skillRoll(SKILL_RELIGION);
          }
          if (d.date[e].getSkill(SKILL_SCIENCE) != 0) {
            troll += d.date[e].skillRoll(SKILL_SCIENCE);
            aroll += pool[p].skillRoll(SKILL_SCIENCE);
          }
          const y = 17;
          if (await dateResult(aroll, troll, d, e, p, y) ==
              DATERESULT_ARRESTED) {
            return 1;
          }
          break;
        }
        if (c == Key.c && pool[p].clinic == 0 && pool[p].blood == 100) {
          startVacation(d, e);
          e = 0;
          pool[p].train(SKILL_SEDUCTION, rng.draw(40) + 15, 99);
          pool[p].train(
            SKILL_SCIENCE,
            math.max(
              (d.date[e].getSkill(SKILL_SCIENCE) -
                      pool[p].getSkill(SKILL_SCIENCE)) *
                  4,
              0,
            ),
            99,
          );
          pool[p].train(
            SKILL_RELIGION,
            math.max(
              (d.date[e].getSkill(SKILL_RELIGION) -
                      pool[p].getSkill(SKILL_RELIGION)) *
                  4,
              0,
            ),
            99,
          );
          pool[p].train(
            SKILL_BUSINESS,
            math.max(
              (d.date[e].getSkill(SKILL_BUSINESS) -
                      pool[p].getSkill(SKILL_BUSINESS)) *
                  4,
              0,
            ),
            99,
          );
          return 0;
        }
        if (c == Key.d) {
          removeEntry(d.date, e);
          break;
        }
        if (c == Key.e && d.date[e].align == -1 && pool[p].clinic == 0) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          int bonus = 0;
          move(17, 0);
          addText(pool[p].name, gameLog);
          if (pool[p].getWeapon().isRanged()) {
            addText(" comes back from the bathroom toting the ", gameLog);
            addText(pool[p].getWeapon().getNameVariant(1), gameLog);
            move(18, 0);
            addText(
              "and threatens to blow the Conservative's brains out!",
              gameLog,
            );
            gameLog.newline();
            bonus = 5;
          } else if (pool[p].isArmed()) {
            addText(
              " grabs the Conservative from behind, holding the ",
              gameLog,
            );
            addText(pool[p].getWeapon().getNameVariant(1), gameLog);
            move(18, 0);
            addText("to the corporate slave's throat!", gameLog);
            gameLog.newline();
            if (pool[p].getWeapon().canTakeHostages()) {
              bonus = 5;
            } else {
              bonus = -1;
            }
          } else {
            addText(
              " seizes the Conservative swine from behind and warns it",
              gameLog,
            );
            move(18, 0);
            if (laws[LAW_FREESPEECH] != -2) {
              addText("not to fuck around!", gameLog);
            } else {
              addText("not to [resist]!", gameLog);
            }
            gameLog.newline();
            bonus += pool[p].getSkill(SKILL_HANDTOHAND) - 1;
          }
          await acknowledge();
          // Kidnap probably succeeds if the conservative isn't very dangerous,
          // but fails 15 times as often if the conservative is tough stuff.
          if (!d.date[e].kidnapResistant() && rng.draw(15) != 0 ||
              rng.draw(2 + bonus) != 0) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(20, 0);
            addText(d.date[e].name, gameLog);
            if (bonus != 0) {
              addText(" doesn't resist.", gameLog);
              gameLog.newline();
            } else {
              addText(
                " struggles and yells for help, but nobody comes.",
                gameLog,
              );
              gameLog.newline();
            }
            await acknowledge();
            move(22, 0);
            addText(pool[p].name, gameLog);
            addText(" kidnaps the Conservative!", gameLog);
            gameLog.nextMessage();
            await acknowledge("${pool[p].name} kidnapped ${d.date[e].name}.");
            d.date[e].nameCreature();
            d.date[e].properName.setText(d.date[e].name.toString());
            d.date[e].location = pool[p].location;
            d.date[e].base = pool[p].base;
            d.date[e].flag |= CREATUREFLAG_MISSING;
            // Kidnapped wearing normal clothes and no weapon
            d.date[e].dropWeaponsAndClips(null);
            final clothes = Armor(
              this,
              armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
              1,
              1,
            );
            d.date[e].giveArmor(clothes, null);
            // Create interrogation data
            d.date[e].activity.interrogation = Interrogation();
            erase();
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(0, 0);
            addText("The Education of ");
            addText(d.date[e].properName);
            move(2, 0);
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            addText("What name will you use for this ");
            addText(d.date[e].getTypeName());
            addText(" in its presence?");
            move(3, 0);
            addText(
              "If you do not enter anything, their real name will be used.",
            );
            await enterName(
              4,
              0,
              d.date[e].name,
              CREATURE_NAMELEN,
              d.date[e].properName.toString(),
            );
            pool.add(d.date[e]);
            statKidnappings++;
            d.date.removeAt(e);
            break;
          } else {
            int y = 20;
            if (rng.draw(2) != 0) {
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              move(y++, 0);
              addText(d.date[e].name, gameLog);
              addText(
                " manages to get away on the way back to the safehouse!",
                gameLog,
              );
              gameLog.newline();
              await acknowledge();
              y++;
              move(y++, 0);
              addText(pool[p].name, gameLog);
              addText(" has failed to kidnap the Conservative.", gameLog);
              gameLog.nextMessage();
              // Charge with kidnapping
              criminalize(pool[p], LAWFLAG_KIDNAPPING);
              await acknowledge(
                "${pool[p].name} failed to kidnap ${d.date[e].name}.",
              );
              removeEntry(d.date, e);
              break;
            } else {
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(y++, 0);
              addText(d.date[e].name, gameLog);
              addText("'s fist is the last thing ", gameLog);
              addText(pool[p].name, gameLog);
              addText(" remembers seeing!", gameLog);
              gameLog.newline();
              await getKey();
              y++;
              move(y++, 0);
              addText("The Liberal wakes up in the police station...", gameLog);
              gameLog.nextMessage();
              // Find the police station
              final ps = findPoliceStationFor(pool[p]);
              // Arrest the Liberal
              removeSquadInfo(pool[p]);
              pool[p].carId = -1;
              pool[p].location = ps;
              pool[p].dropWeaponsAndClips(null);
              pool[p].activity.type = ACTIVITY_NONE;
              // Charge with kidnapping
              criminalize(pool[p], LAWFLAG_KIDNAPPING);
              await getKey();
              removeEntry(d.date, e);
              return 1;
            }
          }
        }
      }
    }
    if (d.date.isNotEmpty) {
      d.timeleft = 0;
      return 0;
    } else {
      return 1;
    }
  }

  // Determines what genre a dating-inspired movie will be
  Future<int> getDatingMovieGenre(
    int pornprob,
    int romprob,
    bool cannoir,
    bool canspy,
    Creature? initiator,
    Creature? target,
  ) async {
    final probabilityList = List<int>.filled(19, 0);
    int tally = 0;
    int randomint = 0;
    int remainder = 0;
    int currentgenre = 0;
    int i = 0;
    Creature? currentDater;
    // Housekeeping
    for (currentgenre = 0; currentgenre < GENRENUM; currentgenre++) {
      probabilityList[currentgenre] = 0;
    }
    // Step 1: pornography
    probabilityList[GENRE_PORNOGRAPHY] = pornprob;
    // Step 2: romance
    probabilityList[GENRE_ROMANCE] = romprob;
    // Step 3: film noir (and related)
    if (cannoir) {
      for (i = 0; i < 2; i++) {
        if (i == 0) {
          currentDater = initiator;
        } else {
          currentDater = target;
        }
        switch (currentDater!.type) {
          case CREATURE_WORKER_SECRETARY:
          case CREATURE_TEACHER:
          case CREATURE_OFFICEWORKER:
          case CREATURE_SOCIALITE:
          case CREATURE_DOCTOR:
          case CREATURE_NURSE:
          case CREATURE_PSYCHOLOGIST:
            probabilityList[GENRE_DRAMA] += 1 + i;
          case CREATURE_BOUNCER:
          case CREATURE_COP:
          case CREATURE_SWAT:
          case CREATURE_DEATHSQUAD:
          case CREATURE_FIREFIGHTER:
          case CREATURE_EDUCATOR:
          case CREATURE_GANGUNIT:
          case CREATURE_JUDGE_LIBERAL:
          case CREATURE_JUDGE_CONSERVATIVE:
          case CREATURE_LAWYER:
          case CREATURE_MUSICIAN:
          case CREATURE_GANGMEMBER:
          case CREATURE_CRACKHEAD:
          case CREATURE_BAKER:
          case CREATURE_BARISTA:
          case CREATURE_BARTENDER:
          case CREATURE_CARSALESMAN:
          case CREATURE_PROSTITUTE:
          case CREATURE_MAILMAN:
          case CREATURE_GARBAGEMAN:
          case CREATURE_PLUMBER:
          case CREATURE_CHEF:
          case CREATURE_AMATEURMAGICIAN:
          case CREATURE_PRISONGUARD:
          case CREATURE_CRITIC_ART:
          case CREATURE_CRITIC_MUSIC:
          case CREATURE_PAINTER:
          case CREATURE_SCULPTOR:
          case CREATURE_AUTHOR:
          case CREATURE_JOURNALIST:
          case CREATURE_DANCER:
          case CREATURE_PHOTOGRAPHER:
          case CREATURE_CAMERAMAN:
          case CREATURE_THIEF:
          case CREATURE_ACTOR:
          case CREATURE_BIKER:
          case CREATURE_TRUCKER:
          case CREATURE_TAXIDRIVER:
          case CREATURE_MAFIA_DON:
          case CREATURE_MAFIA_GOON:
          case CREATURE_MAFIA_HITMAN:
          case CREATURE_MAFIA_LADY:
          case CREATURE_MAFIA_YOYIMBO:
          case CREATURE_AGENCYASSASSIN:
          case CREATURE_SUPERHERO:
          case CREATURE_SUPERCRIMINAL:
          case CREATURE_SUPERMINION:
          case CREATURE_SUPERVILLAIN:
          case CREATURE_DIRECTOR:
          case CREATURE_HSDROPOUT:
            probabilityList[GENRE_NOIR] += 1 + i;
          case CREATURE_FOOTBALLCOACH:
          case CREATURE_MARTIALARTIST:
          case CREATURE_ATHLETE:
          case CREATURE_CHEERLEADER:
            probabilityList[GENRE_MARTIALARTS] += 1 + i;
            probabilityList[GENRE_NOIR] += 1 + i;
          case CREATURE_AMERINDIAN_CITIZEN:
          case CREATURE_AMERINDIAN_POLICE:
            probabilityList[GENRE_NOIR] += 1 + i;
            probabilityList[GENRE_WESTERN] += 1 + i;
          case CREATURE_AMERINDIAN_SHAMAN:
          case CREATURE_TERRAVITAE_SPOUSE:
          case CREATURE_TERRAVITAE_LEADER:
            probabilityList[GENRE_WESTERN] += 1 + i;
          default:
            break;
        }
      }
    }
    // Step 4: spy (and related)
    if (canspy) {
      for (i = 0; i < 2; i++) {
        if (i == 0) {
          currentDater = initiator;
        } else {
          currentDater = target;
        }
        switch (currentDater!.type) {
          case CREATURE_SCIENTIST_LABTECH:
          case CREATURE_SCIENTIST_EMINENT:
          case CREATURE_MATHEMATICIAN:
          case CREATURE_ENGINEER:
          case CREATURE_PROGRAMMER:
            probabilityList[GENRE_SCIFI] += 1 + i;
          case CREATURE_CORPORATE_CEO:
          case CREATURE_AGENT:
          case CREATURE_SOLDIER:
          case CREATURE_CCS_VIGILANTE:
          case CREATURE_CCS_ARCHCONSERVATIVE:
          case CREATURE_POLITICALACTIVIST:
          case CREATURE_CCS_MOLOTOV:
          case CREATURE_CCS_SNIPER:
          case CREATURE_MILITARYPOLICE:
          case CREATURE_SEAL:
          case CREATURE_MILITARYOFFICER:
          case CREATURE_SECRET_SERVICE:
          case CREATURE_POLITICIAN:
          case CREATURE_MAFIA_DON:
          case CREATURE_MAFIA_HITMAN:
          case CREATURE_MAFIA_LADY:
          case CREATURE_MAFIA_YOYIMBO:
          case CREATURE_AGENCYASSASSIN:
          case CREATURE_TERRAVITAE_AGENT:
          case CREATURE_TERRAVITAE_SPOUSE:
            probabilityList[GENRE_SPY] += 1 + i;
          case CREATURE_SWAT:
          case CREATURE_DEATHSQUAD:
          case CREATURE_GANGUNIT:
          case CREATURE_NEWSANCHOR:
          case CREATURE_POWERSOLDIER:
          case CREATURE_TERRAVITAE_LEADER:
          case CREATURE_SUPERHERO:
          case CREATURE_SUPERCRIMINAL:
          case CREATURE_SUPERMINION:
          case CREATURE_SUPERVILLAIN:
            probabilityList[GENRE_SPY] += 1 + i;
            probabilityList[GENRE_SUPERHERO] += 1 + i;
          case CREATURE_RADIOPERSONALITY:
          case CREATURE_VETERAN:
          case CREATURE_HARDENED_VETERAN:
          case CREATURE_AMERINDIAN_CITIZEN:
          case CREATURE_AMERINDIAN_POLICE:
          case CREATURE_AMERINDIAN_SHAMAN:
          case CREATURE_BESTMAN:
          case CREATURE_BRIDE:
          case CREATURE_GROOM:
          case CREATURE_MAIDOFHONOR:
            probabilityList[GENRE_WESTERN] += 1 + i;
          default:
            break;
        }
      }
    }
    // Step 5: tally and return
    for (currentgenre = 0; currentgenre < GENRENUM; currentgenre++) {
      tally += probabilityList[currentgenre];
    }
    randomint = rng.draw(tally);
    remainder = randomint;
    for (currentgenre = 0; currentgenre < GENRENUM; currentgenre++) {
      if (probabilityList[currentgenre] > remainder) {
        return currentgenre;
      } else {
        remainder -= probabilityList[currentgenre];
      }
    }
    addText("get_dating_movie_genre: ran to end of list!");
    await readKey();
    return -1;
  }
}
