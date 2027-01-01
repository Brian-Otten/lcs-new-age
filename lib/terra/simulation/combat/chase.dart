// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CombatChaseRules on TerraSimulation {
  Future<void> resolveArrestInjury(Creature prisoner) async {
    if (prisoner.blood > 0) return;
    await prisoner.die();
    if (prisoner.type == CREATURE_TERRAVITAE_LEADER) {
      newsStories.add(
        tvLeaderDiesStory(prisoner, TVDEATH_KILLED_DURING_ARREST)!,
      );
    }
  }

  Future<bool> chaseSequence() async {
    int p = 0;
    int chasenum = 0;
    int v2 = 0;
    reloadparty(false);
    // BAIL IF NO CHASERS
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists &&
          encounters[e].alive &&
          encounters[e].enemy()) {
        chasenum++;
      }
    }
    if (chasenum == 0) {
      gameLog.newline();
      return true;
    }
    chase.friendcar.clear();
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (activeSquad!.squad[p]!.carId != -1) {
        final v = idGetcar(activeSquad!.squad[p]!.carId);
        if (v == -1) {
          activeSquad!.squad[p]!.isDriver = 0;
          activeSquad!.squad[p]!.carId = -1;
        } else {
          for (v2 = 0; v2 < chase.friendcar.length; v2++) {
            if (chase.friendcar[v2].id() == vehicles[v].id()) {
              break;
            }
          }
          if (v2 == chase.friendcar.length) {
            chase.friendcar.add(vehicles[v]);
          }
        }
      }
    }
    mode = GAMEMODE_CHASECAR;
    music.play(MUSIC_CARCHASE);
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText(
      "As you pull away from the site, you notice that you are ",
      gameLog,
    );
    move(1, 0);
    addText("being followed by Conservative swine!", gameLog);
    gameLog.newline();
    await getKey();
    if (locations[chase.location].parent != -1) {
      chase.location = locations[chase.location].parent;
    }
    final obstacle = Value<int>(-1);
    if (await drivingUpdate(obstacle, initial: true) &&
        squadAlive(activeSquad) > 0) {
      return await footChase();
    }
    while (true) {
      int partysize = squadSize(activeSquad);
      int partyalive = squadAlive(activeSquad);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(0, 0, locations[chase.location].getName(0, false));
      // PRINT PARTY
      if (partyalive == 0) {
        partyStatus = -1;
      }
      printParty();
      if (partyalive > 0) {
        // PRINT DRIVING SITUATION AND INSTRUCTIONS
        if (partysize > 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(9, 40);
        addText("O - Change the squad's Liberal order");
        if (partysize > 0 && (partyStatus == -1 || partysize > 1)) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(10, 40);
        addText("# - Check the status of a squad Liberal");
        if (partyStatus != -1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(11, 40);
        addText("0 - Show the squad's Liberal status");
        const y = 12;
        if (obstacle.value == -1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(9, 1);
          addText("D - Try to lose them!");
          move(10, 1);
          addText("E - Equip");
          move(11, 1);
          addText("F - Fight!");
          move(11, 16);
          addText("H - Aim head!");
        } else {
          switch (obstacle.value) {
            case CARCHASE_OBSTACLE_FRUITSTAND:
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              move(9, 1);
              // LIMIT :------------------------------------:
              addText("You are speeding toward a flimsy fruit stand!", gameLog);
              gameLog.newline();
              move(10, 1);
              addText("D - Swerve to avoid hitting anyone!");
              move(11, 1);
              addText("F - Play it safe and plow through it!");
            case CARCHASE_OBSTACLE_TRUCKPULLSOUT:
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              move(9, 1);
              // LIMIT :------------------------------------:
              addText("A truck pulls out in your path!", gameLog);
              gameLog.newline();
              move(10, 1);
              addText("D - Speed around it!");
              move(11, 1);
              addText("F - Slow down!");
            case CARCHASE_OBSTACLE_CROSSTRAFFIC:
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              move(9, 1);
              // LIMIT :------------------------------------:
              addText("There's a red light with cross traffic ahead!", gameLog);
              gameLog.newline();
              move(10, 1);
              addText("D - Run the light anyway!");
              move(11, 1);
              addText("F - Slow down and turn!");
            case CARCHASE_OBSTACLE_CHILD:
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              move(9, 1);
              // LIMIT :------------------------------------:
              addText("A kid runs into the street for his ball!", gameLog);
              gameLog.newline();
              move(10, 1);
              addText("D - Swerve around him!");
              move(11, 1);
              addText("F - Slam the brakes!");
            case CARCHASE_OBSTACLE_TORNADO:
              setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
              move(9, 1);
              // LIMIT :------------------------------------:
              addText("There is a tornado tearing up the road ahead!", gameLog);
              gameLog.newline();
              move(10, 1);
              addText("D - Take your chances with the storm!");
              move(11, 1);
              addText("F - Take an alternate route!");
          }
        }
        move(y, 1);
        addText("B - Bail out and run!");
        if (chase.canpullover != 0) {
          move(y + 1, 1);
          addText("P - Pull over");
        }
      } else {
        // DESTROY ALL CARS BROUGHT ALONG WITH PARTY
        removeCommon(chase.friendcar, vehicles);
        for (p = 0; p < 6; p++) {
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
        addText("C - Reflect on your lack of skill.");
      }
      // PRINT ENEMIES
      printchaseencounter();
      final c = await getKey();
      if (partyalive == 0 && c == Key.c) {
        if (await endCheck(-1) == 0) {
          mode = GAMEMODE_BASE;
          gameLog.nextMessage();
          return false;
        }
      }
      if (partyalive > 0) {
        if (c == Key.o && partysize > 1) {
          await orderParty();
        }
        if (c == Key.num0) {
          partyStatus = -1;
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
        if (c == Key.b) {
          removeCommon(chase.friendcar, vehicles);
          for (int p = 0; p < 6; p++) {
            if (activeSquad!.squad[p] == null) {
              continue;
            }
            activeSquad!.squad[p]!.carId = -1;
            activeSquad!.squad[p]!.isDriver = 0;
          }
          return await footChase();
        } else if (c == Key.p) {
          if (chase.canpullover != 0) {
            await chaseGiveup();
            mode = GAMEMODE_BASE;
            gameLog.nextMessage();
            return false;
          }
        } else if (obstacle.value == -1) {
          if (c == Key.d) {
            if (encounters[0].exists && encounters[0].type == CREATURE_COP) {
              if (chase.location != 0) {
                siteStory?.crime.add(CRIME_CARCHASE);
              }
              criminalizeParty(LAWFLAG_RESIST);
            }
            await evasiveDrive();
            await enemyAttack();
            await youAttack(0);
            await creatureAdvance();
            if (await drivingUpdate(obstacle)) {
              partysize = squadSize(activeSquad);
              partyalive = squadAlive(activeSquad);
              if (partyalive > 0) {
                return await footChase();
              }
            }
          }
          if (c == Key.f || c == Key.h) {
            if (encounters[0].exists && encounters[0].type == CREATURE_COP) {
              if (chase.location != 0) {
                siteStory?.crime.add(CRIME_CARCHASE);
              }
              criminalizeParty(LAWFLAG_RESIST);
            }
            await youAttack(c);
            await enemyAttack();
            await creatureAdvance();
            if (await drivingUpdate(obstacle)) {
              partysize = squadSize(activeSquad);
              partyalive = squadAlive(activeSquad);
              if (partyalive > 0) {
                return await footChase();
              }
            }
          }
          if (c == Key.e) {
            await equip(activeSquad!.loot, -1);
          }
        } else {
          switch (obstacle.value) {
            case CARCHASE_OBSTACLE_CHILD:
            case CARCHASE_OBSTACLE_CROSSTRAFFIC:
            case CARCHASE_OBSTACLE_TRUCKPULLSOUT:
            case CARCHASE_OBSTACLE_FRUITSTAND:
            case CARCHASE_OBSTACLE_TORNADO:
              if (c == Key.d) {
                if (await obstacleDrive(obstacle.value, 0)) {
                  partysize = squadSize(activeSquad);
                  partyalive = squadAlive(activeSquad);
                  if (partyalive > 0) {
                    return await footChase();
                  }
                }
                await creatureAdvance();
                if (await drivingUpdate(obstacle) &&
                    squadAlive(activeSquad) > 0) {
                  return await footChase();
                }
              }
              if (c == Key.f) {
                if (await obstacleDrive(obstacle.value, 1)) {
                  partysize = squadSize(activeSquad);
                  partyalive = squadAlive(activeSquad);
                  if (partyalive > 0) {
                    return await footChase();
                  }
                }
                await creatureAdvance();
                if (await drivingUpdate(obstacle)) {
                  partysize = squadSize(activeSquad);
                  partyalive = squadAlive(activeSquad);
                  if (partyalive > 0) {
                    return await footChase();
                  }
                }
              }
          }
        }
        // HAVE YOU LOST ALL OF THEM?
        // THEN LEAVE
        partysize = squadSize(activeSquad);
        partyalive = squadAlive(activeSquad);
        int baddiecount = 0;
        for (int e = 0; e < ENCMAX; e++) {
          if (encounters[e].carId != -1 &&
              encounters[e].enemy() &&
              encounters[e].alive &&
              encounters[e].exists) {
            baddiecount++;
          }
        }
        if (partyalive > 0 && baddiecount == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          clearMessageArea(true);
          move(16, 1);
          addText("It looks like you've lost them!", gameLog);
          gameLog.newline();
          await getKey();
          for (int p = 0; p < pool.length; p++) {
            for (int w = 0; w < BODYPARTNUM; w++) {
              pool[p].wound[w] &= ~WOUND_BLEEDING;
            }
          }
          chase.clean();
          mode = GAMEMODE_BASE;
          // Make sure all possible exist of the chase have the nextMessage() call
          // to ensure that the gamelog is split properly into blocks.
          gameLog.nextMessage();
          return true;
        }
      }
    }
  }

  Future<bool> footChase() async {
    // NOTE: THIS FUNCTION RETURNS 1 IF ANYBODY ESCAPES
    // IT SHOULD NOT DELETE SQUADS OR CREATURES
    // SQUADS MAY BE FICTITIOUS AND BOTH WILL BE DELETED LATER ANYWAY
    int p = 0;
    reloadparty(false);
    // NUKE ALL CARS
    chase.enemycar.clear();
    // BAIL IF NO CHASERS
    int chasenum = 0;
    for (int e = 0; e < ENCMAX; e++) {
      if (encounters[e].exists &&
          encounters[e].alive &&
          encounters[e].enemy()) {
        chasenum++;
      }
      encounters[e].carId = -1;
    }
    if (chasenum == 0) {
      return true;
    }
    mode = GAMEMODE_CHASEFOOT;
    music.play(MUSIC_FOOTCHASE);
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText("As you exit the site, you notice that you are ", gameLog);
    move(1, 0);
    gameLog.newline();
    addText("being followed by Conservative swine!", gameLog);
    gameLog.newline();
    await getKey();
    while (true) {
      int partysize = squadSize(activeSquad);
      int partyalive = squadAlive(activeSquad);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(0, 0, locations[chase.location].getName(0, false));
      // PRINT PARTY
      if (partyalive == 0) {
        partyStatus = -1;
      }
      printParty();
      if (partyalive > 0) {
        // PRINT DRIVING SITUATION AND INSTRUCTIONS
        if (partysize > 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(9, 40);
        addText("O - Change the squad's Liberal order");
        if (partysize > 0 && (partyStatus == -1 || partysize > 1)) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(10, 40);
        addText("# - Check the status of a squad Liberal");
        if (partyStatus != -1) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        move(11, 40);
        addText("0 - Show the squad's Liberal status");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(9, 1);
        addText("D - Try to lose them!");
        move(10, 1);
        addText("E - Equip");
        move(11, 1);
        addText("F - Fight!");
        move(11, 17);
        addText("H - Aim head!");
        move(11, 31);
        addText("B - Aim legs!");
        if (chase.canpullover != 0) {
          move(12, 1);
          addText("G - Give Up");
        }
      } else {
        // DESTROY ALL CARS BROUGHT ALONG WITH PARTY
        removeCommon(chase.friendcar, vehicles);
        for (p = 0; p < 6; p++) {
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
        addText("C - Reflect on your lack of skill.");
      }
      // PRINT ENEMIES
      printchaseencounter();
      if (foughtThisRound != 0) {
        gameLog.newline();
      }
      foughtThisRound = 0;
      final c = await getKey();
      if (partyalive == 0 && c == Key.c) {
        if (await endCheck(-1) == 0) {
          mode = GAMEMODE_BASE;
          gameLog.nextMessage();
          return false;
        }
      }
      if (partyalive > 0) {
        if (c == Key.o && partysize > 1) {
          await orderParty();
        }
        if (c == Key.num0) {
          partyStatus = -1;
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
        if (c == Key.g) {
          if (chase.canpullover != 0) {
            await chaseGiveup();
            mode = GAMEMODE_BASE;
            gameLog.nextMessage();
            return false;
          }
        }
        if (c == Key.d) {
          if (encounters[0].exists && encounters[0].type == CREATURE_COP) {
            siteStory?.crime.add(CRIME_FOOTCHASE);
            criminalizeParty(LAWFLAG_RESIST);
          }
          await evasiveRun();
          await enemyAttack();
          await creatureAdvance();
        }
        if (c == Key.f || c == Key.h || c == upperB) {
          if (encounters[0].exists && encounters[0].type == CREATURE_COP) {
            siteStory?.crime.add(CRIME_FOOTCHASE);
            criminalizeParty(LAWFLAG_RESIST);
          }
          await youAttack(c);
          await enemyAttack();
          await creatureAdvance();
        }
        if (c == Key.e) {
          await equip(activeSquad!.loot, -1);
        }
        // HAVE YOU LOST ALL OF THEM?
        // THEN LEAVE
        partysize = squadSize(activeSquad);
        partyalive = squadAlive(activeSquad);
        int baddiecount = 0;
        for (int e = 0; e < ENCMAX; e++) {
          if (encounters[e].enemy() &&
              encounters[e].alive &&
              encounters[e].exists) {
            baddiecount++;
          }
        }
        if (partyalive > 0 && baddiecount == 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          clearMessageArea(true);
          move(16, 1);
          addText("It looks like you've lost them!", gameLog);
          gameLog.newline();
          await getKey();
          for (int p = 0; p < pool.length; p++) {
            for (int w = 0; w < BODYPARTNUM; w++) {
              pool[p].wound[w] &= ~WOUND_BLEEDING;
            }
          }
          mode = GAMEMODE_BASE;
          gameLog.newline();
          return true;
        }
      }
    }
  }

  Future<void> evasiveDrive() async {
    int e = 0;
    final yourrolls = <int>[];
    final theirrolls = <int>[];
    final theirrollsId = <int>[];
    final theirrollsDrv = <int>[];
    int yourworst = 10000;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (activeSquad!.squad[p]!.alive &&
          activeSquad!.squad[p]!.isDriver != 0) {
        final v = idGetcar(activeSquad!.squad[p]!.carId);
        yourrolls.add(
          driveSkill(activeSquad!.squad[p]!, vehicles[v]) +
              rng.draw(DRIVING_RANDOMNESS),
        );
        switch (fieldSkillRate) {
          case FIELDSKILLRATE_FAST:
            activeSquad!.squad[p]!.train(SKILL_DRIVING, rng.draw(50), 99);
          case FIELDSKILLRATE_CLASSIC:
            activeSquad!.squad[p]!.train(SKILL_DRIVING, rng.draw(20), 99);
          case FIELDSKILLRATE_HARD:
            activeSquad!.squad[p]!.train(
              SKILL_DRIVING,
              rng.draw(
                1 < 20 - activeSquad!.squad[p]!.getSkill(SKILL_DRIVING)
                    ? 20 - activeSquad!.squad[p]!.getSkill(SKILL_DRIVING)
                    : 1,
              ),
              99,
            );
        }
        if (yourworst > yourrolls.last) {
          yourworst = yourrolls.last;
        }
      }
    }
    if (yourrolls.isEmpty) {
      yourrolls.add(0);
    }
    for (e = 0; e < ENCMAX; e++) {
      if (encounters[e].carId != -1 &&
          encounters[e].enemy() &&
          encounters[e].alive &&
          encounters[e].exists &&
          encounters[e].isDriver != 0) {
        for (int v = 0; v < chase.enemycar.length; v++) {
          if (chase.enemycar[v].id() == encounters[e].carId) {
            theirrolls.add(
              driveSkill(encounters[e], chase.enemycar[v]) +
                  rng.draw(DRIVING_RANDOMNESS),
            );
            theirrollsId.add(encounters[e].carId);
            theirrollsDrv.add(encounters[e].id);
          }
        }
      } else if (encounters[e].carId == -1) {
        encounters[e].exists = false;
      }
    }
    clearMessageArea(true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(16, 1);
    switch (rng.draw(4)) {
      case 0:
        addText("You keep the gas floored!", gameLog);
        gameLog.newline();
      case 1:
        addText("You swerve around the next corner!", gameLog);
        gameLog.newline();
      case 2:
        addText(
          "You screech through an empty lot to the next street!",
          gameLog,
        );
        gameLog.newline();
      case 3:
        if (yourworst > 15) {
          addText("You boldly weave through oncoming traffic!", gameLog);
        } else {
          addText("You make obscene gestures at the pursuers!", gameLog);
        }
        gameLog.newline();
    }
    await getKey();
    int cnt = 0;
    for (int i = 0; i < theirrolls.length; i++) {
      cnt = rng.pick(yourrolls);
      if (theirrolls[i] < cnt) {
        clearMessageArea(true);
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        move(16, 1);
        for (e = 0; e < ENCMAX; e++) {
          if (encounters[e].id == theirrollsDrv[i]) {
            addText(encounters[e].name, gameLog);
            break;
          }
        }
        switch (rng.draw(cnt ~/ 5)) {
          case 1:
            addText(" skids out!", gameLog);
            gameLog.newline();
          case 2:
            addText(" backs off for safety.", gameLog);
            gameLog.newline();
          case 3:
            addText(" brakes hard and nearly crashes!", gameLog);
            gameLog.newline();
          default:
            addText(" falls behind!", gameLog);
            gameLog.newline();
        }
        for (e = 0; e < ENCMAX; e++) {
          if (encounters[e].carId == theirrollsId[i]) {
            for (int e2 = e; e2 < ENCMAX - 1; e2++) {
              encounters[e2].copyFrom(encounters[e2 + 1]);
            }
            encounters[ENCMAX - 1].exists = false;
            encounters[ENCMAX - 1].carId = -1;
            e--;
          }
        }
        for (int v = 0; v < chase.enemycar.length; v++) {
          if (chase.enemycar[v].id() == theirrollsId[i]) {
            removeEntry(chase.enemycar, v);
            break;
          }
        }
        printchaseencounter();
        await getKey();
      } else {
        clearMessageArea(true);
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        move(16, 1);
        for (int e = 0; e < ENCMAX; e++) {
          if (encounters[e].id == theirrollsDrv[i]) {
            addText(encounters[e].name, gameLog);
            break;
          }
        }
        addText(" is still on your tail!", gameLog);
        gameLog.newline();
        await getKey();
      }
    }
  }

  Future<void> evasiveRun() async {
    final yourspeed = <int>[];
    resizeList(yourspeed, 6, 0);
    int yourworst = 10000;
    int yourbest = 0;
    int theirbest = 0;
    int theirworst = 10000;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (activeSquad!.squad[p]!.alive) {
        if (activeSquad!.squad[p]!.flag & CREATUREFLAG_WHEELCHAIR != 0) {
          yourspeed[p] = 0;
        } else {
          yourspeed[p] =
              activeSquad!.squad[p]!.attributeRoll(ATTRIBUTE_AGILITY) +
              activeSquad!.squad[p]!.attributeRoll(ATTRIBUTE_HEALTH);
          if (activeSquad!.squad[p]!.getArmor().getItemtypename() ==
              "ARMOR_SWIM") {
            yourspeed[p]++;
          }
        }
        if (yourworst > yourspeed[p]) {
          yourworst = yourspeed[p];
        }
        if (yourbest < yourspeed[p]) {
          yourbest = yourspeed[p];
        }
      }
    }
    if (yourworst > 14) {
      yourworst += rng.draw(5);
      clearMessageArea(true);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      switch (rng.draw(yourworst ~/ 5)) {
        case 1:
          addText("You run as fast as you can!", gameLog);
          gameLog.newline();
        case 2:
          addText("You climb a fence in record time!", gameLog);
          gameLog.newline();
        case 3:
          addText(
            "You scale a small building and leap between rooftops!",
            gameLog,
          );
          gameLog.newline();
        default:
          addText("You suddenly dart into an alley!", gameLog);
          gameLog.newline();
      }
      await getKey();
    }
    for (int e = 0; e < ENCMAX; e++) {
      if (!encounters[e].exists ||
          !encounters[e].alive ||
          !encounters[e].enemy()) {
        continue;
      }
      final chaser =
          encounters[e].attributeRoll(ATTRIBUTE_AGILITY) +
          encounters[e].attributeRoll(ATTRIBUTE_HEALTH);
      if (theirbest < chaser) {
        theirbest = chaser;
      }
      if (theirworst > chaser) {
        theirworst = chaser;
      }
      if (encounters[e].type == CREATURE_TANK && rng.draw(10) != 0) {
        clearMessageArea(true);
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        move(16, 1);
        addText(encounters[e].name, gameLog);
        switch (rng.draw(4)) {
          case 0:
            addText(
              " plows through a brick wall like it was nothing!",
              gameLog,
            );
            gameLog.newline();
          case 1:
            addText(
              " charges down an alley, smashing both side walls out!",
              gameLog,
            );
            gameLog.newline();
          case 2:
            addText(
              " smashes straight through traffic, demolishing cars!",
              gameLog,
            );
            gameLog.newline();
          case 3:
            addText(
              " destroys everything in its path, closing the distance!",
              gameLog,
            );
            gameLog.newline();
        }
        await getKey();
      } else if (chaser < yourworst) {
        clearMessageArea(true);
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        move(16, 1);
        addText(encounters[e].name, gameLog);
        if (encounters[e].type == CREATURE_TANK) {
          addText(" tips into a pool. The tank is trapped!", gameLog);
          gameLog.newline();
        } else {
          addText(" can't keep up!", gameLog);
          gameLog.newline();
        }
        deleteEncounter(e--, 0);
        printchaseencounter();
        await getKey();
      } else {
        clearMessageArea(true);
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        move(16, 1);
        addText(encounters[e].name, gameLog);
        addText(" is still on your tail!", gameLog);
        gameLog.newline();
        await getKey();
      }
    }
    // This last loop can be used to have fast people in
    // your squad escape one by one just as the enemy
    // falls behind one by one
    int othersleft = 0;
    for (int p = 5; p >= 0; p--) {
      final captor = encounters.indexWhere(
        (e) => e.exists && e.alive && e.enemy(),
      );
      if (captor < 0) {
        break;
      }
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (activeSquad!.squad[p]!.alive) {
        if (yourspeed[p] > theirbest) {
          if (p == 0 && othersleft == 0) {
            break;
          }
          clearMessageArea(true);
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          addText(" breaks away!", gameLog);
          gameLog.newline();
          await getKey();
          // Unload hauled hostage or body when they get back to the safehouse
          if (activeSquad!.squad[p]!.prisoner != null) {
            // If this is an LCS member or corpse being hauled (marked as in the squad)
            if (activeSquad!.squad[p]!.prisoner!.squadId != -1) {
              // Take them out of the squad
              removeSquadInfo(activeSquad!.squad[p]!.prisoner!);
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
          removeSquadInfo(activeSquad!.squad[p]!);
          printParty();
        } else if (yourspeed[p] < theirbest - 10) {
          clearMessageArea(true);
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          switch (encounters[captor].type) {
            case CREATURE_COP:
              addText(" is seized, ", gameLog);
              if (laws[LAW_POLICEBEHAVIOR] >= ALIGN_LIBERAL) {
                addText("pushed to the ground, and handcuffed!", gameLog);
                gameLog.newline();
              } else {
                if (activeSquad!.squad[p]!.blood <= 10) {
                  addText("thrown to the ground, and tazed to death!", gameLog);
                  activeSquad!.squad[p]!.setLiberalDeath(
                    LIBERALDEATH_POLICEBRUTALITY,
                  );
                  gameLog.newline();
                } else {
                  addText(
                    "thrown to the ground, and tazed repeatedly!",
                    gameLog,
                  );
                  gameLog.newline();
                }
                activeSquad!.squad[p]!.blood -= 10;
              }
            case CREATURE_DEATHSQUAD:
              addText(" is seized, ", gameLog);
              addText("thrown to the ground, and shot in the head!", gameLog);
              activeSquad!.squad[p]!.setLiberalDeath(LIBERALDEATH_DEATHSQUAD);
              gameLog.newline();
              activeSquad!.squad[p]!.blood = 0;
            case CREATURE_TANK:
              addText(" is crushed beneath the tank's treads!", gameLog);
              activeSquad!.squad[p]!.setLiberalDeath(
                LIBERALDEATH_COMBAT_GENERAL,
              );
              gameLog.newline();
              activeSquad!.squad[p]!.blood = 0;
            default:
              addText(" is seized, ", gameLog);
              if (activeSquad!.squad[p]!.blood <= 60) {
                addText("thrown to the ground, and beaten to death!", gameLog);
                activeSquad!.squad[p]!.setLiberalDeath(
                  LIBERALDEATH_COMBAT_GENERAL,
                );
                gameLog.newline();
              } else {
                addText("thrown to the ground, and beaten senseless!", gameLog);
                gameLog.newline();
              }
              activeSquad!.squad[p]!.blood -= 60;
          }
          await resolveArrestInjury(activeSquad!.squad[p]!);
          await captureCreature(activeSquad!.squad[p]!);
          for (int i = p + 1, j = p; i < 6; i++, j++) {
            activeSquad!.squad[j] = activeSquad!.squad[i];
          }
          activeSquad!.squad[5] = null;
          // Death squads don't mess around, and don't fall behind when executing your people
          // Tanks don't stop either.
          if (encounters[captor].type != CREATURE_DEATHSQUAD &&
              encounters[captor].type != CREATURE_TANK) {
            deleteEncounter(captor, 0);
          }
          printParty();
          printchaseencounter();
          await getKey();
        } else {
          othersleft++;
        }
      }
    }
  }

  int driveSkill(Creature cr, Vehicle v) {
    final driveSkill = Value<int>(
      cr.getSkill(SKILL_DRIVING) * (3 + v.drivebonus()),
    );
    healthModRoll(driveSkill, cr);
    if (driveSkill.value < 0) {
      driveSkill.value = 0;
    }
    driveSkill.value *= (cr.blood.toDouble() / 50.0).truncate();
    return driveSkill.value;
  }

  Future<bool> drivingUpdate(
    Value<int> obstacle, {
    bool initial = false,
  }) async {
    // CHECK TO SEE WHICH CARS ARE BEING DRIVEN
    final passenger = <int>[];
    int driver = 0;
    int v = 0;
    int p = 0;
    for (v = chase.friendcar.length - 1; v >= 0; v--) {
      passenger.clear();
      driver = -1;
      for (p = 0; p < 6; p++) {
        if (activeSquad!.squad[p] == null) {
          continue;
        }
        if (activeSquad!.squad[p]!.carId == chase.friendcar[v].id()) {
          if (activeSquad!.squad[p]!.isDriver != 0) {
            if (activeSquad!.squad[p]!.canWalk()) {
              driver = p;
            } else {
              activeSquad!.squad[p]!.isDriver = 0;
            }
          }
          passenger.add(p);
        }
      }
      if (passenger.isNotEmpty && driver == -1) {
        // MAKE BEST DRIVING PASSENGER INTO A DRIVER
        final goodp = <int>[];
        int max = -1;
        for (final index in passenger) {
          final candidate = activeSquad!.squad[index]!;
          if (!candidate.canWalk()) continue;
          // Injury penalties are random. Score each candidate just once.
          final score = driveSkill(candidate, chase.friendcar[v]);
          if (score > max) {
            goodp.clear();
            max = score;
          }
          if (score == max) goodp.add(index);
        }
        if (goodp.isNotEmpty) {
          final p = rng.pick(goodp);
          activeSquad!.squad[p]!.isDriver = 1;
          driver = p;
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          addText(" takes over the wheel.", gameLog);
          gameLog.newline();
          printParty();
          await getKey();
        }
      }
      if (driver == -1) {
        await crashFriendlyCar(v);
        siteStory?.crime.add(CRIME_CARCHASE);
        return true;
      }
    }
    for (v = chase.enemycar.length - 1; v >= 0; v--) {
      passenger.clear();
      driver = -1;
      for (p = 0; p < ENCMAX; p++) {
        if (!encounters[p].exists) {
          continue;
        }
        if (encounters[p].carId == chase.enemycar[v].id()) {
          if (encounters[p].isDriver != 0) {
            if (encounters[p].canWalk()) {
              driver = p;
            } else {
              encounters[p].isDriver = 0;
            }
          }
          passenger.add(p);
        }
      }
      // Enemies don't take over the wheel when driver incapacitated
      if (driver == -1) {
        await crashEnemyCar(v);
        siteStory?.crime.add(CRIME_CARCHASE);
      }
    }
    if (initial) return false;
    // SET UP NEXT OBSTACLE
    if (rng.draw(3) == 0) {
      obstacle.value = rng.draw(CARCHASE_OBSTACLENUM);
    } else {
      obstacle.value = -1;
    }
    return false;
  }

  Future<void> makeChasers(int siteType, int siteCrime) async {
    // Solo activities can start a new pursuit without a site transition.
    chase.clean();
    chase.canpullover = 0;
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    if (siteCrime == 0) {
      return;
    }
    int encslot = 0;
    int n = 0;
    String cartype = '';
    int pnum = 0;
    // 50% of CCS harassing your teams once they reach the
    // "attacks" stage (but not for activities, which are
    // law enforcement response specific)
    if (endGameState < ENDGAME_CCS_DEFEATED &&
        endGameState >= ENDGAME_CCS_ATTACKS &&
        rng.draw(2) != 0 &&
        siteType != -1) {
      cartype = "SUV";
      pnum = rng.draw(siteCrime ~/ 5 + 1) + 1;
      if (pnum > 12) {
        pnum = 12;
      }
      for (n = 0; n < pnum; n++) {
        await makeCreature(encounters[encslot++], CREATURE_CCS_VIGILANTE);
      }
    } else {
      switch (siteType) {
        case SITE_GOVERNMENT_ARMYBASE:
          cartype = "HMMWV";
          pnum = rng.draw(siteCrime ~/ 5 + 1) + 3;
          if (pnum > 6) {
            pnum = 6;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_SOLDIER);
          }
        case SITE_GOVERNMENT_WHITE_HOUSE:
          cartype = "AGENTCAR";
          pnum = rng.draw(siteCrime ~/ 5 + 1) + 1;
          if (pnum > 6) {
            pnum = 6;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_SECRET_SERVICE);
          }
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          cartype = "AGENTCAR";
          pnum = rng.draw(siteCrime ~/ 5 + 1) + 1;
          if (pnum > 6) {
            pnum = 6;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_AGENT);
          }
        case SITE_CORPORATE_HEADQUARTERS:
        case SITE_CORPORATE_HOUSE:
          if (rng.draw(2) != 0) {
            cartype = "SUV";
          } else {
            cartype = "JEEP";
          }
          pnum = rng.draw(siteCrime ~/ 5 + 1) + 1;
          if (pnum > 6) {
            pnum = 6;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_MERC);
          }
        case SITE_MEDIA_AMRADIO:
        case SITE_MEDIA_CABLENEWS:
          cartype = "PICKUP";
          pnum = rng.draw(siteCrime ~/ 3 + 1) + 1;
          if (pnum > 18) {
            pnum = 18;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_HICK);
          }
        case SITE_BUSINESS_CRACKHOUSE:
          cartype = "STATIONWAGON";
          pnum = rng.draw(siteCrime ~/ 3 + 1) + 1;
          if (pnum > 18) {
            pnum = 18;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_GANGMEMBER);
          }
        case SITE_EVIL_SUPERVILLAIN:
          cartype = "HMMWV";
          pnum = rng.draw(siteCrime ~/ 2 + 1) + 4;
          if (pnum > 6) {
            pnum = 6;
          }
          for (n = 0; n < pnum; n++) {
            await makeCreature(encounters[encslot++], CREATURE_SUPERMINION);
          }
        default:
          chase.canpullover = 1;
          cartype = "POLICECAR";
          pnum = rng.draw(siteCrime ~/ 5 + 1) + 1;
          if (pnum > 6) {
            pnum = 6;
          }
          for (n = 0; n < pnum; n++) {
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              await makeCreature(encounters[encslot++], CREATURE_DEATHSQUAD);
              chase.canpullover = 0;
            } else if (laws[LAW_POLICEBEHAVIOR] <= -1) {
              await makeCreature(encounters[encslot++], CREATURE_GANGUNIT);
            } else {
              await makeCreature(encounters[encslot++], CREATURE_COP);
            }
          }
      }
    }
    for (n = 0; n < pnum; n++) {
      conservatise(encounters[n]);
    }
    // ASSIGN CARS TO CREATURES
    int carnum = 0;
    if (pnum <= 2) {
      carnum = 1;
    } else if (pnum <= 3) {
      carnum = rng.draw(2) + 1;
    } else if (pnum <= 5) {
      carnum = rng.draw(2) + 2;
    } else if (pnum <= 7) {
      carnum = rng.draw(2) + 3;
    } else {
      carnum = 4;
    }
    for (int c = 0; c < carnum; c++) {
      final v = Vehicle(this, vehicleTypes[vehicleTypeIndex(cartype)]);
      chase.enemycar.add(v);
      for (n = 0; n < pnum; n++) {
        if (encounters[n].carId == -1) {
          encounters[n].carId = v.id();
          encounters[n].isDriver = 1;
          break;
        }
      }
    }
    final loadGame = <int>[0, 0, 0, 0];
    for (n = 0; n < pnum; n++) {
      if (encounters[n].carId == -1) {
        int v = 0;
        do {
          v = rng.draw(chase.enemycar.length);
          encounters[n].carId = chase.enemycar[v].id();
          encounters[n].isDriver = 0;
        } while (loadGame[v] >= 4);
        loadGame[v]++;
      }
    }
  }

  Future<bool> obstacleDrive(int obstacle, int choice) async {
    switch (obstacle) {
      case CARCHASE_OBSTACLE_CROSSTRAFFIC:
        if (choice == 0) {
          if (await dodgeDrive()) {
            return true;
          }
        } else if (choice == 1) {
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText("You slow down, and turn the corner.", gameLog);
          gameLog.newline();
          await getKey();
          if (rng.draw(3) == 0) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            move(17, 1);
            addText("Here they come!", gameLog);
            gameLog.newline();
            await getKey();
            await enemyAttack();
            await youAttack(0);
          }
        }
      case CARCHASE_OBSTACLE_TRUCKPULLSOUT:
        if (choice == 0) {
          if (await dodgeDrive()) {
            return true;
          }
        } else if (choice == 1) {
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText("You slow down, and carefully evade the truck.", gameLog);
          gameLog.newline();
          await getKey();
          if (rng.draw(3) == 0) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            move(17, 1);
            addText("Here they come!", gameLog);
            gameLog.newline();
            await getKey();
            await enemyAttack();
            await youAttack(0);
          }
        }
      case CARCHASE_OBSTACLE_FRUITSTAND:
        if (choice == 0) {
          if (await dodgeDrive()) {
            return true;
          }
        } else if (choice == 1) {
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText("Fruit smashes all over the windshield!", gameLog);
          gameLog.newline();
          await getKey();
          if (rng.draw(5) == 0) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            move(17, 1);
            addText("The fruit seller is squashed!", gameLog);
            gameLog.newline();
            await getKey();
            criminalizeParty(LAWFLAG_MURDER);
            await checkMurdererOffense(LAWFLAG_MURDER);
          }
        }
      case CARCHASE_OBSTACLE_CHILD:
        if (choice == 0) {
          if (await dodgeDrive()) {
            return true;
          }
        } else if (choice == 1) {
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText("You slow down and carefully avoid the kid.", gameLog);
          gameLog.newline();
          await getKey();
          if (rng.draw(3) == 0) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            move(17, 1);
            addText(
              "The Conservative bastards unleash a hail of gunfire!",
              gameLog,
            );
            gameLog.newline();
            await getKey();
            await enemyAttack();
            await youAttack(0);
          } else {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(17, 1);
            addText(
              "Both sides refrain from endangering the child...",
              gameLog,
            );
            gameLog.newline();
            await getKey();
          }
        }
      case CARCHASE_OBSTACLE_TORNADO:
        if (choice == 0) {
          if (await dodgeDrive()) {
            return true;
          }
        } else if (choice == 1) {
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText(
            "You take a side road, knowing that you won't keep speed up.",
            gameLog,
          );
          gameLog.newline();
          await getKey();
          if (rng.draw(3) == 0) {
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            move(17, 1);
            addText("Here they come!", gameLog);
            gameLog.newline();
            await getKey();
            await enemyAttack();
            await youAttack(0);
          }
        }
    }
    return false;
  }

  Future<bool> dodgeDrive() async {
    int v = 0;
    clearMessageArea(true);
    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
    move(16, 1);
    addText("You swerve to avoid the obstacle!", gameLog);
    gameLog.newline();
    await getKey();
    int driver = 0;
    for (v = chase.friendcar.length - 1; v >= 0; v--) {
      driver = -1;
      for (int p = 0; p < 6; p++) {
        if (activeSquad!.squad[p] == null) {
          continue;
        }
        if (activeSquad!.squad[p]!.carId == chase.friendcar[v].id()) {
          if (activeSquad!.squad[p]!.isDriver != 0) {
            driver = p;
            break;
          }
        }
      }
      if (driver != -1) {
        if (!activeSquad!.squad[driver]!.skillCheck(
          SKILL_DRIVING,
          DIFFICULTY_EASY,
        )) {
          await crashFriendlyCar(v);
          siteStory?.crime.add(CRIME_CARCHASE);
          return true;
        }
      }
    }
    for (v = chase.enemycar.length - 1; v >= 0; v--) {
      driver = -1;
      for (int p = 0; p < ENCMAX; p++) {
        if (!encounters[p].exists) {
          continue;
        }
        if (encounters[p].carId == chase.enemycar[v].id()) {
          if (encounters[p].isDriver != 0) {
            driver = p;
            break;
          }
        }
      }
      if (driver != -1) {
        if (!encounters[driver].skillCheck(SKILL_DRIVING, DIFFICULTY_EASY)) {
          await crashEnemyCar(v);
          siteStory?.crime.add(CRIME_CARCHASE);
        }
      }
    }
    return false;
  }

  Future<void> crashFriendlyCar(int v) async {
    const List<String> carCrashModes = <String>[
      " slams into a building!",
      " skids out and crashes!",
      " hits a parked car and flips over!",
    ];
    const List<String> carCrashFatalities = <String>[
      " is crushed inside the car.",
      "'s lifeless body smashes through the windshield.",
      " is thrown from the car and killed instantly.",
    ];
    // CRASH CAR
    clearMessageArea(true);
    setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
    move(16, 1);
    addText("Your ", gameLog);
    addText(chase.friendcar[v].fullname(false), gameLog);
    addText(rng.pick(carCrashModes), gameLog);
    gameLog.newline();
    printParty();
    await getKey();
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      if (activeSquad!.squad[p]!.carId == chase.friendcar[v].id()) {
        // Inflict injuries on Liberals
        for (int w = 0; activeSquad!.squad[p]!.alive && w < BODYPARTNUM; w++) {
          // If limb is intact
          if (activeSquad!.squad[p]!.wound[w] &
                  (WOUND_CLEANOFF | WOUND_NASTYOFF) ==
              0) {
            // Inflict injuries
            if (rng.draw(2) != 0) {
              activeSquad!.squad[p]!.wound[w] |= WOUND_TORN | WOUND_BLEEDING;
              activeSquad!.squad[p]!.blood -= 1 + rng.draw(25);
            }
            if (rng.draw(3) == 0) {
              activeSquad!.squad[p]!.wound[w] |= WOUND_CUT | WOUND_BLEEDING;
              activeSquad!.squad[p]!.blood -= 1 + rng.draw(25);
            }
            if (rng.draw(2) != 0 || activeSquad!.squad[p]!.wound[w] == 0) {
              activeSquad!.squad[p]!.wound[w] |= WOUND_BRUISED;
              activeSquad!.squad[p]!.blood -= 1 + rng.draw(10);
            }
          }
        }
        // Kill off hostages
        if (activeSquad!.squad[p]!.prisoner != null) {
          // Instant death
          if (activeSquad!.squad[p]!.prisoner!.alive) {
            clearMessageArea(true);
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            move(16, 1);
            addText(activeSquad!.squad[p]!.prisoner!.name, gameLog);
            addText(rng.pick(carCrashFatalities), gameLog);
            gameLog.newline();
            printParty();
            await getKey();
          }
          final carried = activeSquad!.squad[p]!.prisoner!;
          if (carried.alive) {
            await carried.die();
            if (carried.type == CREATURE_TERRAVITAE_LEADER) {
              newsStories.add(
                tvLeaderDiesStory(carried, TVDEATH_KIDNAP_CAR_CRASH)!,
              );
            }
            if (carried.squadId != -1 && carried.align == ALIGN_LIBERAL) {
              statDead++;
              carried.setLiberalDeath(LIBERALDEATH_CARCRASH);
            }
          }
          if (carried.squadId != -1) {
            carried.squadId = -1;
            carried.location = -1;
          }
          activeSquad!.squad[p]!.prisoner = null;
        }
        // A fatal driver injury may itself have caused the crash.
        if (!activeSquad!.squad[p]!.alive) {
          activeSquad!.squad[p]!.squadId = -1;
          activeSquad!.squad[p]!.location = -1;
          activeSquad!.squad[p] = null;
          continue;
        }
        // Handle squad member death
        if (activeSquad!.squad[p]!.blood <= 0) {
          // Inform the player
          clearMessageArea(true);
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          switch (rng.draw(3)) {
            case 0:
              addText(" slumps in ", gameLog);
              addText(activeSquad!.squad[p]!.hisher(), gameLog);
              addText(" seat, out cold, and dies.", gameLog);
            case 1:
              addText(" is crushed by the impact.", gameLog);
            case 2:
              addText(
                " struggles free of the car, then collapses lifelessly.",
                gameLog,
              );
          }
          gameLog.newline();
          printParty();
          await getKey();
          // Mark as dead
          await activeSquad!.squad[p]!.die();
          activeSquad!.squad[p]!.setLiberalDeath(LIBERALDEATH_CARCRASH);
          if (activeSquad!.squad[p]!.type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(
              tvLeaderDiesStory(activeSquad!.squad[p], TVDEATH_CAR_CRASH)!,
            );
          }
          // Account for deaths for high score
          if (activeSquad!.squad[p]!.align == ALIGN_LIBERAL) {
            statDead++;
          }
          // Remove dead Liberal from squad
          activeSquad!.squad[p]!.squadId = -1;
          activeSquad!.squad[p]!.location = -1;
          activeSquad!.squad[p] = null;
        } else {
          // Inform the player of character survival
          clearMessageArea(true);
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(16, 1);
          addText(activeSquad!.squad[p]!.name, gameLog);
          switch (rng.draw(3)) {
            case 0:
              addText(" grips the ", gameLog);
              if (!activeSquad!.squad[p]!.isUnarmed()) {
                addText(
                  activeSquad!.squad[p]!.getWeapon().getShortname(0),
                  gameLog,
                );
              } else {
                addText("car frame", gameLog);
              }
              addText(" and struggles to ", gameLog);
              addText(activeSquad!.squad[p]!.hisher(), gameLog);
              if (activeSquad!.squad[p]!.flag & CREATUREFLAG_WHEELCHAIR != 0) {
                addText(" wheelchair.", gameLog);
              } else {
                addText(" feet.", gameLog);
              }
            case 1:
              addText(" gasps in pain, but lives, for now.", gameLog);
            case 2:
              addText(" crawls free of the car, shivering with pain.", gameLog);
              activeSquad!.squad[p]!.dropWeapon(null);
          }
          gameLog.newline();
          printParty();
          await getKey();
        }
      }
    }
    // CONSOLIDATE SQUAD
    for (int i = 0; i < 5; i++) {
      bool flipstart = false;
      for (int pt = 0; pt < 6; pt++) {
        if (activeSquad!.squad[pt] == null && !flipstart) {
          flipstart = true;
        }
        if (flipstart && pt < 5) {
          activeSquad!.squad[pt] = activeSquad!.squad[pt + 1];
        }
      }
      if (flipstart) {
        activeSquad!.squad[5] = null;
      }
    }
    // GET RID OF CARS
    removeCommon(chase.friendcar, vehicles);
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      activeSquad!.squad[p]!.carId = -1;
      activeSquad!.squad[p]!.isDriver = 0;
    }
  }

  Future<void> crashEnemyCar(int v) async {
    int victimsum = 0;
    for (int p = ENCMAX - 1; p >= 0; p--) {
      if (!encounters[p].exists) {
        continue;
      }
      if (encounters[p].carId == chase.enemycar[v].id()) {
        victimsum++;
        deleteEncounter(p, 0);
      }
    }
    // CRASH CAR
    clearMessageArea(true);
    setColor(COLOR_CYAN, COLOR_BLACK, true, false);
    move(16, 1);
    addText("The ", gameLog);
    addText(chase.enemycar[v].fullname(false), gameLog);
    switch (rng.draw(3)) {
      case 0:
        addText(" slams into a building.", gameLog);
      case 1:
        addText(" spins out and crashes.", gameLog);
        move(17, 1);
        if (victimsum > 1) {
          addText(
            "Everyone inside is peeled off against the pavement.",
            gameLog,
          );
        } else if (victimsum == 1) {
          addText("The person inside is squashed into a cube.", gameLog);
        }
      case 2:
        addText(" hits a parked car and flips over.", gameLog);
    }
    gameLog.newline();
    removeEntry(chase.enemycar, v);
    printchaseencounter();
    await getKey();
  }

  Future<void> chaseGiveup() async {
    int p = 0;
    final ps = findPoliceStation(chase.location);
    removeCommon(chase.friendcar, vehicles);
    int hostagefreed = 0;
    for (p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] == null) {
        continue;
      }
      activeSquad!.squad[p]!.squadId = -1;
      activeSquad!.squad[p]!.carId = -1;
      activeSquad!.squad[p]!.isDriver = 0;
      activeSquad!.squad[p]!.location = ps;
      activeSquad!.squad[p]!.dropWeaponsAndClips(null);
      activeSquad!.squad[p]!.activity.type = ACTIVITY_NONE;
      if (activeSquad!.squad[p]!.prisoner != null) {
        if (activeSquad!.squad[p]!.prisoner!.squadId == -1) {
          hostagefreed++;
        }
        await freehostage(activeSquad!.squad[p]!, 2);
      }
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
    if (mode != GAMEMODE_CHASECAR) {
      addText("You stop and are arrested.", gameLog);
    } else {
      addText("You pull over and are arrested.", gameLog);
    }
    gameLog.newline();
    if (hostagefreed != 0) {
      move(17, 1);
      addText("Your hostage", gameLog);
      if (hostagefreed > 1) {
        addText("s are free.", gameLog);
      } else {
        addText(" is free.", gameLog);
      }
      gameLog.newline();
    }
    await getKey();
  }

  void finishSoloChase(
    Creature cr,
    Squad solo,
    Squad? previous,
    Creature? selected,
    int oldId,
    bool escaped,
  ) {
    final original = squadById(oldId);
    if (escaped) {
      cr.squadId = oldId;
      if (solo.loot.isNotEmpty) {
        final destination = original?.loot ?? locations[cr.base].loot;
        destination.addAll(solo.loot);
        solo.loot.clear();
      }
    } else {
      original?.removeMember(cr);
    }
    activeSquad = previous;
    partyStatus = selected == null ? -1 : previous!.squad.indexOf(selected);
  }

  Future<bool> chaseOnFoot(Creature cr) async {
    final oldsqid = cr.squadId;
    final sq = Squad();
    sq.squad[0] = cr;
    sq.squad[0]!.squadId = nextSquadId;
    nextSquadId++;
    cr.squadId = sq.squad[0]!.squadId;
    cr.carId = -1;
    cr.isDriver = 0;
    final Squad? oact = activeSquad;
    final selected = partyStatus < 0 ? null : oact?.squad[partyStatus];
    activeSquad = sq;
    partyStatus = 0;
    final ret = await footChase();
    finishSoloChase(cr, sq, oact, selected, oldsqid, ret);
    return ret;
  }

  Future<bool> chaseWithVehicle(Creature cr, Vehicle v) async {
    final oldsqid = cr.squadId;
    final sq = Squad();
    sq.squad[0] = cr;
    sq.squad[0]!.squadId = nextSquadId;
    sq.id = nextSquadId;
    nextSquadId++;
    cr.carId = v.id();
    cr.isDriver = 1;
    final Squad? oact = activeSquad;
    final selected = partyStatus < 0 ? null : oact?.squad[partyStatus];
    activeSquad = sq;
    partyStatus = 0;
    final ret = await chaseSequence();
    finishSoloChase(cr, sq, oact, selected, oldsqid, ret);
    cr.carId = -1;
    cr.isDriver = 0;
    gameLog.nextMessage();
    return ret;
  }
}
