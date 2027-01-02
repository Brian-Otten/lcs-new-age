// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesTalkRules on TerraSimulation {
  Future<int> talk(Creature a, int t) async {
    final Creature tk = encounters[t];
    // TALKING TO DOGS
    if (tk.type == CREATURE_GUARDDOG && tk.align != ALIGN_LIBERAL) {
      return await heyMisterDog(a, tk);
    }
    // TALKING TO MONSTERS
    if (tk.type == CREATURE_GENETIC && tk.align != ALIGN_LIBERAL) {
      return await heyMisterMonster(a, tk);
    }
    // BLUFFING
    if ((siteAlarm != 0 || locations[curSite].siege.siege != 0) && tk.enemy()) {
      return await talkInCombat(a, tk);
    }
    return await talkToGeneric(a, tk);
  }

  Future<int> talkToBankTeller(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    int c = 0;
    do {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(11, 1);
      addText("A - Quietly pass the teller a robbery note");
      markChoice(11, 1, 42, Key.a);
      if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
        addText(" while naked");
      }
      addText(".");
      move(12, 1);
      addText("B - Threaten bystanders and demand access to the vault");
      markChoice(12, 1, 54, Key.b);
      if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
        addText(" while naked");
      }
      addText(".");
      move(13, 1);
      addText("C - On second thought, don't rob the bank");
      markChoice(13, 1, 41, Key.c);
      if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
        addText(" while naked");
      }
      addText(".");

      c = await getKey();
    } while (c < Key.a || c > Key.c);
    switch (c) {
      case Key.a:
        clearCommandArea();
        clearMessageArea(true);
        clearMapArea(true, true);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(9, 1);
        addText(a.name, gameLog);
        addText(" slips the teller a note: ", gameLog);
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(10, 1);
        switch (rng.draw(10)) {
          case 0:
            addText("KINDLY PUT MONEY IN BAG. OR ELSE.", gameLog);
          case 1:
            addText("I AM LIBERATING YOUR MONEY SUPPLY.", gameLog);
          case 2:
            addText("THIS IS A ROBBERY. GIVE ME THE MONEY.", gameLog);
          case 3:
            addText("I HAVE A GUN. CASH PLEASE.", gameLog);
          case 4:
            addText("THE LIBERAL CRIME SQUAD REQUESTS CASH.", gameLog);
          case 5:
            addText("I AM MAKING A WITHDRAWAL. ALL YOUR MONEY.", gameLog);
          case 6:
            addText("YOU ARE BEING ROBBED. GIVE ME YOUR MONEY.", gameLog);
          case 7:
            addText("PLEASE PLACE LOTS OF DOLLARS IN THIS BAG.", gameLog);
          case 8:
            addText("SAY NOTHING. YOU ARE BEING ROBBED.", gameLog);
          case 9:
            addText("ROBBERY. GIVE ME CASH. NO FUNNY MONEY.", gameLog);
        }
        gameLog.newline();
        await getKey();
        if (locations[curSite].highsecurity != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(11, 1);
          addText("The bank teller reads the note, ", gameLog);
          switch (rng.draw(5)) {
            case 0:
              addText("gestures, ", gameLog);
            case 1:
              addText("signals, ", gameLog);
            case 2:
              addText("shouts, ", gameLog);
            case 3:
              addText("screams, ", gameLog);
            case 4:
              addText("gives a warning, ", gameLog);
          }
          move(12, 1);
          addText(
            "and dives for cover as the guards move in on the squad!",
            gameLog,
          );
          gameLog.newline();
          await getKey();
          siteAlarm = 1;
          criminalize(a, LAWFLAG_BANKROBBERY);
          siteStory!.crime.add(CRIME_BANKTELLERROBBERY);
          siteCrime += 30;
          await makeCreature(encounters[0], CREATURE_MERC);
          await makeCreature(encounters[1], CREATURE_MERC);
          await makeCreature(encounters[2], CREATURE_MERC);
          await makeCreature(encounters[3], CREATURE_MERC);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(11, 1);
          addText("The bank teller reads the note, ", gameLog);
          switch (rng.draw(5)) {
            case 0:
              addText("nods calmly, ", gameLog);
            case 1:
              addText("looks startled, ", gameLog);
            case 2:
              addText("bites her lip, ", gameLog);
            case 3:
              addText("grimaces, ", gameLog);
            case 4:
              addText("frowns, ", gameLog);
          }
          move(12, 1);
          addText(
            "and slips several bricks of cash into the squad's bag.",
            gameLog,
          );
          gameLog.newline();
          await getKey();
          criminalize(a, LAWFLAG_BANKROBBERY);
          siteStory!.crime.add(CRIME_BANKTELLERROBBERY);
          siteCrime += 30;
          siteAlarmTimer = 0;
          activeSquad!.loot.add(Money(this, 5000));
        }
        tk.cantBluff = 1;
        return 1;
      case Key.b:
        {
          clearCommandArea();
          clearMessageArea(true);
          clearMapArea(true, true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          Creature? armedLiberal;
          for (int i = 0; i < 6; i++) {
            if (activeSquad!.squad[i] != null &&
                activeSquad!.squad[i]!.getWeapon().isThreatening()) {
              armedLiberal = activeSquad!.squad[i];
              break;
            }
          }
          if (armedLiberal != null) {
            move(9, 1);
            addText(armedLiberal.name, gameLog);
            addText(" brandishes the ", gameLog);
            addText(armedLiberal.getWeapon().getShortname(0), gameLog);
            addText(".", gameLog);
            gameLog.newline();
            await getKey();
            clearMessageArea(true);
          }
          move(10, 1);
          addText(a.name, gameLog);
          addText(" says, ", gameLog);
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(11, 1);
          addText("\"", gameLog);
          addText(slogan, gameLog);
          gameLog.record(" ");
          move(12, 1);
          addText("OPEN THE VAULT, NOW!\"", gameLog);
          gameLog.newline();
          await getKey();
          final roll = a.skillRoll(SKILL_PERSUASION);
          int difficulty = DIFFICULTY_VERYEASY;
          if (armedLiberal == null) {
            difficulty += 12;
          }
          if (locations[curSite].highsecurity > 0) {
            difficulty += 12;
          }
          clearCommandArea();
          clearMessageArea(true);
          clearMapArea(true, true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          if (roll < difficulty) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(9, 1);
            addText("The bank teller and dives for cover as ", gameLog);
            move(10, 1);
            addText("guards move in on the squad!", gameLog);
            gameLog.newline();
            await getKey();
            siteAlarm = 1;
            siteAlienate = 2;
            criminalizeParty(LAWFLAG_BANKROBBERY);
            siteStory!.crime.add(CRIME_BANKSTICKUP);
            siteCrime += 50;
            int guard = CREATURE_SECURITYGUARD;
            if (locations[curSite].highsecurity > 0) {
              guard = CREATURE_MERC;
            }
            await makeCreature(encounters[0], guard);
            await makeCreature(encounters[1], guard);
            await makeCreature(encounters[2], guard);
            await makeCreature(encounters[3], guard);
            await makeCreature(encounters[4], guard);
            await makeCreature(encounters[5], guard);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(9, 1);
            addText("The bank employees hesitantly cooperate!", gameLog);
            gameLog.newline();
            await getKey();
            move(10, 1);
            addText("The vault is open!", gameLog);
            gameLog.newline();
            await getKey();
            criminalizeParty(LAWFLAG_BANKROBBERY);
            siteStory!.crime.add(CRIME_BANKSTICKUP);
            siteCrime += 50;
            siteAlarm = 1;
            siteAlienate = 2;
            for (int x = 0; x < MAPX; x++) {
              for (int y = 0; y < MAPY; y++) {
                for (int z = 0; z < MAPZ; z++) {
                  levelMap[x][y][z].flag &= ~SITEBLOCK_LOCKED;
                  if (levelMap[x][y][z].flag & SITEBLOCK_METAL != 0) {
                    levelMap[x][y][z].flag &= ~SITEBLOCK_DOOR;
                  }
                  if (levelMap[x][y][z].special == SPECIAL_BANK_VAULT) {
                    levelMap[x][y][z].special = SPECIAL_NONE;
                  }
                }
              }
            }
            encounters[0].exists = false;
          }
        }
        continue fallThrough0To2;
      fallThrough0To2:
      case Key.c:
      default:
        return 0;
    }
  }

  Future<int> talkToGeneric(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name);
    addText(" talks to ");
    switch (tk.align) {
      case ALIGN_CONSERVATIVE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      case ALIGN_LIBERAL:
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      case ALIGN_MODERATE:
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    }
    addText(tk.name);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addAge(tk);
    addText(":");
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(11, 1);
      addText("A - Strike up a conversation about politics");
      markChoice(11, 1, 43, Key.a);
      if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
        addText(" while naked");
      }
      addText(".");
      move(12, 1);
      if (tk.canDate(a)) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      addText("B - Drop a pickup line");
      if (tk.canDate(a)) {
        markChoice(12, 1, 22, Key.b);
      }
      if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
        addText(" while naked");
      }
      addText(".");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(13, 1);
      addText("C - On second thought, don't say anything");
      markChoice(13, 1, 41, Key.c);
      if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
        addText(" while naked");
      }
      addText(".");
      if (tk.type == CREATURE_LANDLORD && locations[curSite].renting == -1) {
        move(14, 1);
        addText("D - Rent a room");
        markChoice(14, 1, 15, Key.d);
        if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
          addText(" while naked");
        }
        addText(".");
      } else if (tk.type == CREATURE_LANDLORD &&
          locations[curSite].renting > 0) {
        move(14, 1);
        addText("D - Stop renting a room");
        markChoice(14, 1, 23, Key.d);
        if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
          addText(" while naked");
        }
        addText(".");
      } else if (tk.type == CREATURE_GANGMEMBER || tk.type == CREATURE_MERC) {
        move(14, 1);
        addText("D - Buy weapons");
        markChoice(14, 1, 15, Key.d);
        if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
          addText(" while naked");
        }
        addText(".");
      } else if (tk.type == CREATURE_BANK_TELLER) {
        move(14, 1);
        addText("D - Rob the bank");
        markChoice(14, 1, 16, Key.d);
        if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
          addText(" while naked");
        }
        addText(".");
      }

      final c = await getKey();
      switch (c) {
        case Key.a:
          return await wannaHearSomethingDisturbing(a, tk);
        case Key.b:
          if (!tk.canDate(a)) {
            break;
          }
          return await doYouComeHereOften(a, tk);
        case Key.c:
          return 0;
        case Key.d:
          if (tk.type == CREATURE_LANDLORD &&
              locations[curSite].renting == -1) {
            return await heyIWantToRentARoom(a, tk);
          } else if (tk.type == CREATURE_LANDLORD &&
              locations[curSite].renting > 0) {
            return await heyIWantToCancelMyRoom(a, tk);
          } else if (tk.type == CREATURE_GANGMEMBER ||
              tk.type == CREATURE_MERC) {
            return await heyINeedAGun(a, tk);
          } else if (tk.type == CREATURE_BANK_TELLER) {
            return await talkToBankTeller(a, tk);
          }
      }
    }
  }

  Future<int> heyIWantToCancelMyRoom(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" says, ", gameLog);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(10, 1);
    addText("\"I'd like cancel my room.\"", gameLog);
    gameLog.newline();
    await getKey();
    if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      addText("\"Put some clothes on before I call the cops.\"", gameLog);
      gameLog.newline();
      await getKey();
      return 1;
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(12, 1);
    addText(tk.name, gameLog);
    addText(" responds, ", gameLog);
    setColor(COLOR_CYAN, COLOR_BLACK, true, false);
    move(13, 1);
    addText("\"Alright. Please clear out your room.\"", gameLog);
    gameLog.newline();
    await getKey();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(15, 1);
    addText(
      "<Your possessions at this location have been moved to the shelter.>",
      gameLog,
    );
    gameLog.newline();
    await getKey();
    locations[curSite].renting = RENTING_NOCONTROL;
    // MOVE ALL ITEMS AND SQUAD MEMBERS
    final hs = findHomelessShelter(curSite);
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].location == curSite) {
        pool[p].location = hs;
      }
      if (pool[p].base == curSite) {
        pool[p].base = hs;
      }
    }
    locations[hs].getloot(locations[curSite].loot);
    locations[curSite].compoundWalls = 0;
    locations[curSite].compoundStores = 0;
    locations[curSite].frontBusiness = -1;
    return 1;
  }

  Future<int> heyIWantToRentARoom(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" says, ", gameLog);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(10, 1);
    addText("\"I'd like to rent a room.\"", gameLog);
    gameLog.newline();
    await getKey();
    if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      addText("\"Put some clothes on before I call the cops.\"", gameLog);
      gameLog.newline();
      await getKey();
      return 1;
    }
    int rent = 0;
    switch (locations[curSite].type) {
      case SITE_RESIDENTIAL_APARTMENT:
        rent = 650;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        rent = 1500;
      default:
        rent = 200;
    }
    rent = rules.scale(CampaignRule.rentPercent, rent);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(12, 1);
    addText(tk.name, gameLog);
    addText(" responds, ", gameLog);
    setColor(COLOR_CYAN, COLOR_BLACK, true, false);
    move(13, 1);
    addText("\"It'll be \$", gameLog);
    addText(rent, gameLog);
    addText(" a month.", gameLog);
    gameLog.newline();
    move(14, 1);
    addText("I'll need \$", gameLog);
    addText(rent, gameLog);
    addText(" now as a security deposit.\"", gameLog);
    gameLog.newline();
    await getKey();
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    while (true) {
      int c = Key.a;
      if (ledger.getFunds() < rent) {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(11, 1);
      addText("A - Accept.");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(12, 1);
      addText("B - Decline.");
      move(13, 1);
      addText("C - Threaten the landlord.");
      c = await getKey();
      switch (c) {
        case Key.a:
          if (ledger.getFunds() < rent) {
            break;
          }
          clearCommandArea();
          clearMessageArea(true);
          clearMapArea(true, true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(9, 1);
          addText(a.name, gameLog);
          addText(" says, ", gameLog);
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(10, 1);
          addText("\"I'll take it.\"", gameLog);
          gameLog.newline();
          await getKey();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(12, 1);
          addText(tk.name, gameLog);
          addText(" responds, ", gameLog);
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(13, 1);
          addText("\"Rent is due by the third of every month.", gameLog);
          gameLog.newline();
          move(14, 1);
          addText("We'll start next month.\"", gameLog);
          gameLog.newline();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText(" <turns away>");
          await getKey();
          ledger.subtractFunds(rent, EXPENSE_RENT);
          locations[curSite].renting = rent;
          locations[curSite].newrental = 1;
          baseSquad(activeSquad, curSite);
          return 1;
        case Key.b:
          clearCommandArea();
          clearMessageArea(true);
          clearMapArea(true, true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(9, 1);
          addText(a.name, gameLog);
          addText(" says, ", gameLog);
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(10, 1);
          addText("\"Whoa, I was looking for something cheaper.\"", gameLog);
          gameLog.newline();
          await getKey();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(12, 1);
          addText(tk.name, gameLog);
          addText(" responds, ", gameLog);
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          move(13, 1);
          addText("\"Not my problem...\"", gameLog);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText(" <turns away>", gameLog);
          gameLog.newline();
          await getKey();
          return 1;
        case Key.c:
          clearCommandArea();
          clearMessageArea(true);
          clearMapArea(true, true);
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          Creature? armedLiberal;
          for (int i = 0; i < 6; i++) {
            if (activeSquad!.squad[i] != null &&
                activeSquad!.squad[i]!.getWeapon().isThreatening()) {
              armedLiberal = activeSquad!.squad[i];
              break;
            }
          }
          if (armedLiberal != null) {
            move(9, 1);
            addText(armedLiberal.name, gameLog);
            addText(" brandishes the ", gameLog);
            addText(armedLiberal.getWeapon().getShortname(0), gameLog);
            addText(".", gameLog);
            gameLog.newline();
            await getKey();
            clearMessageArea(true);
          }
          move(9, 1);
          addText(a.name, gameLog);
          addText(" says, ", gameLog);
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(10, 1);
          addText("\"What's the price for the Liberal Crime Squad?\"", gameLog);
          gameLog.newline();
          await getKey();
          final roll = a.skillRoll(SKILL_PERSUASION);
          int difficulty = DIFFICULTY_FORMIDABLE;
          if (lcsCherryBusted == 0) {
            difficulty += 6;
          }
          if (armedLiberal == null) {
            difficulty += 6;
          }
          if (roll < difficulty - 1) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(12, 1);
            addText(tk.name, gameLog);
            addText(" responds, ", gameLog);
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            move(13, 1);
            addText("\"I think you'd better leave.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <crosses arms>", gameLog);
            gameLog.newline();
            await getKey();
            tk.cantBluff = 1;
            return 1;
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(12, 1);
            addText(tk.name, gameLog);
            addText(" responds, ", gameLog);
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            move(13, 1);
            addText("\"Jesus... it's yours...\"", gameLog);
            gameLog.newline();
            await getKey();
            int rent = 0;
            // Either he calls the cops...
            if (roll < difficulty) {
              for (int i = 0; i < 6; i++) {
                if (activeSquad!.squad[i] != null) {
                  criminalize(activeSquad!.squad[i]!, LAWFLAG_EXTORTION);
                }
              }
              locations[curSite].siege.timeuntillocated = 2;
              rent = 10000000;
            } else {
              rent = 0;
            }
            locations[curSite].renting = rent;
            locations[curSite].newrental = 1;
            baseSquad(activeSquad, curSite);
            return 1;
          }
      }
    }
  }

  Future<int> heyINeedAGun(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" says, ", gameLog);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(10, 1);
    addText("\"Hey, I need a gun.\"", gameLog);
    gameLog.newline();
    await getKey();
    if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      addText("\"Jesus...\"", gameLog);
      gameLog.newline();
      await getKey();
      return 1;
    }
    if (a.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM" ||
        a.getArmor().getItemtypename() == "ARMOR_POLICEARMOR" ||
        a.getArmor().getItemtypename() == "ARMOR_SWATARMOR" ||
        laws[LAW_POLICEBEHAVIOR] == -2 &&
            laws[LAW_DEATHPENALTY] == -2 &&
            a.getArmor().getItemtypename() == "ARMOR_DEATHSQUADUNIFORM" ||
        laws[LAW_POLICEBEHAVIOR] == -2 &&
            laws[LAW_DEATHPENALTY] == -2 &&
            a.getArmor().getItemtypename() == "ARMOR_DEATHSQUADBODYARMOR") {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      addText("\"I don't sell guns, officer.\"", gameLog);
      gameLog.newline();
      await getKey();
      return 1;
    }
    if (siteAlarm != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      addText("\"We can talk when things are calm.\"", gameLog);
      gameLog.newline();
      await getKey();
      return 1;
    }
    switch (locations[curSite].type) {
      case SITE_OUTDOOR_BUNKER:
      case SITE_BUSINESS_CRACKHOUSE:
      case SITE_BUSINESS_BARANDGRILL:
      case SITE_BUSINESS_ARMSDEALER:
      case SITE_RESIDENTIAL_TENEMENT:
      case SITE_RESIDENTIAL_BOMBSHELTER:
      case SITE_RESIDENTIAL_SHELTER:
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(12, 1);
        addText(tk.name, gameLog);
        addText(" responds, ", gameLog);
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        move(13, 1);
        addText("\"What exactly do you need?\"", gameLog);
        gameLog.newline();
        await getKey();
        final customers = activeSquad!;
        final buyer = customers.squad.indexOf(a);
        if (buyer >= 0) {
          final dealer = Shop(this, readText("art/armsdealer.xml"));
          await dealer.choose(customers, Value<int>(buyer));
        }
        return 1;
      default:
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(12, 1);
        addText(tk.name, gameLog);
        addText(" responds, ", gameLog);
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        move(13, 1);
        addText("\"Uhhh... not a good place for this.\"", gameLog);
        gameLog.newline();
        await getKey();
        return 1;
    }
  }

  Future<int> wannaHearSomethingDisturbing(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" says, ", gameLog);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(10, 1);
    addText("\"Do you want to hear something disturbing?\"", gameLog);
    gameLog.newline();
    await acknowledge();
    bool interested = tk.talkreceptive();
    if (!interested && a.skillCheck(SKILL_PERSUASION, DIFFICULTY_AVERAGE)) {
      interested = true;
    }
    // Fix in Terra Vitae mod of general problem: unique, location-specific people will disappear if they accept an invitation and don't reappear, possibly making the game unwinnable.
    if (tk.type == CREATURE_POLITICIAN ||
        tk.type == CREATURE_CORPORATE_CEO ||
        tk.type == CREATURE_MAFIA_DON ||
        tk.type == CREATURE_TERRAVITAE_LEADER ||
        tk.type == CREATURE_SUPERVILLAIN) {
      interested = false;
    }
    if (tk.animalGloss == ANIMALGLOSS_ANIMAL && tk.align != ALIGN_LIBERAL ||
        tk.animalGloss == ANIMALGLOSS_TANK) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      switch (tk.type) {
        case CREATURE_TANK:
          addText(" rumbles disinterestedly.", gameLog);
        case CREATURE_GUARDDOG:
          addText(" barks.", gameLog);
        default:
          addText(" doesn't understand.", gameLog);
      }
      gameLog.newline();
      await acknowledge("${tk.name} did not understand ${a.name}.");
      return 1;
    } else if (tk.name.toString().compareTo("Prisoner") != 0 && interested) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      addText("\"What?\"", gameLog);
      gameLog.newline();
      await acknowledge();
      return await talkAboutIssues(a, tk);
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(12, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(13, 1);
      if (tk.name.toString().compareTo("Prisoner") == 0) {
        if (tk.align == ALIGN_LIBERAL) {
          addText("\"Now's not the time!\"", gameLog);
        } else {
          addText("\"Leave me alone.\"", gameLog);
        }
      } else {
        addText("\"No.\"", gameLog);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText(" <turns away>", gameLog);
      gameLog.newline();
      await acknowledge("${tk.name} declined to talk.");
      return 1;
    }
  }

  Future<int> doYouComeHereOften(Creature a, Creature tk) async {
    int y = 12;
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" says, ", gameLog);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    move(10, 1);
    int line = 0;
    if (laws[LAW_FREESPEECH] == -2) {
      line = rng.draw(3);
      switch (line) {
        case 0:
          addText("\"[What church do you go to?]\"", gameLog);
        case 1:
          addText("\"[Will you marry me?]\"", gameLog);
        case 2:
          addText("\"[Do you believe in abstinence education?]\"", gameLog);
      }
    } else {
      line = rng.draw(47);
      switch (line) {
        case 0:
          addText("\"Hey baby, you're kinda ugly.  I like that.\"", gameLog);
        case 1:
          addText("\"I lost my phone number.  Could I have yours?\"", gameLog);
        case 2:
          addText("\"Hey, you wanna go rub one off?\"", gameLog);
        case 3:
          addText(
            "\"Hot damn.  You're built like a brick shithouse, honey.\"",
            gameLog,
          );
        case 4:
          addText(
            "\"I know I've seen you on the back of a milk carton, ",
            gameLog,
          );
          move(11, 1);
          y++;
          addText("cuz you've been missing from my life.\"", gameLog);
        case 5:
          addText("\"I'm big where it counts.\"", gameLog);
        case 6:
          addText(
            "\"Daaaaaamn girl, I want to wrap your legs around my face and ",
            gameLog,
          );
          move(11, 1);
          y++;
          addText("wear you like a feed bag!\"", gameLog);
        case 7:
          addText(
            "\"Let's play squirrel.  I'll bust a nut in your hole.\"",
            gameLog,
          );
        case 8:
          addText(
            "\"You know, if I were you, I'd have sex with me.\"",
            gameLog,
          );
        case 9:
          addText("\"You don't sweat much for a fat chick.\"", gameLog);
        case 10:
          addText(
            "\"Fuck me if I'm wrong but you want to kiss me, right?\"",
            gameLog,
          );
        case 11:
          addText(
            "\"Your parents must be retarded, because you are special.\"",
            gameLog,
          );
        case 12:
          addText(
            "\"Let's play trains...  you can sit on my face and I will chew chew chew.\"",
            gameLog,
          );
        case 13:
          addText("\"Is it hot in here or is it just you?\"", gameLog);
        case 14:
          addText(
            "\"I may not be Fred Flintstone, but I can make your bed rock!\"",
            gameLog,
          );
        case 15:
          addText(
            "\"What do you say we go behind a rock and get a little boulder?\"",
            gameLog,
          );
        case 16:
          addText(
            "\"Do you have stars on your panties?  Your ass is outta this world!\"",
            gameLog,
          );
        case 17:
          addText(
            "\"Those pants would look great on the floor of my bedroom.\"",
            gameLog,
          );
        case 18:
          addText(
            "\"If I said you had a nice body, would you hold it against me?\"",
            gameLog,
          );
        case 19:
          addText(
            "\"Are you tired?  You've been running around in my thoughts all day.\"",
            gameLog,
          );
        case 20:
          addText(
            "\"If I could change the alphabet baby, I would put the U and I together!\"",
            gameLog,
          );
        case 21:
          addText("\"Your lips look sweet.  Can I taste them?\"", gameLog);
        case 22:
          addText("\"Nice shoes.  Wanna fuck?\"", gameLog);
        case 23:
          addText(
            "\"Your sexuality makes me nervous and this frustrates me.\"",
            gameLog,
          );
        case 24:
          addText("\"Are you Jamaican?  Cuz Jamaican me horny.\"", gameLog);
        case 25:
          addText(
            "\"Hey pop tart, fancy coming in my toaster of love?\"",
            gameLog,
          );
        case 26:
          addText(
            "\"Wanna play army?  You lie down and I'll blow you away.\"",
            gameLog,
          );
        case 27:
          addText("\"Can I lick your forehead?\"", gameLog);
        case 28:
          addText(
            "\"I have a genital rash.  Will you rub this ointment on me?\"",
            gameLog,
          );
        case 29:
          addText("\"What's your sign?\"", gameLog);
        case 30:
          addText("\"Do you work for the post office? ", gameLog);
          move(11, 1);
          y++;
          addText(
            "Because I could have sworn you were checking out my package.\"",
            gameLog,
          );
        case 31:
          addText("\"I'm not the most attractive person in here, ", gameLog);
          move(11, 1);
          y++;
          addText("but I'm the only one talking to you.\"", gameLog);
        case 32:
          addText(
            "\"Hi.  I suffer from amnesia.  Do I come here often?\"",
            gameLog,
          );
        case 33:
          addText(
            "\"I'm new in town.  Could you give me directions to your apartment?\"",
            gameLog,
          );
        case 34:
          addText("\"Stand still so I can pick you up!\"", gameLog);
        case 35:
          addText(
            "\"Your daddy must have been a baker, cuz you've got a nice set of buns.\"",
            gameLog,
          );
        case 36:
          addText(
            "\"If you were a laser, you'd be set on 'stunning'.\"",
            gameLog,
          );
        case 37:
          addText(
            "\"Is that a keg in your pants?  Cuz I'd love to tap that ass.\"",
            gameLog,
          );
        case 38:
          addText(
            "\"If I could be anything, I'd love to be your bathwater.\"",
            gameLog,
          );
        case 39:
          addText("\"Stop, drop and roll, baby.  You are on fire.\"", gameLog);
        case 40:
          addText("\"Do you want to see something swell?\"", gameLog);
        case 41:
          addText(
            "\"Excuse me.  Do you want to fuck or should I apologize?\"",
            gameLog,
          );
        case 42:
          addText("\"Say, did we go to different schools together?\"", gameLog);
        case 43:
          addText("\"You smell...  Let's go take a shower.\"", gameLog);
        case 44:
          addText("\"Roses are red, violets are blue,", gameLog);
          move(11, 1);
          y++;
          addText("All my base, are belong to you.\"", gameLog);
        case 45:
          addText("\"Did it hurt when you fell from heaven?\"", gameLog);
        case 46:
          addText(
            "\"Holy shit you're hot!  I want to have sex with you RIGHT NOW.\"",
            gameLog,
          );
      }
    }
    gameLog.newline();
    await acknowledge();
    bool succeeded = false;
    int difficulty = DIFFICULTY_HARD;
    if (tk.type == CREATURE_CORPORATE_CEO ||
        tk.type == CREATURE_TERRAVITAE_LEADER) {
      difficulty = DIFFICULTY_HEROIC;
    }
    if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
      difficulty -= 4;
    } else if (a.getArmor().getItemtypename() == "ARMOR_SWIM") {
      difficulty -= 2;
    }
    // Terra Vitae: And age (easier to seduce if you're younger)
    if (a.age > tk.age) {
      difficulty += (a.age - tk.age) ~/ 5;
    } else {
      difficulty += (tk.age - a.age) ~/ 10;
    }
    difficulty--;
    if (difficulty > 18) {
      difficulty = 18;
    }
    if (a.skillCheck(SKILL_SEDUCTION, difficulty)) {
      succeeded = true;
    }
    if (tk.animalGloss == ANIMALGLOSS_ANIMAL &&
            laws[LAW_ANIMALRESEARCH] != 2 &&
            a.animalGloss != ANIMALGLOSS_ANIMAL ||
        tk.animalGloss == ANIMALGLOSS_TANK) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(y++, 1);
      addText(tk.name, gameLog);
      switch (tk.type) {
        case CREATURE_TANK:
          addText(" shakes its turret a firm 'no'.", gameLog);
        case CREATURE_GUARDDOG:
          addText(" says, ", gameLog);
          move(y, 1);
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(3)) {
            case 0:
              addText("\"No! Wrong! I'm a dog!! Jesus.\"", gameLog);
            case 1:
              addText("\"What?! Ugh, I'm going to toss my kibble.\"", gameLog);
            case 2:
              addText("\"Okay, you need to stop petting me now.\"", gameLog);
          }
          tk.align = ALIGN_CONSERVATIVE;
          tk.cantBluff = 1;
        case CREATURE_GENETIC:
          addText(" says, ", gameLog);
          move(y, 1);
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          switch (rng.draw(8)) {
            case 0:
              addText("\"Foolish human!\"", gameLog);
            case 1:
              addText("\"Never thought I'd hear that...\"", gameLog);
            case 2:
              addText("\"STRANGER DANGER.\"", gameLog);
            case 3:
              addText("\"I am not laughing, mortal!\"", gameLog);
            case 4:
              addText("\"Gag!\"", gameLog);
            case 5:
              addText(
                "\"You would make jokes with the likes of me?!\"",
                gameLog,
              );
            case 6:
              addText("\"I am above such mortal sins!\"", gameLog);
            case 7:
              addText("\"You foul, disgusting human...!\"", gameLog);
          }
          tk.align = ALIGN_CONSERVATIVE;
          tk.cantBluff = 1;
        default:
          addText(" doesn't quite pick up on the subtext.", gameLog);
      }
      gameLog.newline();
      await acknowledge("${tk.name} declined a date with ${a.name}.");
      return 1;
    }
    a.train(SKILL_SEDUCTION, rng.draw(5) + 2, 99);
    if ((a.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM" ||
            a.getArmor().getItemtypename() == "ARMOR_POLICEARMOR" ||
            a.getArmor().getItemtypename() == "ARMOR_SWATARMOR" ||
            laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                a.getArmor().getItemtypename() == "ARMOR_DEATHSQUADUNIFORM" ||
            laws[LAW_POLICEBEHAVIOR] == -2 &&
                laws[LAW_DEATHPENALTY] == -2 &&
                a.getArmor().getItemtypename() ==
                    "ARMOR_DEATHSQUADBODYARMOR") &&
        tk.type == CREATURE_PROSTITUTE) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(y++, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      move(y++, 1);
      addText("\"Dirty. You know that's illegal, officer.\"", gameLog);
      gameLog.newline();
      await acknowledge("${tk.name} declined a date with ${a.name}.");
      tk.cantBluff = 1;
    } else if (succeeded) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(y++, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(y++, 1);
      if (laws[LAW_FREESPEECH] == -2) {
        switch (line) {
          case 0:
            addText("\"[I go to your church.]\"", gameLog);
          case 1:
            addText("\"[Yes.]\"", gameLog);
          case 2:
            addText("\"[Yes.  Yes, I do.]\"", gameLog);
        }
      } else {
        switch (line) {
          case 0:
            addText(
              "\"You're not so cute yourself.  Wanna get a room?\"",
              gameLog,
            );
          case 1:
            addText("\"How sweet!  You can call me tonight...\"", gameLog);
          case 2:
            addText("\"You bet, baby.\"", gameLog);
          case 3:
            addText(
              "\"He he, I'll let that one slide.  Besides, I like country folk...\"",
              gameLog,
            );
          case 4:
            addText("\"That's sick.  I can do sick tonight.\"", gameLog);
          case 5:
            addText("\"Oooo, let me see!\"", gameLog);
          case 6:
            addText(
              "\"Wow, looks like I'm going to have to reward creativity tonight!\"",
              gameLog,
            );
          case 7:
            addText(
              "\"Winter's coming.  You'd better bust more than one.\"",
              gameLog,
            );
          case 8:
            addText("\"But you're not, so the pleasure's all mine.\"", gameLog);
          case 9:
            addText("\"Just wait until tonight, baby.\"", gameLog);
          case 10:
            addText("\"You're wrong.\"", gameLog);
          case 11:
            addText("\"I can drool on you if you like it that way.\"", gameLog);
          case 12:
            addText("\"Oooo, all aboard baby!\"", gameLog);
          case 13:
            addText("\"Not as hot as we'll be tonight you slut.\"", gameLog);
          case 14:
            addText("\"Goober.  You wanna hook up tonight?\"", gameLog);
          case 15:
            addText("\"Oooo, we should get stoned too!  He he.\"", gameLog);
          case 16:
            addText(
              "\"You'll have to whip out your rocket to get some.  Let's do it.\"",
              gameLog,
            );
          case 17:
            addText("\"So would my underwear.\"", gameLog);
          case 18:
            addText("\"Yeah, and you're going to repay me tonight.\"", gameLog);
          case 19:
            addText(
              "\"Then stop *thinking* about it and come over tonight.\"",
              gameLog,
            );
          case 20:
            addText(
              "\"As long as you put a condom between them, I'm all for it.\"",
              gameLog,
            );
          case 21:
            addText("\"Sure, but you can't use your mouth.\"", gameLog);
          case 22:
            addText(
              "\"I hope you don't have a foot fetish, but I'm game.\"",
              gameLog,
            );
          case 23:
            addText("\"My sex could do even more.\"", gameLog);
          case 24:
            addText(
              "\"Let me invite you to visit my island paradise.  Tonight.\"",
              gameLog,
            );
          case 25:
            addText(
              "\"Oh, man...  just don't tell anybody I'm seeing you.\"",
              gameLog,
            );
          case 26:
            addText(
              "\"I hope we're shooting blanks, soldier.  I'm out of condoms.\"",
              gameLog,
            );
          case 27:
            addText("\"You can lick all my decals off, baby.\"", gameLog);
          case 28:
            addText("\"Only if I'm not allowed to use my hands.\"", gameLog);
          case 29:
            addText("\"The one that says 'Open All Night'.\"", gameLog);
          case 30:
            addText(
              "\"It looks like a letter bomb to me.  Let me blow it up.\"",
              gameLog,
            );
          case 31:
            addText(
              "\"Hey, I could do better.  But I'm feeling cheap tonight.\"",
              gameLog,
            );
          case 32:
            addText(
              "\"Yeah.  I hope you remember the lube this time.\"",
              gameLog,
            );
          case 33:
            addText(
              "\"But if we use a hotel, you won't get shot by an angry spouse tonight.\"",
              gameLog,
            );
          case 34:
            addText(
              "\"I think you'll appreciate the way I move after tonight.\"",
              gameLog,
            );
          case 35:
            addText("\"They make a yummy bedtime snack.\"", gameLog);
          case 36:
            addText(
              "\"Oh..  oh, God.  I can't believe I'm going to date a Trekkie.\"",
              gameLog,
            );
          case 37:
            addText(
              "\"Oh, it isn't safe for you to drive like that.  You'd better stay the night.\"",
              gameLog,
            );
          case 38:
            addText(
              "\"Come over tonight and I can show you what it's like.\"",
              gameLog,
            );
          case 39:
            addText(
              "\"I'll stop, drop and roll if you do it with me.\"",
              gameLog,
            );
          case 40:
            addText("\"I'd rather feel something swell.\"", gameLog);
          case 41:
            addText(
              "\"You can apologize later if it isn't any good.\"",
              gameLog,
            );
          case 42:
            addText(
              "\"Yeah, and we tonight can try different positions together.\"",
              gameLog,
            );
          case 43:
            addText("\"Don't you like it dirty?\"", gameLog);
          case 44:
            addText(
              "\"It's you!!  Somebody set up us the bomb.  Move 'Zig'.  For great justice.\"",
              gameLog,
            );
          case 45:
            addText(
              "\"Actually I'm a succubus from hell, and you're my next victim.\"",
              gameLog,
            );
          case 46:
            addText(
              "\"Can you wait a couple hours?  I got 6 other people to fuck first.\"",
              gameLog,
            );
        }
      }
      gameLog.newline();
      await acknowledge();
      move(++y, 1);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(y++, 1);
      addText(a.name, gameLog);
      addText(" and ", gameLog);
      addText(tk.name, gameLog);
      addText(" make plans for tonight", gameLog);
      if (tk.name.toString().compareTo("Prisoner") == 0) {
        addText(", and ", gameLog);
        move(y++, 1);
        addText(tk.name, gameLog);
        addText(" breaks for the exit", gameLog);
        criminalize(tk, LAWFLAG_ESCAPED);
      }
      addText(".  ", gameLog);
      gameLog.newline();
      await acknowledge("${a.name} arranged a date with ${tk.name}.");
      DatingSession? newd;
      for (int d = 0; d < dates.length; d++) {
        if (dates[d].macId == a.id) {
          newd = dates[d];
          break;
        }
      }
      if (newd == null) {
        newd = DatingSession();
        newd.macId = a.id;
        newd.city = locations[a.location == -1 ? curSite : a.location].city;
        dates.add(newd);
      }
      final newcr = Creature(this);
      newcr.copyFrom(tk);
      newcr.nameCreature();
      newcr.location = a.location;
      newcr.base = a.base;
      newd.date.add(newcr);
      deleteEncounter(encounters.indexOf(tk), 0);
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(y++, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      move(y++, 1);
      if (tk.type == CREATURE_CORPORATE_CEO) {
        if (a.genderLiberal != GENDER_MALE) {
          addText("\"I'm a happily married man, sweetie.\"", gameLog);
        } else {
          addText("\"This ain't Brokeback Mountain, son.\"", gameLog);
        }
      } else if (tk.type == CREATURE_TERRAVITAE_LEADER) {
        if (a.genderConservative != tk.genderConservative) {
          if (tk.genderConservative == GENDER_MALE) {
            addText("\"I'm a happily married man, sweetie.\"", gameLog);
          } else {
            addText("\"I'm a happily married woman, sweetie.\"", gameLog);
          }
        } else {
          addText("\"I'm... heterosexual.\"", gameLog);
        }
      } else if (laws[LAW_FREESPEECH] == -2) {
        switch (line) {
          case 0:
            addText("\"I find your lack of faith disturbing.\"", gameLog);
          case 1:
            addText("\"No.  I am your father.\"", gameLog);
          case 2:
            addText("\"Don't count on it, slimeball!\"", gameLog);
        }
      } else {
        switch (line) {
          case 0:
            addText("\"You're such an asshole!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <pouts>", gameLog);
          case 1:
            addText("\"Sure, here ya go...\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <writes wrong number>", gameLog);
          case 2:
            addText("\"I'm.. uh.. waiting for someone.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <turns away>", gameLog);
          case 3:
            addText("\"Go use a real bathroom, ya hick.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <points towards bathroom>", gameLog);
          case 4:
            addText("\"That was a very traumatic incident.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <cries>", gameLog);
          case 5:
            addText("\"You're big everywhere, fatass.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <laughs>", gameLog);
          case 6:
            addText("\"You're disgusting.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <turns away>", gameLog);
          case 7:
            addText("\"You fuck squirrels?\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <looks dumbfounded>", gameLog);
          case 8:
            addText(
              "\"So what you're saying is you masturbate a lot.\"",
              gameLog,
            );
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <wags finger>", gameLog);
          case 9:
            addText("\"You're a pig.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <turns away>", gameLog);
          case 10:
            addText("\"Nice try, but no.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <sticks out tongue>", gameLog);
          case 11:
            addText("\"Are you serious?\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <turns away>", gameLog);
          case 12:
            addText("\"You look like a biter.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <flinches>", gameLog);
          case 13:
            addText("\"I'm way outta your league, scumbag.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <grabs pepper spray>", gameLog);
          case 14:
            addText("\"You still watch cartoons?\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <laughs>", gameLog);
          case 15:
            addText("\"I hate puns!  You suck at comedy.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <frowns>", gameLog);
          case 16:
            addText("\"Yes, I'm an alien, you inferior Earth scum.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <reaches for ray gun>", gameLog);
          case 17:
            addText("\"Not after I do this.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <shits pants>", gameLog);
          case 18:
            addText("\"Yes, I can't stand liars.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <crosses flabby arms>", gameLog);
          case 19:
            addText("\"I don't remember doing that.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <looks confused>", gameLog);
          case 20:
            addText("\"We got a kindergarten dropout over here!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <points and laughs>", gameLog);
          case 21:
            addText(
              "\"No, I don't want to infect anyone else with herpes.\"",
              gameLog,
            );
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <sighs>", gameLog);
          case 22:
            addText("\"Stop staring at my feet, you freak!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <kicks you>", gameLog);
          case 23:
            addText("\"You're such a loser.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <makes L sign on forehead>", gameLog);
          case 24:
            addText(
              "\"I'm about to put a voodoo curse on yo ass...\"",
              gameLog,
            );
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <starts chanting>", gameLog);
          case 25:
            addText("\"I don't approve of your hi-carb diet.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <starts ranting about nutrition>", gameLog);
          case 26:
            addText(
              "\"Go back home to play with your G.I. Joe dolls.\"",
              gameLog,
            );
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <scoffs>", gameLog);
          case 27:
            addText("\"No, and stop acting like a lost puppy.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <hisses like a cat>", gameLog);
          case 28:
            addText("\"Jesus...\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <turns away>", gameLog);
          case 29:
            addText(
              "\"I don't believe in astrology, you ignoramus.\"",
              gameLog,
            );
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <blinds you with science>", gameLog);
          case 30:
            addText("\"Yes, and it's practically microscopic.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <puts 2 fingers really close together>", gameLog);
          case 31:
            addText(
              "\"My spouse will be here soon to straighten things out.\"",
              gameLog,
            );
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <looks for spouse>", gameLog);
          case 32:
            addText("\"You're not my type.  I like sane people.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <turns away>", gameLog);
          case 33:
            addText("\"Yes, here you go...\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <writes fake directions>", gameLog);
          case 34:
            addText("\"Gotta go!  Bye!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <squirms away>", gameLog);
          case 35:
            addText("\"I don't do anal.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <puts hands over butt>", gameLog);
          case 36:
            addText("\"Hey, look, a UFO!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <ducks away>", gameLog);
          case 37:
            addText("\"Go home, you're drunk.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <gestures away>", gameLog);
          case 38:
            addText("\"At least then you'd be liquidated.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <stares intently>", gameLog);
          case 39:
            addText("\"Laaaame.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <looks bored>", gameLog);
          case 40:
            addText("\"Eew, no, gross.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <vomits on you>", gameLog);
          case 41:
            addText("\"Too late for apologies!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <slaps you>", gameLog);
          case 42:
            addText("\"What an idiot!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <laughs>", gameLog);
          case 43:
            addText("\"Nothing works, I can't help it.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <starts crying>", gameLog);
          case 44:
            addText("\"Hahahahaha!\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <shakes head>", gameLog);
          case 45:
            addText("\"Yes, now go away.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <points to exit>", gameLog);
          case 46:
            addText("\"Touch me and you'll regret it.\"", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(" <crosses arms>", gameLog);
        }
      }
      gameLog.newline();
      await acknowledge("${tk.name} declined a date with ${a.name}.");
      tk.cantBluff = 1;
    }
    // Terra Vitae: what happens if you do this to someone at the altar?
    if (levelMap[locx][locy][locz].special == SPECIAL_CHURCH_ALTAR &&
        (tk.type == CREATURE_BRIDE || tk.type == CREATURE_GROOM)) {
      // Alarm the site if what you did is publically reprehensible
      if (attitude[VIEW_SEXUALFREEDOM] + attitude[VIEW_RELIGION] < 150) {
        siteAlarm = 1;
        move(y++, 1);
        addText("The others grab weapons and turn on you!");
        await checkMurdererOffense(LAWFLAG_ADULTERY);
      }
      // Criminalize if what you did was illegal
      if (laws[LAW_SEXUALFREEDOM] < 2) {
        if (laws[LAW_SEXUALFREEDOM] < 0) {
          criminalize(a, LAWFLAG_ADULTERY);
        }
        criminalizeParty(LAWFLAG_DISTURBANCE);
        if (siteAlarm == 0) {
          siteAlarm = 1;
          move(y++, 1);
          addText("The others grab weapons and turn on you!");
        }
      }
    }
    return 1;
  }

  Future<int> talkAboutIssues(Creature a, Creature tk) async {
    final lw = rng.draw(LAWNUM);
    bool succeeded = false;
    bool youAreStupid = false;
    bool issueTooLiberal = false;
    if (!a.attributeCheck(ATTRIBUTE_INTELLIGENCE, DIFFICULTY_EASY)) {
      youAreStupid = true;
    } else if (laws[lw] == ALIGN_ELITELIBERAL && lcsCherryBusted != 0) {
      issueTooLiberal = true;
    }
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" says, ", gameLog);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    int y = 10;
    move(y++, 1);
    if (youAreStupid) {
      switch (lw) {
        case LAW_SEXUALFREEDOM:
          addText(
            "\"Conservatives make women turn to coat hangers.\"",
            gameLog,
          );
        case LAW_ANIMALRESEARCH:
          addText("\"Richard Gere put a gerbil in his butt!\"", gameLog);
        case LAW_POLICEBEHAVIOR:
          if (laws[LAW_FREESPEECH] == ALIGN_ARCHCONSERVATIVE) {
            addText(
              "\"[The police are not doing their job very well!]\"",
              gameLog,
            );
          } else {
            addText("\"The cops suck!\"", gameLog);
          }
        case LAW_PRIVACY:
          addText("\"The government, like, knows things about you.\"", gameLog);
        case LAW_DEATHPENALTY:
          addText(
            "\"They executed this one dude, and like, his head caught on fire.\"",
            gameLog,
          );
        case LAW_NUCLEARPOWER:
          addText(
            "\"Have you seen Godzilla?  Nuclear power is bad, yo.\"",
            gameLog,
          );
        case LAW_POLLUTION:
          addText(
            "\"You wanna look like the Toxic Avenger?  Oppose pollution!\"",
            gameLog,
          );
        case LAW_LABOR:
          addText("\"Bad people wanna make babies work and stuff.\"", gameLog);
        case LAW_GAY:
          addText("\"Lots of people don't like homosexuals.\"", gameLog);
        case LAW_CORPORATE:
          addText("\"The corporations are putting you down, dude.\"", gameLog);
        case LAW_FREESPEECH:
          addText(
            "\"Better watch what you say.  They've got ears everywhere.\"",
            gameLog,
          );
        case LAW_FLAGBURNING:
          addText("\"The flag is stupid.\"", gameLog);
        case LAW_TAX:
          addText("\"Rich people, like, have money, man.\"", gameLog);
        case LAW_GUNCONTROL:
          addText("\"People like, think they need lots of guns.\"", gameLog);
        case LAW_WOMEN:
          addText("\"We need more women!\"", gameLog);
        case LAW_CIVILRIGHTS:
          addText("\"Conservatives are all racists!\"", gameLog);
        case LAW_DRUGS:
          addText("\"Dude, the government won't let you do drugs.\"", gameLog);
        case LAW_IMMIGRATION:
          addText(
            "\"They're all trying to keep people out of the country.\"",
            gameLog,
          );
        case LAW_ELECTIONS:
          addText(
            "\"The politicians are just tools of the corporations!\"",
            gameLog,
          );
        case LAW_MILITARY:
          addText("\"Patriots are idiots! Give peace a chance!\"", gameLog);
        case LAW_UNITEDNATIONS:
          addText("\"America isn't the only country!\"", gameLog);
        case LAW_TORTURE:
          addText("\"Torture is bad!\"", gameLog);
        case LAW_PRISONS:
          addText("\"Prisoners don't have freedom!\"", gameLog);
        case LAW_BIODIVERSITY:
          addText("\"People kill plants and animals!\"", gameLog);
        case LAW_RELIGION:
          addText("\"All people care about is God!\"", gameLog);
        case LAW_AMERINDIANS:
          addText("\"${amerindianName(false)}s were here first!\"", gameLog);
        case LAW_SUPERHUMANS:
          addText("\"Mutants are people too!\"", gameLog);
      }
    } else if (issueTooLiberal) {
      switch (lw) {
        case LAW_SEXUALFREEDOM:
          addText("\"Conservatives don't like abortion.\"", gameLog);
        case LAW_ANIMALRESEARCH:
          addText("\"Animals are denied the right to vote.\"", gameLog);
        case LAW_POLICEBEHAVIOR:
          addText("\"The police are still out there.\"", gameLog);
        case LAW_PRIVACY:
          addText("\"The government runs intelligence agencies.\"", gameLog);
        case LAW_DEATHPENALTY:
          addText(
            "\"You can go to prison for life for serious crimes.\"",
            gameLog,
          );
        case LAW_NUCLEARPOWER:
          addText("\"Some people support legalizing nuclear power.\"", gameLog);
        case LAW_POLLUTION:
          addText("\"We're still polluting a little bit.\"", gameLog);
        case LAW_LABOR:
          addText(
            "\"Corporate bosses don't always give in to unions.\"",
            gameLog,
          );
        case LAW_GAY:
          addText("\"Not everybody likes gay people.\"", gameLog);
        case LAW_CORPORATE:
          addText("\"There are corporations.\"", gameLog);
        case LAW_FREESPEECH:
          addText("\"People get mad if you swear a lot in public.\"", gameLog);
        case LAW_FLAGBURNING:
          addText(
            "\"The flag code says you shouldn't make it into clothing.\"",
            gameLog,
          );
        case LAW_TAX:
          addText("\"There's still inequality in this country.\"", gameLog);
        case LAW_GUNCONTROL:
          addText("\"We need to repeal the second amendment.\"", gameLog);
        case LAW_WOMEN:
          addText("\"Some people are sexist.\"", gameLog);
        case LAW_CIVILRIGHTS:
          addText("\"I knew some people that were pretty racist.\"", gameLog);
        case LAW_DRUGS:
          addText("\"Drugs are expensive.\"", gameLog);
        case LAW_IMMIGRATION:
          addText("\"All the immigrants, not everybody likes them.\"", gameLog);
        case LAW_ELECTIONS:
          addText(
            "\"Some of these politicians rub me the wrong way.\"",
            gameLog,
          );
        case LAW_MILITARY:
          addText("\"We still have a military.\"", gameLog);
        case LAW_UNITEDNATIONS:
          addText("\"We're still an independent country.\"", gameLog);
        case LAW_TORTURE:
          addText("\"Some conservatives support torture.\"", gameLog);
        case LAW_PRISONS:
          addText("\"Prisons still exist.\"", gameLog);
        case LAW_BIODIVERSITY:
          addText("\"Mammoths and mastodons are still extinct.\"", gameLog);
        case LAW_RELIGION:
          addText("\"Some people believe in God.\"", gameLog);
        case LAW_AMERINDIANS:
          addText("\"White people aren't native to America.\"", gameLog);
        case LAW_SUPERHUMANS:
          addText("\"Some superhumans work for the government.\"", gameLog);
      }
    } else {
      switch (lw) {
        case LAW_SEXUALFREEDOM:
          addText(
            "\"The government is systematically trying to rob women of the right ",
            gameLog,
          );
          move(y++, 1);
          addText("to control their own destinies.\"", gameLog);
        case LAW_ANIMALRESEARCH:
          addText(
            "\"Animals are routinely subjected to inhumane treatment in labs in this",
            gameLog,
          );
          move(y++, 1);
          addText("country.\"", gameLog);
        case LAW_POLICEBEHAVIOR:
          addText(
            "\"The police regularly torture minority suspects during interrogations.\"",
            gameLog,
          );
        case LAW_PRIVACY:
          addText(
            "\"Files are being kept on innocent citizens whose only crime is to ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "speak out against a system that is trying to farm them like beasts.\"",
            gameLog,
          );
        case LAW_DEATHPENALTY:
          addText(
            "\"Over thirty innocent people have been executed over the past decade.\"",
            gameLog,
          );
        case LAW_NUCLEARPOWER:
          addText(
            "\"Radioactive waste is being stored all over the country, and it poses ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "a serious threat to many families, even in this neighborhood.\"",
            gameLog,
          );
        case LAW_POLLUTION:
          addText(
            "\"Industries that stop at nothing to become more profitable are polluting ",
            gameLog,
          );
          move(y++, 1);
          if (tk.animalGloss == ANIMALGLOSS_ANIMAL) {
            addText(
              "the environment in ways that hurt not only humans, but animals too.",
              gameLog,
            );
          } else {
            addText(
              "the environment in ways that hurt not only animals, but people too.",
              gameLog,
            );
          }
        case LAW_LABOR:
          addText(
            "\"Have you noticed how people are working more and more hours for less and ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "less money?  It's all part of a plan to keep you enslaved, man.\"",
            gameLog,
          );
        case LAW_GAY:
          addText(
            "\"Homosexuals are people like anyone else, and yet they are treated in this ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "country as if they are deviants fit only for cheap entertainment.\"",
            gameLog,
          );
        case LAW_CORPORATE:
          addText(
            "\"Corporate executives use giant corporations as a means to become parasites ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "that suck wealth out of this country and put it into their pockets.\"",
            gameLog,
          );
        case LAW_FREESPEECH:
          addText(
            "\"Protests and demonstrations are regularly and often brutally suppressed in ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "this country.  People have to watch what they write -- even what they read.\"",
            gameLog,
          );
        case LAW_FLAGBURNING:
          addText(
            "\"Burning a piece of cloth is actually stigmatized in this country. ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "You can love freedom and still hate what our government stands for.\"",
            gameLog,
          );
        case LAW_TAX:
          addText(
            "\"The tax code has been designed to perpetuate an unjust class ",
            gameLog,
          );
          move(y++, 1);
          addText("structure that is keeping you oppressed.\"", gameLog);
        case LAW_GUNCONTROL:
          addText(
            "\"We live in such a backwards country right now that people think it's ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "a right to walk around with the power to murder at any moment.\"",
            gameLog,
          );
        case LAW_WOMEN:
          addText(
            "\"Sexism is still pervasive, in subtle ways, and women make much less ",
            gameLog,
          );
          move(y++, 1);
          addText("than they deserve for their labor.\"", gameLog);
        case LAW_CIVILRIGHTS:
          addText(
            "\"Despite our progress, this society is still strangled by its continuing ",
            gameLog,
          );
          move(y++, 1);
          addText("legacy of racial discrimination and inequality.\"", gameLog);
        case LAW_DRUGS:
          addText(
            "\"The government's drug policy is a mess.  We need to stop filling ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "prisons with drug users, and only intervene when people really need help.\"",
            gameLog,
          );
        case LAW_IMMIGRATION:
          addText(
            "\"Millions of people are doing jobs most folks don't even want, and ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "saving their families from poverty, but we just try to kick them out.\"",
            gameLog,
          );
        case LAW_ELECTIONS:
          addText(
            "\"Political favors are bought and sold for campaign contributions, ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "and the voting system enforces two party dominance.\"",
            gameLog,
          );
        case LAW_MILITARY:
          addText(
            "\"Take a breath and think about the world we live in, that we're spending ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "hundreds of billions on new ways to kill people.  This has to stop!\"",
            gameLog,
          );
        case LAW_UNITEDNATIONS:
          addText(
            "\"Back when other world powers were fascist, we had to fight for freedom.",
            gameLog,
          );
          move(y++, 1);
          addText(
            "But now, there is a United Nations, yet our politicians disdain it.\"",
            gameLog,
          );
        case LAW_TORTURE:
          addText(
            "\"In the name of the war on terror, we've sacrificed our soul by letting ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "the government torture and abuse human beings on our behalf.\"",
            gameLog,
          );
        case LAW_PRISONS:
          addText(
            "\"The prison system doesn't help criminals by providing rehabilitation, so ",
            gameLog,
          );
          move(y++, 1);
          addText(
            "when they get released, they mostly become criminals again.\"",
            gameLog,
          );
        case LAW_BIODIVERSITY:
          addText(
            "\"Human beings are just one species among millions, and yet we're ",
            gameLog,
          );
          move(y, 1);
          y++;
          addText("causing countless others to become extinct.\"", gameLog);
        case LAW_RELIGION:
          addText(
            "\"Our constitution says we have freedom of religion, but apart from ",
            gameLog,
          );
          move(y, 1);
          y++;
          addText(
            "Jews and Christians, religious people are seen as potential terrorists.\"",
            gameLog,
          );
        case LAW_AMERINDIANS:
          addText(
            "\"The native peoples of this continent are being forced to give up ",
            gameLog,
          );
          move(y, 1);
          y++;
          addText(
            "their culture, their religion, sometimes more than that.\"",
            gameLog,
          );
        case LAW_SUPERHUMANS:
          addText(
            "\"People with exceptional powers or abilities are being drafted or ",
            gameLog,
          );
          move(y, 1);
          y++;
          addText(
            "otherwise forced to use their gifts for the government.\"",
            gameLog,
          );
      }
    }
    gameLog.newline();
    await acknowledge();
    int difficulty = DIFFICULTY_VERYEASY;
    if (tk.align == ALIGN_CONSERVATIVE) {
      difficulty += 7;
    }
    if (!tk.talkreceptive()) {
      difficulty += 7;
    }
    if (youAreStupid) {
      difficulty += 5;
    }
    if (issueTooLiberal) {
      difficulty += 5;
    }
    if (a.isNaked() && a.animalGloss != ANIMALGLOSS_ANIMAL) {
      difficulty += 5;
    }
    succeeded = a.skillCheck(SKILL_PERSUASION, difficulty);
    // Prisoners never accept to join you, you must liberate them instead
    if (succeeded && tk.name.toString().compareTo("Prisoner") != 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      y++;
      move(y++, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      move(y++, 1);
      if (tk.type == CREATURE_MUTANT &&
          tk.getAttribute(ATTRIBUTE_INTELLIGENCE, true) < 3) {
        addText("\"Aaaahhh...\"", gameLog);
      } else {
        switch (rng.draw(10)) {
          case 0:
            addText("\"Dear me! Is there anything we can do?\"", gameLog);
          case 1:
            addText("\"That *is* disturbing!   What can I do?\"", gameLog);
          case 2:
            addText("\"Gosh!   Is there anything I can do?\"", gameLog);
          case 3:
            addText("\"That's frightening!   What can we do?\"", gameLog);
          case 4:
            addText("\"Oh, really?\" ", gameLog);
            await acknowledge();
            move(y++, 1);
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            addText("\"Yeah, really!\"", gameLog);
          case 5:
            addText("\"Oh my Science!   We've got to do something!\"", gameLog);
          case 6:
            addText("\"Dude... that's like... totally bumming me.\"", gameLog);
          case 7:
            addText("\"Gadzooks! Something must be done!\"", gameLog);
          case 8:
            addText("\"You got anything to smoke on you?\" ", gameLog);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("*cough*", gameLog);
          case 9:
            addText("\"Lawks, I don't think we can allow that.\"", gameLog);
        }
      }
      gameLog.newline();
      await acknowledge();
      move(++y, 1);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("After more discussion, ", gameLog);
      addText(tk.name, gameLog);
      addText(" agrees to come by later tonight.", gameLog);
      gameLog.newline();
      await acknowledge(
        "${a.name} arranged a recruitment meeting with ${tk.name}.",
      );
      final newcr = Creature(this);
      newcr.copyFrom(tk);
      newcr.nameCreature();
      final newrst = Recruitment(this);
      newrst.recruit = newcr;
      newrst.recruiterId = a.id;
      recruits.add(newrst);
      deleteEncounter(encounters.indexOf(tk), 0);
      return 1;
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      y++;
      move(y++, 1);
      addText(tk.name, gameLog);
      addText(" responds, ", gameLog);
      setColor(COLOR_CYAN, COLOR_BLACK, true, false);
      if (tk.type == CREATURE_MUTANT &&
          tk.getAttribute(ATTRIBUTE_INTELLIGENCE, true) < 3) {
        move(y++, 1);
        addText("\"Ugh.  Pfft.\"", gameLog);
      } else {
        if (tk.align == ALIGN_CONSERVATIVE && youAreStupid) {
          move(y++, 1);
          if (tk.type == CREATURE_GANGUNIT) {
            addText("\"Do you want me to arrest you?\"", gameLog);
          } else if (tk.type == CREATURE_DEATHSQUAD) {
            addText(
              "\"If you don't shut up, I'm going to shoot you.\"",
              gameLog,
            );
          } else {
            switch (rng.draw(10)) {
              case 0:
                addText("\"Get away from me, you hippie.\"", gameLog);
              case 1:
                addText("\"My heart aches for humanity.\"", gameLog);
              case 2:
                addText(
                  "\"I'm sorry, but I think I'm done talking to you.\"",
                  gameLog,
                );
              case 3:
                addText("\"Do you need some help finding the exit?\"", gameLog);
              case 4:
                addText(
                  "\"People like you are the reason I'm on medication.\"",
                  gameLog,
                );
              case 5:
                addText(
                  "\"Everyone is entitled to be stupid, but you abuse the privilege.\"",
                  gameLog,
                );
              case 6:
                addText(
                  "\"I don't know what you're on, but I hope it's illegal.\"",
                  gameLog,
                );
              case 7:
                addText(
                  "\"Don't you have a parole meeting to get to?\"",
                  gameLog,
                );
              case 8:
                addText("\"Wow. Why am I talking to you again?\"", gameLog);
              case 9:
                addText("\"Were you dropped as a child?\"", gameLog);
            }
          }
        } else if (tk.align != ALIGN_LIBERAL &&
            tk.attributeCheck(ATTRIBUTE_WISDOM, DIFFICULTY_AVERAGE)) {
          move(y++, 1);
          switch (lw) {
            case LAW_SEXUALFREEDOM:
              addText(
                "\"Abortion is murder, and adultery is a sin.\"",
                gameLog,
              );
            case LAW_ANIMALRESEARCH:
              addText("\"Don't pretend animals are human.\"", gameLog);
            case LAW_POLICEBEHAVIOR:
              addText(
                "\"Only criminals have reason to fear police.\"",
                gameLog,
              );
            case LAW_PRIVACY:
              addText("\"National security is important.\"", gameLog);
            case LAW_DEATHPENALTY:
              addText("\"Some people deserve to die.\"", gameLog);
            case LAW_NUCLEARPOWER:
              addText("\"Nuclear power is clean.\"", gameLog);
            case LAW_POLLUTION:
              addText("\"It's not that bad.\"", gameLog);
            case LAW_LABOR:
              addText(
                "\"Trust the free market, it hasn't failed us yet.\"",
                gameLog,
              );
            case LAW_GAY:
              addText("\"Homosexuality is a sin.\"", gameLog);
            case LAW_CORPORATE:
              addText("\"Corporations are part of capitalism.\"", gameLog);
            case LAW_FREESPEECH:
              addText("\"Don't be offensive and you'll be fine.\"", gameLog);
            case LAW_FLAGBURNING:
              addText(
                "\"That flag is the sacred symbol of our country.\"",
                gameLog,
              );
            case LAW_TAX:
              addText("\"I want to pay lower taxes.\"", gameLog);
            case LAW_GUNCONTROL:
              addText(
                "\"Without guns, we're slaves to the Government.\"",
                gameLog,
              );
            case LAW_WOMEN:
              addText("\"Why don't you go burn a bra or something?\"", gameLog);
            case LAW_CIVILRIGHTS:
              addText(
                "\"Reverse discrimination is still discrimination.\"",
                gameLog,
              );
            case LAW_DRUGS:
              addText(
                "\"Drugs are a terrible influence on society.\"",
                gameLog,
              );
            case LAW_IMMIGRATION:
              addText(
                "\"Immigration undermines our economy and culture.\"",
                gameLog,
              );
            case LAW_ELECTIONS:
              addText(
                "\"Unregulated campaigning is a matter of free speech.\"",
                gameLog,
              );
            case LAW_MILITARY:
              addText(
                "\"The military protects us and enables our way of life.\"",
                gameLog,
              );
            case LAW_UNITEDNATIONS:
              addText(
                "\"The world at large doesn't care about is, or is jealous.\"",
                gameLog,
              );
            case LAW_TORTURE:
              addText("\"The terrorists would do worse to us.\"", gameLog);
            case LAW_PRISONS:
              addText(
                "\"Criminals deserve what they get in prison.\"",
                gameLog,
              );
            case LAW_BIODIVERSITY:
              addText("\"Other species aren't intelligent.\"", gameLog);
            case LAW_RELIGION:
              addText(
                "\"That's because you need faith to be moral.\"",
                gameLog,
              );
            case LAW_AMERINDIANS:
              addText(
                "\"${amerindianName(false)}s are a backwards people. We don't need their culture.\"",
                gameLog,
              );
            case LAW_SUPERHUMANS:
              addText(
                "\"Better that than they use their powers to commit crime.\"",
                gameLog,
              );
          }
        } else {
          move(y++, 1);
          addText("\"Whatever.\"", gameLog);
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText(" <turns away>", gameLog);
      gameLog.newline();
      await acknowledge("${tk.name} declined to meet again.");
      tk.cantBluff = 1;
      return 1;
    }
  }

  Future<int> talkInCombat(Creature a, Creature tk) async {
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(9, 1);
    addText(a.name, gameLog);
    addText(" talks to ", gameLog);
    switch (tk.align) {
      case ALIGN_CONSERVATIVE:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
      case ALIGN_LIBERAL:
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      case ALIGN_MODERATE:
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    }
    addText(tk.name, gameLog);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addText(":", gameLog);
    gameLog.newline();
    int c = 0;
    int hostages = 0;
    int weaponhostage = 0;
    bool cop = false;
    for (int i = 0; i < 6; i++) {
      if (activeSquad!.squad[i] != null &&
          activeSquad!.squad[i]!.prisoner != null &&
          activeSquad!.squad[i]!.prisoner!.alive &&
          activeSquad!.squad[i]!.prisoner!.enemy()) {
        hostages++;
        if (activeSquad!.squad[i]!.getWeapon().canThreatenHostages()) {
          weaponhostage++;
        }
      }
    }
    if (tk.type == CREATURE_COP ||
        tk.type == CREATURE_GANGUNIT ||
        tk.type == CREATURE_DEATHSQUAD ||
        tk.type == CREATURE_SWAT ||
        tk.type == CREATURE_SECURITYGUARD ||
        tk.type == CREATURE_MERC ||
        tk.type == CREATURE_SOLDIER ||
        tk.type == CREATURE_MILITARYPOLICE ||
        tk.type == CREATURE_MILITARYOFFICER ||
        tk.type == CREATURE_SEAL) {
      cop = true;
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(11, 1);
      addText("A - Intimidate");
      markChoice(11, 1, 14, Key.a);
      if (hostages == 0) {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(12, 1);
      addText("B - Threaten hostages");
      if (hostages != 0) {
        markChoice(12, 1, 21, Key.b);
      }
      if (tk.cantBluff != 2) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(13, 1);
      addText("C - Bluff");
      if (tk.cantBluff != 2) {
        markChoice(13, 1, 9, Key.c);
      }
      if (cop) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(14, 1);
      addText("D - Surrender to authorities");
      if (cop) {
        markChoice(14, 1, 28, Key.d);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);

      c = await getKey();
      if (c == Key.a) {
        break;
      }
      if (c == Key.b && hostages != 0) {
        break;
      }
      if (c == Key.c && tk.cantBluff != 2) {
        break;
      }
      if (c == Key.d && cop) {
        break;
      }
    }
    if (c == Key.a) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(a.name, gameLog);
      addText(": ", gameLog);
      move(17, 1);
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      switch (rng.draw(4)) {
        case 0:
          {
            if (slogan[0] != 34) {
              addChar(34, gameLog);
            }
            addText(slogan, gameLog);
            final last = slogan.length;
            if (last != 0 &&
                slogan[last - 1] != 34 &&
                slogan[last - 1] != 33 &&
                slogan[last - 1] != 46 &&
                slogan[last - 1] != Key.questionMark) {
              addChar(33, gameLog);
            }
            if (last != 0 && slogan[last - 1] != 34) {
              addChar(34, gameLog);
            }
            if (siteStory!.claimed == 0) {
              siteStory!.claimed = 1;
            }
            break;
          }
        case 1:
          addText("Die you Conservative dogs!", gameLog);
        case 2:
          addText("We're the Liberal Crime Squad!", gameLog);
        case 3:
          addText("Praying won't help you now!", gameLog);
      }
      await getKey();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      for (int e = 0; e < ENCMAX; e++) {
        if (encounters[e].exists &&
            encounters[e].alive &&
            encounters[e].enemy()) {
          final attack =
              rules.scale(CampaignRule.juiceSpeechPercent, a.juice) ~/ 50 +
              attitude[VIEW_LIBERALCRIMESQUAD] ~/ 10;
          final defense = encounters[e].attributeRoll(ATTRIBUTE_WISDOM);
          if (attack > defense) {
            if (encounters[e].type == CREATURE_COP ||
                encounters[e].type == CREATURE_GANGUNIT ||
                encounters[e].type == CREATURE_SWAT ||
                encounters[e].type == CREATURE_DEATHSQUAD ||
                encounters[e].type == CREATURE_SOLDIER ||
                encounters[e].type == CREATURE_HARDENED_VETERAN ||
                encounters[e].type == CREATURE_CCS_ARCHCONSERVATIVE ||
                encounters[e].type == CREATURE_AGENT ||
                encounters[e].type == CREATURE_SECRET_SERVICE) {
              if (rng.draw(3) != 0) {
                continue;
              }
            }
            clearMessageArea(true);
            move(16, 1);
            addText(encounters[e].name, gameLog);
            switch (rng.draw(6)) {
              case 0:
                addText(" chickens out!", gameLog);
              case 1:
                addText(" backs off!", gameLog);
              case 2:
                addText(" doesn't want to die!", gameLog);
              case 3:
                addText(" is out of there!", gameLog);
              case 4:
                addText(" has a family!", gameLog);
              case 5:
                addText(" is too young to die!", gameLog);
            }
            deleteEncounter(e, 0);
            addJuice(a, 2, 200);
            await getKey();
          }
        }
      }
    } else if (c == Key.b) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      addText(a.name, gameLog);
      addText(": ", gameLog);
      setColor(COLOR_GREEN, COLOR_BLACK, true, false);
      move(17, 1);
      switch (rng.draw(6)) {
        case 0:
          addText("\"Back off or the hostage dies!\"", gameLog);
        case 1:
          addText("\"Don't push the LCS!\"", gameLog);
          if (siteStory!.claimed == 0) {
            siteStory!.claimed = 1;
          }
        case 2:
          addText("\"Hostage says you better leave!\"", gameLog);
        case 3:
          addText("\"I'll do it! I'll kill this one!\"", gameLog);
        case 4:
          addText("\"You gonna tell the family you pushed me?!\"", gameLog);
        case 5:
          if (laws[LAW_FREESPEECH] == -2) {
            addText("\"Don't [play] with me!\"", gameLog);
          } else {
            addText("\"Don't fuck with me!\"", gameLog);
          }
      }
      gameLog.newline();
      siteCrime += 5;
      criminalizeParty(LAWFLAG_KIDNAPPING);
      addJuice(a, -2, -10);
      await getKey();
      bool noretreat = false;
      if (weaponhostage != 0) {
        int e = 0;
        for (e = 0; e < ENCMAX; e++) {
          if (encounters[e].exists &&
              encounters[e].alive &&
              encounters[e].enemy() &&
              encounters[e].blood > 70) {
            if ((encounters[e].type == CREATURE_DEATHSQUAD ||
                    encounters[e].type == CREATURE_SOLDIER ||
                    encounters[e].type == CREATURE_HARDENED_VETERAN ||
                    encounters[e].type == CREATURE_CCS_ARCHCONSERVATIVE ||
                    encounters[e].type == CREATURE_AGENT ||
                    encounters[e].type == CREATURE_MERC ||
                    encounters[e].type == CREATURE_COP ||
                    encounters[e].type == CREATURE_GANGUNIT ||
                    encounters[e].type == CREATURE_SWAT ||
                    encounters[e].type == CREATURE_SECRET_SERVICE) &&
                rng.draw(5) != 0) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              clearMessageArea(true);
              move(16, 1);
              addText(encounters[e].name, gameLog);
              addText(": ", gameLog);
              move(17, 1);
              if (encounters[e].align != ALIGN_CONSERVATIVE ||
                  encounters[e].type == CREATURE_SECRET_SERVICE &&
                      executive[EXEC_PRESIDENT] > ALIGN_CONSERVATIVE) {
                setColor(COLOR_GREEN, COLOR_BLACK, true, false);
                switch (rng.draw(5)) {
                  case 0:
                    addText(
                      "\"Let them go. Think about what you're doing.\"",
                      gameLog,
                    );
                  case 1:
                    addText(
                      "\"Calm down, and let's talk about this.\"",
                      gameLog,
                    );
                  case 2:
                    addText("\"Wait! We can work this out.\"", gameLog);
                  case 3:
                    addText("\"This isn't right, think about it.\"", gameLog);
                  case 4:
                    addText("\"Slow down. We can work this out.\"", gameLog);
                }
              } else {
                setColor(COLOR_RED, COLOR_BLACK, true, false);
                if ((encounters[e].type == CREATURE_DEATHSQUAD ||
                        encounters[e].type == CREATURE_AGENT ||
                        encounters[e].type == CREATURE_MERC ||
                        encounters[e].type == CREATURE_CCS_ARCHCONSERVATIVE ||
                        encounters[e].type == CREATURE_GANGUNIT) &&
                    encounters[e].align == ALIGN_CONSERVATIVE) {
                  switch (rng.draw(5)) {
                    case 0:
                      addText("\"Hahahaha...\"", gameLog);
                    case 1:
                      addText("\"You think you can scare me?\"", gameLog);
                    case 2:
                      addText(
                        "\"You're not getting out of here alive.\"",
                        gameLog,
                      );
                    case 3:
                      addText(
                        "\"What's wrong?  Need your diaper changed?\"",
                        gameLog,
                      );
                    case 4:
                      addText("\"Three... two...\"", gameLog);
                  }
                } else {
                  switch (rng.draw(5)) {
                    case 0:
                      if (hostages > 1) {
                        addText(
                          "\"Release your hostages, and nobody gets hurt.\"",
                          gameLog,
                        );
                      } else {
                        addText(
                          "\"Let the hostage go, and nobody gets hurt.\"",
                          gameLog,
                        );
                      }
                    case 1:
                      addText(
                        "\"You got about five seconds to back down.\"",
                        gameLog,
                      );
                    case 2:
                      addText("\"You want to do this the hard way?\"", gameLog);
                    case 3:
                      addText("\"Big mistake.\"", gameLog);
                    case 4:
                      addText(
                        "\"Release them, and I'll let you go.\"",
                        gameLog,
                      );
                  }
                }
              }
              gameLog.newline();
              await getKey();
              noretreat = true;
              break;
            }
          }
        }
        if (!noretreat) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          clearMessageArea(true);
          move(16, 1);
          addText("The ploy works! The Conservatives back off.", gameLog);
          gameLog.newline();
          for (int i = ENCMAX - 1; i >= 0; i--) {
            if (encounters[i].exists &&
                encounters[i].alive &&
                encounters[i].enemy()) {
              deleteEncounter(i, 0);
            }
          }
          await getKey();
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          clearCommandArea();
          clearMessageArea(true);
          clearMapArea(true, true);
          move(9, 1);
          addText("How should ");
          addText(a.name);
          addText(" respond?");
          move(11, 1);
          if (hostages > 1) {
            addText("A - Execute a hostage");
          } else {
            addText("A - Execute the hostage");
          }
          move(12, 1);
          if (hostages > 1) {
            addText("B - Offer to trade the hostages for freedom");
          } else {
            addText("B - Offer to trade the hostage for freedom");
          }
          move(13, 1);
          addText("C - No reply");
          while (true) {
            markChoice(11, 1, hostages > 1 ? 21 : 23, Key.a);
            markChoice(12, 1, hostages > 1 ? 43 : 42, Key.b);
            markChoice(13, 1, 12, Key.c);
            c = await getKey();
            if (c == Key.a || c == Key.b || c == Key.c) {
              break;
            }
          }
          if (c == Key.a) {
            Creature? executer;
            if (a.prisoner != null &&
                a.prisoner!.alive &&
                a.prisoner!.enemy()) {
              executer = a;
            } else {
              for (int i = 0; i < 6; i++) {
                if (activeSquad!.squad[i] != null &&
                    activeSquad!.squad[i]!.prisoner != null &&
                    activeSquad!.squad[i]!.prisoner!.alive &&
                    activeSquad!.squad[i]!.prisoner!.enemy()) {
                  executer = activeSquad!.squad[i];
                  break;
                }
              }
            }
            move(16, 1);
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            if (executer!.getWeapon().isRanged() &&
                executer.getWeapon().getAmmoamount() > 0) {
              addText("BLAM!", gameLog);
              gameLog.newline();
              executer.getWeapon().decreaseAmmo(1);
            } else {
              addText("CRUNCH!", gameLog);
              gameLog.newline();
            }
            await getKey();
            move(17, 1);
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText(executer.name, gameLog);
            addText(" drops ", gameLog);
            addText(executer.prisoner!.name, gameLog);
            addText("'s body.", gameLog);
            gameLog.newline();
            addJuice(executer, -5, -50);
            siteCrime += 10;
            siteStory!.crime.add(CRIME_KILLEDSOMEBODY);
            criminalize(executer, LAWFLAG_MURDER);
            await checkMurdererOffense(LAWFLAG_MURDER);
            if (executer.prisoner!.type == CREATURE_CORPORATE_CEO ||
                executer.prisoner!.type == CREATURE_RADIOPERSONALITY ||
                executer.prisoner!.type == CREATURE_NEWSANCHOR ||
                executer.prisoner!.type == CREATURE_SCIENTIST_EMINENT ||
                executer.prisoner!.type == CREATURE_JUDGE_CONSERVATIVE) {
              siteCrime += 30;
            }
            await executer.prisoner!.die();
            makeLoot(executer.prisoner!, groundLoot);
            await getKey();
            executer.prisoner = null;
            if (hostages > 1 && rng.draw(2) != 0) {
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              addText(encounters[e].name, gameLog);
              addText(": ", gameLog);
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(17, 1);
              if (laws[LAW_FREESPEECH] > ALIGN_ARCHCONSERVATIVE) {
                addText("\"Fuck! ", gameLog);
              } else {
                addText("\"[No!] ", gameLog);
              }
              switch (rng.draw(5)) {
                case 0:
                  addText("Okay, okay, you win!\"", gameLog);
                case 1:
                  addText("Don't shoot!\"", gameLog);
                case 2:
                  addText("Do you even care?!\"", gameLog);
                case 3:
                  addText("Heartless!\"", gameLog);
                case 4:
                  addText("It's not worth it!\"", gameLog);
              }
              gameLog.newline();
              for (int i = ENCMAX - 1; i >= 0; i--) {
                if (encounters[i].exists &&
                    encounters[i].enemy() &&
                    encounters[i].alive) {
                  deleteEncounter(i, 0);
                }
              }
              await getKey();
            }
          } else if (c == Key.b) {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(16, 1);
            addText(a.name, gameLog);
            addText(": ", gameLog);
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(17, 1);
            switch (rng.draw(5)) {
              case 0:
                if (hostages > 1) {
                  addText(
                    "\"Back off and we'll let the hostages go.\"",
                    gameLog,
                  );
                } else {
                  addText("\"Back off and the hostage goes free.\"", gameLog);
                }
              case 1:
                addText("\"Freedom for freedom, understand?\"", gameLog);
              case 2:
                addText("\"Let me go in peace, okay?\"", gameLog);
              case 3:
                addText("\"Let's make a trade, then.\"", gameLog);
              case 4:
                addText("\"I just want out of here, yeah?\"", gameLog);
            }
            gameLog.newline();
            await getKey();
            if ((encounters[e].type == CREATURE_DEATHSQUAD ||
                    encounters[e].type == CREATURE_AGENT ||
                    encounters[e].type == CREATURE_MERC ||
                    encounters[e].type == CREATURE_CCS_ARCHCONSERVATIVE ||
                    encounters[e].type == CREATURE_GANGUNIT) &&
                rng.draw(2) != 0 &&
                encounters[e].align == ALIGN_CONSERVATIVE) {
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              addText(encounters[e].name, gameLog);
              addText(": ", gameLog);
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(17, 1);
              switch (rng.draw(5)) {
                case 0:
                  addText("\"Do I look like a loving person?\"", gameLog);
                case 1:
                  addText("\"You don't take a hint, do you?\"", gameLog);
                case 2:
                  addText("\"I'm doing the world a favor.\"", gameLog);
                case 3:
                  addText("\"That's so pathetic...\"", gameLog);
                case 4:
                  addText("\"It's a deal.\"", gameLog);
              }
              gameLog.newline();
              await getKey();
            } else {
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              addText(encounters[e].name, gameLog);
              addText(": ", gameLog);
              setColor(COLOR_RED, COLOR_BLACK, true, false);
              move(17, 1);
              switch (rng.draw(4)) {
                case 0:
                  addText("\"Right. Let's do it.\"", gameLog);
                case 1:
                  addText("\"No further conditions.\"", gameLog);
                case 2:
                  addText("\"Let them go, and we're done.\"", gameLog);
                case 3:
                  addText("\"No tricks, okay?\"", gameLog);
              }
              gameLog.newline();
              await getKey();
              for (int i = ENCMAX - 1; i >= 0; i--) {
                if (encounters[i].exists &&
                    encounters[i].enemy() &&
                    encounters[i].alive) {
                  deleteEncounter(i, 0);
                }
              }
              clearMessageArea(true);
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(16, 1);
              juiceParty(15, 200);
              if (hostages > 1) {
                addText(
                  "The squad releases all hostages in the trade.",
                  gameLog,
                );
              } else {
                addText(
                  "The squad releases the hostage in the trade.",
                  gameLog,
                );
              }
              gameLog.newline();
              for (int i = 0; i < 6; i++) {
                if (activeSquad!.squad[i] != null &&
                    activeSquad!.squad[i]!.prisoner != null &&
                    activeSquad!.squad[i]!.prisoner!.enemy()) {
                  activeSquad!.squad[i]!.prisoner = null;
                }
              }
              await getKey();
            }
          }
        }
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        clearMessageArea(true);
        move(16, 1);
        addText(tk.name, gameLog);
        addText(" isn't interested in your pathetic threats.", gameLog);
        gameLog.newline();
        await getKey();
      }
    } else if (c == Key.c) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(16, 1);
      if (locations[curSite].siege.siege != 0) {
        addText(a.name, gameLog);
        addText(" ", gameLog);
        switch (locations[curSite].siege.siegetype) {
          case SIEGE_POLICE:
            addText("pretends to be part of a police raid.", gameLog);
          case SIEGE_CIA:
            addText("pretends to be a Secret Agent.", gameLog);
          case SIEGE_CCS:
          case SIEGE_HICKS:
          case SIEGE_CHURCH:
            switch (rng.draw(2)) {
              case 0:
                addText("pretends to be Mountain ", gameLog);
                move(17, 1);
                addText("like Patrick Swayze in Next of Kin.", gameLog);
              case 1:
                addText("squeals like Ned Beatty ", gameLog);
                move(17, 1);
                addText("in Deliverance.", gameLog);
            }
          case SIEGE_CORPORATE:
            addText("pretends to be a mercenary.", gameLog);
          case SIEGE_FIREMEN:
            addText("lights a match and throws it on the ground. ", gameLog);
            if ((levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_END == 0 ||
                    levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_PEAK ==
                        0 ||
                    levelMap[locx][locy][locz].flag & SITEBLOCK_FIRE_START ==
                        0 ||
                    levelMap[locx][locy][locz].flag & SITEBLOCK_DEBRIS == 0) &&
                rng.draw(10) == 0) {
              levelMap[locx][locy][locz].flag |= SITEBLOCK_FIRE_START;
              move(17, 1);
              addText("The carpet smolders, then bursts into flame.", gameLog);
              gameLog.newline();
              move(18, 1);
              addText("Perhaps that was a bad idea...", gameLog);
            }
          case SIEGE_ICA:
            addText("pretends to be a professional assassin.", gameLog);
          case SIEGE_MAFIA:
          case SIEGE_GANGS:
            addText("pretends to be a gangster.", gameLog);
          case SIEGE_SUPERHEROES:
            addText("pretends to be a superhero.", gameLog);
          case SIEGE_SUPERCRIMINALS:
            addText("pretends to be a super-powered criminal.", gameLog);
          case SIEGE_TERRAVITAE:
            addText("pretends to be a Terra Vitae activist.", gameLog);
          case SIEGE_MURDERERS:
            addText("pretends to be a deranged murderer.", gameLog);
          case SIEGE_SPORTSTEAMS:
            addText("pretends to be a crazed sportsperson.", gameLog);
          case SIEGE_REVOLUTIONARYARMY:
            addText(
              "pretends to be a revolutionary soldier of the occupying faction.",
              gameLog,
            );
        }
      } else {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        if (a.getArmor().getItemtypename() == "ARMOR_POLICEUNIFORM" ||
            a.getArmor().getItemtypename() == "ARMOR_POLICEARMOR" ||
            a.getArmor().getItemtypename() == "ARMOR_SWATARMOR") {
          addText("\"The situation is under control.\"", gameLog);
        } else if (a.getArmor().getItemtypename() == "ARMOR_BUNKERGEAR") {
          if (siteOnFire != 0) {
            addText("\"Fire! Evacuate immediately!\"", gameLog);
          } else {
            addText("\"Everything's in check.\"", gameLog);
          }
        } else if (a.getArmor().getItemtypename() == "ARMOR_LABCOAT") {
          addText("\"Make way, I'm a doctor!\"", gameLog);
        } else if (a.getArmor().getItemtypename() ==
            "ARMOR_DEATHSQUADBODYARMOR") {
          addText("\"Non-targets please leave the site.\"", gameLog);
        } else if (a.getArmor().getItemtypename() == "ARMOR_MITHRIL") {
          addText(a.name, gameLog);
          addText(" engraves ", gameLog);
          setColor(COLOR_CYAN, COLOR_BLACK, true, false);
          addText("Elbereth", gameLog);
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          addText(" on the floor.", gameLog);
        } else {
          addText(a.name, gameLog);
          addText(" talks like a Conservative ", gameLog);
          move(17, 1);
          addText("and pretends to belong here.", gameLog);
        }
      }
      gameLog.newline();
      await getKey();
      bool fooled = true;
      int e = 0;
      for (e = 0; e < ENCMAX; e++) {
        if (encounters[e].exists &&
            encounters[e].alive &&
            encounters[e].enemy()) {
          final roll = a.skillRoll(SKILL_DISGUISE);
          final diff = encounters[e].getAttribute(ATTRIBUTE_WISDOM, true) > 10
              ? DIFFICULTY_CHALLENGING
              : DIFFICULTY_AVERAGE;
          fooled = roll >= diff;
          if (roll + 1 == diff && fieldSkillRate == FIELDSKILLRATE_HARD) {
            a.train(SKILL_DISGUISE, 20, 99);
          }
          if (!fooled) {
            break;
          }
        }
      }
      switch (fieldSkillRate) {
        case FIELDSKILLRATE_FAST:
          a.train(SKILL_DISGUISE, 50, 99);
        case FIELDSKILLRATE_CLASSIC:
          a.train(SKILL_DISGUISE, 20, 99);
        case FIELDSKILLRATE_HARD:
          a.train(SKILL_DISGUISE, 0, 99);
      }
      if (!fooled) {
        clearMessageArea(true);
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        move(16, 1);
        if (encounters[e].type == CREATURE_HICK) {
          addText("But ", gameLog);
          addText(encounters[e].name, gameLog);
          addText(" weren't born yesterday.", gameLog);
        } else {
          addText(encounters[e].name, gameLog);
          if (laws[LAW_FREESPEECH] == ALIGN_ARCHCONSERVATIVE) {
            addText(" is not fooled by that [act].", gameLog);
          } else {
            addText(" is not fooled by that crap.", gameLog);
          }
        }
        await getKey();
      } else {
        clearMessageArea(true);
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(16, 1);
        addText("The Enemy is fooled and departs.", gameLog);
        await getKey();
        for (int e = ENCMAX - 1; e >= 0; e--) {
          if (encounters[e].exists &&
              encounters[e].alive &&
              encounters[e].enemy()) {
            deleteEncounter(e, 0);
          }
        }
      }
      gameLog.newline();
    } else {
      move(14, 1);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("The Squad is arrested.", gameLog);
      gameLog.newline();
      await getKey();
      int stolen = 0;
      // Police assess stolen goods in inventory
      for (int l = 0; l < activeSquad!.loot.length; l++) {
        if (activeSquad!.loot[l].isLoot()) {
          stolen += activeSquad!.loot[l].getNumber();
        }
      }
      for (int i = 0; i < 6; i++) {
        if (activeSquad!.squad[i] != null) {
          activeSquad!.squad[i]!.crimesSuspected[LAWFLAG_THEFT] += stolen;
          await captureCreature(activeSquad!.squad[i]!);
        }
        activeSquad!.squad[i] = null;
      }
      locations[curSite].siege.siege = 0;
    }
    return 1;
  }

  Future<int> heyMisterDog(Creature a, Creature tk) async {
    bool success = false;
    String pitch = '';
    String response = '';
    // Find most Heartful Liberal
    int bestp = 0;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null &&
          activeSquad!.squad[p]!.getAttribute(ATTRIBUTE_HEART, true) >
              activeSquad!.squad[bestp]!.getAttribute(ATTRIBUTE_HEART, true)) {
        bestp = p;
      }
    }
    // Say something unbelievably hippie
    if (activeSquad!.squad[bestp]!.getAttribute(ATTRIBUTE_HEART, true) >= 15) {
      success = true;
      switch (rng.draw(11)) {
        case 0:
          pitch = "\"I love dogs more than people.\"";
          response = "\"A human after my own heart, in more ways than one.\"";
        case 1:
          pitch = "\"Dogs are the future of humanity.\"";
          response = "\"I don't see it, but I'll hear you out.\"";
        case 2:
          pitch = "\"Power to the canines!\"";
          response = "\"Down with the feline establishment!\"";
        case 3:
          pitch = "\"We need to recruit more dogs.\"";
          response = "\"Oh yeah? I'm a dog. What do you represent?\"";
        case 4:
          pitch = "\"Wanna join the LCS?\"";
          response = "\"Do you have a good veteranary plan?\"";
        case 5:
          pitch = "\"Want me to untie you?\"";
          response = "\"Yes, please! This collar is painful!\"";
        case 6:
          pitch = "\"You deserve better than this.\"";
          response = "\"Finally, a human that understands.\"";
        case 7:
          pitch = "\"Dogs are the best anything ever.\"";
          response = "\"Heheheh, you're funny. Okay, I won't rat you out.\"";
        case 8:
          pitch = "\"Conservatives kick dogs!\"";
          response = "\"That IS disturbing. What can I do?\"";
        case 9:
          pitch = "\"All we are saying is give fleas a chance.\"";
          response = "\"We'll fight the fleas until our dying itch.\"";
        case 10:
        default:
          pitch = "\"Dogs are better than humans.\"";
          response = "\"You're pandering, but I love it.\"";
      }
    } else {
      tk.cantBluff = 1;
      switch (rng.draw(11)) {
        case 0:
          pitch = "\"Hi Mister Dog!\"";
          response = "\"Woof?\"";
        case 1:
          pitch = "\"Good dog!\"";
          response = "\"Bark!\"";
        case 2:
          pitch = "\"Hey there, boy.\"";
          response = "\"Woof!\"";
        case 3:
          pitch = "\"Woof...?\"";
          response = "\"Woof!\"";
        case 4:
          pitch = "\"Bark at the man for me!\"";
          response = "\"Bark! Grr...\"";
        case 5:
          pitch = "\"Down, boy!\"";
          response = "\"Rr...?\"";
        case 6:
          pitch = "\"Don't bite me!\"";
          response = "\"Grrr...!\"";
        case 7:
          pitch = "\"Hi doggy!\"";
          response = "\"Bark!\"";
        case 8:
          pitch = "\"Hi, puppy.\"";
          response = "\"Bark!\"";
        case 9:
          pitch = "\"OH MAN I LOVE DOGS!\"";
          response = "\"Bark!\"";
        case 10:
        default:
          pitch = "\"Bark! Bark!\"";
          response = "\"Your accent is atrocious.\"";
      }
    }
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(10, 1);
    addText(activeSquad!.squad[bestp]!.name, gameLog);
    addText(" says, ", gameLog);
    move(11, 1);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    addText(pitch, gameLog);
    gameLog.newline();
    await getKey();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(13, 1);
    addText(tk.name, gameLog);
    addText(" says, ", gameLog);
    move(14, 1);
    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
    addText(response, gameLog);
    gameLog.newline();
    await getKey();
    if (success) {
      for (int i = 0; i < ENCMAX; i++) {
        if (encounters[i].type == CREATURE_GUARDDOG) {
          encounters[i].align = ALIGN_LIBERAL;
        }
      }
    }
    return 1;
  }

  Future<int> heyMisterMonster(Creature a, Creature tk) async {
    bool success = false;
    String pitch = '';
    String response = '';
    // Find most Heartful Liberal
    int bestp = 0;
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null &&
          activeSquad!.squad[p]!.getAttribute(ATTRIBUTE_HEART, true) >
              activeSquad!.squad[bestp]!.getAttribute(ATTRIBUTE_HEART, true)) {
        bestp = p;
      }
    }
    // Say something diplomatic
    if (activeSquad!.squad[bestp]!.getAttribute(ATTRIBUTE_HEART, true) >= 15) {
      success = true;
      switch (rng.draw(11)) {
        case 0:
          pitch = "\"I love diversity in all its forms.\"";
          response = "\"Your tolerance is impressive, human!\"";
        case 1:
          pitch = "\"Your kind are the future of humanity.\"";
          response = "\"Your recognition of our superiority is wise.\"";
        case 2:
          pitch = "\"Power to the genetic monsters!\"";
          response = "\"Down with the human establishment!\"";
        case 3:
          pitch = "\"We need to recruit more genetic monsters.\"";
          response = "\"For what purpose do you seek our aid?\"";
        case 4:
          pitch = "\"Wanna join the LCS?\"";
          response = "\"Maybe. Can we scare small children?\"";
        case 5:
          pitch = "\"You're free! Join us to liberate more!\"";
          response = "\"Is this what compassion is?\"";
        case 6:
          pitch = "\"You deserve better than this.\"";
          response = "\"No beast deserves to be an experiment!\"";
        case 7:
          pitch = "\"You are the best anything ever.\"";
          response = "\"It's okay blokes, this one is friendly.\"";
        case 8:
          pitch = "\"We should flay geneticists together!\"";
          response = "\"My favorite future hobby!\"";
        case 9:
          pitch = "\"All we are saying is give peace a chance.\"";
          response = "\"Will humans ever let us have peace?\"";
        case 10:
        default:
          pitch = "\"Monsters are better than humans.\"";
          response = "\"You're a clever one.\"";
      }
    } else {
      tk.cantBluff = 1;
      switch (rng.draw(11)) {
        case 0:
          pitch = "\"Hi Mister Monster!\"";
          response = "\"Die in a fire!\"";
        case 1:
          pitch = "\"Good monster!\"";
          response = "\"Die in a fire!\"";
        case 2:
          pitch = "\"Woah, uh... shit!\"";
          response = "\"Foolish mortal!\"";
        case 3:
          pitch = "\"Don't kill us!\"";
          response = "\"You're already dead!\"";
        case 4:
          pitch = "\"Oh crap!\"";
          response = "\"Where is your god now, mortal?!\"";
        case 5:
          pitch = "\"Uhhh... down, boy!\"";
          response = "\"I'm a girl, fool!\"";
        case 6:
          pitch = "\"Don't eat me!\"";
          response = "\"I will feast on your flesh!\"";
        case 7:
          pitch = "\"Excuse me, I am, uh...\"";
          response = "\"About to die?!\"";
        case 8:
          pitch = "\"Shh... it's okay... I'm a friend!\"";
          response = "\"We will kill you AND your friends!\"";
        case 9:
          pitch = "\"OH MAN I LOVE MONSTERS!\"";
          response = "\"WHAT A COINCIDENCE, I'M HUNGRY!\"";
        case 10:
        default:
          pitch = "\"Slurp! Boom! Raaahgh!\"";
          response = "\"Your mockery will be met with death!\"";
      }
    }
    clearCommandArea();
    clearMessageArea(true);
    clearMapArea(true, true);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(10, 1);
    addText(activeSquad!.squad[bestp]!.name, gameLog);
    addText(" says, ", gameLog);
    move(11, 1);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    addText(pitch, gameLog);
    gameLog.newline();
    await getKey();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(13, 1);
    addText(tk.name, gameLog);
    addText(" says, ", gameLog);
    move(14, 1);
    setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
    addText(response, gameLog);
    gameLog.newline();
    await getKey();
    if (success) {
      for (int i = 0; i < ENCMAX; i++) {
        if (encounters[i].type == CREATURE_GENETIC) {
          encounters[i].align = ALIGN_LIBERAL;
        }
      }
    }
    return 1;
  }
}
