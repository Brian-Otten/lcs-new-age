// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesSpecialsRules on TerraSimulation {
  Future<void> specialBouncerGreetSquad() async {
    // add a bouncer if there isn't one in the first slot
    if (siteAlarm == 0 && locations[curSite].renting != RENTING_PERMANENT) {
      if (locations[curSite].renting == RENTING_CCS) {
        await makeCreature(encounters[0], CREATURE_CCS_VIGILANTE);
        await makeCreature(encounters[1], CREATURE_CCS_VIGILANTE);
      } else if (locations[curSite].type == SITE_BUSINESS_TERRAVITAE) {
        await makeCreature(encounters[0], CREATURE_TERRAVITAE_AGENT);
        await makeCreature(encounters[1], CREATURE_TERRAVITAE_SPOUSE);
        await makeCreature(encounters[2], CREATURE_TERRAVITAE_AGENT);
        await makeCreature(encounters[3], CREATURE_TERRAVITAE_SPOUSE);
      } else if (!encounters[0].exists ||
          encounters[0].type != CREATURE_BOUNCER) {
        await makeCreature(encounters[0], CREATURE_BOUNCER);
        await makeCreature(encounters[1], CREATURE_BOUNCER);
      }
    }
  }

  Future<void> specialBouncerAssessSquad() async {
    if (locations[curSite].renting == RENTING_PERMANENT) {
      return;
    }
    bool autoadmit = false;
    final sleepername = FixedText(80);
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    await specialBouncerGreetSquad();
    if (!encounters[0].exists) {
      levelMap[locx][locy][locz].special = SPECIAL_NONE;
      return;
    }
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].base == curSite && pool[p].type == CREATURE_BOUNCER) {
        autoadmit = true;
        sleepername.setText(pool[p].name.toString());
        encounters[0].name.setText(sleepername.toString());
        encounters[0].align = 1;
        break;
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    if (autoadmit) {
      addText("Sleeper ", gameLog);
      addText(sleepername, gameLog);
      addText(" smirks and lets the squad in.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
    } else {
      if (locations[curSite].renting == RENTING_CCS) {
        addText("The Conservative scum block the door.", gameLog);
      } else {
        addText("The bouncer assesses your squad.", gameLog);
      }
      gameLog.newline();
      levelMap[locx][locy][locz].special = SPECIAL_CLUB_BOUNCER_SECONDVISIT;
    }
    printencounter();
    await getKey();
    int rejected = NOT_REJECTED;
    // Size up the squad for entry
    if (!autoadmit) {
      for (int s = 0; s < 6; s++) {
        if (activeSquad!.squad[s] != null) {
          // Wrong clothes? Gone
          if (activeSquad!.squad[s]!.isNaked() &&
              activeSquad!.squad[s]!.animalGloss != ANIMALGLOSS_ANIMAL &&
              siteType != SITE_BUSINESS_TERRAVITAE) {
            if (rejected > REJECTED_NUDE) {
              rejected = REJECTED_NUDE;
            }
          }
          if (hasDisguise(activeSquad!.squad[s]!) == 0) {
            if (rejected > REJECTED_DRESSCODE) {
              rejected = REJECTED_DRESSCODE;
            }
          }
          // Busted, cheap, bloody clothes? Gone
          if (activeSquad!.squad[s]!.getArmor().isBloody()) {
            if (rejected > REJECTED_BLOODYCLOTHES) {
              rejected = REJECTED_BLOODYCLOTHES;
            }
          }
          if (activeSquad!.squad[s]!.getArmor().isDamaged()) {
            if (rejected > REJECTED_DAMAGEDCLOTHES) {
              rejected = REJECTED_DAMAGEDCLOTHES;
            }
          }
          if (activeSquad!.squad[s]!.getArmor().getQuality() != 1) {
            if (rejected > REJECTED_SECONDRATECLOTHES) {
              rejected = REJECTED_SECONDRATECLOTHES;
            }
          }
          // Suspicious weapons? Gone
          if (weaponCheck(activeSquad!.squad[s]!, false) > 0) {
            if (rejected > REJECTED_WEAPONS) {
              rejected = REJECTED_WEAPONS;
            }
          }
          // Fail a tough disguise check? Gone
          if (disguiseSite(siteType) != 0 &&
              !activeSquad!.squad[s]!.skillCheck(
                SKILL_DISGUISE,
                DIFFICULTY_CHALLENGING,
              )) {
            if (rejected > REJECTED_SMELLFUNNY) {
              rejected = REJECTED_SMELLFUNNY;
            }
          }
          // Underage? Gone
          if (activeSquad!.squad[s]!.age < 18) {
            if (rejected > REJECTED_UNDERAGE) {
              rejected = REJECTED_UNDERAGE;
            }
          }
          // Not a gentleman by their definition?
          if (siteType == SITE_BUSINESS_CIGARBAR &&
              (activeSquad!.squad[s]!.genderConservative != GENDER_MALE ||
                  activeSquad!.squad[s]!.genderLiberal == GENDER_FEMALE) &&
              laws[LAW_WOMEN] < 1) {
            // Are you passing as a man? Are you skilled enough to pull it off?
            if (activeSquad!.squad[s]!.genderLiberal == GENDER_FEMALE) {
              // Not a man by your own definition either
              if (rejected > REJECTED_FEMALE) {
                rejected = REJECTED_FEMALE;
              }
            } else if (disguiseSite(siteType) != 0 &&
                !activeSquad!.squad[s]!.skillCheck(
                  SKILL_DISGUISE,
                  DIFFICULTY_HARD,
                ) &&
                laws[LAW_GAY] != 2) {
              // Not skilled enough to pull it off
              if (rejected > REJECTED_FEMALEISH) {
                rejected = REJECTED_FEMALEISH;
              }
            }
          }
          // High security in gentleman's club? Gone
          if (siteType == SITE_BUSINESS_CIGARBAR &&
              locations[curSite].highsecurity != 0) {
            if (rejected > REJECTED_GUESTLIST) {
              rejected = REJECTED_GUESTLIST;
            }
          }
          if (locations[curSite].renting == RENTING_CCS &&
              locations[curSite].type != SITE_BUSINESS_BARANDGRILL) {
            rejected = REJECTED_CCS;
          }
        }
      }
      move(17, 1);
      switch (rejected) {
        case REJECTED_CCS:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(11)) {
            case 0:
              addText("\"Can I see... heh heh... some ID?\"", gameLog);
            case 1:
              addText("\"Woah... you think you're coming in here?\"", gameLog);
            case 2:
              addText("\"Check out this fool. Heh.\"", gameLog);
            case 3:
              addText("\"Want some trouble, dumpster breath?\"", gameLog);
            case 4:
              addText(
                "\"You're gonna stir up the hornet's nest, fool.\"",
                gameLog,
              );
            case 5:
              addText("\"Come on, take a swing at me. Just try it.\"", gameLog);
            case 6:
              addText("\"You really don't want to fuck with me.\"", gameLog);
            case 7:
              addText("\"Hey girly, have you written your will?\"", gameLog);
            case 8:
              addText("\"Oh, you're trouble. I *like* trouble.\"", gameLog);
            case 9:
              addText(
                "\"I'll bury you in those planters over there.\"",
                gameLog,
              );
            case 10:
              addText(
                "\"Looking to check on the color of your blood?\"",
                gameLog,
              );
          }
        case REJECTED_NUDE:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(4)) {
            case 0:
              addText("\"No shirt, no underpants, no service.\"", gameLog);
            case 1:
              addText("\"Put some clothes on! That's disgusting.\"", gameLog);
            case 2:
              addText("\"No! No, you can't come in naked! God!!\"", gameLog);
            case 3:
              addText(
                "\"No shoes, no shirt and you don't get service\"",
                gameLog,
              );
          }
        case REJECTED_UNDERAGE:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(5)) {
            case 0:
              addText("\"Hahaha, come back in a few years.\"", gameLog);
            case 1:
              addText("\"Find some kiddy club.\"", gameLog);
            case 2:
              addText("\"You don't look 18 to me.\"", gameLog);
            case 3:
              addText("\"Go back to your treehouse.\"", gameLog);
            case 4:
              addText("\"Where's your mother?\"", gameLog);
          }
        case REJECTED_FEMALE:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(4)) {
            case 0:
              addText("\"Move along ma'am, this club's for men.\"", gameLog);
            case 1:
              addText("\"This 'ain't no sewing circle, ma'am.\"", gameLog);
            case 2:
              addText(
                "\"Sorry ma'am, this place is only for the men.\"",
                gameLog,
              );
            case 3:
              addText("\"Where's your husband?\"", gameLog);
          }
        case REJECTED_FEMALEISH:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(3)) {
            case 0:
              addText(
                "\"You /really/ don't look like a man to me...\"",
                gameLog,
              );
            case 1:
              addText(
                "\"Y'know... the 'other' guys won't like you much.\"",
                gameLog,
              );
            case 2:
              addText(
                "\"Uhh... can't let you in, ma'am. Sir. Whatever.\"",
                gameLog,
              );
          }
        case REJECTED_DRESSCODE:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(3)) {
            case 0:
              addText("\"Check the dress code.\"", gameLog);
            case 1:
              addText("\"We have a dress code here.\"", gameLog);
            case 2:
              addText("\"I can't let you in looking like that.\"", gameLog);
          }
        case REJECTED_SMELLFUNNY:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(6)) {
            case 0:
              addText("\"God, you smell.\"", gameLog);
            case 1:
              addText("\"Not letting you in. Because I said so.\"", gameLog);
            case 2:
              addText("\"There's just something off about you.\"", gameLog);
            case 3:
              addText("\"Take a shower.\"", gameLog);
            case 4:
              addText(
                "\"You'd just harass the others, wouldn't you?\"",
                gameLog,
              );
            case 5:
              if (laws[LAW_FREESPEECH] == -2) {
                addText("\"Get the [heck] out of here.\"", gameLog);
              } else if (laws[LAW_FREESPEECH] == 2) {
                addText("\"Get the fuck out of here.\"", gameLog);
              } else {
                addText("\"Get the hell out of here.\"", gameLog);
              }
          }
        case REJECTED_BLOODYCLOTHES:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(5)) {
            case 0:
              addText(
                "\"Good God! What is wrong with your clothes?\"",
                gameLog,
              );
            case 1:
              addText("\"Absolutely not. Clean up a bit.\"", gameLog);
            case 2:
              addText(
                "\"This isn't a goth club, bloody clothes don't cut it here.\"",
                gameLog,
              );
            case 3:
              addText(
                "\"Uh, maybe you should wash... replace... those clothes.\"",
                gameLog,
              );
            case 4:
              addText("\"Did you spill something on your clothes?\"", gameLog);
            case 5:
              addText(
                "\"Come back when you get the red wine out of your clothes.\"",
                gameLog,
              );
          }
        case REJECTED_DAMAGEDCLOTHES:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(2)) {
            case 0:
              addText(
                "\"Good God! What is wrong with your clothes?\"",
                gameLog,
              );
            case 1:
              addText(
                "\"This isn't a goth club, ripped clothes don't cut it here.\"",
                gameLog,
              );
          }
        case REJECTED_SECONDRATECLOTHES:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(2)) {
            case 0:
              addText("\"That looks like you sewed it yourself.\"", gameLog);
            case 1:
              addText(
                "\"If badly cut clothing is a hot new trend, I missed it.\"",
                gameLog,
              );
          }
        case REJECTED_WEAPONS:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(5)) {
            case 0:
              addText("\"No weapons allowed.\"", gameLog);
            case 1:
              addText("\"I can't let you in carrying that.\"", gameLog);
            case 2:
              addText("\"I can't let you take that in.\"", gameLog);
            case 3:
              addText(
                "\"Come to me armed, and I'll tell you to take a hike.\"",
                gameLog,
              );
            case 4:
              addText(
                "\"Real men fight with fists. And no, you can't come in.\"",
                gameLog,
              );
          }
        case REJECTED_GUESTLIST:
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("\"This club is by invitation only.\"", gameLog);
        case NOT_REJECTED:
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          if (locations[curSite].type != SITE_BUSINESS_TERRAVITAE) {
            switch (rng.draw(4)) {
              case 0:
                addText("\"Keep it civil and don't drink too much.\"", gameLog);
              case 1:
                addText("\"Let me get the door for you.\"", gameLog);
              case 2:
                addText("\"Ehh, alright, go on in.\"", gameLog);
              case 3:
                addText("\"Come on in.\"", gameLog);
            }
          } else {
            addText("\"Ehh, alright, go on in.\"", gameLog);
          }
      }
      gameLog.newline();
      await getKey();
    } else {
      encounters[0].exists = false;
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {
        if (levelMap[locx + dx][locy + dy][locz].flag & SITEBLOCK_DOOR != 0) {
          if (rejected < NOT_REJECTED) {
            levelMap[locx + dx][locy + dy][locz].flag |= SITEBLOCK_LOCKED;
            levelMap[locx + dx][locy + dy][locz].flag |= SITEBLOCK_CLOCK;
          } else {
            levelMap[locx + dx][locy + dy][locz].flag &= ~SITEBLOCK_DOOR;
          }
        }
      }
    }
    encounters[0].cantBluff = 1;
  }

  Future<void> specialLabCosmeticsCagedanimals() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see fluffy white rabbits in a locked cage.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Free them? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (await unlock(UNLOCK_CAGE, actual) != 0) {
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          siteCrime++;
          juiceParty(3, 100);
          siteStory!.crime.add(CRIME_FREE_RABBITS);
          criminalizeParty(LAWFLAG_VANDALISM);
        }
        if (actual.value != 0) {
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
          levelMap[locx][locy][locz].special = -1;
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialReadsign(int sign) async {
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    switch (sign) {
      case SPECIAL_SIGN_ONE:
        switch (locations[curSite].type) {
          case SITE_INDUSTRY_NUCLEAR:
            move(16, 1);
            addText("Welcome to the NPP Nuclear Plant. Please enjoy");
            move(17, 1);
            addText("the museum displays in the gift shop.");
          case SITE_RESIDENTIAL_TENEMENT:
          case SITE_RESIDENTIAL_APARTMENT:
          case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
            move(16, 1);
            addText("The landlord's office is the first door");
            move(17, 1);
            addText("on the left.");
          default:
            move(16, 1);
            addText("\"The best way not to fail is to succeed.\"");
        }
      case SPECIAL_SIGN_TWO:
        switch (locations[curSite].type) {
          default:
            move(16, 1);
            addText("\"Great work is done by people who do great work.\"");
        }
      case SPECIAL_SIGN_THREE:
        switch (locations[curSite].type) {
          default:
            move(16, 1);
            addText("Employees Only");
        }
    }
    await getKey();
  }

  Future<void> specialNuclearOnoff() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      if (laws[LAW_NUCLEARPOWER] == 2) {
        move(16, 1);
        addText("You see the nuclear waste center control room.", gameLog);
        gameLog.newline();
        move(17, 1);
        addText("Attempt to release nuclear waste? (Yes or No)");
      } else {
        move(16, 1);
        addText("You see the nuclear power plant control room.", gameLog);
        gameLog.newline();
        move(17, 1);
        addText("Mess with the reactor settings? (Yes or No)");
      }
      final c = await getKey();
      if (c == Key.y) {
        clearMessageArea(true);
        levelMap[locx][locy][locz].special = -1;
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        const max = DIFFICULTY_HARD;
        Creature? maxs;
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] != null && activeSquad!.squad[p]!.alive) {
            if (activeSquad!.squad[p]!.skillCheck(SKILL_SCIENCE, max)) {
              maxs = activeSquad!.squad[p];
              break;
            }
          }
        }
        if (maxs != null) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText(maxs.name, gameLog);
          addText(" presses the big red button!", gameLog);
          gameLog.newline();
          await getKey();
          move(17, 1);
          addText(".", gameLog);
          await getKey();
          addText(".", gameLog);
          await getKey();
          addText(".", gameLog);
          await getKey();
          if (laws[LAW_NUCLEARPOWER] == 2) {
            move(17, 1);
            addText(
              "The nuclear waste gets released into the state's water supply!",
              gameLog,
            );
            gameLog.newline();
            changePublicOpinion(VIEW_NUCLEARPOWER, 15, 0, 95);
            changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, -50, 0, 0);
            await getKey();
            juiceParty(40, 1000);
            siteCrime += 25;
            siteStory!.crime.add(CRIME_SHUTDOWNREACTOR);
          } else {
            move(16, 1);
            addText("A deafening alarm sounds!", gameLog);
            gameLog.newline();
            addText("                ");
            move(17, 1);
            addText("The reactor is overheating!", gameLog);
            gameLog.newline();
            changePublicOpinion(VIEW_NUCLEARPOWER, 15, 0, 95);
            await getKey();
            juiceParty(100, 1000);
            siteCrime += 50;
            siteStory!.crime.add(CRIME_SHUTDOWNREACTOR);
          }
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText(
            "After some failed attempts, and a very loud alarm, ",
            gameLog,
          );
          move(17, 1);
          addText(
            "the Squad resigns to just leaving a threatening note.",
            gameLog,
          );
          gameLog.newline();
          await getKey();
          juiceParty(15, 500);
        }
        siteAlarm = 1;
        await alienationCheck(1);
        levelMap[locx][locy][locz].special = -1;
        siteCrime += 5;
        criminalizeParty(LAWFLAG_TERRORISM);
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialLabGeneticCagedanimals() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(
        "You see horrible misshapen creatures in a sealed cage.",
        gameLog,
      );
      gameLog.newline();
      move(17, 1);
      addText("Free them? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (await unlock(UNLOCK_CAGE_HARD, actual) != 0) {
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          siteCrime++;
          juiceParty(5, 200);
          siteStory!.crime.add(CRIME_FREE_BEASTS);
          criminalizeParty(LAWFLAG_VANDALISM);
          if (rng.draw(2) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "Uh, maybe that idea was Conservative in retrospect...",
              gameLog,
            );
            gameLog.newline();
            int numleft = rng.draw(6) + 1;
            for (int e = 0; e < ENCMAX; e++) {
              if (!encounters[e].exists) {
                await makeCreature(encounters[e], CREATURE_GENETIC);
                numleft--;
              }
              if (numleft == 0) {
                break;
              }
            }
            if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
              printchaseencounter();
            } else {
              printencounter();
            }
            await getKey();
            siteAlarm = 1;
            await alienationCheck(1);
          } else {
            await alienationCheck(0);
          }
        } else if (actual.value != 0) {
          await noticeCheck(-1, DIFFICULTY_EASY);
        }
        if (actual.value != 0) {
          levelMap[locx][locy][locz].special = -1;
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialPolicestationLockup() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see prisoners in the detention room.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Free them? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_CELL, actual) != 0) {
          int numleft = rng.draw(8) + 2;
          for (int e = 0; e < ENCMAX; e++) {
            if (!encounters[e].exists) {
              await makeCreature(encounters[e], CREATURE_PRISONER);
              numleft--;
            }
            if (numleft == 0) {
              break;
            }
          }
          juiceParty(50, 1000);
          siteCrime += 20;
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
            printchaseencounter();
          } else {
            printencounter();
          }
          refresh();
          await partyrescue(SPECIAL_POLICESTATION_LOCKUP);
        }
        if (actual.value != 0) {
          await alienationCheck(1);
          await noticeCheck(-1, DIFFICULTY_HARD);
          levelMap[locx][locy][locz].special = -1;
          siteCrime += 2;
          siteStory!.crime.add(CRIME_POLICE_LOCKUP);
          criminalizeParty(LAWFLAG_HELPESCAPE);
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialCourthouseLockup() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see prisoners in the Courthouse jail.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Free them? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_CELL, actual) != 0) {
          int numleft = rng.draw(8) + 2;
          for (int e = 0; e < ENCMAX; e++) {
            if (!encounters[e].exists) {
              await makeCreature(encounters[e], CREATURE_PRISONER);
              numleft--;
            }
            if (numleft == 0) {
              break;
            }
          }
          juiceParty(50, 1000);
          siteCrime += 20;
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
            printchaseencounter();
          } else {
            printencounter();
          }
          refresh();
          await partyrescue(SPECIAL_COURTHOUSE_LOCKUP);
        }
        if (actual.value != 0) {
          await alienationCheck(1);
          await noticeCheck(-1, DIFFICULTY_HARD);
          levelMap[locx][locy][locz].special = -1;
          siteCrime += 3;
          siteStory!.crime.add(CRIME_COURTHOUSE_LOCKUP);
          criminalizeParty(LAWFLAG_HELPESCAPE);
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialCourthouseJury() async {
    int p = 0;
    if (siteAlarm != 0 || siteAlienate != 0) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("It appears as if this room has been ", gameLog);
      move(17, 1);
      addText("vacated in a hurry.", gameLog);
      gameLog.newline();
      await getKey();
      return;
    }
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found a Jury in deliberations!", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Attempt to influence them? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        levelMap[locx][locy][locz].special = -1;
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        int succeed = 0;
        int maxattack = 0;
        int maxp = -1;
        for (p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] != null) {
            if (activeSquad!.squad[p]!.alive) {
              if (activeSquad!.squad[p]!.getAttribute(
                        ATTRIBUTE_CHARISMA,
                        true,
                      ) +
                      activeSquad!.squad[p]!.getAttribute(
                        ATTRIBUTE_INTELLIGENCE,
                        true,
                      ) +
                      activeSquad!.squad[p]!.getSkill(SKILL_PERSUASION) +
                      activeSquad!.squad[p]!.getSkill(SKILL_LAW) >
                  maxattack) {
                maxattack =
                    activeSquad!.squad[p]!.getAttribute(
                      ATTRIBUTE_CHARISMA,
                      true,
                    ) +
                    activeSquad!.squad[p]!.getAttribute(
                      ATTRIBUTE_INTELLIGENCE,
                      true,
                    ) +
                    activeSquad!.squad[p]!.getSkill(SKILL_PERSUASION) +
                    activeSquad!.squad[p]!.getSkill(SKILL_LAW);
                maxp = p;
              }
            }
          }
        }
        if (maxp > -1) {
          final p = maxp;
          activeSquad!.squad[p]!.train(SKILL_PERSUASION, 20, 99);
          activeSquad!.squad[p]!.train(SKILL_LAW, 20, 99);
          if (activeSquad!.squad[p]!.skillCheck(
                SKILL_PERSUASION,
                DIFFICULTY_HARD,
              ) &&
              activeSquad!.squad[p]!.skillCheck(
                SKILL_LAW,
                DIFFICULTY_CHALLENGING,
              )) {
            succeed = 1;
          }
          if (succeed != 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(activeSquad!.squad[p]!.name, gameLog);
            addText(
              " works the room like in Twelve Angry Men, and the jury ",
              gameLog,
            );
            move(17, 1);
            addText("concludes that ", gameLog);
            switch (rng.draw(19)) {
              case 0:
                addText("murder", gameLog);
              case 1:
                addText("assault", gameLog);
              case 2:
                addText("theft", gameLog);
              case 3:
                addText("mugging", gameLog);
              case 4:
                addText("burglary", gameLog);
              case 5:
                addText("property destruction", gameLog);
              case 6:
                addText("vandalism", gameLog);
              case 7:
                addText("libel", gameLog);
              case 8:
                addText("slander", gameLog);
              case 9:
                addText("sodomy", gameLog);
              case 10:
                addText("obstruction of justice", gameLog);
              case 11:
                addText("breaking and entering", gameLog);
              case 12:
                addText("public indecency", gameLog);
              case 13:
                addText("arson", gameLog);
              case 14:
                addText("resisting arrest", gameLog);
              case 15:
                addText("tax evasion", gameLog);
              case 16:
                addText("adultery", gameLog);
              case 17:
                addText("homosexuality", gameLog);
              case 18:
                addText("sexual treason", gameLog);
            }
            addText(" wasn't really wrong here.", gameLog);
            gameLog.newline();
            await getKey();
            await alienationCheck(0);
            await noticeCheck(-1, DIFFICULTY_EASY);
            // INSTANT JUICE BONUS
            addJuice(activeSquad!.squad[p]!, 25, 200);
          } else {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(activeSquad!.squad[p]!.name, gameLog);
            addText(" wasn't quite convincing...", gameLog);
            gameLog.newline();
            await getKey();
            int numleft = 12;
            for (int e = 0; e < ENCMAX; e++) {
              if (!encounters[e].exists) {
                await makeCreature(encounters[e], CREATURE_JUROR);
                numleft--;
              }
              if (numleft == 0) {
                break;
              }
            }
            if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
              printchaseencounter();
            } else {
              printencounter();
            }
            refresh();
            siteAlarm = 1;
            siteAlienate = 2;
            siteCrime += 10;
            siteStory!.crime.add(CRIME_JURYTAMPERING);
            criminalizeParty(LAWFLAG_JURY);
          }
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialPrisonControl(int prisonControlType) async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found the ", gameLog);
      if (prisonControlType == SPECIAL_PRISON_CONTROL_LOW) {
        addText("low security ", gameLog);
      } else if (prisonControlType == SPECIAL_PRISON_CONTROL_MEDIUM) {
        addText("medium security ", gameLog);
      } else if (prisonControlType == SPECIAL_PRISON_CONTROL_HIGH) {
        addText("high security ", gameLog);
      }
      addText("prison control room.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Free the prisoners? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        int numleft = rng.draw(8) + 2;
        if (prisonControlType == SPECIAL_PRISON_CONTROL_LOW) {
          switch (laws[LAW_DEATHPENALTY]) {
            case -1:
              numleft = rng.draw(6) + 2;
            case -2:
              numleft = rng.draw(3) + 1;
          }
        } else if (prisonControlType == SPECIAL_PRISON_CONTROL_MEDIUM) {
          if (siteStory!.godeeplong == 0 && rng.draw(4) == 0) {
            siteStory!.godeeplong++;
          }
          switch (laws[LAW_DEATHPENALTY]) {
            case 2:
              numleft = rng.draw(4) + 1;
              continue fallThrough1To1;
            fallThrough1To1:
            case 1:
              numleft = rng.draw(6) + 1;
          }
        } else if (prisonControlType == SPECIAL_PRISON_CONTROL_HIGH) {
          if (siteStory!.godeeplong == 0) {
            siteStory!.godeeplong++;
          }
          switch (laws[LAW_DEATHPENALTY]) {
            case 2:
              numleft = 0;
            case 1:
              numleft = rng.draw(4);
            case -1:
              numleft += rng.draw(4);
            case -2:
              numleft += rng.draw(4) + 2;
          }
        }
        for (int e = 0; e < ENCMAX; e++) {
          if (!encounters[e].exists) {
            await makeCreature(encounters[e], CREATURE_PRISONER);
            numleft--;
          }
          if (numleft == 0) {
            break;
          }
        }
        int time = 20 + rng.draw(10);
        if (time < 1) {
          time = 1;
        }
        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        }
        if (mode == GAMEMODE_CHASECAR || mode == GAMEMODE_CHASEFOOT) {
          printchaseencounter();
        } else {
          printencounter();
        }
        refresh();
        await partyrescue(prisonControlType);
        await alienationCheck(1);
        await noticeCheck(-1, DIFFICULTY_EASY);
        levelMap[locx][locy][locz].special = -1;
        siteCrime += 30;
        juiceParty(50, 1000);
        siteStory!.crime.add(CRIME_PRISON_RELEASE);
        criminalizeParty(LAWFLAG_HELPESCAPE);
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialIntelSupercomputer() async {
    if (siteAlarm != 0 || siteAlienate != 0) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The security alert has caused the ", gameLog);
      move(17, 1);
      addText("computer to shut down.", gameLog);
      gameLog.newline();
      await getKey();
      return;
    }
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found the Intelligence Supercomputer.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Hack it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await hack(HACK_SUPERCOMPUTER, actual) != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The Squad obtains sensitive information", gameLog);
          if (endGameState >= ENDGAME_CCS_APPEARANCE &&
              endGameState < ENDGAME_CCS_DEFEATED &&
              ccsExposure < CCSEXPOSURE_LCSGOTDATA) {
            addText(",", gameLog);
            move(17, 1);
            addText(
              "including a list of government backers of the CCS.",
              gameLog,
            );
            final Item it = Loot(
              this,
              lootTypes[lootTypeIndex("LOOT_CCS_BACKERLIST")],
              1,
            );
            activeSquad!.loot.add(it);
            ccsExposure = CCSEXPOSURE_LCSGOTDATA;
          } else {
            addText(".", gameLog);
          }
          gameLog.newline();
          juiceParty(50, 1000);
          final Item it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_INTHQDISK")],
            1,
          );
          activeSquad!.loot.add(it);
          await getKey();
        }
        if (actual.value != 0) {
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          await alienationCheck(1);
          await noticeCheck(-1, DIFFICULTY_HARD);
          levelMap[locx][locy][locz].special = -1;
          siteCrime += 3;
          siteStory!.crime.add(CRIME_HACK_INTEL);
          criminalizeParty(LAWFLAG_TREASON);
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialGraffiti() async {
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    addText("The squad sprays Liberal Graffiti!", gameLog);
    gameLog.newline();
    if (siteStory!.claimed == 0) {
      siteStory!.claimed = 1;
    }
    await getKey();
    int time = 20 + rng.draw(10);
    if (time < 1) {
      time = 1;
    }
    if (siteAlarmTimer > time || siteAlarmTimer == -1) {
      siteAlarmTimer = time;
    }
    await alienationCheck(0);
    await noticeCheck(-1, DIFFICULTY_HARD);
    levelMap[locx][locy][locz].flag |= SITEBLOCK_GRAFFITI;
    levelMap[locx][locy][locz].flag &=
        ~(SITEBLOCK_GRAFFITI_CCS | SITEBLOCK_GRAFFITI_OTHER);
    if (locations[curSite].highsecurity == 0) {
      // Erase any previous semi-permanent graffiti here
      for (int i = 0; i < locations[curSite].changes.length; i++) {
        if (locations[curSite].changes[i].x == locx &&
            locations[curSite].changes[i].y == locy &&
            locations[curSite].changes[i].z == locz &&
            (locations[curSite].changes[i].flag == SITEBLOCK_GRAFFITI ||
                locations[curSite].changes[i].flag == SITEBLOCK_GRAFFITI_CCS ||
                locations[curSite].changes[i].flag ==
                    SITEBLOCK_GRAFFITI_OTHER)) {
          locations[curSite].changes.removeAt(i);
          break;
        }
      }
      // Add new semi-permanent graffiti
      final change = SiteChange.at(locx, locy, locz, SITEBLOCK_GRAFFITI);
      locations[curSite].changes.add(SiteChange.copy(change));
    }
    siteCrime++;
    for (int i = 0; i < 6; i++) {
      if (activeSquad!.squad[i] != null) {
        addJuice(activeSquad!.squad[i]!, 1, 50);
      }
    }
    criminalizeParty(LAWFLAG_VANDALISM);
    siteStory!.crime.add(CRIME_TAGGING);
    return;
  }

  Future<void> specialSweatshopEquipment() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see some textile equipment.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Destroy it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        int time = 20 + rng.draw(10);
        if (time < 1) {
          time = 1;
        }
        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        }
        await alienationCheck(0);
        await noticeCheck(-1, DIFFICULTY_HEROIC);
        levelMap[locx][locy][locz].special = -1;
        levelMap[locx][locy][locz].flag |= SITEBLOCK_DEBRIS;
        siteCrime++;
        juiceParty(5, 100);
        siteStory!.crime.add(CRIME_BREAK_SWEATSHOP);
        criminalizeParty(LAWFLAG_VANDALISM);
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialPolluterEquipment() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see some industrial equipment.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Destroy it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        int time = 20 + rng.draw(10);
        if (time < 1) {
          time = 1;
        }
        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        }
        changePublicOpinion(VIEW_POLLUTION, 2, 1, 70);
        await alienationCheck(0);
        await noticeCheck(-1, DIFFICULTY_HEROIC);
        levelMap[locx][locy][locz].special = -1;
        levelMap[locx][locy][locz].flag |= SITEBLOCK_DEBRIS;
        siteCrime += 2;
        juiceParty(5, 100);
        siteStory!.crime.add(CRIME_BREAK_FACTORY);
        criminalizeParty(LAWFLAG_VANDALISM);
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialHousePhotos() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found a safe.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Open it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_SAFE, actual) != 0) {
          bool empty = true;
          Item? it;
          if (!deagle) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The squad has found a Desert Eagle.", gameLog);
            gameLog.newline();
            await getKey();
            final de = Weapon(
              this,
              weaponTypes[weaponTypeIndex("WEAPON_DESERT_EAGLE")],
              1,
            );
            final r = Clip(this, clipTypes[clipTypeIndex("CLIP_50AE")], 1);
            de.reload(r);
            activeSquad!.loot.add(de);
            it = Clip(this, clipTypes[clipTypeIndex("CLIP_50AE")], 9);
            activeSquad!.loot.add(it);
            deagle = true;
            empty = false;
          }
          if (rng.draw(2) != 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("This guy sure had a lot of \$100 bills.", gameLog);
            gameLog.newline();
            await getKey();
            it = Money(this, 1000 * (1 + rng.draw(10)));
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(2) != 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The squad Liberates some expensive jewelery.", gameLog);
            gameLog.newline();
            await getKey();
            it = Loot(
              this,
              lootTypes[lootTypeIndex("LOOT_EXPENSIVEJEWELERY")],
              3,
            );
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "There are some... very compromising photos here.",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            it = Loot(this, lootTypes[lootTypeIndex("LOOT_CEOPHOTOS")], 1);
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("There are some drugs here.", gameLog);
            gameLog.newline();
            await getKey();
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("Wow, get a load of these love letters. ", gameLog);
            move(17, 1);
            addText("The squad will take those.");
            gameLog.newline();
            await getKey();
            it = Loot(this, lootTypes[lootTypeIndex("LOOT_CEOLOVELETTERS")], 1);
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("These documents show serious tax evasion.", gameLog);
            gameLog.newline();
            await getKey();
            it = Loot(this, lootTypes[lootTypeIndex("LOOT_CEOTAXPAPERS")], 1);
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (empty) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("Wow, it's empty.  That sucks.", gameLog);
            gameLog.newline();
            await getKey();
          } else {
            juiceParty(50, 1000);
            siteCrime += 40;
            siteStory!.crime.add(CRIME_HOUSE_PHOTOS);
            criminalizeParty(LAWFLAG_THEFT);
            int time = 20 + rng.draw(10);
            if (time < 1) {
              time = 1;
            }
            if (siteAlarmTimer > time || siteAlarmTimer == -1) {
              siteAlarmTimer = time;
            }
          }
        }
        if (actual.value != 0) {
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
          levelMap[locx][locy][locz].special = -1;
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialArmory() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found the armory.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Break in? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        clearMessageArea(true);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        siteAlarm = 1;
        move(16, 1);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText("Alarms go off!", gameLog);
        gameLog.newline();
        await getKey();
        bool empty = true;
        Item? it;
        if (!m249 && locations[curSite].type == SITE_GOVERNMENT_ARMYBASE) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("Jackpot! The squad found a M249 Machine Gun!", gameLog);
          gameLog.newline();
          await getKey();
          final de = Weapon(
            this,
            weaponTypes[weaponTypeIndex("WEAPON_M249_MACHINEGUN")],
            1,
          );
          final r = Clip(this, clipTypes[clipTypeIndex("CLIP_DRUM")], 1);
          de.reload(r);
          activeSquad!.loot.add(de);
          it = Clip(this, clipTypes[clipTypeIndex("CLIP_DRUM")], 9);
          activeSquad!.loot.add(it);
          m249 = true;
          empty = false;
        }
        if (rng.draw(2) != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The squad finds some M16 Assault Rifles.", gameLog);
          gameLog.newline();
          await getKey();
          int num = 0;
          do {
            final de = Weapon(
              this,
              weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_M16")],
              1,
            );
            final r = Clip(this, clipTypes[clipTypeIndex("CLIP_ASSAULT")], 1);
            de.reload(r);
            activeSquad!.loot.add(de);
            it = Clip(this, clipTypes[clipTypeIndex("CLIP_ASSAULT")], 5);
            activeSquad!.loot.add(it);
            num++;
          } while (num < 2 || rng.draw(2) != 0 && num < 5);
          empty = false;
        }
        if (rng.draw(2) != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The squad finds some M4 Carbines.", gameLog);
          gameLog.newline();
          await getKey();
          int num = 0;
          do {
            final de = Weapon(
              this,
              weaponTypes[weaponTypeIndex("WEAPON_CARBINE_M4")],
              1,
            );
            final r = Clip(this, clipTypes[clipTypeIndex("CLIP_ASSAULT")], 1);
            de.reload(r);
            activeSquad!.loot.add(de);
            it = Clip(this, clipTypes[clipTypeIndex("CLIP_ASSAULT")], 5);
            activeSquad!.loot.add(it);
            num++;
          } while (num < 2 || rng.draw(2) != 0 && num < 5);
          empty = false;
        }
        if (rng.draw(2) != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The squad finds some body armor.", gameLog);
          gameLog.newline();
          await getKey();
          int num = 0;
          do {
            Armor? de;
            if (locations[curSite].type == SITE_GOVERNMENT_ARMYBASE) {
              de = Armor(
                this,
                armorTypes[armorTypeIndex("ARMOR_ARMYARMOR")],
                1,
                1,
              );
            } else {
              de = Armor(
                this,
                armorTypes[armorTypeIndex("ARMOR_CIVILLIANARMOR")],
                1,
                1,
              );
            }
            activeSquad!.loot.add(de);
            num++;
          } while (num < 2 || rng.draw(2) != 0 && num < 5);
          empty = false;
        }
        if (empty) {
          criminalizeParty(LAWFLAG_TREASON);
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("It's a trap!  The armory is empty.", gameLog);
          gameLog.newline();
          await getKey();
          int numleft = rng.draw(8) + 2;
          for (int e = 0; e < ENCMAX; e++) {
            if (!encounters[e].exists) {
              if (locations[curSite].type == SITE_GOVERNMENT_ARMYBASE) {
                await makeCreature(encounters[e], CREATURE_SOLDIER);
              } else {
                await makeCreature(encounters[e], CREATURE_MERC);
              }
              numleft--;
            }
            if (numleft == 0) {
              break;
            }
          }
        } else {
          juiceParty(50, 1000);
          siteCrime += 40;
          siteStory!.crime.add(CRIME_ARMORY);
          criminalizeParty(LAWFLAG_THEFT);
          criminalizeParty(LAWFLAG_TREASON);
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("Guards are everywhere!", gameLog);
          gameLog.newline();
          await getKey();
          int numleft = rng.draw(4) + 2;
          for (int e = 0; e < ENCMAX; e++) {
            if (!encounters[e].exists) {
              if (locations[curSite].type == SITE_GOVERNMENT_ARMYBASE) {
                await makeCreature(encounters[e], CREATURE_SOLDIER);
              } else {
                await makeCreature(encounters[e], CREATURE_MERC);
              }
              numleft--;
            }
            if (numleft == 0) {
              break;
            }
          }
        }
        await alienationCheck(0);
        await noticeCheck(-1, DIFFICULTY_EASY);
        levelMap[locx][locy][locz].special = -1;
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialCorporateFiles() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found a safe.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Open it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_SAFE, actual) != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The Squad has found some very interesting files.", gameLog);
          gameLog.newline();
          Item? it = Loot(this, lootTypes[lootTypeIndex("LOOT_CORPFILES")], 1);
          activeSquad!.loot.add(it);
          it = Loot(this, lootTypes[lootTypeIndex("LOOT_CORPFILES")], 1);
          activeSquad!.loot.add(it);
          juiceParty(50, 1000);
          siteCrime += 40;
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          await getKey();
        }
        if (actual.value != 0) {
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
          levelMap[locx][locy][locz].special = -1;
          siteCrime += 3;
          siteStory!.crime.add(CRIME_CORP_FILES);
          criminalizeParty(LAWFLAG_THEFT);
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialRadioBroadcaststudio() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      if (siteAlarm != 0 || siteAlienate != 0) {
        move(16, 1);
        addText("The radio broadcasters left the equipment on in ", gameLog);
        move(17, 1);
        addText("their rush to get out.", gameLog);
        gameLog.newline();
        addText(" Take over the studio? (Yes or No)");
      } else {
        move(16, 1);
        addText("You've found a radio broadcasting room.", gameLog);
        gameLog.newline();
        move(17, 1);
        addText("Interrupt this evening's programming? (Yes or No)");
      }
      final c = await getKey();
      if (c == Key.y) {
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await radioBroadcast() != 0) {
          siteStory!.claimed = 2;
          levelMap[locx][locy][locz].special = -1;
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialNewsBroadcaststudio() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      if (siteAlarm != 0 || siteAlienate != 0) {
        move(16, 1);
        addText(
          "The Cable News broadcasters left the equipment on in",
          gameLog,
        );
        move(17, 1);
        addText("their rush to get out.");
        gameLog.newline();
        addText(" Take over the studio? (Yes or No)");
      } else {
        move(16, 1);
        addText("You've found a Cable News broadcasting studio.", gameLog);
        move(17, 1);
        addText("Start an impromptu news program? (Yes or No)");
      }
      final c = await getKey();
      if (c == Key.y) {
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await newsBroadcast() != 0) {
          siteStory!.claimed = 2;
          levelMap[locx][locy][locz].special = -1;
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialDisplayCase() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see a display case.", gameLog);
      move(17, 1);
      addText("Smash it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        int time = 20 + rng.draw(10);
        if (time < 1) {
          time = 1;
        }
        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        }
        await alienationCheck(0);
        await noticeCheck(-1, DIFFICULTY_HEROIC);
        levelMap[locx][locy][locz].special = -1;
        levelMap[locx][locy][locz].flag |= SITEBLOCK_DEBRIS;
        siteCrime++;
        juiceParty(5, 100);
        siteStory!.crime.add(CRIME_VANDALISM);
        criminalizeParty(LAWFLAG_VANDALISM);
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> spawnSecurity() async {
    // add a bouncer if there isn't one in the first slot
    if (siteAlarm == 0 && !encounters[0].exists) {
      switch (locations[curSite].type) {
        case SITE_GOVERNMENT_POLICESTATION:
        case SITE_GOVERNMENT_COURTHOUSE:
        case SITE_OUTDOOR_PUBLICPARK:
          await makeCreature(encounters[0], CREATURE_COP);
          await makeCreature(encounters[1], CREATURE_COP);
        case SITE_GOVERNMENT_PRISON:
          await makeCreature(encounters[0], CREATURE_PRISONGUARD);
          await makeCreature(encounters[1], CREATURE_PRISONGUARD);
          await makeCreature(encounters[2], CREATURE_GUARDDOG);
        case SITE_GOVERNMENT_WHITE_HOUSE:
          await makeCreature(encounters[0], CREATURE_SECRET_SERVICE);
          await makeCreature(encounters[1], CREATURE_SECRET_SERVICE);
          await makeCreature(encounters[2], CREATURE_SECRET_SERVICE);
          await makeCreature(encounters[3], CREATURE_SECRET_SERVICE);
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          await makeCreature(encounters[0], CREATURE_AGENT);
          await makeCreature(encounters[1], CREATURE_AGENT);
          await makeCreature(encounters[2], CREATURE_GUARDDOG);
        case SITE_GOVERNMENT_ARMYBASE:
          await makeCreature(encounters[0], CREATURE_MILITARYPOLICE);
          await makeCreature(encounters[1], CREATURE_MILITARYPOLICE);
        case SITE_BUSINESS_BARANDGRILL:
        case SITE_RESIDENTIAL_BOMBSHELTER:
        case SITE_OUTDOOR_BUNKER:
          if (locations[curSite].renting == RENTING_CCS) {
            await makeCreature(encounters[0], CREATURE_CCS_VIGILANTE);
            await makeCreature(encounters[1], CREATURE_CCS_VIGILANTE);
          }
        case SITE_BUSINESS_TERRAVITAE:
        case SITE_RESIDENTIAL_TERRAVITAE:
          if (locations[curSite].renting == RENTING_TERRAVITAE) {
            if (terraVitaeJuice > rng.draw(1000)) {
              await makeCreature(encounters[0], CREATURE_TERRAVITAE_AGENT);
            } else {
              await makeCreature(encounters[0], CREATURE_TERRAVITAE_STUDENT);
            }
            if (terraVitaeJuice > rng.draw(1000)) {
              await makeCreature(encounters[1], CREATURE_TERRAVITAE_AGENT);
            } else {
              await makeCreature(encounters[1], CREATURE_TERRAVITAE_STUDENT);
            }
          } else {
            await makeCreature(encounters[0], CREATURE_AGENT);
            await makeCreature(encounters[1], CREATURE_AGENT);
          }
        case SITE_RESIDENTIAL_MAFIA:
          await makeCreature(encounters[0], CREATURE_MAFIA_GOON);
          await makeCreature(encounters[1], CREATURE_MAFIA_GOON);
        case SITE_EVIL_SUPERVILLAIN:
          await makeCreature(encounters[0], CREATURE_SUPERMINION);
          await makeCreature(encounters[1], CREATURE_SUPERMINION);
        case SITE_CORPORATE_HEADQUARTERS:
        case SITE_CORPORATE_HOUSE:
        case SITE_BUSINESS_ARMSDEALER:
        case SITE_BUSINESS_BANK:
        case SITE_INDUSTRY_NUCLEAR:
        case SITE_MEDIA_MOVIES:
        default:
          await makeCreature(encounters[0], CREATURE_MERC);
          await makeCreature(encounters[1], CREATURE_MERC);
      }
    }
  }

  Future<void> specialSecurity(bool metaldetect) async {
    int autoadmit = 0;
    final sleepername = FixedText(80);
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    await spawnSecurity();
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].base == curSite) {
        autoadmit = 1;
        if (pool[p].type == encounters[0].type) {
          autoadmit = 2;
          sleepername.setText(pool[p].name.toString());
          encounters[0].name.setText(sleepername.toString());
          encounters[0].align = 1;
          encounters[0].cantBluff = 1;
          break;
        }
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    if (siteAlarm != 0) {
      addText("The security checkpoint is abandoned.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = SPECIAL_NONE;
      return;
    } else if (autoadmit != 0) {
      addText("The squad flashes ID badges.", gameLog);
      metaldetect = false;
      gameLog.newline();
      levelMap[locx][locy][locz].special = SPECIAL_SECURITY_SECONDVISIT;
    } else {
      if (metaldetect) {
        addText("The squad steps into a metal detector.", gameLog);
      } else {
        addText("This door is guarded.", gameLog);
      }
      gameLog.newline();
      levelMap[locx][locy][locz].special = SPECIAL_SECURITY_SECONDVISIT;
    }
    printencounter();
    await getKey();
    int rejected = NOT_REJECTED;
    // Size up the squad for entry
    for (int s = 0; s < 6; s++) {
      if (activeSquad!.squad[s] != null) {
        // Wrong clothes? Gone
        if (activeSquad!.squad[s]!.isNaked() &&
            activeSquad!.squad[s]!.animalGloss != ANIMALGLOSS_ANIMAL) {
          if (rejected > REJECTED_NUDE) {
            rejected = REJECTED_NUDE;
          }
        }
        if (autoadmit < 1 && hasDisguise(activeSquad!.squad[s]!) == 0) {
          if (rejected > REJECTED_DRESSCODE) {
            rejected = REJECTED_DRESSCODE;
          }
        }
        // Busted, cheap, bloody clothes? Gone
        if (autoadmit < 2 && activeSquad!.squad[s]!.getArmor().isBloody()) {
          if (rejected > REJECTED_BLOODYCLOTHES) {
            rejected = REJECTED_BLOODYCLOTHES;
          }
        }
        if (autoadmit < 2 && activeSquad!.squad[s]!.getArmor().isDamaged()) {
          if (rejected > REJECTED_DAMAGEDCLOTHES) {
            rejected = REJECTED_DAMAGEDCLOTHES;
          }
        }
        if (autoadmit < 2 &&
            activeSquad!.squad[s]!.getArmor().getQuality() != 1) {
          if (rejected > REJECTED_SECONDRATECLOTHES) {
            rejected = REJECTED_SECONDRATECLOTHES;
          }
        }
        // Suspicious weapons? Gone
        if (autoadmit < 2 &&
            weaponCheck(activeSquad!.squad[s]!, metaldetect) > 0) {
          if (rejected > REJECTED_WEAPONS) {
            rejected = REJECTED_WEAPONS;
          }
        }
        // Fail a tough disguise check? Gone
        if (autoadmit < 1 &&
            disguiseSite(siteType) != 0 &&
            !activeSquad!.squad[s]!.skillCheck(
              SKILL_DISGUISE,
              DIFFICULTY_CHALLENGING,
            )) {
          if (rejected > REJECTED_SMELLFUNNY) {
            rejected = REJECTED_SMELLFUNNY;
          }
        }
        // Underage? Gone
        if (autoadmit < 1 && activeSquad!.squad[s]!.age < 18) {
          if (rejected > REJECTED_UNDERAGE) {
            rejected = REJECTED_UNDERAGE;
          }
        }
      }
    }
    move(17, 1);
    switch (rejected) {
      case REJECTED_NUDE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        if (autoadmit != 0) {
          addText("\"Jesus! Put some clothes on!\"", gameLog);
        } else {
          switch (rng.draw(4)) {
            case 0:
              addText("\"Get out of here you nudist!!\"", gameLog);
            case 1:
              addText("\"Back off, creep!\"", gameLog);
            case 2:
              addText("\"Jesus!! Somebody call the cops!\"", gameLog);
            case 3:
              addText("\"Are you sleepwalking?!\"", gameLog);
          }
        }
        gameLog.newline();
      case REJECTED_UNDERAGE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (rng.draw(4)) {
          case 0:
            addText("\"No admittance, youngster.\"", gameLog);
          case 1:
            addText("\"You're too young to work here.\"", gameLog);
          case 2:
            addText("\"Go play someplace else.\"", gameLog);
          case 3:
            addText("\"Where's your mother?\"", gameLog);
        }
        gameLog.newline();
      case REJECTED_DRESSCODE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (rng.draw(1)) {
          case 0:
            addText("\"Employees only.\"", gameLog);
        }
        gameLog.newline();
      case REJECTED_SMELLFUNNY:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (rng.draw(4)) {
          case 0:
            addText("\"You don't work here, do you?\"", gameLog);
          case 1:
            addText("\"Hmm... can I see your badge?\"", gameLog);
          case 2:
            addText("\"There's just something off about you.\"", gameLog);
          case 3:
            addText("\"You must be new. You'll need your badge.\"", gameLog);
        }
        gameLog.newline();
      case REJECTED_BLOODYCLOTHES:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (rng.draw(5)) {
          case 0:
            addText("\"Good God! What is wrong with your clothes?\"", gameLog);
          case 1:
            addText(
              "\"Are you hurt?! The aid station is the other way!\"",
              gameLog,
            );
          case 2:
            addText("\"Your clothes, that's blood!\"", gameLog);
          case 3:
            addText(
              "\"Blood?! That's more than a little suspicious...\"",
              gameLog,
            );
          case 4:
            addText("\"Did you just butcher a cat?!\"", gameLog);
          case 5:
            addText("\"Blood everywhere...?\"", gameLog);
        }
        gameLog.newline();
      case REJECTED_DAMAGEDCLOTHES:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (rng.draw(2)) {
          case 0:
            addText("\"Good God! What is wrong with your clothes?\"", gameLog);
          case 1:
            addText("\"Is that a damaged halloween costume?\"", gameLog);
        }
        gameLog.newline();
      case REJECTED_SECONDRATECLOTHES:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        switch (rng.draw(2)) {
          case 0:
            addText("\"That looks like you sewed it yourself.\"", gameLog);
          case 1:
            addText(
              "\"That's a poor excuse for a uniform. Who are you?\"",
              gameLog,
            );
        }
        gameLog.newline();
      case REJECTED_WEAPONS:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        if (metaldetect) {
          addText("-BEEEP- -BEEEP- -BEEEP-", gameLog);
          siteAlarm = 1;
        } else {
          switch (rng.draw(5)) {
            case 0:
              addText("\"Put that away!\"", gameLog);
            case 1:
              addText("\"Hey, back off!\"", gameLog);
            case 2:
              addText("\"Don't try anything!\"", gameLog);
            case 3:
              addText("\"Are you here to make trouble?\"", gameLog);
            case 4:
              addText("\"Stay back!\"", gameLog);
          }
        }
        gameLog.newline();
      case NOT_REJECTED:
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        switch (rng.draw(4)) {
          case 0:
            addText("\"Move along.\"", gameLog);
          case 1:
            addText("\"Have a nice day.\"", gameLog);
          case 2:
            addText("\"Quiet day, today.\"", gameLog);
          case 3:
            addText("\"Go on in.\"", gameLog);
        }
        gameLog.newline();
    }
    await getKey();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {
        if (levelMap[locx + dx][locy + dy][locz].flag & SITEBLOCK_DOOR != 0) {
          if (rejected < NOT_REJECTED) {
            levelMap[locx + dx][locy + dy][locz].flag |= SITEBLOCK_LOCKED;
            levelMap[locx + dx][locy + dy][locz].flag |= SITEBLOCK_CLOCK;
          } else {
            levelMap[locx + dx][locy + dy][locz].flag &= ~SITEBLOCK_DOOR;
          }
        }
      }
    }
    encounters[0].cantBluff = 1;
  }

  Future<void> specialSecurityCheckpoint() async {
    await specialSecurity(false);
  }

  Future<void> specialSecurityMetaldetectors() async {
    await specialSecurity(true);
  }

  Future<void> specialSecuritySecondvisit() async {
    await spawnSecurity();
  }

  Future<void> specialBankVault() async {
    clearMessageArea(true);
    move(16, 1);
    addText("The vault door has three layers: A combo lock, ", gameLog);
    move(17, 1);
    addText("an electronic lock, and a biometric lock.", gameLog);
    gameLog.newline();
    await getKey();
    clearMessageArea(true);
    move(16, 1);
    addText("You will need a security expert, a computer ", gameLog);
    move(17, 1);
    addText("expert, and one of the bank managers.", gameLog);
    gameLog.newline();
    await getKey();
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].type == CREATURE_BANK_MANAGER &&
          pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
          pool[p].base == curSite) {
        clearMessageArea(true);
        move(16, 1);
        addText("Sleeper ", gameLog);
        addText(pool[p].name, gameLog);
        addText(" can handle the biometrics, ", gameLog);
        move(17, 1);
        addText("but you'll still have to crack the other locks.", gameLog);
        gameLog.newline();
        await getKey();
        break;
      }
    }
    while (true) {
      clearMessageArea(true);
      move(16, 1);
      addText("Open the bank vault? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText("First is the combo lock that will have ", gameLog);
        move(17, 1);
        addText("be cracked by a security expert.", gameLog);
        gameLog.newline();
        await getKey();
        if (await unlock(UNLOCK_VAULT, actual) == 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The squad can only dream of the money ", gameLog);
          move(17, 1);
          addText("on the other side of this door...", gameLog);
          gameLog.newline();
          await getKey();
          levelMap[locx][locy][locz].special = -1;
        } else {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("Next is the electronic lock that will have ", gameLog);
          move(17, 1);
          addText("be bypassed by a computer expert.", gameLog);
          gameLog.newline();
          await getKey();
          if (await hack(HACK_VAULT, actual) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "The money was so close the squad could taste it!",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            levelMap[locx][locy][locz].special = -1;
          } else {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("Last is the biometric lock that keyed only ", gameLog);
            move(17, 1);
            addText("to the bank's managers.", gameLog);
            gameLog.newline();
            await getKey();
            Creature? manager;
            bool canbreakin = false;
            for (int s = 0; s < 6; s++) {
              final Creature? c = activeSquad!.squad[s];
              if (c != null) {
                if (c.type == CREATURE_BANK_MANAGER) {
                  manager = c;
                  if (c.joinDays < 30 && c.flag & CREATUREFLAG_KIDNAPPED == 0) {
                    clearMessageArea(true);
                    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                    move(16, 1);
                    addText(c.name, gameLog);
                    addText(" opens the vault.", gameLog);
                    gameLog.newline();
                    await getKey();
                    canbreakin = true;
                    break;
                  }
                }
                if (c.prisoner != null &&
                    c.prisoner!.type == CREATURE_BANK_MANAGER) {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("The hostage is forced to open the vault.", gameLog);
                  gameLog.newline();
                  await getKey();
                  canbreakin = true;
                  break;
                }
              }
            }
            if (!canbreakin) {
              for (int p = 0; p < pool.length; p++) {
                if (pool[p].base == curSite &&
                    pool[p].type == CREATURE_BANK_MANAGER) {
                  clearMessageArea(true);
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(16, 1);
                  addText("Sleeper ", gameLog);
                  addText(pool[p].name, gameLog);
                  addText(" opens the vault, ", gameLog);
                  move(17, 1);
                  addText(
                    "and will join the active LCS to avoid arrest.",
                    gameLog,
                  );
                  gameLog.newline();
                  await getKey();
                  canbreakin = true;
                  pool[p].location = pool[p].base = activeSquad!.squad[0]!.base;
                  pool[p].flag &= ~CREATUREFLAG_SLEEPER;
                  pool[p].activity.type = ACTIVITY_NONE;
                  pool[p].crimesSuspected[LAWFLAG_BANKROBBERY]++;
                  break;
                }
              }
            }
            if (canbreakin) {
              criminalizeParty(LAWFLAG_BANKROBBERY);
              siteCrime += 20;
              siteStory!.crime.add(CRIME_BANKVAULTROBBERY);
              levelMap[locx + 1][locy][locz].flag &= ~SITEBLOCK_DOOR;
              levelMap[locx - 1][locy][locz].flag &= ~SITEBLOCK_DOOR;
              levelMap[locx][locy + 1][locz].flag &= ~SITEBLOCK_DOOR;
              levelMap[locx][locy - 1][locz].flag &= ~SITEBLOCK_DOOR;
              levelMap[locx][locy][locz].special = -1;
            } else {
              if (manager != null) {
                clearMessageArea(true);
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(16, 1);
                addText(manager.name, gameLog);
                addText(" is no longer recognized.", gameLog);
                gameLog.newline();
                await getKey();
              } else {
                clearMessageArea(true);
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(16, 1);
                addText("The squad has nobody that can do the job.", gameLog);
                gameLog.newline();
                await getKey();
              }
            }
          }
        }
        if (actual.value != 0) {
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialBankTeller() async {
    if (siteAlarm != 0 ||
        siteAlienate != 0 ||
        locations[curSite].siege.siege != 0) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The teller window is empty.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
    } else {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("A bank teller is available.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      await makeCreature(encounters[0], CREATURE_BANK_TELLER);
    }
  }

  Future<void> specialBankMoney() async {
    clearMessageArea(false);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(16, 1);
    addText("The squad loads bricks of cash into a duffel bag.", gameLog);
    gameLog.newline();
    levelMap[locx][locy][locz].special = -1;
    activeSquad!.loot.add(Money(this, 20000));
    siteCrime += 20;
    if (siteAlarm == 0 && siteAlarmTimer != 0) {
      siteAlarmTimer = 0;
    } else if (siteAlarm == 0 && rng.draw(2) == 0) {
      siteAlarm = 1;
    } else if (siteAlarm != 0 && postAlarmTimer <= 60) {
      postAlarmTimer += 20;
    } else if (siteAlarm != 0 && postAlarmTimer <= 80 && rng.draw(2) != 0) {
      postAlarmTimer = 81;
    } else if (siteAlarm != 0 &&
        postAlarmTimer > 80 &&
        rng.draw(2) != 0 &&
        swatCounter < 2) {
      await getKey();
      if (siteStory!.godeeplong < 2) {
        siteStory!.godeeplong += 2;
      }
      move(17, 1);
      if (swatCounter > 0) {
        addText("Another SWAT team moves in!!", gameLog);
      } else {
        addText("A SWAT team storms the vault!!", gameLog);
      }
      gameLog.newline();
      swatCounter++;
      int swatnum = 9;
      for (int e = 0; e < ENCMAX; e++) {
        if (!encounters[e].exists) {
          await makeCreature(encounters[e], CREATURE_SWAT);
          swatnum--;
          if (swatnum <= 0) {
            break;
          }
        }
      }
    }
    await getKey();
  }

  Future<void> specialOvalOffice() async {
    // Clear entire Oval Office area
    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {
        if (levelMap[locx + dx][locy + dy][locz].special ==
                SPECIAL_OVAL_OFFICE_NW ||
            levelMap[locx + dx][locy + dy][locz].special ==
                SPECIAL_OVAL_OFFICE_NE ||
            levelMap[locx + dx][locy + dy][locz].special ==
                SPECIAL_OVAL_OFFICE_SW ||
            levelMap[locx + dx][locy + dy][locz].special ==
                SPECIAL_OVAL_OFFICE_SE) {
          levelMap[locx + dx][locy + dy][locz].special = -1;
        }
      }
    }
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    if (siteAlarm != 0) {
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(16, 1, "The President isn't here... ", gameLog);
      printsitemap(locx, locy, locz);
      await getKey();
      textAt(17, 1, "Secret Service agents ambush the squad!", gameLog);
      gameLog.newline();
      for (int e = 0; e < 6; e++) {
        await makeCreature(encounters[e], CREATURE_SECRET_SERVICE);
      }
      printencounter();
      await getKey();
      await enemyAttack();
      await creatureAdvance();
    } else {
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(16, 1, "The President is in the Oval Office.", gameLog);
      gameLog.newline();
      printsitemap(locx, locy, locz);
      for (int e = 0; e < 2; e++) {
        await makeCreature(encounters[e], CREATURE_SECRET_SERVICE);
      }
      encounters[2].copyFrom(await uniqueCreatures.president());
      printencounter();
      await getKey();
    }
  }

  Future<void> specialCcsBoss() async {
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    if (siteAlarm != 0 ||
        siteAlienate != 0 ||
        locations[curSite].siege.siege != 0) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The CCS leader is ready for you!", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      await makeCreature(encounters[0], CREATURE_CCS_ARCHCONSERVATIVE);
      await makeCreature(encounters[1], CREATURE_CCS_VIGILANTE);
      await makeCreature(encounters[2], CREATURE_CCS_VIGILANTE);
      await makeCreature(encounters[3], CREATURE_CCS_VIGILANTE);
      await makeCreature(encounters[4], CREATURE_CCS_VIGILANTE);
      await makeCreature(encounters[5], CREATURE_CCS_VIGILANTE);
    } else {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The CCS leader is here.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      await makeCreature(encounters[0], CREATURE_CCS_ARCHCONSERVATIVE);
    }
  }

  Future<void> specialTerraVitaeOffice() async {
    levelMap[locx][locy][locz].special = -1;
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    if (locations[curSite].siege.siege != 0) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The TV founder is not in ", gameLog);
      addText(tvLeaderHisher(), gameLog);
      addText("office.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
    } else if ((siteAlarm != 0 ||
            siteAlienate != 0 ||
            locations[curSite].siege.siege != 0) &&
        uniqueCreatures.tvLeaderState == UNIQUECREATURE_ALIVE) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(uniqueCreatures.tvLeader().name, gameLog);
      addText(" is ready for you!", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      encounters[0].copyFrom(uniqueCreatures.tvLeader());
      await makeCreature(encounters[1], CREATURE_TERRAVITAE_AGENT);
      await makeCreature(encounters[2], CREATURE_TERRAVITAE_AGENT);
      await makeCreature(encounters[3], CREATURE_TERRAVITAE_AGENT);
      await makeCreature(encounters[4], CREATURE_TERRAVITAE_AGENT);
      await makeCreature(encounters[5], CREATURE_TERRAVITAE_AGENT);
    } else {
      switch (uniqueCreatures.tvLeaderState) {
        case UNIQUECREATURE_ALIVE:
          clearMessageArea(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText(uniqueCreatures.tvLeader().name, gameLog);
          addText(" is in ", gameLog);
          addText(tvLeaderHisher(), gameLog);
          addText(" office.", gameLog);
          gameLog.newline();
          levelMap[locx][locy][locz].special = -1;
          await getKey();
          for (int e = 0; e < ENCMAX; e++) {
            encounters[e].exists = false;
          }
          encounters[0].copyFrom(uniqueCreatures.tvLeader());
          encounters[0].exists = true;
        case UNIQUECREATURE_DEAD:
          clearMessageArea(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The Terra Vitae founder is dead.", gameLog);
          gameLog.newline();
          levelMap[locx][locy][locz].special = -1;
          await getKey();
        case UNIQUECREATURE_LIBERAL:
          clearMessageArea(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The TV founder is not in ", gameLog);
          addText(tvLeaderHisher(), gameLog);
          addText(" office", gameLog);
          gameLog.newline();
          levelMap[locx][locy][locz].special = -1;
          await getKey();
      }
    }
  }

  Future<void> specialTerraVitaeBed() async {
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    if (locations[curSite].siege.siege != 0) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The TV founder is not in ", gameLog);
      addText(tvLeaderHisher(), gameLog);
      addText(" home", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
    } else if ((siteAlarm != 0 ||
            siteAlienate != 0 ||
            locations[curSite].siege.siege != 0) &&
        uniqueCreatures.tvLeaderState == UNIQUECREATURE_ALIVE) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(uniqueCreatures.tvLeader().name, gameLog);
      addText(" must have escaped out ", gameLog);
      addText(tvLeaderHisher(), gameLog);
      addText("bedroom door!", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
    } else {
      switch (uniqueCreatures.tvLeaderState) {
        case UNIQUECREATURE_ALIVE:
          clearMessageArea(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText(uniqueCreatures.tvLeader().name, gameLog);
          if (uniqueCreatures.tvLeader().genderConservative == GENDER_FEMALE) {
            addText(" is in bed with her husband.", gameLog);
          } else {
            addText(" is in bed with his wife.", gameLog);
          }
          gameLog.newline();
          levelMap[locx][locy][locz].special = -1;
          await getKey();
          for (int e = 0; e < ENCMAX; e++) {
            encounters[e].exists = false;
          }
          encounters[0].copyFrom(uniqueCreatures.tvLeader());
          encounters[0].exists = true;
          await makeCreature(encounters[1], CREATURE_TERRAVITAE_AGENT);
          if (uniqueCreatures.tvLeader().genderConservative == GENDER_FEMALE) {
            encounters[1].genderLiberal = encounters[1].genderConservative =
                GENDER_MALE;
          } else {
            encounters[1].genderLiberal = encounters[1].genderConservative =
                GENDER_FEMALE;
          }
          encounters[1].age = encounters[0].age + rng.draw(5) - 2;
        case UNIQUECREATURE_DEAD:
          clearMessageArea(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText(locations[curSite].name, gameLog);
          addText("'s owner is dead.", gameLog);
          gameLog.newline();
          levelMap[locx][locy][locz].special = -1;
          await getKey();
        case UNIQUECREATURE_LIBERAL:
          clearMessageArea(false);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The TV founder is not in ", gameLog);
          addText(tvLeaderHisher(), gameLog);
          addText(" bedroom", gameLog);
          gameLog.newline();
          levelMap[locx][locy][locz].special = -1;
          await getKey();
        default:
          addText("special_terra_vitae_bed: bad TV leader state ");
          addText(uniqueCreatures.tvLeaderState);
          await readKey();
          endGame(1);
      }
    }
    levelMap[locx][locy][locz].special = -1;
  }

  Future<void> specialWildernessTree() async {
    int bestsciencescore = 0;
    int bestscienceperson = 0;
    int i = 0;
    int escapedifficulty = 0;
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You see an endangered ", gameLog);
      switch ((locx + locy).remainder(18)) {
        case 0:
          addText("redwood", gameLog);
        case 1:
          addText("cypress", gameLog);
        case 2:
          addText("juniper", gameLog);
        case 3:
          addText("pine", gameLog);
        case 4:
          addText("spruce", gameLog);
        case 5:
          addText("hemlock", gameLog);
        case 6:
          addText("oak", gameLog);
        case 7:
          addText("hickory", gameLog);
        case 8:
          addText("elm", gameLog);
        case 9:
          addText("maple", gameLog);
        case 10:
          addText("chestnut", gameLog);
        case 11:
          addText("buckeye", gameLog);
        case 12:
          addText("laurel", gameLog);
        case 13:
          addText("palm", gameLog);
        case 14:
          addText("yucca", gameLog);
        case 15:
          addText("cycad", gameLog);
        case 16:
          addText("tree fern", gameLog);
        case 17:
          addText("lycopod", gameLog);
      }
      addText(".", gameLog);
      move(17, 1);
      if (wildernessHealth >= WILDERNESS_HEALTH_MAXIMUM) {
        addText(
          "This environment is as pristine as when humans first arrived.",
        );
      } else if (laws[LAW_BIODIVERSITY] > -2) {
        addText("Try to save it? (Yes or No)");
      } else {
        addText("Try to save it? This would be treason! (Yes or No)");
      }
      final c = await getKey();
      if (wildernessHealth >= WILDERNESS_HEALTH_MAXIMUM) {
        levelMap[locx][locy][locz].special = -1;
        return;
      }
      if (c == Key.y) {
        levelMap[locx][locy][locz].special = -1;
        int time = 20 + rng.draw(10);
        if (time < 1) {
          time = 1;
        }
        if (siteAlarmTimer > time || siteAlarmTimer == -1) {
          siteAlarmTimer = time;
        }
        await alienationCheck(0);
        await noticeCheck(-1, DIFFICULTY_CHALLENGING);
        siteCrime += 10;
        // Find the best science skill of the squad
        i = 0;
        bestscienceperson = 0;
        bestsciencescore = 0;
        for (; activeSquad!.squad[i] != null; i++) {
          if (activeSquad!.squad[i]!.getSkill(SKILL_SCIENCE) +
                  activeSquad!.squad[i]!.getAttribute(
                        ATTRIBUTE_INTELLIGENCE,
                        true,
                      ) ~/
                      2 >
              bestsciencescore) {
            bestsciencescore =
                activeSquad!.squad[i]!.getSkill(SKILL_SCIENCE) +
                activeSquad!.squad[i]!.getAttribute(
                      ATTRIBUTE_INTELLIGENCE,
                      true,
                    ) ~/
                    2;
            bestscienceperson = i;
          }
          activeSquad!.squad[i]!.train(SKILL_SCIENCE, 20, 99);
        }
        if (activeSquad!.squad[bestscienceperson]!.skillCheck(
          SKILL_SCIENCE,
          DIFFICULTY_FORMIDABLE,
        )) {
          move(16, 1);
          addText(
            "You manage to save an endangered species! Hooray for the LCS!",
          );
          wildernessHealth++;
          juiceParty(20, 500);
          await readKey();
          escapedifficulty =
              DIFFICULTY_CHALLENGING -
              (laws[LAW_BIODIVERSITY] + laws[LAW_CORPORATE]);
          siteStory!.crime.add(CRIME_SAVE_TREES);
          siteCrime += 5 * (1 + (laws[LAW_BIODIVERSITY].abs() == 2 ? 1 : 0));
          if (!activeSquad!.squad[bestscienceperson]!.skillCheck(
            SKILL_STEALTH,
            escapedifficulty,
          )) {
            siteAlarm = 1;
            move(17, 1);
            if (laws[LAW_BIODIVERSITY] == -2) {
              criminalizeParty(LAWFLAG_TREASON);
            } else {
              criminalizeParty(LAWFLAG_VANDALISM);
            }
            if (endGameState >= ENDGAME_CCS_APPEARANCE &&
                endGameState < ENDGAME_CCS_DEFEATED) {
              addText("The CCS moves in on the squad!");
              for (int e = 0; e < ENCMAX; e++) {
                encounters[e].exists = false;
              }
              for (i = 0; i < ENCMAX; i++) {
                if (rng.draw(i) > 3) {
                  break;
                }
                switch (rng.draw(10)) {
                  case 6:
                  case 7:
                    await makeCreature(encounters[i], CREATURE_CCS_SNIPER);
                  case 8:
                    await makeCreature(encounters[i], CREATURE_CCS_MOLOTOV);
                  case 9:
                    await makeCreature(
                      encounters[i],
                      CREATURE_CCS_ARCHCONSERVATIVE,
                    );
                  case 0:
                  case 1:
                  case 2:
                  case 3:
                  case 4:
                  case 5:
                  default:
                    await makeCreature(encounters[i], CREATURE_CCS_VIGILANTE);
                }
              }
            } else {
              addText("Corporate mercenaries move in on the squad!");
              for (int e = 0; e < ENCMAX; e++) {
                encounters[e].exists = false;
              }
              for (i = 0; i < ENCMAX; i++) {
                if (rng.draw(i) > 3) {
                  break;
                }
                await makeCreature(encounters[i], CREATURE_MERC);
              }
            }
          }
        } else {
          move(16, 1);
          addText(
            "Ecology is a science, and the squad hasn't mastered it enough to use it!",
          );
          await readKey();
          escapedifficulty =
              DIFFICULTY_HARD - (laws[LAW_BIODIVERSITY] + laws[LAW_CORPORATE]);
          if (!activeSquad!.squad[bestscienceperson]!.skillCheck(
            SKILL_STEALTH,
            escapedifficulty,
          )) {
            siteAlarm = 1;
            move(17, 1);
            if (laws[LAW_BIODIVERSITY] == -2) {
              criminalizeParty(LAWFLAG_TREASON);
            } else {
              criminalizeParty(LAWFLAG_VANDALISM);
            }
            addText("You have the feeling that you should not linger here.");
          }
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialChurchAltar() async {
    if (siteAlarm != 0) {
      siteCrime += 10;
      siteStory!.crime.add(CRIME_DISRUPT_WEDDING);
      levelMap[locx][locy][locz].special = -1;
    }
    clearMessageArea(false);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    addText("A wedding is taking place here.", gameLog);
    gameLog.newline();
    await getKey();
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    await makeCreature(encounters[0], CREATURE_PRIEST);
    await makeCreature(encounters[1], CREATURE_GROOM);
    await makeCreature(encounters[2], CREATURE_BRIDE);
  }

  Future<void> specialChurchSafe() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found a safe.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Open it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_SAFE, actual) != 0) {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("Who knew that churches kept files like these?", gameLog);
          gameLog.newline();
          Item? it = Loot(
            this,
            lootTypes[lootTypeIndex("LOOT_CHURCHFILES")],
            1,
          );
          activeSquad!.loot.add(it);
          it = Loot(this, lootTypes[lootTypeIndex("LOOT_CHURCHFILES")], 1);
          activeSquad!.loot.add(it);
          juiceParty(50, 1000);
          siteCrime += 40;
          int time = 20 + rng.draw(10);
          if (time < 1) {
            time = 1;
          }
          if (siteAlarmTimer > time || siteAlarmTimer == -1) {
            siteAlarmTimer = time;
          }
          await getKey();
        }
        if (actual.value != 0) {
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
          levelMap[locx][locy][locz].special = -1;
          siteCrime += 3;
          siteStory!.crime.add(CRIME_CHURCH_FILES);
          criminalizeParty(LAWFLAG_THEFT);
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialMafiaFiles() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found a safe.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Open it? (Yes or No)");
      final c = await getKey();
      if (c == Key.y) {
        final actual = Value<int>(0);
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_SAFE, actual) != 0) {
          bool empty = true;
          Item? it;
          if (!deagle) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The squad has found a Desert Eagle.", gameLog);
            gameLog.newline();
            await getKey();
            final de = Weapon(
              this,
              weaponTypes[weaponTypeIndex("WEAPON_DESERT_EAGLE")],
              1,
            );
            final r = Clip(this, clipTypes[clipTypeIndex("CLIP_50AE")], 1);
            de.reload(r);
            activeSquad!.loot.add(de);
            it = Clip(this, clipTypes[clipTypeIndex("CLIP_50AE")], 9);
            activeSquad!.loot.add(it);
            deagle = true;
            empty = false;
          }
          if (rng.draw(2) != 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "You probably don't want to know where the Mob got these \$100 bills.",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            it = Money(this, 1000 * (1 + rng.draw(10)));
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(2) != 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "The squad Liberates some expensive Mafia jewelery.",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            it = Loot(
              this,
              lootTypes[lootTypeIndex("LOOT_EXPENSIVEJEWELERY")],
              3,
            );
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "There are some... very compromising photos here.",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            it = Loot(this, lootTypes[lootTypeIndex("LOOT_MAFIAPHOTOS")], 1);
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("There are some drugs here.", gameLog);
            gameLog.newline();
            await getKey();
            empty = false;
          }
          if (rng.draw(3) == 0) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(
              "You find documents describing blatant criminal Mafia activity.",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            it = Loot(this, lootTypes[lootTypeIndex("LOOT_MAFIAFILES")], 1);
            activeSquad!.loot.add(it);
            empty = false;
          }
          if (empty) {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("Wow, it's empty.  That sucks.", gameLog);
            gameLog.newline();
            await getKey();
          } else {
            juiceParty(50, 1000);
            siteCrime += 40;
            siteStory!.crime.add(CRIME_MAFIA_PHOTOS);
            int time = 20 + rng.draw(10);
            if (time < 1) {
              time = 1;
            }
            if (siteAlarmTimer > time || siteAlarmTimer == -1) {
              siteAlarmTimer = time;
            }
          }
        }
        if (actual.value != 0) {
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
          levelMap[locx][locy][locz].special = -1;
        }
        return;
      } else if (c == Key.n) {
        return;
      }
    }
  }

  Future<void> specialMafiaDon() async {
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    if (siteAlarm != 0 ||
        siteAlienate != 0 ||
        locations[curSite].siege.siege != 0) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The Mob boss has laid a trap for you!", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      await makeCreature(encounters[0], CREATURE_MAFIA_HITMAN);
      await makeCreature(encounters[1], CREATURE_MAFIA_HITMAN);
      await makeCreature(encounters[2], CREATURE_MAFIA_YOYIMBO);
      await makeCreature(encounters[3], CREATURE_MAFIA_GOON);
      await makeCreature(encounters[4], CREATURE_MAFIA_GOON);
      await makeCreature(encounters[5], CREATURE_MAFIA_GOON);
    } else {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The Mafia Don is here.", gameLog);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      await makeCreature(encounters[0], CREATURE_MAFIA_DON);
      await makeCreature(encounters[1], CREATURE_MAFIA_LADY);
    }
  }

  Future<void> specialEvilSupervillain() async {
    final evilindex = await uniqueCreatures.getSupervillainIndex(curSite, true);
    final eviltype = await uniqueCreatures.getSupervillainType(evilindex);
    int evilminion = -1;
    if (eviltype == SUPERVILLAIN_TYPE_NOVILLAIN) {
      move(16, 1);
      addText("The base is empty, and contains no supervillain");
    } else if (siteAlarm != 0 ||
        siteAlienate != 0 ||
        locations[curSite].siege.siege != 0) {
      if (siteStory!.godeeplong == 0) {
        siteStory!.godeeplong++;
      }
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(uniqueCreatures.supervillain(evilindex).name);
      addText(" is waiting for you!");
      move(17, 1);
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText("\"Mwa ha ha ha ha ha!\"");
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      gameLog.newline();
      levelMap[locx][locy][locz].special = -1;
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      encounters[0].copyFrom(uniqueCreatures.supervillain(evilindex));
      encounters[0].exists = true;
      switch (eviltype) {
        case SUPERVILLAIN_TYPE_CRIMELORD:
          evilminion = CREATURE_MAFIA_HITMAN;
        case SUPERVILLAIN_TYPE_MILITARY:
          evilminion = CREATURE_SOLDIER;
        case SUPERVILLAIN_TYPE_SORCERY:
          evilminion = CREATURE_SUPERMINION;
        case SUPERVILLAIN_TYPE_SCIENCE:
          evilminion = CREATURE_GENETIC;
        case SUPERVILLAIN_TYPE_CORPORATE:
          evilminion = CREATURE_MERC;
        case SUPERVILLAIN_TYPE_MUTANT:
          evilminion = CREATURE_SUPERMINION;
        case SUPERVILLAIN_TYPE_ALIEN:
          evilminion = CREATURE_AGENT;
        default:
          addText("special_evil_supervillain: villain type ");
          addText(eviltype);
          addText(" bad");
          await readKey();
          endGame(1);
      }
      await makeCreature(encounters[1], evilminion);
      await makeCreature(encounters[2], evilminion);
      await makeCreature(encounters[3], evilminion);
      await makeCreature(encounters[4], evilminion);
      await makeCreature(encounters[5], evilminion);
    } else {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You have found the evil ");
      addText(uniqueCreatures.supervillain(evilindex).name);
      addText("!");
      await getKey();
      for (int e = 0; e < ENCMAX; e++) {
        encounters[e].exists = false;
      }
      encounters[0].copyFrom(uniqueCreatures.supervillain(evilindex));
      encounters[0].exists = true;
    }
    levelMap[locx][locy][locz].special = -1;
  }

  Future<void> specialEvilTrap() async {
    final evilindex = await uniqueCreatures.getSupervillainIndex(curSite, true);
    final eviltype = await uniqueCreatures.getSupervillainType(evilindex);
    bool trapevaded = true;
    int damage = 0;
    addText("Trap here");
    await readKey();
    if (eviltype == SUPERVILLAIN_TYPE_NOVILLAIN) {
      // No villains, no traps
      levelMap[locx][locy][locz].special = -1;
      return;
    } else {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(uniqueCreatures.supervillain(evilindex).name);
      addText(" has created a devious trap for you here!");
      await getKey();
      for (int i = 0; i < 6; i++) {
        if (activeSquad!.squad[i] != null) {
          if (!activeSquad!.squad[i]!.attributeCheck(
                ATTRIBUTE_AGILITY,
                DIFFICULTY_HARD,
              ) &&
              !activeSquad!.squad[i]!.attributeCheck(
                ATTRIBUTE_INTELLIGENCE,
                DIFFICULTY_HARD,
              )) {
            damage = 20 + rng.draw(120);
            damage -=
                2 * activeSquad!.squad[i]!.getAttribute(ATTRIBUTE_HEALTH, true);
            damage = 0 < damage ? damage : 0;
            move(16, 1);
            trapevaded = false;
            if (damage == 0) {
              addText(activeSquad!.squad[i]!.name);
              addText(
                " is caught in the trap but through luck or fortitude survives!",
              );
            } else {
              activeSquad!.squad[i]!.blood -= damage;
              activeSquad!.squad[i]!.blood =
                  (0 < activeSquad!.squad[i]!.blood
                          ? activeSquad!.squad[i]!.blood
                          : 0)
                      .toSigned(16);
              if (activeSquad!.squad[i]!.blood > 0) {
                addText(activeSquad!.squad[i]!.name);
                addText(" is caught in the trap and is injured!");
              } else {
                addText(activeSquad!.squad[i]!.name);
                addText(" falls victim to the deadly trap!");
                await activeSquad!.squad[i]!.die();
                if (activeSquad!.squad[i]!.type == CREATURE_TERRAVITAE_LEADER) {
                  newsStories.add(
                    tvLeaderDiesStory(activeSquad!.squad[i], TVDEATH_TRAP)!,
                  );
                }
                activeSquad!.squad[i]!.location = -1;
                activeSquad!.squad[i] = null;
              }
            }
            await getKey();
          }
        }
      }
      if (trapevaded) {
        move(16, 1);
        addText("But your squad either outwits or dodges the trap!");
      }
    }
    levelMap[locx][locy][locz].special = -1;
  }

  Future<void> specialMoviesScript() async {
    int f = 0;
    int i = 0;
    // Step one: find a movie in the list!
    if (films.isEmpty) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(
        "There are no movies with scripts currently being written!",
        gameLog,
      );
      gameLog.newline();
      refresh();
      await readKey();
      return;
    } else {
      f = rng.draw(films.length);
      i = 0;
      for (; i.toUnsigned(32) < films.length; i++) {
        f--;
        if (f < 0) {
          f = films.length - 1;
        }
        if (films[f].releasestage >= MOVIERELEASE_WRITING &&
            films[f].releasestage <= MOVIERELEASE_EDITING) {
          break;
        }
      }
      if (i.toUnsigned(32) >= films.length) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(
          "There are no movies with scripts currently being written!",
          gameLog,
        );
        gameLog.newline();
        refresh();
        await readKey();
        return;
      }
    }
    int p = 0;
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found the script for a movie in production!", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Attempt to modify it? (Yes or No)");
      refresh();
      final c = Value<int>(await readKey());
      c.value = translateKey(c.value);
      if (c.value == Key.y) {
        levelMap[locx][locy][locz].special = -1;
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        int maxattack = 0;
        int maxp = -1;
        for (p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] != null) {
            if (activeSquad!.squad[p]!.alive) {
              if (activeSquad!.squad[p]!.getSkill(SKILL_WRITING) > maxattack) {
                maxattack = activeSquad!.squad[p]!.getSkill(SKILL_WRITING);
                maxp = p;
              }
            }
          }
        }
        if (maxp > -1) {
          final p = maxp;
          final xp = activeSquad!.squad[p]!.skillRoll(SKILL_WRITING);
          activeSquad!.squad[p]!.train(SKILL_WRITING, xp, 99);
          films[f].liberalscriptediting += xp;
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          addText(
            " tweaks the script to be more favourable to liberalism.",
            gameLog,
          );
          gameLog.newline();
          refresh();
          await readKey();
          await alienationCheck(0);
          await noticeCheck(-1, DIFFICULTY_EASY);
          addJuice(activeSquad!.squad[p]!, xp, xp * 10);
        }
        levelMap[locx][locy][locz].special = -1;
        return;
      } else if (c.value == Key.n) {
        return;
      }
    }
  }

  Future<void> specialMoviesFunds() async {
    while (true) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You've found the safe with the movie funds.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("Open it? (Yes or No)");
      refresh();
      final c = Value<int>(await readKey());
      c.value = translateKey(c.value);
      if (c.value == Key.y) {
        final actual = Value<int>(0);
        clearMessageArea(true);
        siteAlarm = 1;
        move(16, 1);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText("Alarms go off!", gameLog);
        gameLog.newline();
        refresh();
        await readKey();
        if (siteStory!.godeeplong == 0) {
          siteStory!.godeeplong++;
        }
        if (await unlock(UNLOCK_VAULT, actual) != 0) {
          int f = 0;
          int i = 0;
          // Step one: find a movie in the list!
          if (films.isEmpty) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            clearMessageArea(true);
            move(16, 1);
            addText(
              "What a drag! It's empty! There must be no movies in production!",
              gameLog,
            );
            gameLog.newline();
          } else {
            f = rng.draw(films.length);
            i = 0;
            for (; i.toUnsigned(32) < films.length; i++) {
              f--;
              if (f < 0) {
                f = films.length - 1;
              }
              if (films[f].releasestage >= MOVIERELEASE_WRITING &&
                  films[f].releasestage <= MOVIERELEASE_EDITING) {
                break;
              }
            }
            if (i.toUnsigned(32) >= films.length) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              clearMessageArea(true);
              move(16, 1);
              addText(
                "What a drag! It's empty! There must be no movies in production!",
                gameLog,
              );
              gameLog.newline();
            } else {
              final fundslooted = rng.draw(films[f].budget ~/ 2);
              siteCrime += fundslooted ~/ 1000;
              films[f].budget -= fundslooted;
              activeSquad!.loot.add(Money(this, fundslooted));
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              addText("The squad grabs as much as they can.", gameLog);
              gameLog.newline();
              criminalizeParty(LAWFLAG_THEFT);
              juiceParty(20, 250);
            }
            refresh();
            await readKey();
          }
        } else {
          clearMessageArea(true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(16, 1);
          addText("The squad is barred from the mountains of cash.", gameLog);
          gameLog.newline();
          refresh();
          await readKey();
        }
        await alienationCheck(0);
        await noticeCheck(-1, DIFFICULTY_EASY);
        levelMap[locx][locy][locz].special = -1;
        return;
      } else if (c.value == Key.n) {
        return;
      }
    }
  }

  Future<void> specialMoviesLead() async {
    int f = 0;
    int i = 0;
    int emptyforLCS = 0;
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    // Step one: find a movie in the list!
    if (films.isEmpty) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(
        "The star's office is empty! There must be no movies in production!",
        gameLog,
      );
      gameLog.newline();
      refresh();
      await readKey();
      return;
    } else {
      f = rng.draw(films.length);
      i = 0;
      for (; i.toUnsigned(32) < films.length; i++) {
        f--;
        if (f < 0) {
          f = films.length - 1;
        }
        if (films[f].releasestage >= MOVIERELEASE_WRITING &&
            films[f].releasestage <= MOVIERELEASE_EDITING) {
          for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (pool[p].id == films[f].leadid) {
              emptyforLCS = 1;
            }
          }
          if (emptyforLCS == 0) {
            break;
          }
        }
      }
      if (i.toUnsigned(32) >= films.length) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        if (emptyforLCS == 0) {
          addText(
            "The star's office is empty! There must be no movies in production!",
            gameLog,
          );
        } else {
          addText(
            "All of the studio's star actors are already sleepers for the LCS!",
            gameLog,
          );
        }
        gameLog.newline();
        refresh();
        await readKey();
        return;
      }
    }
    // If we're here, then we have a film
    for (i = 0; i < ENCMAX; i++) {
      encounters[i].exists = false;
    }
    if (films[f].leadid < 0) {
      await makeCreature(encounters[0], CREATURE_ACTOR);
      await makeCreature(encounters[1], CREATURE_MERC);
      await makeCreature(encounters[2], CREATURE_MERC);
      encounters[0].name.setText("Lead Star");
      encounters[0].align = ALIGN_CONSERVATIVE;
      films[f].leadid = encounters[0].id;
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The movie's lead actor is in ", gameLog);
      addText(encounters[0].hisher());
      addText(" suite, along with two burly bodyguards!");
      gameLog.newline();
      printencounter();
      refresh();
      await readKey();
    }
  }

  Future<void> specialMoviesDirector() async {
    int f = 0;
    int i = 0;
    int emptyforLCS = 0;
    if (siteStory!.godeeplong == 0) {
      siteStory!.godeeplong++;
    }
    // Step one: find a movie in the list!
    if (films.isEmpty) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(
        "The director's office is empty! There must be no movies in production!",
        gameLog,
      );
      gameLog.newline();
      refresh();
      await readKey();
      return;
    } else {
      f = rng.draw(films.length);
      i = 0;
      for (; i.toUnsigned(32) < films.length; i++) {
        f--;
        if (f < 0) {
          f = films.length - 1;
        }
        if (films[f].releasestage >= MOVIERELEASE_WRITING &&
            films[f].releasestage <= MOVIERELEASE_EDITING) {
          for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (pool[p].id == films[f].leadid) {
              emptyforLCS = 1;
            }
          }
          if (emptyforLCS == 0) {
            break;
          }
        }
      }
      if (i.toUnsigned(32) >= films.length) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        if (emptyforLCS == 0) {
          addText(
            "The director's office is empty! There must be no movies in production!",
            gameLog,
          );
        } else {
          addText(
            "All of the studio's directors are already sleepers for the LCS!",
            gameLog,
          );
        }
        gameLog.newline();
        refresh();
        await readKey();
        return;
      }
    }
    // If we're here, then we have a film
    for (i = 0; i < ENCMAX; i++) {
      encounters[i].exists = false;
    }
    if (films[f].leadid < 0) {
      await makeCreature(encounters[0], CREATURE_DIRECTOR);
      await makeCreature(encounters[1], CREATURE_MERC);
      await makeCreature(encounters[2], CREATURE_MERC);
      encounters[0].align = ALIGN_CONSERVATIVE;
      films[f].directorid = encounters[0].id;
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The movie's director is in ", gameLog);
      addText(encounters[0].hisher());
      addText(" office, along with two burly bodyguards!");
      gameLog.newline();
      printencounter();
      refresh();
      await readKey();
    }
  }
}
