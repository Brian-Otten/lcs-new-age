// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension _HostageChecks on Creature {
  int hostageAttribute(int id) =>
      getAttribute(id, true, juiceContext: CampaignRule.juiceHostagePercent);
  int hostageRoll(int id) => game.rollCheck(hostageAttribute(id));
}

extension DailyInterrogationRules on TerraSimulation {
  // Clear sidebar
  void clearInterrogationSidebar() {
    for (int i = 4; i < 23; i++) {
      textAt(i, 40, "                                  ");
    }
  }

  // Shows the interrogation data at the right side of the screen
  void showInterrogationSidebar(Creature? cr, Creature? a) {
    clearInterrogationSidebar();
    int y = 4;
    final Rapport rapport = cr!.activity.interrogation!.rapport;
    move(y, 40);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("Prisoner: ");
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    addText(cr.name);
    move(y += 2, 40);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("Health: ");
    printHealthStat(cr, y, 48, 0);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(++y, 40);
    addText("Heart: ");
    addText(cr.hostageAttribute(ATTRIBUTE_HEART));
    move(++y, 40);
    addText("Wisdom: ");
    addText(cr.hostageAttribute(ATTRIBUTE_WISDOM));
    move(++y, 40);
    addText("Health: ");
    addText(cr.getAttribute(ATTRIBUTE_HEALTH, true));
    move(y = 13, 40);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("Lead Interrogator: ");
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    addText(a!.name);
    move(y += 2, 40);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("Health: ");
    printHealthStat(a, y, 48, 0);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(++y, 40);
    addText("Psychology Skill: ");
    addText(a.getSkill(SKILL_PSYCHOLOGY));
    move(++y, 40);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("Heart: ");
    addText(a.getAttribute(ATTRIBUTE_HEART, true));
    move(++y, 40);
    addText("Wisdom: ");
    addText(a.getAttribute(ATTRIBUTE_WISDOM, true));
    move(++y, 40);
    addText("Outfit: ");
    addText(a.getArmor().getName());
    move(y += 2, 40);
    // What would 4, 2, 0, -2, -3, and/or -5 mean? (Some of these may not exist) -- LK
    // These are greater than and less than comparisons, so they are testing ranges -Fox
    if (rapport[a.id] > 3.0) {
      addText("The Conservative clings helplessly ");
      move(++y, 40);
      addText("to ");
      addText(a.name);
      addText(" as its only friend.");
    } else if (rapport[a.id] > 1.0) {
      addText("The Conservative likes ");
      addText(a.name);
      addText(".");
    } else if (rapport[a.id] > -1.0) {
      addText("The Conservative is uncooperative ");
      move(++y, 40);
      addText("toward ");
      addText(a.name);
      addText(".");
    } else if (rapport[a.id] > -4.0) {
      addText("The Conservative hates ");
      addText(a.name);
      addText(".");
    } else {
      addText("The Conservative would like to ");
      move(++y, 40);
      addText("murder ");
      addText(a.name);
      addText(".");
    }
  }

  Future<void> tendHostage(Creature? cr, Value<int> clearformess) async {
    music.play(MUSIC_INTERROGATION);
    final temppool = <Creature>[];
    int p = 0;
    Creature? a;
    final Interrogation? intr = cr!.activity.interrogation;
    final List<bool> techniques = intr!.techniques;
    int druguse = intr.druguse;
    final Rapport rapport = intr.rapport;
    // Find all tenders who are set to this hostage
    for (p = 0; p < pool.length; p++) {
      if (!pool[p].alive) {
        continue;
      }
      if (pool[p].activity.type == ACTIVITY_HOSTAGETENDING &&
          pool[p].activity.arg == cr.id) {
        // If they're in the same location as the hostage,
        // include them in the interrogation
        if (pool[p].location == cr.location && pool[p].location != -1) {
          temppool.add(pool[p]);
        } else {
          pool[p].activity.type = ACTIVITY_NONE;
        }
      }
    }
    if (cr.location == -1) {
      return;
    }
    // possible hostage escape attempt if unattended or unrestrained
    if (temppool.isEmpty || !techniques[TECHNIQUE_RESTRAIN]) {
      // CHECK FOR HOSTAGE ESCAPE
      if (rng.draw(200) + 25 * temppool.length <
              cr.getAttribute(ATTRIBUTE_INTELLIGENCE, true) +
                  cr.getAttribute(ATTRIBUTE_AGILITY, true) +
                  cr.getAttribute(ATTRIBUTE_STRENGTH, true) &&
          cr.joinDays >= 5) {
        for (int p = 0; p < pool.length; p++) {
          if (pool[p] == cr) {
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(cr.name, gameLog);
            addText(" has escaped!", gameLog);
            gameLog.nextMessage();
            locations[cr.location].siege.timeuntillocated = 3;
            await getKey();
            // clear activities for tenders
            for (int i = 0; i < pool.length; i++) {
              if (!pool[i].alive) {
                continue;
              }
              if (pool[i].activity.type == ACTIVITY_HOSTAGETENDING &&
                  pool[i].activity.arg == cr.id) {
                pool[i].activity.type = ACTIVITY_NONE;
              }
            }
            removeEntry(pool, p);
            break;
          }
        }
        return;
      }
      if (temppool.isEmpty) {
        return;
      }
    }
    clearformess.value = 1;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText("The Education of ");
    addText(cr.name);
    addText(": Day ");
    addText(cr.joinDays);
    await acknowledge();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    int turned = 0;
    int y = 3;
    {
      // each day, the attack roll is initialized to the number of days of the stay with
      // the LCS -- they will eventually break, but also eventually become too traumatized
      // to continue
      int p = 0;
      int business = 0;
      int religion = 0;
      int science = 0;
      int attack = 0;
      final attackByMember = List<int>.filled(temppool.length, 0);
      for (p = 0; p < temppool.length; p++) {
        attackByMember[p] = 0;
        if (temppool[p].alive) {
          if (temppool[p].getSkill(SKILL_BUSINESS) > business) {
            business = temppool[p].getSkill(SKILL_BUSINESS);
          }
          if (temppool[p].getSkill(SKILL_RELIGION) > religion) {
            religion = temppool[p].getSkill(SKILL_RELIGION);
          }
          if (temppool[p].getSkill(SKILL_SCIENCE) > science) {
            science = temppool[p].getSkill(SKILL_SCIENCE);
          }
          attackByMember[p] =
              temppool[p].getAttribute(ATTRIBUTE_HEART, true) -
              temppool[p].getAttribute(ATTRIBUTE_WISDOM, true) +
              temppool[p].getSkill(SKILL_PSYCHOLOGY) * 2;
          attackByMember[p] += temppool[p]
              .getArmor()
              .getInterrogationBasepower();
          if (attackByMember[p] < 0) {
            attackByMember[p] = 0;
          }
          if (attackByMember[p] > attack) {
            attack = attackByMember[p];
          }
        }
      }
      final goodp = <int>[];
      for (p = 0; p < temppool.length; p++) {
        if (temppool[p].alive && attackByMember[p] == attack) {
          goodp.add(p);
        }
      }
      a = temppool[rng.pick(goodp)];
      attack += temppool.length;
      attack += cr.joinDays;
      attack += business - cr.getSkill(SKILL_BUSINESS);
      attack += religion - cr.getSkill(SKILL_RELIGION);
      attack += science - cr.getSkill(SKILL_SCIENCE);
      attack += a.skillRoll(SKILL_PSYCHOLOGY) - cr.skillRoll(SKILL_PSYCHOLOGY);
      attack += cr.hostageRoll(ATTRIBUTE_HEART);
      attack -= cr.hostageRoll(ATTRIBUTE_WISDOM) * 2;
      while (true) {
        y = 2;
        if (techniques[TECHNIQUE_KILL]) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(y, 0);
          y += 2;
          addText("The Execution of an Automaton         ");
        } else {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(y, 0);
          y += 2;
          addText("Selecting a Liberal Interrogation Plan");
        }
        if (techniques[TECHNIQUE_KILL]) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, techniques[TECHNIQUE_TALK], false);
        }
        move(y++, 0);
        addText("A - ");
        if (!techniques[TECHNIQUE_TALK]) {
          addText("No Verbal Contact     ");
        } else {
          addText("Attempt to Convert");
        }
        if (!techniques[TECHNIQUE_KILL]) {
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            techniques[TECHNIQUE_RESTRAIN],
            false,
          );
        }
        move(y++, 0);
        addText("B - ");
        if (!techniques[TECHNIQUE_RESTRAIN]) {
          addText("No ");
        }
        addText("Physical Restraints   ");
        if (!techniques[TECHNIQUE_KILL]) {
          setColor(COLOR_WHITE, COLOR_BLACK, techniques[TECHNIQUE_BEAT], false);
        }
        move(y++, 0);
        addText("C - ");
        if (!techniques[TECHNIQUE_BEAT]) {
          addText("Not ");
        }
        addText("Violently Beaten    ");
        if (!techniques[TECHNIQUE_KILL]) {
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            techniques[TECHNIQUE_PROPS],
            false,
          );
        }
        move(y, 0);
        addText("D - ");
        if (!techniques[TECHNIQUE_PROPS]) {
          addText("No ");
        }
        addText("Expensive Props     ");
        move(y++, 27);
        addText("(\$250)");
        if (!techniques[TECHNIQUE_KILL]) {
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            techniques[TECHNIQUE_DRUGS],
            false,
          );
        }
        move(y, 0);
        addText("E - ");
        if (!techniques[TECHNIQUE_DRUGS]) {
          addText("No ");
        }
        addText("Hallucinogenic Drugs    ");
        move(y, 28);
        y += 2;
        addText("(\$50)");
        if (techniques[TECHNIQUE_KILL]) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(y, 0);
        y += 2;
        addText("K - Kill the Hostage");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y++, 0);
        addText("Press Enter to Confirm the Plan");
        showInterrogationSidebar(cr, a);
        final c = await getKey();
        if (!techniques[TECHNIQUE_KILL] && c >= Key.a && c <= Key.e) {
          techniques[c - Key.a] = !techniques[c - Key.a];
        }
        if (c == Key.k) {
          techniques[TECHNIQUE_KILL] = !techniques[TECHNIQUE_KILL];
        }
        if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
          break;
        }
      }
      if (techniques[TECHNIQUE_KILL]) {
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(0, 0);
        addText("The Final Education of ", gameLog);
        addText(cr.name, gameLog);
        addText(": Day ", gameLog);
        addText(cr.joinDays, gameLog);
        gameLog.newline();
        a = null;
        for (int i = 0; i < temppool.length; i++) {
          if (rng.draw(50) <
                  rules.scale(
                    CampaignRule.juiceExecutionPercent,
                    temppool[i].juice,
                  ) ||
              rng.draw(9) + 1 >=
                  temppool[i].getAttribute(ATTRIBUTE_HEART, false)) {
            a = temppool[i];
            break;
          }
        }
        if (a != null) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
          await cr.die();
          if (cr.type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(tvLeaderDiesStory(cr, TVDEATH_EXECUTED_LCS)!);
          }
          statKills++;
          move(y++, 0);
          addText(a.name, gameLog);
          addText(" executes ", gameLog);
          addText(cr.name, gameLog);
          addText(" by ", gameLog);
          switch (rng.draw(5)) {
            case 0:
              addText("strangling it to death.", gameLog);
            case 1:
              addText("beating it to death.", gameLog);
            case 2:
              addText("burning photos of Reagan in front of it.", gameLog);
            case 3:
              addText("telling it that taxes have been increased.", gameLog);
            case 4:
              addText("telling it its parents wanted to abort it.", gameLog);
          }
          await acknowledge();
          if (rng.draw(a.getAttribute(ATTRIBUTE_HEART, false)) > rng.draw(3)) {
            gameLog.newline();
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(a.name, gameLog);
            addText(" feels sick to the stomach afterward and ", gameLog);
            a.adjustAttribute(ATTRIBUTE_HEART, -1);
            move(y++, 0);
            switch (rng.draw(4)) {
              case 0:
                addText("throws up in a trash can.", gameLog);
              case 1:
                addText("gets drunk, eventually falling asleep.", gameLog);
              case 2:
                addText("curls up in a ball, crying softly.", gameLog);
              case 3:
                addText(
                  "shoots up and collapses in a heap on the floor.",
                  gameLog,
                );
            }
          } else if (rng.draw(3) == 0) {
            gameLog.newline();
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(a.name, gameLog);
            addText(" grows colder.", gameLog);
            a.adjustAttribute(ATTRIBUTE_WISDOM, 1);
          }
          gameLog.nextMessage();
        } else {
          setColor(COLOR_YELLOW, COLOR_BLACK, false, false);
          move(y++, 0);
          addText("There is no one able to get up the nerve to ", gameLog);
          move(y++, 0);
          addText("execute ", gameLog);
          addText(cr.name, gameLog);
          addText(" in cold blood.", gameLog);
          gameLog.nextMessage();
          // Interrogation will continue as planned, with
          // these restrictions:
          techniques[TECHNIQUE_TALK] = false;
          techniques[TECHNIQUE_BEAT] = false;
          techniques[TECHNIQUE_DRUGS] = false;
        }
        await getKey();
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(24, 0);
        addText("Press any key to reflect on this.");
        await acknowledge();
        if (!cr.alive) {
          for (int p = 0; p < pool.length; p++) {
            if (!pool[p].alive) {
              continue;
            }
            if (pool[p].activity.type == ACTIVITY_HOSTAGETENDING &&
                pool[p].activity.arg == cr.id) {
              pool[p].activity.type = ACTIVITY_NONE;
            }
          }
          return;
        }
      }
      if (techniques[TECHNIQUE_PROPS] && ledger.getFunds() >= 250) {
        ledger.subtractFunds(250, EXPENSE_HOSTAGE);
      } else {
        techniques[TECHNIQUE_PROPS] = false;
      }
      if (techniques[TECHNIQUE_DRUGS] && ledger.getFunds() >= 50) {
        ledger.subtractFunds(50, EXPENSE_HOSTAGE);
      } else {
        techniques[TECHNIQUE_DRUGS] = false;
      }
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("The Education of ", gameLog);
      addText(cr.name, gameLog);
      addText(": Day ", gameLog);
      addText(cr.joinDays, gameLog);
      gameLog.newline();
      y = 2;
      move(y++, 0);
      addText("The Automaton", gameLog);
      if (techniques[TECHNIQUE_RESTRAIN]) {
        addText(" is tied hands and feet to a metal chair", gameLog);
        move(y++, 0);
        addText("in the middle of a back room.", gameLog);
        gameLog.newline();
        attack += 5;
      } else {
        addText(" is locked in a back room ", gameLog);
        move(y++, 0);
        addText("converted into a makeshift cell.", gameLog);
        gameLog.newline();
      }
      await acknowledge();
      if (techniques[TECHNIQUE_DRUGS]) {
        move(++y, 0);
        addText("It is subjected to dangerous hallucinogens.", gameLog);
        gameLog.newline();
        int drugbonus = 10 + a!.getArmor().getInterrogationDrugbonus();
        // Possible permanent health damage
        if (rng.draw(50) < ++druguse) {
          cr.adjustAttribute(ATTRIBUTE_HEALTH, -1);
          move(++y, 0);
          await acknowledge();
          addText(cr.name, gameLog);
          addText(
            " foams at the mouth and its eyes roll back in its skull.",
            gameLog,
          );
          gameLog.newline();
          move(++y, 0);
          await acknowledge();
          Creature? doctor = a;
          int maxskill = doctor.getSkill(SKILL_FIRSTAID);
          for (int i = 0; i < temppool.length; i++) {
            if (temppool[i].getSkill(SKILL_FIRSTAID) > maxskill) {
              maxskill = (doctor = temppool[i]).getSkill(SKILL_FIRSTAID);
            }
          }
          if (cr.getAttribute(ATTRIBUTE_HEALTH, false) <= 0 || maxskill == 0) {
            if (maxskill != 0) {
              addText(doctor!.name, gameLog);
              addText(" uses a defibrillator repeatedly but ", gameLog);
              addText(cr.name, gameLog);
              addText(" flatlines.", gameLog);
            } else {
              addText(doctor!.name, gameLog);
              if (laws[LAW_FREESPEECH] == -2) {
                addText(" has a panic attack and [makes a stinky].", gameLog);
              } else {
                addText(" has a panic attack and shits ", gameLog);
                addText(doctor.hisher(), gameLog);
                addText(" pants.", gameLog);
              }
            }
            gameLog.newline();
            move(++y, 0);
            await acknowledge();
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            if (maxskill != 0) {
              addText("It is a lethal overdose in ", gameLog);
              addText(cr.name, gameLog);
              addText("'s weakened state.", gameLog);
            } else {
              addText(cr.name, gameLog);
              addText(" dies due to ", gameLog);
              addText(doctor.name, gameLog);
              addText("'s incompetence at first aid.", gameLog);
            }
            gameLog.newline();
            await cr.die();
            if (cr.type == CREATURE_TERRAVITAE_LEADER) {
              newsStories.add(tvLeaderDiesStory(cr, TVDEATH_INTERROGATION)!);
            }
          } else {
            addText(doctor!.name, gameLog);
            if (doctor.skillCheck(SKILL_FIRSTAID, DIFFICULTY_CHALLENGING)) {
              doctor.train(
                SKILL_FIRSTAID,
                5 * math.max(10 - doctor.getSkill(SKILL_FIRSTAID), 0),
                10,
              );
              addText(
                " deftly rescues it from cardiac arrest with a defibrillator.",
                gameLog,
              );
              gameLog.newline();
              move(++y, 0);
              await acknowledge();
              addText(doctor.name, gameLog);
              addText(" skillfully saves ", gameLog);
              addText(cr.name, gameLog);
              addText(" from any health damage.", gameLog);
              cr.adjustAttribute(ATTRIBUTE_HEALTH, 1);
              techniques[TECHNIQUE_DRUGS] = (druguse = drugbonus = 0) != 0;
            } else {
              doctor.train(
                SKILL_FIRSTAID,
                5 * math.max(5 - doctor.getSkill(SKILL_FIRSTAID), 0),
                5,
              );
              addText(
                " clumsily rescues it from cardiac arrest with a defibrillator.",
                gameLog,
              );
              gameLog.newline();
              move(++y, 0);
              await acknowledge();
              addText(cr.name, gameLog);
              if (cr.getSkill(SKILL_RELIGION) != 0) {
                addText(
                  " had a near-death experience and met God in heaven.",
                  gameLog,
                );
              } else {
                addText(
                  " had a near-death experience and met John Lennon.",
                  gameLog,
                );
              }
              drugbonus *= 2;
            }
            rapport[doctor.id] += 0.5;
            gameLog.newline();
          }
        }
        attack += drugbonus;
        move(++y, 0);
        await acknowledge();
      }
      if (techniques[TECHNIQUE_BEAT] && turned == 0 && cr.alive) {
        move(++y, 0);
        int forceroll = 0;
        bool tortured = false;
        for (int i = 0; i < temppool.length; i++) {
          // add interrogator's strength to beating strength
          forceroll += temppool[i].attributeRoll(ATTRIBUTE_STRENGTH);
          // reduce rapport with each interrogator
          rapport[temppool[i].id] -= 0.400000006;
        }
        // Yeah, you kinda don't want this to happen
        if (!a!.attributeCheck(ATTRIBUTE_HEART, DIFFICULTY_EASY) &&
            techniques[TECHNIQUE_PROPS]) {
          tortured = true;
          // Torture more devastating than normal beating
          forceroll *= 5;
          // Extremely bad for rapport with lead interrogator
          rapport[a.id] -= 3.0;
          addText(a.name, gameLog);
          switch (rng.draw(6)) {
            case 0:
              addText(" reenacts scenes from Abu Ghraib", gameLog);
            case 1:
              addText(" whips the Automaton with a steel cable", gameLog);
            case 2:
              addText(" holds the hostage's head under water", gameLog);
            case 3:
              addText(
                " pushes needles under the Automaton's fingernails",
                gameLog,
              );
            case 4:
              addText(" beats the hostage with a metal bat", gameLog);
            case 5:
              addText(" beats the hostage with a belt", gameLog);
          }
          addText(", ", gameLog);
          move(++y, 0);
          addText("screaming \"", gameLog);
          for (int i = 0; i < 2; i++) {
            switch (rng.draw(10)) {
              case 0:
                addText("I hate you", gameLog);
              case 1:
                addText("Does it hurt?", gameLog);
              case 2:
                addText("Nobody loves you", gameLog);
              case 3:
                addText("God hates you", gameLog);
              case 4:
                addText("Don't fuck with me", gameLog);
              case 5:
                addText("This is Liberalism", gameLog);
              case 6:
                addText("Convert, bitch", gameLog);
              case 7:
                addText("I'm going to kill you", gameLog);
              case 8:
                addText("Do you love me?", gameLog);
              case 9:
                addText("I am your God", gameLog);
            }
            if (i < 1) {
              addText("! ", gameLog);
            }
          }
          addText("!\" in its face.", gameLog);
          gameLog.newline();
          if (cr.hostageAttribute(ATTRIBUTE_HEART) > 1) {
            cr.adjustAttribute(ATTRIBUTE_HEART, -1);
          }
          if (cr.hostageAttribute(ATTRIBUTE_WISDOM) > 1) {
            cr.adjustAttribute(ATTRIBUTE_WISDOM, -1);
          }
        } else {
          if (temppool.length == 1) {
            addText(temppool[0].name, gameLog);
            addText(" beats", gameLog);
          } else if (temppool.length == 2) {
            addText(temppool[0].name, gameLog);
            addText(" and ", gameLog);
            addText(temppool[1].name, gameLog);
            addText(" beat", gameLog);
          } else {
            addText(cr.name);
            addText("'s guards beat", gameLog);
          }
          addText(" the Automaton", gameLog);
          if (techniques[TECHNIQUE_PROPS]) {
            switch (rng.draw(6)) {
              case 0:
                addText(" with a giant stuffed elephant", gameLog);
              case 1:
                addText(" while draped in a Confederate flag", gameLog);
              case 2:
                addText(" with a cardboard cutout of Reagan", gameLog);
              case 3:
                addText(" with a King James Bible", gameLog);
              case 4:
                addText(" with fists full of money", gameLog);
              case 5:
                addText(" with Conservative propaganda on the walls", gameLog);
            }
          }
          addText(", ", gameLog);
          move(++y, 0);
          switch (rng.draw(4)) {
            case 0:
              addText("scream", gameLog);
            case 1:
              addText("yell", gameLog);
            case 2:
              addText("shout", gameLog);
            case 3:
              addText("holler", gameLog);
          }
          addText("ing \"", gameLog);
          for (int i = 0; i < 3; i++) {
            switch (rng.draw(20)) {
              case 0:
                addText("McDonalds", gameLog);
              case 1:
                addText("Microsoft", gameLog);
              case 2:
                addText("Bill Gates", gameLog);
              case 3:
                addText("Wal-Mart", gameLog);
              case 4:
                addText("George W. Bush", gameLog);
              case 5:
                addText("ExxonMobil", gameLog);
              case 6:
                addText("Trickle-down economics", gameLog);
              case 7:
                addText("Family values", gameLog);
              case 8:
                addText("Conservatism", gameLog);
              case 9:
                addText("War on Drugs", gameLog);
              case 10:
                addText("War on Terror", gameLog);
              case 11:
                addText("Ronald Reagan", gameLog);
              case 12:
                addText("Rush Limbaugh", gameLog);
              case 13:
                addText("Tax cuts", gameLog);
              case 14:
                addText("Military spending", gameLog);
              case 15:
                addText("Ann Coulter", gameLog);
              case 16:
                addText("Deregulation", gameLog);
              case 17:
                addText("Police", gameLog);
              case 18:
                addText("Corporations", gameLog);
              case 19:
                addText("Wiretapping", gameLog);
            }
            if (i < 2) {
              addText("! ", gameLog);
            }
          }
          addText("!\" in its face.", gameLog);
          gameLog.newline();
        }
        y++;
        cr.blood -=
            (5 + rng.draw(5)) * (1 + (techniques[TECHNIQUE_PROPS] ? 1 : 0));
        await acknowledge();
        if (!cr.attributeCheck(ATTRIBUTE_HEALTH, forceroll)) {
          if (cr.skillCheck(SKILL_RELIGION, forceroll)) {
            move(y++, 0);
            addText(cr.name, gameLog);
            if (!techniques[TECHNIQUE_DRUGS]) {
              switch (rng.draw(2)) {
                case 0:
                  addText(" prays...", gameLog);
                case 1:
                  addText(" cries out for God.", gameLog);
              }
              gameLog.newline();
            } else {
              switch (rng.draw(2)) {
                case 0:
                  addText(
                    " takes solace in the personal appearance of God.",
                    gameLog,
                  );
                case 1:
                  addText(
                    " appears to be having a religious experience.",
                    gameLog,
                  );
              }
              gameLog.newline();
            }
          } else if (forceroll >
              cr.hostageAttribute(ATTRIBUTE_WISDOM) * 3 +
                  cr.hostageAttribute(ATTRIBUTE_HEART) * 3 +
                  cr.getAttribute(ATTRIBUTE_HEALTH, true) * 3) {
            move(y++, 0);
            addText(cr.name, gameLog);
            switch (rng.draw(4)) {
              case 0:
                addText(" screams helplessly for ", gameLog);
                if (techniques[TECHNIQUE_DRUGS]) {
                  addText("John Lennon's mercy.", gameLog);
                } else if (cr.getSkill(SKILL_RELIGION) != 0) {
                  addText("God's mercy.", gameLog);
                } else {
                  addText("mommy.", gameLog);
                }
              case 1:
                if (techniques[TECHNIQUE_RESTRAIN]) {
                  addText(" goes limp in the restraints.", gameLog);
                } else {
                  addText(" curls up in the corner and doesn't move.", gameLog);
                }
              case 2:
                if (techniques[TECHNIQUE_DRUGS] && rng.draw(5) == 0) {
                  addText(" barks helplessly.", gameLog);
                } else {
                  addText(" cries helplessly.", gameLog);
                }
              case 3:
                if (techniques[TECHNIQUE_DRUGS] && rng.draw(3) == 0) {
                  addText(" wonders about apples.", gameLog);
                } else {
                  addText(" wonders about death.", gameLog);
                }
            }
            gameLog.newline();
            if (cr.getAttribute(ATTRIBUTE_HEART, false) > 1) {
              cr.adjustAttribute(ATTRIBUTE_HEART, -1);
            }
            if (rng.draw(2) != 0 && cr.juice > 0) {
              if ((cr.juice += rules.juiceChange(-forceroll)) < 0) {
                cr.juice = 0;
              }
            } else if (cr.getAttribute(ATTRIBUTE_WISDOM, false) > 1) {
              cr.setAttribute(
                ATTRIBUTE_WISDOM,
                cr.getAttribute(ATTRIBUTE_WISDOM, false) - forceroll ~/ 10,
              );
              if (cr.getAttribute(ATTRIBUTE_WISDOM, false) < 1) {
                cr.setAttribute(ATTRIBUTE_WISDOM, 1);
              }
            }
            if (!locations[cr.workLocation].mapped && rng.draw(5) == 0) {
              await acknowledge();
              move(y++, 0);
              addText(a.name, gameLog);
              addText(" beats information out of the pathetic thing.", gameLog);
              gameLog.newline();
              move(y++, 0);
              await acknowledge("${cr.name} gave up information.");
              if (locations[cr.workLocation].type <= SITE_RESIDENTIAL_SHELTER) {
                addText(
                  "Unfortunately, none of it is useful to the LCS.",
                  gameLog,
                );
              } else {
                addText("A detailed map has been created of ", gameLog);
                addText(locations[cr.workLocation].name, gameLog);
                addText(".", gameLog);
              }
              gameLog.newline();
              locations[cr.workLocation].mapped = true;
              locations[cr.workLocation].hidden = false;
            }
          } else {
            move(y++, 0);
            addText(cr.name, gameLog);
            addText(" seems to be getting the message.", gameLog);
            gameLog.newline();
            if (cr.juice > 0) {
              if ((cr.juice += rules.juiceChange(-forceroll)) < 0) {
                cr.juice = 0;
              }
            }
            if (cr.getAttribute(ATTRIBUTE_WISDOM, false) > 1) {
              cr.setAttribute(
                ATTRIBUTE_WISDOM,
                cr.getAttribute(ATTRIBUTE_WISDOM, false) -
                    (forceroll ~/ 10 + 1),
              );
              if (cr.getAttribute(ATTRIBUTE_WISDOM, false) < 1) {
                cr.setAttribute(ATTRIBUTE_WISDOM, 1);
              }
            }
          }
          if (!cr.attributeCheck(ATTRIBUTE_HEALTH, forceroll ~/ 3)) {
            await acknowledge();
            move(y++, 0);
            if (cr.getAttribute(ATTRIBUTE_HEALTH, false) > 1) {
              cr.adjustAttribute(ATTRIBUTE_HEALTH, -1);
              addText(cr.name, gameLog);
              addText(" is badly hurt.", gameLog);
              gameLog.newline();
            } else {
              cr.setAttribute(ATTRIBUTE_HEALTH, 0);
              addText(cr.name, gameLog);
              addText(
                "'s weakened body crumbles under the brutal assault.",
                gameLog,
              );
              gameLog.newline();
              await cr.die();
              if (cr.type == CREATURE_TERRAVITAE_LEADER) {
                newsStories.add(tvLeaderDiesStory(cr, TVDEATH_INTERROGATION)!);
              }
            }
          }
        } else {
          move(y++, 0);
          addText(cr.name, gameLog);
          addText(" takes it well.", gameLog);
          gameLog.newline();
        }
        await acknowledge(screen.text(y - 1, y - 1));
        if (tortured && cr.alive) {
          if (rng.draw(a.getAttribute(ATTRIBUTE_HEART, false)) > rng.draw(3)) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(a.name, gameLog);
            addText(" feels sick to the stomach afterward and ", gameLog);
            a.adjustAttribute(ATTRIBUTE_HEART, -1);
            move(y++, 0);
            switch (rng.draw(4)) {
              case 0:
                addText("throws up in a trash can.", gameLog);
              case 1:
                addText("gets drunk, eventually falling asleep.", gameLog);
              case 2:
                addText("curls up in a ball, crying softly.", gameLog);
              case 3:
                addText(
                  "shoots up and collapses in a heap on the floor.",
                  gameLog,
                );
            }
            gameLog.newline();
          } else if (rng.draw(3) == 0) {
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            move(y++, 0);
            addText(a.name, gameLog);
            addText(" grows colder.", gameLog);
            gameLog.newline();
            a.adjustAttribute(ATTRIBUTE_WISDOM, 1);
          }
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        }
      }
      // Verbal Interrogation
      if (techniques[TECHNIQUE_TALK] && cr.alive) {
        double rapportTemp = rapport[a!.id];
        if (!techniques[TECHNIQUE_RESTRAIN]) {
          attack += 5;
        }
        attack += float32(rapport[a.id] * 3.0).truncate();
        y++;
        move(y++, 0);
        addText(a.name, gameLog);
        if (techniques[TECHNIQUE_PROPS]) {
          attack += 10;
          switch (rng.draw(9)) {
            case 0:
              addText(" plays violent video games with ", gameLog);
            case 1:
              addText(" reads Origin of the Species to ", gameLog);
            case 2:
              addText(" burns flags in front of ", gameLog);
            case 3:
              addText(
                " explores an elaborate political fantasy with ",
                gameLog,
              );
            case 4:
              addText(
                " watches controversial avant-garde films with ",
                gameLog,
              );
            case 5:
              addText(" plays the anime film Bible Black for ", gameLog);
            case 6:
              addText(
                " watches a documentary about Emmett Till with ",
                gameLog,
              );
            case 7:
              addText(" watches Michael Moore films with ", gameLog);
            case 8:
              addText(" listens to Liberal radio shows with ", gameLog);
          }
          gameLog.newline();
        } else {
          switch (rng.draw(4)) {
            case 0:
              addText(" talks about ", gameLog);
              addText(getView(rng.draw(VIEWNUM - 4), true), gameLog);
              addText(" with ", gameLog);
            case 1:
              addText(" argues about ", gameLog);
              addText(getView(rng.draw(VIEWNUM - 4), true), gameLog);
              addText(" with ", gameLog);
            case 2:
              addText(" tries to expose the true Liberal side of ", gameLog);
            case 3:
              addText(" attempts to recruit ", gameLog);
          }
        }
        addText(cr.name, gameLog);
        addText(".", gameLog);
        gameLog.newline();
        // Hallucinogenic drugs:
        // Re-interprets lead interrogator
        if (techniques[TECHNIQUE_DRUGS]) {
          await acknowledge();
          move(y++, 0);
          if (cr.skillCheck(SKILL_PSYCHOLOGY, DIFFICULTY_CHALLENGING)) {
            switch (rng.draw(4)) {
              case 0:
                addText(cr.name);
                addText(
                  " takes the drug-induced hallucinations with stoicism.",
                  gameLog,
                );
              case 1:
                addText(cr.name);
                addText(" mutters its initials over and over again.", gameLog);
              case 2:
                addText(cr.name);
                addText(" babbles continuous numerical sequences.", gameLog);
              case 3:
                addText(cr.name);
                addText(
                  " manages to remain grounded through the hallucinations.",
                  gameLog,
                );
            }
            gameLog.newline();
          } else if (rapport[a.id] > 1.0 && rng.draw(3) == 0 ||
              rng.draw(10) == 0) {
            rapportTemp = 10.0;
            switch (rng.draw(4)) {
              case 0:
                addText(cr.name, gameLog);
                addText(" hallucinates and sees ", gameLog);
                addText(a.name, gameLog);
                addText(" as an angel.", gameLog);
              case 1:
                addText(cr.name);
                addText(" realizes with joy that ", gameLog);
                addText(a.name, gameLog);
                addText(" is Ronald Reagan!", gameLog);
              case 2:
                addText(cr.name, gameLog);
                addText(" stammers and ", gameLog);
                if (techniques[TECHNIQUE_RESTRAIN]) {
                  addText("talks about hugging ", gameLog);
                } else {
                  addText("hugs ", gameLog);
                }
                addText(a.name, gameLog);
                addText(".", gameLog);
              case 3:
                addText(cr.name, gameLog);
                addText(" begs ", gameLog);
                addText(a.name, gameLog);
                addText(" to let the colors stay forever.", gameLog);
            }
            gameLog.newline();
          } else if (rapport[a.id] < -1.0 && rng.draw(3) != 0 ||
              rng.draw(5) == 0) {
            attack = 0;
            switch (rng.draw(4)) {
              case 0:
                addText(cr.name, gameLog);
                addText(" screams in horror as ", gameLog);
                addText(a.name, gameLog);
                addText(" turns into an alien.", gameLog);
              case 1:
                addText(cr.name, gameLog);
                if (!techniques[TECHNIQUE_RESTRAIN]) {
                  addText(" curls up and", gameLog);
                }
                addText(" begs for the nightmare to end.", gameLog);
              case 2:
                addText(cr.name, gameLog);
                addText(" watches ", gameLog);
                addText(a.name, gameLog);
                addText(" shift from one demonic form to another.", gameLog);
              case 3:
                if (rapport[a.id] < -3.0) {
                  addText(cr.name, gameLog);
                  addText(" begs Hitler to stay and kill ", gameLog);
                  addText(a.name, gameLog);
                  addText(".", gameLog);
                } else {
                  addText(cr.name, gameLog);
                  addText(" screams for ", gameLog);
                  addText(a.name, gameLog);
                  addText(" to stop looking like Hitler.", gameLog);
                }
            }
            gameLog.newline();
          } else {
            switch (rng.draw(4)) {
              case 0:
                addText(cr.name, gameLog);
                addText(" comments on the swirling light ", gameLog);
                addText(a.name, gameLog);
                addText(" is radiating.", gameLog);
              case 1:
                addText(cr.name, gameLog);
                addText(" can't stop looking at the moving colors.", gameLog);
              case 2:
                addText(cr.name, gameLog);
                addText(" laughs hysterically at ", gameLog);
                addText(a.name, gameLog);
                addText("'s altered appearance.", gameLog);
              case 3:
                addText(cr.name, gameLog);
                addText(" barks and woofs like a dog.", gameLog);
            }
            gameLog.newline();
          }
        }
        await acknowledge();
        if (cr.getSkill(SKILL_PSYCHOLOGY) > a.getSkill(SKILL_PSYCHOLOGY)) {
          move(y++, 0);
          switch (rng.draw(4)) {
            case 0:
              addText(cr.name, gameLog);
              addText(" plays mind games with ", gameLog);
              addText(a.name, gameLog);
              addText(".", gameLog);
            case 1:
              addText(cr.name, gameLog);
              addText(" knows how this works, and won't budge.", gameLog);
            case 2:
              addText(cr.name, gameLog);
              addText(
                " asks if Liberal mothers would approve of this.",
                gameLog,
              );
            case 3:
              addText(cr.name, gameLog);
              addText(
                " seems resistant to this form of interrogation.",
                gameLog,
              );
          }
        } else if (techniques[TECHNIQUE_BEAT] || rapportTemp < -2.0) {
          move(y++, 0);
          addText(cr.name, gameLog);
          switch (rng.draw(7)) {
            case 0:
              addText(" babbles mindlessly.", gameLog);
            case 1:
              addText(" just whimpers.", gameLog);
            case 2:
              addText(" cries helplessly.", gameLog);
            case 3:
              addText(" is losing faith in the world.", gameLog);
            case 4:
              addText(" only grows more distant.", gameLog);
            case 5:
              addText(" is too terrified to even speak to ", gameLog);
              addText(a.name);
              addText(".");
            case 6:
              addText(" just hates the LCS even more.", gameLog);
          }
          gameLog.newline();
          if (a.skillCheck(SKILL_SEDUCTION, DIFFICULTY_CHALLENGING)) {
            await acknowledge();
            move(y++, 0);
            addText(a.name, gameLog);
            switch (rng.draw(7)) {
              case 0:
                addText(" consoles the Conservative automaton.", gameLog);
              case 1:
                addText(" shares some chocolates.", gameLog);
              case 2:
                addText(" provides a shoulder to cry on.", gameLog);
              case 3:
                addText(" understands ", gameLog);
                addText(cr.name, gameLog);
                addText("'s pain.", gameLog);
              case 4:
                addText("'s heart opens to the poor Conservative.", gameLog);
              case 5:
                addText(
                  " helps the poor thing to come to terms with captivity.",
                  gameLog,
                );
              case 6:
                addText(
                  "'s patience and kindness leaves the Conservative confused.",
                  gameLog,
                );
            }
            gameLog.newline();
            rapport[a.id] += 0.699999988;
            if (rapport[a.id] > 3.0) {
              await acknowledge();
              move(y++, 0);
              addText(cr.name, gameLog);
              switch (rng.draw(7)) {
                case 0:
                  addText(" emotionally clings to ", gameLog);
                  addText(a.name, gameLog);
                  addText("'s sympathy.", gameLog);
                case 1:
                  addText(" begs ", gameLog);
                  addText(a.name, gameLog);
                  addText(" for help.", gameLog);
                case 2:
                  addText(" promises to be good.", gameLog);
                case 3:
                  addText(" reveals childhood pains.", gameLog);
                case 4:
                  addText(" thanks ", gameLog);
                  addText(a.name, gameLog);
                  addText(" for being merciful.", gameLog);
                case 5:
                  addText(" cries in ", gameLog);
                  addText(a.name, gameLog);
                  addText("'s arms.", gameLog);
                case 6:
                  addText(" really likes ", gameLog);
                  addText(a.name, gameLog);
                  addText(".", gameLog);
              }
              gameLog.newline();
              if (rapport[a.id] > 5.0) {
                turned = 1;
              }
            }
          }
          if (cr.getAttribute(ATTRIBUTE_HEART, false) > 1) {
            cr.adjustAttribute(ATTRIBUTE_HEART, -1);
          }
        } else if (cr.getSkill(SKILL_RELIGION) >
                a.getSkill(SKILL_RELIGION) + a.getSkill(SKILL_PSYCHOLOGY) &&
            !techniques[TECHNIQUE_DRUGS]) {
          move(y++, 0);
          switch (rng.draw(4)) {
            case 0:
              addText(a.name);
              addText(" is unable to shake ", gameLog);
              addText(cr.name, gameLog);
              addText("'s religious conviction.", gameLog);
            case 1:
              addText(cr.name, gameLog);
              addText(
                " will never be broken so long as God grants it strength.",
                gameLog,
              );
            case 2:
              addText(a.name, gameLog);
              addText("'s efforts to question ", gameLog);
              addText(cr.name, gameLog);
              addText("'s faith seem futile.", gameLog);
            case 3:
              addText(cr.name, gameLog);
              addText(
                " calmly explains the Conservative tenets of its faith.",
                gameLog,
              );
          }
          gameLog.newline();
          a.train(SKILL_RELIGION, cr.getSkill(SKILL_RELIGION) * 4, 99);
        } else if (cr.getSkill(SKILL_BUSINESS) >
                a.getSkill(SKILL_BUSINESS) + a.getSkill(SKILL_PSYCHOLOGY) &&
            !techniques[TECHNIQUE_DRUGS]) {
          move(y++, 0);
          switch (rng.draw(4)) {
            case 0:
              addText(cr.name, gameLog);
              addText(" will never be moved by ", gameLog);
              addText(a.name, gameLog);
              addText("'s pathetic economic ideals.", gameLog);
            case 1:
              addText(cr.name, gameLog);
              addText(
                " wishes a big company would just buy the LCS and shut it down.",
                gameLog,
              );
            case 2:
              addText(cr.name, gameLog);
              addText(" explains to ", gameLog);
              addText(a.name, gameLog);
              addText(" why communism failed.", gameLog);
            case 3:
              addText(cr.name, gameLog);
              addText(" mumbles incoherently about Reaganomics.", gameLog);
          }
          gameLog.newline();
          a.train(SKILL_BUSINESS, cr.getSkill(SKILL_BUSINESS) * 4, 99);
        } else if (cr.getSkill(SKILL_SCIENCE) >
                a.getSkill(SKILL_SCIENCE) + a.getSkill(SKILL_PSYCHOLOGY) &&
            !techniques[TECHNIQUE_DRUGS]) {
          move(y++, 0);
          switch (rng.draw(4)) {
            case 0:
              addText(cr.name, gameLog);
              addText(" wonders what mental disease has possessed ", gameLog);
              addText(a.name, gameLog);
              addText(".", gameLog);
            case 1:
              addText(cr.name, gameLog);
              addText(" explains why nuclear energy is safe.", gameLog);
            case 2:
              addText(cr.name, gameLog);
              addText(" makes Albert Einstein faces at ", gameLog);
              addText(a.name, gameLog);
              addText(".", gameLog);
            case 3:
              addText(cr.name, gameLog);
              addText(" pities ", gameLog);
              addText(a.name, gameLog);
              addText("'s blind ignorance of science.", gameLog);
          }
          gameLog.newline();
          a.train(SKILL_SCIENCE, cr.getSkill(SKILL_SCIENCE) * 4, 99);
        } else if (cr.hostageRoll(ATTRIBUTE_WISDOM) < attack ~/ 6) {
          if (cr.juice > 0) {
            cr.juice += rules.juiceChange(-attack);
            if (cr.juice < 0) {
              cr.juice = 0;
            }
          }
          if (cr.getAttribute(ATTRIBUTE_HEART, false) < 10) {
            cr.adjustAttribute(ATTRIBUTE_HEART, 1);
          }
          // Improve rapport with interrogator
          rapport[a.id] += 1.5;
          // Join LCS??
          // 1) They were liberalized
          if (cr.hostageAttribute(ATTRIBUTE_HEART) >
              cr.hostageAttribute(ATTRIBUTE_WISDOM) + 4) {
            turned = 1;
          }
          // 2) They were befriended
          if (rapport[a.id] > 4.0) {
            turned = 1;
          }
          move(y++, 0);
          addText(cr.name, gameLog);
          switch (rng.draw(5)) {
            case 0:
              addText("'s Conservative beliefs are shaken.", gameLog);
            case 1:
              addText(" quietly considers these ideas.", gameLog);
            case 2:
              addText(" is beginning to see Liberal reason.", gameLog);
            case 3:
              addText(" has a revelation of understanding.", gameLog);
            case 4:
              addText(" grudgingly admits sympathy for LCS ideals.", gameLog);
          }
          gameLog.newline();
          if (!locations[cr.workLocation].mapped && rng.draw(5) == 0) {
            y++;
            move(y++, 0);
            addText(cr.name, gameLog);
            addText(" reveals details about the ", gameLog);
            addText(locations[cr.workLocation].name, gameLog);
            addText(".", gameLog);
            gameLog.newline();
            move(y++, 0);
            if (locations[cr.workLocation].type <= SITE_RESIDENTIAL_SHELTER) {
              addText(
                "Unfortunately, none of it is useful to the LCS.",
                gameLog,
              );
            } else {
              addText(a.name, gameLog);
              addText(
                " was able to create a map of the site with this information.",
                gameLog,
              );
            }
            gameLog.newline();
            locations[cr.workLocation].mapped = true;
            locations[cr.workLocation].hidden = false;
          }
        } else if (!cr.skillCheck(
              SKILL_PERSUASION,
              a.getAttribute(ATTRIBUTE_HEART, true),
            ) ||
            techniques[TECHNIQUE_PROPS]) {
          rapport[a.id] += 0.200000003;
          move(y++, 0);
          addText(cr.name, gameLog);
          addText(" holds firm.", gameLog);
          gameLog.newline();
        } else {
          // Consolation prize is that they end up liking the
          // liberal more
          rapport[a.id] += 0.5;
          a.adjustAttribute(ATTRIBUTE_WISDOM, 1);
          move(y++, 0);
          addText(cr.name, gameLog);
          addText(" turns the tables on ", gameLog);
          addText(a.name, gameLog);
          addText("!", gameLog);
          gameLog.newline();
          await acknowledge();
          move(y++, 0);
          addText(a.name, gameLog);
          addText(" has been tainted with wisdom!", gameLog);
          gameLog.newline();
        }
        await acknowledge(screen.text(y - 1, y - 1));
      }
      // Lead interrogator gets bonus experience
      if (!techniques[TECHNIQUE_KILL]) {
        a!.train(SKILL_PSYCHOLOGY, attack ~/ 2 + 1, 99);
        // Others also get experience
        for (int i = 0; i < temppool.length; i++) {
          temppool[i].train(SKILL_PSYCHOLOGY, attack ~/ 4 + 1, 99);
        }
      }
      // Possibly suicidal when heart is down to 1 and prisoner has already been
      // captive for a week without rescue
      if (turned == 0 &&
          cr.alive &&
          cr.getAttribute(ATTRIBUTE_HEART, false) <= 1 &&
          rng.draw(3) != 0 &&
          cr.joinDays > 6) {
        move(++y, 0);
        // can't commit suicide if restrained
        if (rng.draw(6) != 0 || techniques[TECHNIQUE_RESTRAIN]) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
          addText(cr.name, gameLog);
          // can't cut self if restrained
          switch (rng.draw(5 - (techniques[TECHNIQUE_RESTRAIN] ? 1 : 0))) {
            case 0:
              addText(" mutters about death.", gameLog);
            case 1:
              addText(" broods darkly.", gameLog);
            case 2:
              addText(" has lost hope of rescue.", gameLog);
            case 3:
              addText(" is making peace with God.", gameLog);
            case 4:
              addText(" is bleeding from self-inflicted wounds.", gameLog);
              cr.blood -= rng.draw(15) + 10;
          }
          gameLog.newline();
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText(cr.name, gameLog);
          addText(" has committed suicide.", gameLog);
          gameLog.newline();
          await cr.die();
          if (cr.type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(tvLeaderDiesStory(cr, TVDEATH_SUICIDE)!);
          }
        }
        y++;
        await getKey();
      }
      // Death
      if (!cr.alive || cr.blood < 1) {
        // Earlier scenes may have already applied lobby and army effects
        // and published the leader's specific cause of death.
        if (cr.alive) {
          await cr.die();
          if (cr.type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(tvLeaderDiesStory(cr, TVDEATH_INTERROGATION)!);
          }
        }
        statKills++;
        move(++y, 0);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText(cr.name, gameLog);
        addText(" is dead", gameLog);
        if (a != null) {
          addText(" under ", gameLog);
          addText(a.name, gameLog);
          addText("'s interrogation.", gameLog);
        } else {
          addText(".", gameLog);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        y++;
        await getKey();
        if (a != null) {
          if (rng.draw(a.getAttribute(ATTRIBUTE_HEART, false)) != 0) {
            gameLog.newline();
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(++y, 0);
            addText(a.name, gameLog);
            addText(" feels sick to the stomach afterward and ", gameLog);
            a.adjustAttribute(ATTRIBUTE_HEART, -1);
            move(++y, 0);
            switch (rng.draw(4)) {
              case 0:
                addText("throws up in a trash can.", gameLog);
              case 1:
                addText("gets drunk, eventually falling asleep.", gameLog);
              case 2:
                addText("curls up in a ball, crying softly.", gameLog);
              case 3:
                addText(
                  "shoots up and collapses in a heap on the floor.",
                  gameLog,
                );
            }
          } else if (rng.draw(3) == 0) {
            gameLog.newline();
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            move(++y, 0);
            addText(a.name, gameLog);
            addText(" grows colder.", gameLog);
            a.adjustAttribute(ATTRIBUTE_WISDOM, 1);
          }
        }
      }
      gameLog.nextMessage();
    }
    if (turned != 0 && cr.alive) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(++y, 0);
      addText(
        "The Automaton has been Enlightened!   Your Liberal ranks are swelling!",
        gameLog,
      );
      if (cr.hostageAttribute(ATTRIBUTE_HEART) > 7 &&
          cr.hostageAttribute(ATTRIBUTE_WISDOM) > 2 &&
          rng.draw(4) == 0 &&
          cr.flag & CREATUREFLAG_KIDNAPPED != 0) {
        move(++y, 0);
        gameLog.newline();
        addText(
          "The conversion is convincing enough that the police no longer consider it a kidnapping.",
          gameLog,
        );
        // Actually liberalized -- they'll clean up the kidnapping story
        cr.flag &= ~CREATUREFLAG_MISSING;
        cr.flag &= ~CREATUREFLAG_KIDNAPPED;
      }
      cr.flag |= CREATUREFLAG_BRAINWASHED;
      for (int p = 0; p < pool.length; p++) {
        if (pool[p].activity.type == ACTIVITY_HOSTAGETENDING &&
            pool[p].activity.arg == cr.id) {
          pool[p].activity.type = ACTIVITY_NONE;
        }
      }
      y += 2;
      await liberalize(cr, false);
      cr.hireId = a!.id;
      statRecruits++;
      if (!locations[cr.workLocation].mapped ||
          locations[cr.workLocation].hidden) {
        gameLog.newline();
        move(y, 0);
        addText(cr.name, gameLog);
        addText(" reveals details about the ", gameLog);
        addText(locations[cr.workLocation].name, gameLog);
        addText(".", gameLog);
        gameLog.newline();
        move(++y, 0);
        if (locations[cr.workLocation].type <= SITE_RESIDENTIAL_SHELTER) {
          addText("Unfortunately, none of it is useful to the LCS.", gameLog);
        } else {
          addText(a.name, gameLog);
          addText(
            " was able to create a map of the site with this information.",
            gameLog,
          );
        }
        locations[cr.workLocation].mapped = true;
        locations[cr.workLocation].hidden = false;
        MonthWait.current?.note(
          "${cr.name} revealed the layout of ${locations[cr.workLocation].name}.",
        );
        y += 2;
      }
      if (cr.flag & CREATUREFLAG_MISSING != 0 &&
          cr.flag & CREATUREFLAG_KIDNAPPED == 0) {
        await acknowledge();
        erase();
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(y = 1, 0);
        gameLog.newline();
        addText(cr.name, gameLog);
        addText("'s disappearance has not yet been reported.", gameLog);
        await sleeperizePrompt(cr, a, y += 2);
        cr.flag &= ~CREATUREFLAG_MISSING;
        gameLog.nextMessage();
        return;
      }
    }
    if (cr.align == 1 || !cr.alive) {
      for (int p = 0; p < pool.length; p++) {
        if (!pool[p].alive) {
          continue;
        }
        if (pool[p].activity.type == ACTIVITY_HOSTAGETENDING &&
            pool[p].activity.arg == cr.id) {
          pool[p].activity.type = ACTIVITY_NONE;
        }
      }
    }
    gameLog.nextMessage();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(24, 0);
    addText("Press any key to reflect on this.");
    await acknowledge(
      cr.align == ALIGN_LIBERAL
          ? "${cr.name} joined the LCS."
          : "Interrogated ${cr.name}.",
    );
  }
}
