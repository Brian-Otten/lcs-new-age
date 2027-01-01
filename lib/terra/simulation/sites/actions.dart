// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesActionsRules on TerraSimulation {
  Future<int> unlock(int type, Value<int> actual) async {
    int p = 0;
    int difficulty = 0;
    switch (type) {
      case UNLOCK_DOOR:
        if (securityAble(locations[curSite].type) == 1) {
          difficulty = DIFFICULTY_CHALLENGING;
        } else if (securityAble(locations[curSite].type) > 1) {
          difficulty = DIFFICULTY_HARD;
        } else {
          difficulty = DIFFICULTY_EASY;
        }
      case UNLOCK_CAGE:
        difficulty = DIFFICULTY_VERYEASY;
      case UNLOCK_CAGE_HARD:
        difficulty = DIFFICULTY_AVERAGE;
      case UNLOCK_CELL:
        difficulty = DIFFICULTY_FORMIDABLE;
      case UNLOCK_ARMORY:
        difficulty = DIFFICULTY_HEROIC;
      case UNLOCK_SAFE:
        difficulty = DIFFICULTY_HEROIC;
      case UNLOCK_VAULT:
        difficulty = DIFFICULTY_HEROIC;
    }
    int maxattack = -1;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive) {
          if (activeSquad!.squad[p]!.getSkill(SKILL_SECURITY) > maxattack) {
            maxattack = activeSquad!.squad[p]!.getSkill(SKILL_SECURITY);
          }
        }
      }
    }
    final goodp = <int>[];
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive) {
          if (activeSquad!.squad[p]!.getSkill(SKILL_SECURITY) == maxattack) {
            goodp.add(p);
          }
        }
      }
    }
    if (goodp.isNotEmpty) {
      final p = rng.pick(goodp);
      // lock pick succeeded.
      if (activeSquad!.squad[p]!.skillCheck(SKILL_SECURITY, difficulty)) {
        // skill goes up in proportion to the chance of you failing.
        if (maxattack <= difficulty) {
          switch (fieldSkillRate) {
            case FIELDSKILLRATE_FAST:
              activeSquad!.squad[p]!.train(SKILL_SECURITY, 10 * difficulty, 99);
            case FIELDSKILLRATE_CLASSIC:
              activeSquad!.squad[p]!.train(
                SKILL_SECURITY,
                1 + (difficulty - maxattack),
                99,
              );
            case FIELDSKILLRATE_HARD:
              activeSquad!.squad[p]!.train(SKILL_SECURITY, 0, 99);
          }
        }
        clearMessageArea(false);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(activeSquad!.squad[p]!.name, gameLog);
        addText(" ", gameLog);
        switch (type) {
          case UNLOCK_DOOR:
            addText("unlocks the door", gameLog);
          case UNLOCK_CAGE_HARD:
          case UNLOCK_CAGE:
            addText("unlocks the cage", gameLog);
          case UNLOCK_SAFE:
            addText("cracks the safe", gameLog);
          case UNLOCK_ARMORY:
            addText("opens the armory", gameLog);
          case UNLOCK_CELL:
            addText("unlocks the cell", gameLog);
          case UNLOCK_VAULT:
            addText("cracks the combo locks", gameLog);
        }
        addText("!", gameLog);
        gameLog.newline();
        for (int j = 0; j < 6; j++) {
          if (j == p) {
            continue;
          }
          if (activeSquad!.squad[j] != null &&
              activeSquad!.squad[j]!.alive &&
              activeSquad!.squad[j]!.getSkill(SKILL_SECURITY) < difficulty) {
            if (activeSquad!.squad[j]!.alive) {
              switch (fieldSkillRate) {
                case FIELDSKILLRATE_FAST:
                  activeSquad!.squad[j]!.train(
                    SKILL_SECURITY,
                    5 * difficulty,
                    99,
                  );
                case FIELDSKILLRATE_CLASSIC:
                  activeSquad!.squad[j]!.train(
                    SKILL_SECURITY,
                    difficulty -
                        activeSquad!.squad[j]!.getSkill(SKILL_SECURITY),
                    99,
                  );
                case FIELDSKILLRATE_HARD:
                  activeSquad!.squad[j]!.train(SKILL_SECURITY, 0, 99);
              }
            }
          }
        }
        await getKey();
        actual.value = 1;
        return 1;
      } else {
        clearMessageArea(false);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        int i = 0;
        // gain some experience for failing only if you could have succeeded.
        for (i = 0; i < 3; i++) {
          if (activeSquad!.squad[p]!.skillCheck(SKILL_SECURITY, difficulty)) {
            switch (fieldSkillRate) {
              case FIELDSKILLRATE_FAST:
                activeSquad!.squad[p]!.train(SKILL_SECURITY, 50, 99);
              case FIELDSKILLRATE_CLASSIC:
                activeSquad!.squad[p]!.train(SKILL_SECURITY, 10, 99);
              case FIELDSKILLRATE_HARD:
                activeSquad!.squad[p]!.train(SKILL_SECURITY, 10, 99);
            }
            addText(activeSquad!.squad[p]!.name, gameLog);
            addText(" is close, but can't quite get the lock open.", gameLog);
            gameLog.newline();
            break;
          }
        }
        if (i == 3) {
          addText(activeSquad!.squad[p]!.name, gameLog);
          addText(" can't figure the lock out.", gameLog);
          gameLog.newline();
        }
        await getKey();
        actual.value = 1;
        return 0;
      }
    } else {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You can't find anyone to do the job.", gameLog);
      gameLog.newline();
      await getKey();
    }
    actual.value = 0;
    return 0;
  }

  Future<int> bash(int type, Value<int> actual) async {
    int difficulty = 0;
    int p = 0;
    bool crowable = false;
    switch (type) {
      case BASH_DOOR:
        if (securityAble(locations[curSite].type) == 0) {
          difficulty = DIFFICULTY_EASY;
          crowable = true;
        } else if (locations[curSite].type != SITE_GOVERNMENT_PRISON &&
            locations[curSite].type != SITE_GOVERNMENT_INTELLIGENCEHQ) {
          difficulty = DIFFICULTY_CHALLENGING;
          crowable = true;
        } else {
          difficulty = DIFFICULTY_FORMIDABLE;
          crowable = false;
        }
    }
    if (crowable) {
      crowable = false;
      for (int p = 0; p < 6; p++) {
        if (activeSquad!.squad[p] != null) {
          if (activeSquad!.squad[p]!.getWeapon().autoBreaksLocks()) {
            crowable = true;
          }
        }
      }
      if (!crowable) {
        for (int l = 0; l < activeSquad!.loot.length; l++) {
          if (activeSquad!.loot[l].isWeapon()) {
            final Weapon? w = activeSquad!.loot[l] as Weapon?;
            if (w!.autoBreaksLocks()) {
              crowable = true;
            }
          }
        }
      }
    }
    int maxattack = 0;
    int maxp = 0;
    if (!crowable) {
      for (p = 0; p < 6; p++) {
        if (activeSquad!.squad[p] != null) {
          if (activeSquad!.squad[p]!.alive) {
            if (float32(
                  activeSquad!.squad[p]!
                          .getAttribute(ATTRIBUTE_STRENGTH, true)
                          .toDouble() *
                      activeSquad!.squad[p]!.getWeapon().getBashstrengthmod(),
                ) >
                maxattack.toDouble()) {
              maxattack = float32(
                activeSquad!.squad[p]!
                        .getAttribute(ATTRIBUTE_STRENGTH, true)
                        .toDouble() *
                    activeSquad!.squad[p]!.getWeapon().getBashstrengthmod(),
              ).truncate();
              maxp = p;
            }
          }
        }
      }
    }
    difficulty = float32(
      difficulty.toDouble() /
          activeSquad!.squad[maxp]!.getWeapon().getBashstrengthmod(),
    ).truncate();
    if (crowable ||
        activeSquad!.squad[maxp]!.attributeCheck(
          ATTRIBUTE_STRENGTH,
          difficulty,
        )) {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(activeSquad!.squad[maxp]!.name, gameLog);
      addText(" ", gameLog);
      switch (type) {
        case BASH_DOOR:
          if (crowable) {
            addText("uses a crowbar on the door", gameLog);
          } else if (activeSquad!.squad[maxp]!
                  .getWeapon()
                  .getBashstrengthmod() >
              1.0) {
            addText("smashes in the door", gameLog);
          } else if (activeSquad!.squad[maxp]!.flag & CREATUREFLAG_WHEELCHAIR !=
              0) {
            addText("rams open the door", gameLog);
          } else {
            addText("kicks in the door", gameLog);
          }
      }
      addText("!", gameLog);
      gameLog.newline();
      await getKey();
      int timer = 5;
      if (crowable) {
        timer = 20;
      }
      if (siteAlarmTimer < 0 || siteAlarmTimer > timer) {
        siteAlarmTimer = timer;
      } else {
        siteAlarmTimer = 0;
      }
      // Bashing doors in secure areas sets off alarms
      if ((locations[curSite].type == SITE_GOVERNMENT_PRISON ||
              locations[curSite].type == SITE_GOVERNMENT_INTELLIGENCEHQ) &&
          siteAlarm == 0) {
        siteAlarm = 1;
        move(17, 1);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText("Alarms go off!", gameLog);
        gameLog.newline();
        await getKey();
      }
      actual.value = 1;
      return 1;
    } else {
      clearMessageArea(false);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(activeSquad!.squad[maxp]!.name, gameLog);
      switch (type) {
        case BASH_DOOR:
          if (activeSquad!.squad[maxp]!.flag & CREATUREFLAG_WHEELCHAIR != 0) {
            addText(" rams into the door", gameLog);
          } else {
            addText(" kicks the door", gameLog);
          }
      }
      addText("!", gameLog);
      gameLog.newline();
      await getKey();
      if (siteAlarmTimer < 0) {
        siteAlarmTimer = 25;
      } else if (siteAlarmTimer > 10) {
        siteAlarmTimer -= 10;
      } else {
        siteAlarmTimer = 0;
      }
      actual.value = 1;
      return 0;
    }
  }

  Future<int> hack(int type, Value<int> actual) async {
    int difficulty = 0;
    int p = 0;
    switch (type) {
      case HACK_SUPERCOMPUTER:
        difficulty = DIFFICULTY_HEROIC;
      case HACK_VAULT:
        difficulty = DIFFICULTY_CHALLENGING;
    }
    int maxattack = 0;
    int maxblindattack = -3;
    int hacker = -1;
    int blind = -1;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.alive &&
            activeSquad!.squad[p]!.getSkill(SKILL_COMPUTERS) != 0) {
          int roll = activeSquad!.squad[p]!.skillRoll(SKILL_COMPUTERS);
          if (activeSquad!.squad[p]!.special[SPECIALWOUND_RIGHTEYE] == 0 &&
              activeSquad!.squad[p]!.special[SPECIALWOUND_LEFTEYE] == 0) {
            roll -= 3;
            if (roll > maxblindattack) {
              maxblindattack = roll;
              blind = p;
            }
          } else {
            if (roll > maxattack) {
              maxattack = roll;
              hacker = p;
            }
          }
        }
      }
    }
    if (blind > -1 &&
        (hacker == -1 || maxblindattack > maxattack && maxblindattack > 0)) {
      hacker = blind;
      maxattack = maxblindattack;
      blind = 1;
    } else if (blind > -1 && hacker == -1 && maxblindattack <= 0) {
      blind = 1;
    } else {
      blind = 0;
    }
    if (hacker > -1) {
      activeSquad!.squad[hacker]!.train(SKILL_COMPUTERS, difficulty, 99);
      if (maxattack > difficulty) {
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(activeSquad!.squad[hacker]!.name, gameLog);
        if (blind == 0) {
          addText(" has", gameLog);
        }
        switch (type) {
          case HACK_SUPERCOMPUTER:
            addText(" burned a disk of top secret files", gameLog);
          case HACK_VAULT:
            addText(" disabled the second layer of security", gameLog);
        }
        if (blind != 0) {
          addText(" despite being blind", gameLog);
        }
        addText("!", gameLog);
        gameLog.newline();
        await getKey();
        actual.value = 1;
        return 1;
      } else {
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText(activeSquad!.squad[hacker]!.name, gameLog);
        addText(" couldn't", gameLog);
        if (blind != 0) {
          addText(" see how to", gameLog);
        }
        switch (type) {
          case HACK_SUPERCOMPUTER:
            addText(" bypass the supercomputer security.", gameLog);
          case HACK_VAULT:
            addText(" bypass the vault's electronic lock.", gameLog);
        }
        gameLog.newline();
        await getKey();
        actual.value = 1;
        return 0;
      }
    } else {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("You can't find anyone to do the job.", gameLog);
      gameLog.newline();
      if (blind != 0) {
        await getKey();
        move(17, 1);
        addText("Including the BLIND HACKER you brought.", gameLog);
        gameLog.newline();
      }
      await getKey();
    }
    actual.value = 0;
    return 0;
  }

  Future<int> radioBroadcast() async {
    siteAlarm = 1;
    int enemy = 0;
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists && encounters[e].alive) {
        if (encounters[e].align == -1) {
          enemy++;
        }
      }
    }
    if (enemy > 0) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The Conservatives in the room hurry the Squad, so ", gameLog);
      move(17, 1);
      addText("the broadcast never happens.", gameLog);
      gameLog.newline();
      await getKey();
      return 0;
    }
    criminalizeParty(LAWFLAG_DISTURBANCE);
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    addText("The Squad takes control of the microphone and ", gameLog);
    move(17, 1);
    int viewhit = rng.draw(VIEWNUM);
    switch (viewhit) {
      case VIEW_GAY:
        addText("discusses homosexual rights.", gameLog);
      case VIEW_DEATHPENALTY:
        addText("examines the death penalty.", gameLog);
      case VIEW_TAXES:
        addText("discusses the tax code.", gameLog);
      case VIEW_NUCLEARPOWER:
        addText("runs down nuclear power.", gameLog);
      case VIEW_ANIMALRESEARCH:
        addText("discusses the horrors of animal research.", gameLog);
      case VIEW_FOOD:
        addText("discusses animal cruelty.", gameLog);
      case VIEW_POLICEBEHAVIOR:
        addText("goes over cases of police brutality.", gameLog);
      case VIEW_TORTURE:
        addText("discusses prisoner abuse and torture.", gameLog);
      case VIEW_PRISONS:
        addText("discusses the prison system's flaws.", gameLog);
      case VIEW_ELECTIONS:
        addText("promotes bribe-free elections.", gameLog);
      case VIEW_INTELLIGENCE:
        addText("debates privacy law.", gameLog);
      case VIEW_FREESPEECH:
        addText("talks about free speech.", gameLog);
      case VIEW_PATRIOTISM:
        addText("talks about patriotic indoctrination.", gameLog);
      case VIEW_GENETICS:
        addText("discusses the implications of genetic research.", gameLog);
      case VIEW_JUSTICES:
        addText("talks about the record of a Conservative judge.", gameLog);
      case VIEW_GUNCONTROL:
        addText("talks about gun control.", gameLog);
      case VIEW_SWEATSHOPS:
        addText("brings details about sweatshops to light.", gameLog);
      case VIEW_POLLUTION:
        addText("does a show on industrial pollution.", gameLog);
      case VIEW_CORPORATECULTURE:
        addText("jokes about corporate culture.", gameLog);
      case VIEW_CEOSALARY:
        addText("gives examples of CEO excesses.", gameLog);
      case VIEW_WOMEN:
        addText("talks about sexual equality in the workplace.", gameLog);
      case VIEW_SEXUALFREEDOM:
        addText("discusses abortion and adultery laws.", gameLog);
      case VIEW_ATHLETICS:
        addText("extols athletic expression.", gameLog);
      case VIEW_CIVILRIGHTS:
        addText("debates affirmative action.", gameLog);
      case VIEW_DRUGS:
        addText("has a frank talk about drugs.", gameLog);
      case VIEW_IMMIGRATION:
        addText("examines the issue of immigration.", gameLog);
      case VIEW_MILITARY:
        addText("talks about militarism in modern culture.", gameLog);
      case VIEW_UNITEDNATIONS:
        addText("promotes international U.N. sanctions.", gameLog);
      case VIEW_AMRADIO:
        addText("discusses other AM radio shows.", gameLog);
      case VIEW_CABLENEWS:
        addText("talks about Cable News.", gameLog);
      case VIEW_LIBERALCRIMESQUAD:
        addText("lets people know about the Liberal Crime Squad.", gameLog);
      case VIEW_CONSERVATIVECRIMESQUAD:
        addText("demonizes the Conservative Crime Squad.", gameLog);
      case VIEW_BIODIVERSITY:
        addText("extols the plight of endangered species.", gameLog);
      case VIEW_RELIGION:
        addText("brings up examples of religious persecution.", gameLog);
      case VIEW_AMERINDIANS:
        addText("discuss the rights of indigenous peoples.", gameLog);
      case VIEW_SUPERHUMANS:
        addText("talks about super-registration acts.", gameLog);
      case VIEW_TERRAVITAE:
        addText("tries to promote Terra Vitae.", gameLog);
      case VIEW_LIBERALCRIMESQUADPOS:
      default:
        addText("extols the virtues of the Liberal Crime Squad.", gameLog);
    }
    gameLog.newline();
    await getKey();
    int segmentpower = 0;
    final partysize = squadAlive(activeSquad);
    int p = 0;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (!activeSquad!.squad[p]!.alive) {
          continue;
        }
        segmentpower += activeSquad!.squad[p]!.getAttribute(
          ATTRIBUTE_INTELLIGENCE,
          true,
        );
        segmentpower += activeSquad!.squad[p]!.getAttribute(
          ATTRIBUTE_HEART,
          true,
        );
        segmentpower += activeSquad!.squad[p]!.getAttribute(
          ATTRIBUTE_CHARISMA,
          true,
        );
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_MUSIC);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_RELIGION);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_SCIENCE);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_BUSINESS);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_PERSUASION);
        activeSquad!.squad[p]!.train(SKILL_PERSUASION, 50, 99);
      }
    }
    final segmentbonus = segmentpower ~/ 4;
    if (partysize > 1) {
      segmentpower ~/= partysize;
    }
    segmentpower += segmentbonus;
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    if (segmentpower < 25) {
      addText("The Squad sounds wholly insane.", gameLog);
    } else if (segmentpower < 35) {
      addText("The show really sucks.", gameLog);
    } else if (segmentpower < 45) {
      addText("It is a very boring hour.", gameLog);
    } else if (segmentpower < 55) {
      addText("It is mediocre radio.", gameLog);
    } else if (segmentpower < 70) {
      addText("The show was all right.", gameLog);
    } else if (segmentpower < 85) {
      addText("The Squad put on a good show.", gameLog);
    } else if (segmentpower < 100) {
      addText("It was thought-provoking, even humorous.", gameLog);
    } else {
      addText("It was the best hour of AM radio EVER.", gameLog);
    }
    gameLog.newline();
    await getKey();
    // CHECK PUBLIC OPINION
    changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
    changePublicOpinion(
      VIEW_LIBERALCRIMESQUADPOS,
      (segmentpower - 50) ~/ 2,
      1,
      100,
    );
    if (viewhit != VIEW_LIBERALCRIMESQUAD) {
      changePublicOpinion(viewhit, (segmentpower - 50) ~/ 2, 1, 100);
    } else {
      changePublicOpinion(viewhit, segmentpower ~/ 2, 1, 100);
    }
    // PRISONER PARTS
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.prisoner != null &&
            activeSquad!.squad[p]!.prisoner!.alive) {
          if (activeSquad!.squad[p]!.prisoner!.type ==
              CREATURE_RADIOPERSONALITY) {
            viewhit = rng.draw(VIEWNUM);
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The hostage ", gameLog);
            addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
            addText(" is forced on to ", gameLog);
            move(17, 1);
            switch (viewhit) {
              case VIEW_GAY:
                addText("discuss homosexual rights.", gameLog);
              case VIEW_DEATHPENALTY:
                addText("examine the death penalty.", gameLog);
              case VIEW_TAXES:
                addText("discuss the tax code.", gameLog);
              case VIEW_NUCLEARPOWER:
                addText("run down nuclear power.", gameLog);
              case VIEW_ANIMALRESEARCH:
                addText("discuss the horrors of animal research.", gameLog);
              case VIEW_FOOD:
                addText("discuss animal cruelty.", gameLog);
              case VIEW_POLICEBEHAVIOR:
                addText("go over cases of police brutality.", gameLog);
              case VIEW_TORTURE:
                addText("discuss prisoner abuse and torture.", gameLog);
              case VIEW_PRISONS:
                addText("discuss the prison system's flaws.", gameLog);
              case VIEW_ELECTIONS:
                addText("promote bribe-free elections.", gameLog);
              case VIEW_INTELLIGENCE:
                addText("debate privacy law.", gameLog);
              case VIEW_FREESPEECH:
                addText("talk about free speech.", gameLog);
              case VIEW_PATRIOTISM:
                addText("talk about patriotic indoctrination.", gameLog);
              case VIEW_GENETICS:
                addText(
                  "discuss the implications of genetic research.",
                  gameLog,
                );
              case VIEW_JUSTICES:
                addText(
                  "talk about the record of a Conservative judge.",
                  gameLog,
                );
              case VIEW_GUNCONTROL:
                addText("talk about gun control.", gameLog);
              case VIEW_SWEATSHOPS:
                addText("bring details about sweatshops to light.", gameLog);
              case VIEW_POLLUTION:
                addText("do a show on industrial pollution.", gameLog);
              case VIEW_CORPORATECULTURE:
                addText("joke about corporate culture.", gameLog);
              case VIEW_CEOSALARY:
                addText("give examples of CEO excesses.", gameLog);
              case VIEW_WOMEN:
                addText(
                  "talk about sexual equality in the workplace.",
                  gameLog,
                );
              case VIEW_SEXUALFREEDOM:
                addText("discuss abortion and adultery laws.", gameLog);
              case VIEW_ATHLETICS:
                addText("extol athletic expression.", gameLog);
              case VIEW_CIVILRIGHTS:
                addText("debate affirmative action.", gameLog);
              case VIEW_DRUGS:
                addText("have a frank talk about drugs.", gameLog);
              case VIEW_IMMIGRATION:
                addText("examine the issue of immigration.", gameLog);
              case VIEW_MILITARY:
                addText("talk about militarism in modern culture.", gameLog);
              case VIEW_UNITEDNATIONS:
                addText("promote international U.N. sanctions.", gameLog);
              case VIEW_AMRADIO:
                addText("discuss other AM radio shows.", gameLog);
              case VIEW_CABLENEWS:
                addText("talk about Cable News.", gameLog);
              case VIEW_LIBERALCRIMESQUAD:
                addText(
                  "let people know about the Liberal Crime Squad.",
                  gameLog,
                );
              case VIEW_CONSERVATIVECRIMESQUAD:
                addText("demonize the Conservative Crime Squad.", gameLog);
              case VIEW_BIODIVERSITY:
                addText("extol the plight of endangered species.", gameLog);
              case VIEW_RELIGION:
                addText("bring up examples of religious persecution.", gameLog);
              case VIEW_AMERINDIANS:
                addText("discuss the rights of indigenous peoples.", gameLog);
              case VIEW_SUPERHUMANS:
                addText("talk about super-registration acts.", gameLog);
              case VIEW_TERRAVITAE:
                addText("try to promote Terra Vitae.", gameLog);
              case VIEW_LIBERALCRIMESQUADPOS:
              default:
                addText(
                  "extol the virtues of the Liberal Crime Squad.",
                  gameLog,
                );
            }
            gameLog.newline();
            int usegmentpower = 10;
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getAttribute(
              ATTRIBUTE_INTELLIGENCE,
              true,
            );
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getAttribute(
              ATTRIBUTE_HEART,
              true,
            );
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getAttribute(
              ATTRIBUTE_CHARISMA,
              true,
            );
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getSkill(
              SKILL_PERSUASION,
            );
            if (viewhit != VIEW_LIBERALCRIMESQUAD) {
              changePublicOpinion(viewhit, (usegmentpower - 10) ~/ 2, 1, 80);
            } else {
              changePublicOpinion(viewhit, usegmentpower ~/ 2, 1, 100);
            }
            segmentpower += usegmentpower;
            await getKey();
          } else {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
            addText(", the hostage, is kept off-air.", gameLog);
            gameLog.newline();
            await getKey();
          }
        }
      }
    }
    if (siteAlienate >= 1 && segmentpower >= 40) {
      siteAlienate = 0;
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("Moderates at the station appreciated the show.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("They no longer feel alienated.", gameLog);
      gameLog.newline();
      await getKey();
    }
    // POST-SECURITY BLITZ IF IT SUCKED
    if (segmentpower < 90) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("Security is waiting for the Squad ", gameLog);
      move(17, 1);
      addText("after the show!", gameLog);
      gameLog.newline();
      await getKey();
      int numleft = rng.draw(8) + 2;
      for (int e = 0; e < ENCMAX; e++) {
        if (!encounters[e].exists) {
          await makeCreature(encounters[e], CREATURE_SECURITYGUARD);
          numleft--;
        }
        if (numleft == 0) {
          break;
        }
      }
    } else {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The show was so good that security listened to it ", gameLog);
      move(17, 1);
      addText("at their desks.  The Squad might yet escape.", gameLog);
      gameLog.newline();
      await getKey();
    }
    return 1;
  }

  Future<int> newsBroadcast() async {
    siteAlarm = 1;
    int p = 0;
    int enemy = 0;
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists && encounters[e].alive) {
        if (encounters[e].align == -1) {
          enemy++;
        }
      }
    }
    if (enemy > 0) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The Conservatives in the room hurry the Squad, so ", gameLog);
      move(17, 1);
      addText("the broadcast never happens.", gameLog);
      gameLog.newline();
      await getKey();
      return 0;
    }
    criminalizeParty(LAWFLAG_DISTURBANCE);
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    addText("The Squad steps in front of the cameras and ", gameLog);
    move(17, 1);
    int viewhit = rng.draw(VIEWNUM);
    switch (viewhit) {
      case VIEW_GAY:
        addText("discusses homosexual rights.", gameLog);
      case VIEW_DEATHPENALTY:
        addText("examines the death penalty.", gameLog);
      case VIEW_TAXES:
        addText("discusses the tax code.", gameLog);
      case VIEW_NUCLEARPOWER:
        addText("runs down nuclear power.", gameLog);
      case VIEW_ANIMALRESEARCH:
        addText("discusses the horrors of animal research.", gameLog);
      case VIEW_FOOD:
        addText("discusses animal cruelty.", gameLog);
      case VIEW_POLICEBEHAVIOR:
        addText("goes over cases of police brutality.", gameLog);
      case VIEW_TORTURE:
        addText("discusses prisoner abuse and torture.", gameLog);
      case VIEW_PRISONS:
        addText("discusses the prison system's flaws.", gameLog);
      case VIEW_ELECTIONS:
        addText("promotes bribe-free elections.", gameLog);
      case VIEW_INTELLIGENCE:
        addText("debates privacy law.", gameLog);
      case VIEW_FREESPEECH:
        addText("talks about free speech.", gameLog);
      case VIEW_PATRIOTISM:
        addText("talks about patriotic indoctrination.", gameLog);
      case VIEW_GENETICS:
        addText("discusses the implications of genetic research.", gameLog);
      case VIEW_JUSTICES:
        addText("talks about the record of a Conservative judge.", gameLog);
      case VIEW_GUNCONTROL:
        addText("talks about gun control.", gameLog);
      case VIEW_SWEATSHOPS:
        addText("brings details about sweatshops to light.", gameLog);
      case VIEW_POLLUTION:
        addText("does a show on industrial pollution.", gameLog);
      case VIEW_CORPORATECULTURE:
        addText("jokes about corporate culture.", gameLog);
      case VIEW_CEOSALARY:
        addText("gives examples of CEO excesses.", gameLog);
      case VIEW_WOMEN:
        addText("talks about sexual equality in the workplace.", gameLog);
      case VIEW_SEXUALFREEDOM:
        addText("discusses abortion and adultery laws.", gameLog);
      case VIEW_ATHLETICS:
        addText("extols athletic expression.", gameLog);
      case VIEW_CIVILRIGHTS:
        addText("debates affirmative action.", gameLog);
      case VIEW_DRUGS:
        addText("has a frank talk about drugs.", gameLog);
      case VIEW_IMMIGRATION:
        addText("examines the issue of immigration.", gameLog);
      case VIEW_MILITARY:
        addText("talks about militarism in modern culture.", gameLog);
      case VIEW_UNITEDNATIONS:
        addText("promotes international U.N. sanctions.", gameLog);
      case VIEW_AMRADIO:
        addText("discusses other AM radio shows.", gameLog);
      case VIEW_CABLENEWS:
        addText("talks about Cable News.", gameLog);
      case VIEW_LIBERALCRIMESQUAD:
        addText("lets people know about the Liberal Crime Squad.", gameLog);
      case VIEW_CONSERVATIVECRIMESQUAD:
        addText("demonizes the Conservative Crime Squad.", gameLog);
      case VIEW_BIODIVERSITY:
        addText("extols the plight of endangered species.", gameLog);
      case VIEW_RELIGION:
        addText("brings up examples of religious persecution.", gameLog);
      case VIEW_AMERINDIANS:
        addText("discuss the rights of indigenous peoples.", gameLog);
      case VIEW_SUPERHUMANS:
        addText("talks about super-registration acts.", gameLog);
      case VIEW_TERRAVITAE:
        addText("tries to promote Terra Vitae.", gameLog);
      case VIEW_LIBERALCRIMESQUADPOS:
      default:
        addText("extols the virtues of the Liberal Crime Squad.", gameLog);
    }
    gameLog.newline();
    await getKey();
    int segmentpower = 0;
    final partysize = squadAlive(activeSquad);
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (!activeSquad!.squad[p]!.alive) {
          continue;
        }
        segmentpower += activeSquad!.squad[p]!.getAttribute(
          ATTRIBUTE_INTELLIGENCE,
          true,
        );
        segmentpower += activeSquad!.squad[p]!.getAttribute(
          ATTRIBUTE_HEART,
          true,
        );
        segmentpower += activeSquad!.squad[p]!.getAttribute(
          ATTRIBUTE_CHARISMA,
          true,
        );
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_MUSIC);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_RELIGION);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_SCIENCE);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_BUSINESS);
        segmentpower += activeSquad!.squad[p]!.getSkill(SKILL_PERSUASION);
        activeSquad!.squad[p]!.train(SKILL_PERSUASION, 50, 99);
      }
    }
    // LCS colors enhance the broadcast significantly
    if (activeSquad!.stance == SQUADSTANCE_BATTLECOLORS) {
      segmentpower = segmentpower * 3 ~/ 2;
    }
    final segmentbonus = segmentpower ~/ 4;
    if (partysize > 1) {
      segmentpower ~/= partysize;
    }
    segmentpower += segmentbonus;
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    if (segmentpower < 25) {
      addText("The Squad looks completely insane.", gameLog);
    } else if (segmentpower < 35) {
      addText("The show really sucks.", gameLog);
    } else if (segmentpower < 45) {
      addText("It is a very boring hour.", gameLog);
    } else if (segmentpower < 55) {
      addText("It is mediocre TV.", gameLog);
    } else if (segmentpower < 70) {
      addText("The show was all right.", gameLog);
    } else if (segmentpower < 85) {
      addText("The Squad put on a good show.", gameLog);
    } else if (segmentpower < 100) {
      addText("It was thought-provoking, even humorous.", gameLog);
    } else {
      addText("It was the best hour of Cable TV EVER.", gameLog);
    }
    gameLog.newline();
    await getKey();
    // CHECK PUBLIC OPINION
    changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
    changePublicOpinion(
      VIEW_LIBERALCRIMESQUADPOS,
      (segmentpower - 50) ~/ 10,
      1,
      100,
    );
    if (viewhit != VIEW_LIBERALCRIMESQUAD) {
      changePublicOpinion(viewhit, (segmentpower - 50) ~/ 5, 1, 100);
    } else {
      changePublicOpinion(viewhit, segmentpower ~/ 10, 1, 100);
    }
    // PRISONER PARTS
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (activeSquad!.squad[p]!.prisoner != null &&
            activeSquad!.squad[p]!.prisoner!.alive) {
          if (activeSquad!.squad[p]!.prisoner!.type == CREATURE_NEWSANCHOR) {
            viewhit = rng.draw(VIEWNUM);
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText("The hostage ", gameLog);
            addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
            addText(" is forced on to ", gameLog);
            move(17, 1);
            switch (viewhit) {
              case VIEW_GAY:
                addText("discuss homosexual rights.", gameLog);
              case VIEW_DEATHPENALTY:
                addText("examine the death penalty.", gameLog);
              case VIEW_TAXES:
                addText("discuss the tax code.", gameLog);
              case VIEW_NUCLEARPOWER:
                addText("run down nuclear power.", gameLog);
              case VIEW_ANIMALRESEARCH:
                addText("discuss the horrors of animal research.", gameLog);
              case VIEW_FOOD:
                addText("discuss animal cruelty.", gameLog);
              case VIEW_POLICEBEHAVIOR:
                addText("go over cases of police brutality.", gameLog);
              case VIEW_TORTURE:
                addText("discuss prisoner abuse and torture.", gameLog);
              case VIEW_PRISONS:
                addText("discuss the prison system's flaws.", gameLog);
              case VIEW_ELECTIONS:
                addText("promote bribe-free elections.", gameLog);
              case VIEW_INTELLIGENCE:
                addText("debate privacy law.", gameLog);
              case VIEW_FREESPEECH:
                addText("talk about free speech.", gameLog);
              case VIEW_PATRIOTISM:
                addText("talk about patriotic indoctrination.", gameLog);
              case VIEW_GENETICS:
                addText(
                  "discuss the implications of genetic research.",
                  gameLog,
                );
              case VIEW_JUSTICES:
                addText(
                  "talk about the record of a Conservative judge.",
                  gameLog,
                );
              case VIEW_GUNCONTROL:
                addText("talk about gun control.", gameLog);
              case VIEW_SWEATSHOPS:
                addText("bring details about sweatshops to light.", gameLog);
              case VIEW_POLLUTION:
                addText("do a show on industrial pollution.", gameLog);
              case VIEW_CORPORATECULTURE:
                addText("joke about corporate culture.", gameLog);
              case VIEW_CEOSALARY:
                addText("give examples of CEO excesses.", gameLog);
              case VIEW_WOMEN:
                addText(
                  "talk about sexual equality in the workplace.",
                  gameLog,
                );
              case VIEW_SEXUALFREEDOM:
                addText("discuss abortion and adultery laws.", gameLog);
              case VIEW_ATHLETICS:
                addText("extol athletic expression.", gameLog);
              case VIEW_CIVILRIGHTS:
                addText("debate affirmative action.", gameLog);
              case VIEW_DRUGS:
                addText("have a frank talk about drugs.", gameLog);
              case VIEW_IMMIGRATION:
                addText("examine the issue of immigration.", gameLog);
              case VIEW_MILITARY:
                addText("talk about militarism in modern culture.", gameLog);
              case VIEW_UNITEDNATIONS:
                addText("promote international U.N. sanctions.", gameLog);
              case VIEW_AMRADIO:
                addText("discuss other AM radio shows.", gameLog);
              case VIEW_CABLENEWS:
                addText("talk about Cable News.", gameLog);
              case VIEW_LIBERALCRIMESQUAD:
                addText(
                  "let people know about the Liberal Crime Squad.",
                  gameLog,
                );
              case VIEW_CONSERVATIVECRIMESQUAD:
                addText("demonize the Conservative Crime Squad.", gameLog);
              case VIEW_BIODIVERSITY:
                addText("extol the plight of endangered species.", gameLog);
              case VIEW_RELIGION:
                addText("bring up examples of religious persecution.", gameLog);
              case VIEW_AMERINDIANS:
                addText("discuss the rights of indigenous peoples.", gameLog);
              case VIEW_SUPERHUMANS:
                addText("talk about super-registration acts.", gameLog);
              case VIEW_TERRAVITAE:
                addText("try to promote Terra Vitae.", gameLog);
              case VIEW_LIBERALCRIMESQUADPOS:
              default:
                addText(
                  "extol the virtues of the Liberal Crime Squad.",
                  gameLog,
                );
            }
            gameLog.newline();
            int usegmentpower = 10;
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getAttribute(
              ATTRIBUTE_INTELLIGENCE,
              true,
            );
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getAttribute(
              ATTRIBUTE_HEART,
              true,
            );
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getAttribute(
              ATTRIBUTE_CHARISMA,
              true,
            );
            usegmentpower += activeSquad!.squad[p]!.prisoner!.getSkill(
              SKILL_PERSUASION,
            );
            if (viewhit != VIEW_LIBERALCRIMESQUAD) {
              changePublicOpinion(viewhit, (usegmentpower - 10) ~/ 2, 1, 100);
            } else {
              changePublicOpinion(viewhit, usegmentpower ~/ 2, 1, 100);
            }
            segmentpower += usegmentpower;
            await getKey();
          } else {
            clearMessageArea(true);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
            addText(", the hostage, is kept off-air.", gameLog);
            gameLog.newline();
            await getKey();
          }
        }
      }
    }
    if (siteAlienate >= 1 && segmentpower >= 40) {
      siteAlienate = 0;
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("Moderates at the station appreciated the show.", gameLog);
      gameLog.newline();
      move(17, 1);
      addText("They no longer feel alienated.", gameLog);
      gameLog.newline();
      await getKey();
    }
    // POST - SECURITY BLITZ IF IT SUCKED
    if (segmentpower < 85 && segmentpower >= 25) {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("Security is waiting for the Squad ", gameLog);
      move(17, 1);
      addText("after the show!", gameLog);
      gameLog.newline();
      await getKey();
      int numleft = rng.draw(8) + 2;
      for (int e = 0; e < ENCMAX; e++) {
        if (!encounters[e].exists) {
          await makeCreature(encounters[e], CREATURE_SECURITYGUARD);
          numleft--;
        }
        if (numleft == 0) {
          break;
        }
      }
    } else {
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText("The show was so ", gameLog);
      if (segmentpower < 50) {
        addText("hilarious", gameLog);
      } else {
        addText("entertaining", gameLog);
      }
      addText(" that security watched it ", gameLog);
      move(17, 1);
      addText("at their desks.  The Squad might yet escape.", gameLog);
      gameLog.newline();
      await getKey();
    }
    return 1;
  }

  bool canCarryRescue(Creature person) =>
      person.alive &&
      person.prisoner == null &&
      (person.canWalk() || person.flag & CREATUREFLAG_WHEELCHAIR != 0);

  Future<void> partyrescue(int special) async {
    int freeslots = 0;
    int p = 0;
    int pl = 0;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        freeslots++;
      }
    }
    final carriers = activeSquad!.squad
        .whereType<Creature>()
        .where(canCarryRescue)
        .toList();
    final waitingForRescue = <Creature>[];
    for (pl = 0; pl < pool.length; pl++) {
      if (pool[pl].location == curSite &&
          pool[pl].alive &&
          pool[pl].flag & CREATUREFLAG_SLEEPER == 0 &&
          !(special == SPECIAL_PRISON_CONTROL_LOW &&
              !(pool[pl].sentence > 0 && pool[pl].deathPenalty == 0)) &&
          !(special == SPECIAL_PRISON_CONTROL_MEDIUM &&
              !(pool[pl].sentence < 0 && pool[pl].deathPenalty == 0)) &&
          !(special == SPECIAL_PRISON_CONTROL_HIGH &&
              pool[pl].deathPenalty == 0)) {
        waitingForRescue.add(pool[pl]);
      }
    }
    for (pl = 0; pl < waitingForRescue.length; pl++) {
      if (rng.draw(2) != 0 &&
          freeslots != 0 &&
          (waitingForRescue[pl].canWalk() ||
              waitingForRescue[pl].flag & CREATUREFLAG_WHEELCHAIR != 0)) {
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] == null) {
            activeSquad!.squad[p] = waitingForRescue[pl];
            activeSquad!.squad[p]!.squadId = activeSquad!.id;
            criminalize(activeSquad!.squad[p]!, LAWFLAG_ESCAPED);
            activeSquad!.squad[p]!.flag |= CREATUREFLAG_JUSTESCAPED;
            break;
          }
        }
        if (canCarryRescue(waitingForRescue[pl])) {
          carriers.add(waitingForRescue[pl]);
        }
        freeslots--;
        clearMessageArea(true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(16, 1);
        addText("You've rescued ", gameLog);
        addText(waitingForRescue[pl].name, gameLog);
        addText(" from the Conservatives.", gameLog);
        gameLog.newline();
        printParty();
        await getKey();
        waitingForRescue[pl].location = -1;
        waitingForRescue[pl].base = activeSquad!.squad[0]!.base;
        waitingForRescue.removeAt(pl);
        --pl;
      }
    }
    for (pl = 0; pl < waitingForRescue.length; pl++) {
      if (carriers.isNotEmpty) {
        for (int p = 0; p < 6; p++) {
          if (activeSquad!.squad[p] != null) {
            if (carriers.remove(activeSquad!.squad[p]!)) {
              activeSquad!.squad[p]!.prisoner = waitingForRescue[pl];
              waitingForRescue[pl].squadId = activeSquad!.id;
              criminalize(waitingForRescue[pl], LAWFLAG_ESCAPED);
              waitingForRescue[pl].flag |= CREATUREFLAG_JUSTESCAPED;
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              addText("You've rescued ", gameLog);
              addText(waitingForRescue[pl].name, gameLog);
              addText(" from the Conservatives.", gameLog);
              gameLog.newline();
              await getKey();
              clearMessageArea(true);
              move(16, 1);
              addText(waitingForRescue[pl].name, gameLog);
              addText(" ", gameLog);
              switch (rng.draw(3)) {
                case 0:
                  addText("was tortured recently ", gameLog);
                case 1:
                  addText("was beaten severely yesterday ", gameLog);
                case 2:
                  addText("was on a hunger strike ", gameLog);
              }
              move(17, 1);
              addText("so ", gameLog);
              addText(activeSquad!.squad[p]!.name, gameLog);
              addText(" will have to haul a Liberal.", gameLog);
              gameLog.newline();
              waitingForRescue[pl].location = -1;
              waitingForRescue[pl].base = activeSquad!.squad[p]!.base;
              printParty();
              await getKey();
              waitingForRescue.removeAt(pl);
              --pl;
              break;
            }
          }
        }
      }
      if (carriers.isEmpty) {
        break;
      }
    }
    if (waitingForRescue.length == 1) {
      clearMessageArea(true);
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      move(16, 1);
      addText("There's nobody left to carry ", gameLog);
      addText(waitingForRescue[0].name, gameLog);
      addText(".", gameLog);
      gameLog.newline();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(17, 1);
      addText("You'll have to come back later.", gameLog);
      gameLog.newline();
      await getKey();
    } else if (waitingForRescue.length > 1) {
      clearMessageArea(true);
      setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
      move(16, 1);
      addText("There's nobody left to carry the others.", gameLog);
      gameLog.newline();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(17, 1);
      addText("You'll have to come back later.", gameLog);
      gameLog.newline();
      await getKey();
    }
  }

  void reloadparty(bool wasteful) {
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (!activeSquad!.squad[p]!.alive) {
        continue;
      }
      if (activeSquad!.squad[p]!.hasThrownWeapon) {
        activeSquad!.squad[p]!.readyAnotherThrowingWeapon();
      } else if (activeSquad!.squad[p]!.canReload()) {
        activeSquad!.squad[p]!.reload(wasteful);
      }
    }
  }
}
