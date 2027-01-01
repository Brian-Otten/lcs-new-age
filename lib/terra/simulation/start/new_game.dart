// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension StartNewGameRules on TerraSimulation {
  Future<void> setupNewGame() async {
    music.play(MUSIC_NEWGAME);
    bool classicmode = false;
    bool strongccs = false;
    bool nightmarelaws = false;
    multipleCityMode = false;
    stalinMode = false;
    erase();
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(4, 6);
      addText("New Game of Liberal Crime Squad: Advanced Gameplay Options");
      move(7, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (classicmode) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" A - Classic Mode: No Conservative Crime Squad.");
      markChoice(screen.y, 0, screen.x, Key.a);
      move(9, 0);
      if (!classicmode) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      if (strongccs) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        " B - We Didn't Start The Fire: The CCS starts active and extremely strong.",
      );
      if (!classicmode) markChoice(screen.y, 0, screen.x, Key.b);
      move(11, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (nightmarelaws) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        " C - Nightmare Mode: Liberalism is forgotten. Is it too late to fight back?",
      );
      markChoice(screen.y, 0, screen.x, Key.c);
      move(13, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (multipleCityMode) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" D - National LCS: Advanced play across multiple cities.");
      markChoice(screen.y, 0, screen.x, Key.d);
      move(15, 0);
      if (noCourtPurge) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        " E - Marathon Mode: Prevent Liberals from amending the Constitution.",
      );
      markChoice(screen.y, 0, screen.x, Key.e);
      move(17, 0);
      if (stalinMode) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        " F - Stalinist Mode: Enable Stalinist Comrade Squad (not fully implemented).",
      );
      markChoice(screen.y, 0, screen.x, Key.f);
      move(21, 4);
      addText("Press any other key to continue...");
      markChoice(screen.y, 4, screen.x - 4, Key.space);
      final c = await getKey();
      if (c == Key.a) {
        classicmode = !classicmode;
        continue;
      }
      if (c == Key.b) {
        strongccs = !strongccs;
        continue;
      }
      if (c == Key.c) {
        nightmarelaws = !nightmarelaws;
        continue;
      }
      if (c == Key.d) {
        multipleCityMode = !multipleCityMode;
        continue;
      }
      if (c == Key.e) {
        noCourtPurge = !noCourtPurge;
        noTermLimit = !noTermLimit;
        continue;
      }
      if (c == Key.f) {
        stalinMode = !stalinMode;
        continue;
      }
      break;
    }
    // Set up Terra Vitae to have medium health, but increase if initial difficulty is high
    terraVitaeHealth = 8;
    if (nightmarelaws) {
      for (int l = 0; l < LAWNUM; l++) {
        laws[l] = ALIGN_ARCHCONSERVATIVE;
      }
      for (int a = 0; a < VIEWNUM - 4; a++) {
        attitude[a] = rng.draw(20);
      }
      for (int s = 0; s < SENATENUM; s++) {
        if (s < 55) {
          senate[s] = ALIGN_ARCHCONSERVATIVE;
        } else if (s < 70) {
          senate[s] = ALIGN_CONSERVATIVE;
        } else if (s < 80) {
          senate[s] = ALIGN_MODERATE;
        } else if (s < 97) {
          senate[s] = ALIGN_LIBERAL;
        } else {
          senate[s] = ALIGN_ELITELIBERAL;
        }
      }
      for (int h = 0; h < HOUSENUM; h++) {
        if (h < 220) {
          house[h] = ALIGN_ARCHCONSERVATIVE;
        } else if (h < 350) {
          house[h] = ALIGN_CONSERVATIVE;
        } else if (h < 400) {
          house[h] = ALIGN_MODERATE;
        } else if (h < 425) {
          house[h] = ALIGN_LIBERAL;
        } else {
          house[h] = ALIGN_ELITELIBERAL;
        }
      }
      for (int c = 0; c < COURTNUM; c++) {
        if (c < 5) {
          court[c] = ALIGN_ARCHCONSERVATIVE;
        } else if (c < 7) {
          court[c] = ALIGN_CONSERVATIVE;
        } else if (c < 8) {
          court[c] = ALIGN_MODERATE;
        } else if (c < 8) {
          court[c] = ALIGN_LIBERAL;
        } else {
          court[c] = ALIGN_ELITELIBERAL;
        }
        do {
          if (court[c] == ALIGN_ARCHCONSERVATIVE) {
            generateName(courtName[c], GENDER_WHITEMALEPATRIARCH);
          } else {
            generateName(courtName[c], GENDER_NEUTRAL);
          }
        } while (courtName[c].length > 20);
      }
      terraVitaeHealth += 4;
    }
    if (classicmode) {
      endGameState = ENDGAME_CCS_DEFEATED;
      terraVitaeHealth -= 2;
    } else if (strongccs) {
      endGameState = ENDGAME_CCS_ATTACKS;
      terraVitaeHealth += 4;
    }
    erase();
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(2, 6);
      addText("New Game of Liberal Crime Squad: Your Agenda");
      move(6, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (winCondition == WINCONDITION_ELITE) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        " A - No Compromise Classic - I will make all our laws Elite Liberal!",
      );
      markChoice(screen.y, 0, screen.x, Key.a);
      move(8, 0);
      if (!classicmode) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      if (winCondition == WINCONDITION_EASY) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        " B - Democrat Mode - Most laws must be Elite Liberal, some can be Liberal.",
      );
      if (!classicmode) markChoice(screen.y, 0, screen.x, Key.b);
      move(10, 0);
      if (!classicmode) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(13, 4);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Press any other key to continue...");
      markChoice(screen.y, 4, screen.x - 4, Key.space);
      final c = await getKey();
      if (c == Key.a) {
        winCondition = WINCONDITION_ELITE;
        continue;
      }
      if (c == Key.b) {
        winCondition = WINCONDITION_EASY;
        terraVitaeHealth -= 2;
        continue;
      }
      break;
    }
    erase();
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(2, 6);
      addText("New Game of Liberal Crime Squad: the Fires of Civil War");
      move(6, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (globalViolenceThreshold == VIOLENCE_CIVILWAR_LIKELY &&
          civilwarcherry == 0) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(
        "A - Civil war hasn't started yet, but the country is a powder keg!",
      );
      markChoice(screen.y, 0, screen.x, Key.a);
      move(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (globalViolenceThreshold == VIOLENCE_CIVILWAR_NORMAL &&
          civilwarcherry == 0) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText("B - Most Americans aren't considering civil war... yet.");
      markChoice(screen.y, 0, screen.x, Key.b);
      move(10, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (globalViolenceThreshold == VIOLENCE_CIVILWAR_UNLIKELY &&
          civilwarcherry == 0) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText("C - The LCS (and CCS) will have to work to start a civil war!");
      markChoice(screen.y, 0, screen.x, Key.c);
      move(12, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (civilwarcherry > 0) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText("D - The civil war has already begun! Watch the country burn!");
      markChoice(screen.y, 0, screen.x, Key.d);
      move(14, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (civilwarcherry < 0) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText("E - Classic mode; civil war can never happen!");
      markChoice(screen.y, 0, screen.x, Key.e);
      move(18, 4);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Press any other key to continue...");
      markChoice(screen.y, 4, screen.x - 4, Key.space);
      final c = await getKey();
      if (c == Key.a) {
        globalViolenceThreshold = VIOLENCE_CIVILWAR_LIKELY;
        civilwarcherry = 0;
        continue;
      }
      if (c == Key.b) {
        globalViolenceThreshold = VIOLENCE_CIVILWAR_NORMAL;
        civilwarcherry = 0;
        continue;
      }
      if (c == Key.c) {
        globalViolenceThreshold = VIOLENCE_CIVILWAR_UNLIKELY;
        civilwarcherry = 0;
        continue;
      }
      if (c == Key.d) {
        globalViolenceThreshold = VIOLENCE_CIVILWAR_NORMAL;
        civilwarcherry = 1;
        continue;
      }
      if (c == Key.e) {
        globalViolenceThreshold = VIOLENCE_CIVILWAR_NORMAL;
        civilwarcherry = -1;
        continue;
      }
      break;
    }
    erase();
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(4, 6);
      addText("New Game of Liberal Crime Squad: Field Learning");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(5, 6);
      addText("(affects Security, Stealth, Disguise, & Driving)");
      move(8, 0);
      if (fieldSkillRate == FIELDSKILLRATE_FAST) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" A - Fast skills - Grinding is Conservative!");
      markChoice(screen.y, 0, screen.x, Key.a);
      move(10, 0);
      if (fieldSkillRate == FIELDSKILLRATE_CLASSIC) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" B - Classic - Excellence requires practice.");
      markChoice(screen.y, 0, screen.x, Key.b);
      move(12, 0);
      if (fieldSkillRate == FIELDSKILLRATE_HARD) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" C - Hard Mode - Learn from the best, or face arrest!");
      markChoice(screen.y, 0, screen.x, Key.c);
      move(16, 4);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Press any other key to continue...");
      markChoice(screen.y, 4, screen.x - 4, Key.space);
      final c = await getKey();
      if (c == Key.a) {
        fieldSkillRate = FIELDSKILLRATE_FAST;
        terraVitaeHealth -= 2;
        continue;
      }
      if (c == Key.b) {
        fieldSkillRate = FIELDSKILLRATE_CLASSIC;
        continue;
      }
      if (c == Key.c) {
        fieldSkillRate = FIELDSKILLRATE_HARD;
        terraVitaeHealth += 4;
        continue;
      }
      break;
    }
    erase();
    while (true) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(4, 6);
      addText("New Game of Liberal Crime Squad: Movie frequency");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(5, 6);
      addText("(how often movies happen)");
      move(8, 0);
      if (movieFrequency == MOVIENUMBER_FREQUENT) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" A - Frequent movies - the more the merrier!");
      markChoice(screen.y, 0, screen.x, Key.a);
      move(10, 0);
      if (movieFrequency == MOVIENUMBER_COMMON) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" B - Common movies - half as many as frequent");
      markChoice(screen.y, 0, screen.x, Key.b);
      move(12, 0);
      if (movieFrequency == MOVIENUMBER_UNCOMMON) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" C - Uncommon movies - half as many as common");
      markChoice(screen.y, 0, screen.x, Key.c);
      move(14, 0);
      if (movieFrequency == MOVIENUMBER_RARE) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" D - Rare movies - half as many as uncommon");
      markChoice(screen.y, 0, screen.x, Key.d);
      move(16, 0);
      if (movieFrequency == MOVIENUMBER_EXOTIC) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" E - Exotic movies - half as many as rare");
      markChoice(screen.y, 0, screen.x, Key.e);
      move(18, 0);
      if (movieFrequency == MOVIENUMBER_NEVER) {
        addText("[X]");
      } else {
        addText("[ ]");
      }
      addText(" F - no movies - movies will not trigger ever");
      markChoice(screen.y, 0, screen.x, Key.f);
      move(20, 4);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Press any other key to continue...");
      markChoice(screen.y, 4, screen.x - 4, Key.space);
      final c = await getKey();
      if (c == Key.a) {
        movieFrequency = MOVIENUMBER_FREQUENT;
        continue;
      }
      if (c == Key.b) {
        movieFrequency = MOVIENUMBER_COMMON;
        continue;
      }
      if (c == Key.c) {
        movieFrequency = MOVIENUMBER_UNCOMMON;
        continue;
      }
      if (c == Key.d) {
        movieFrequency = MOVIENUMBER_RARE;
        continue;
      }
      if (c == Key.e) {
        movieFrequency = MOVIENUMBER_EXOTIC;
        continue;
      }
      if (c == Key.f) {
        movieFrequency = MOVIENUMBER_NEVER;
        continue;
      }
      break;
    }
    if (!nightmarelaws) {
      wildernessHealth = WILDERNESS_HEALTH_MAXIMUM * 3 ~/ 4;
    } else {
      wildernessHealth = WILDERNESS_HEALTH_MAXIMUM ~/ 2;
    }
    necState = NEC_DORMANT;
    for (int i = 0; i < SKILLNUM; i++) {
      necDefeats[i] = 0;
    }
    await initializeLobbies("Lobbies.txt");
  }

  Future<void> makeCharacter() async {
    final newcr = Creature(this);
    final movieodds = 10 * (endGameState + 4 - laws[LAW_FREESPEECH]);
    newcr.align = 1;
    newcr.setAttribute(ATTRIBUTE_HEART, 8);
    newcr.setAttribute(ATTRIBUTE_WISDOM, 1);
    newcr.setAttribute(ATTRIBUTE_INTELLIGENCE, 3);
    newcr.setAttribute(ATTRIBUTE_AGILITY, 5);
    newcr.setAttribute(ATTRIBUTE_STRENGTH, 4);
    newcr.setAttribute(ATTRIBUTE_HEALTH, 6);
    newcr.setAttribute(ATTRIBUTE_CHARISMA, 4);
    for (int sk = 0; sk < SKILLNUM; sk++) {
      newcr.setSkill(sk, 0);
    }
    final first = List<FixedText>.generate(
      3,
      (_) => FixedText(80),
      growable: false,
    );
    final last = FixedText(80);
    final male = rng.draw(2) != 0;
    int gender = newcr.genderLiberal = newcr.genderConservative =
        (male ? GENDER_MALE : GENDER_FEMALE).toSigned(8);
    do {
      firstName(first[0], GENDER_NEUTRAL);
      firstName(first[1], GENDER_MALE);
      firstName(first[2], GENDER_FEMALE);
      lastName(last, false);
    } while (first[0].toString().compareTo(last.toString()) == 0 &&
        first[1].toString().compareTo(last.toString()) == 0 &&
        first[2].toString().compareTo(last.toString()) == 0);
    {
      final a = Armor(this, armorTypes[armorTypeIndex("ARMOR_CLOTHES")], 1, 1);
      newcr.giveArmor(a, null);
    }
    bool choices = true;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(4, 6);
      addText("The Founder of the Liberal Crime Squad");
      move(7, 2);
      addText("FIRST NAME: ");
      addText(first[gender]);
      move(7, 30);
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText(" (Press A to have your parents reconsider)");
      move(9, 2);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("LAST NAME: ");
      addText(last);
      move(9, 30);
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText(" (Press B to be born to a different family)");
      move(11, 2);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("SEX: ");
      if (newcr.genderConservative == GENDER_MALE) {
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        addText("Male");
      } else if (newcr.genderConservative == GENDER_FEMALE) {
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        addText("Female");
      } else {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        addText("It's Complicated");
      }
      move(11, 30);
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText(" (Press C to change your sex at birth)");
      move(13, 2);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("HISTORY: ");
      if (choices) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        addText("Let Me Choose");
      } else {
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText("Let Fate Decide");
      }
      move(13, 30);
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      addText(" (Press D to toggle childhood)");
      if (!multipleCityMode) {
        move(15, 2);
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        addText("CITY: ");
        addText(localCityName);
        move(15, 30);
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        addText(" (Press E to relocate)");
      }
      move(19 - (multipleCityMode ? 1 : 0) * 2, 4);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("Press any other key when ready to begin...");
      final c = await getKey();
      if (c == Key.a) {
        do {
          firstName(first[gender], newcr.genderConservative);
        } while (first[gender].toString().compareTo(last.toString()) == 0);
        continue;
      }
      if (c == Key.b) {
        do {
          lastName(last, false);
        } while (first[0].toString().compareTo(last.toString()) == 0 &&
            first[1].toString().compareTo(last.toString()) == 0 &&
            first[2].toString().compareTo(last.toString()) == 0);
        continue;
      }
      if (c == Key.c) {
        if (newcr.genderConservative == GENDER_FEMALE && !male ||
            newcr.genderConservative == GENDER_NEUTRAL && male) {
          newcr.genderConservative = GENDER_MALE;
        } else if (newcr.genderConservative == GENDER_MALE && !male ||
            newcr.genderConservative == GENDER_FEMALE && male) {
          newcr.genderConservative = GENDER_NEUTRAL;
        } else {
          newcr.genderConservative = GENDER_FEMALE;
        }
        gender = newcr.genderLiberal = newcr.genderConservative;
        continue;
      }
      if (c == Key.d) {
        choices = !choices;
        continue;
      }
      if (c == Key.e && !multipleCityMode) {
        localCityName.setText(cityName());
        continue;
      }
      break;
    }
    newcr.properName.setText(first[gender].toString());
    newcr.properName.append(" ");
    newcr.properName.append(last.toString());
    int c = 0;
    bool hasmaps = false;
    bool makelawyer = false;
    bool gaylawyer = false;
    Vehicle? startcar;
    int recruits = RECRUITS_NONE;
    int base = SITE_RESIDENTIAL_SHELTER;
    for (int q = 0; q < 10; q++) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Insight into a Revolution:  My Traumatic Childhood");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      final selection = rng.draw(5);
      switch (q) {
        case 0:
          move(2, 0);
          addText("The day I was born in 1984...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - the Polish priest Popieluszko was kidnapped by government agents.",
            );
          }
          // ATTRIBUTE_AGILITY 2
          // Oct. 19, 1984
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - was the 3rd anniversary of the assassination attempt on Ronald Reagan.",
            );
          }
          // ATTRIBUTE_STRENGTH 2
          // Mar. 3, 1984
          move(9, 0);
          if (choices || selection == 2) {
            addText("C - the Macintosh was introduced.");
          }
          // ATTRIBUTE_INTELLIGENCE 2
          // Jan. 24, 1984
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - the Nobel Peace Prize went to Desmond Tutu for opposition to apartheid.",
            );
          }
          // ATTRIBUTE_HEART 2
          // Oct. 16, 1984
          move(13, 0);
          if (choices || selection == 4) {
            addText("E - the Sandanista Front won the elections in Nicaragua.");
          }
          move(17, 0);
          addText("The doctor said I was ");
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          if (newcr.genderConservative == GENDER_MALE) {
            addText("a boy");
          } else if (newcr.genderConservative == GENDER_FEMALE) {
            addText("a girl");
          } else {
            addText("an intersex baby");
          }
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText(".");
          move(19, 0);
          addText("My parents ");
          if (newcr.genderConservative == GENDER_NEUTRAL) {
            addText("insisted otherwise.");
            move(20, 0);
            addText("They ");
          }
          addText("named me ");
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText(newcr.properName);
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText(".");
        case 1:
          move(2, 0);
          addText("When I was bad...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - my parents grounded me and hid my toys, but I knew where they put them.",
            );
          }
          // SKILL_SECURITY 1
          // ATTRIBUTE_AGILITY 1
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - my father beat me.  I learned to take a punch earlier than most.",
            );
          }
          // SKILL_HANDTOHAND 1
          // ATTRIBUTE_HEALTH 1
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - I was sent to my room, where I studied quietly by myself, alone.",
            );
          }
          // SKILL_WRITING 1
          // ATTRIBUTE_INTELLIGENCE 1
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - my parents argued with each other about me, but I was never punished.",
            );
          }
          // SKILL_PERSUASION 1
          // ATTRIBUTE_HEART 1
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - my father lectured me endlessly, trying to make me think like him.",
            );
          }
        case 2:
          move(2, 0);
          addText("In elementary school...");
          move(5, 0);
          if (choices || selection == 0) {
            addText("A - I was mischievous, and always up to something.");
          }
          // SKILL_DISGUISE 1
          // ATTRIBUTE_AGILITY 1
          move(7, 0);
          if (choices || selection == 1) {
            addText("B - I had a lot of repressed anger.  I hurt animals.");
          }
          // SKILL_PSYCHOLOGY 1
          // ATTRIBUTE_STRENGTH 1
          // ATTRIBUTE_AGILITY 1
          // ATTRIBUTE_HEART -1 <--- !
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - I was at the head of the class, and I worked very hard.",
            );
          }
          // ATTRIBUTE_INTELLIGENCE 1
          // SKILL_WRITING 1
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - I was unruly and often fought with the other children.",
            );
          }
          // SKILL_HANDTOHAND 1
          // ATTRIBUTE_STRENGTH 1
          move(13, 0);
          if (choices || selection == 4) {
            addText("E - I was the class clown.  I even had some friends.");
          }
        case 3:
          move(2, 0);
          addText("When I turned 10...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - my parents divorced.  Whenever I talked, they argued, so I stayed quiet.",
            );
          }
          // SKILL_STEALTH 1
          move(7, 0);
          if (choices || selection == 1) {
            addText("B - my parents divorced.  Violently.");
          }
          // SKILL_HANDTOHAND 1
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - my parents divorced.  Acrimoniously.  I once tripped over the paperwork!",
            );
          }
          // SKILL_LAW 1
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - my parents divorced.  Mom slept with the divorce lawyer.",
            );
          }
          // SKILL_SEDUCTION 1
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - my parents divorced.  It still hurts to read my old diary.",
            );
          }
        case 4:
          move(2, 0);
          addText("In junior high school...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - I was into chemistry.  I wanted to know what made the world tick.",
            );
          }
          // SKILL_SCIENCE 2
          // ATTRIBUTE_INTELLIGENCE 2
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - I played guitar in a grunge band.  We sucked, but so did life.",
            );
          }
          // SKILL_MUSIC 2
          // ATTRIBUTE_CHARISMA 2
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - I drew things, a lot.  I was drawing a world better than this.",
            );
          }
          // SKILL_ART 2
          // ATTRIBUTE_HEART 2
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - I played violent video games at home.  I was a total outcast.",
            );
          }
          // SKILL_COMPUTERS 2
          // ATTRIBUTE_AGILITY 2
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - I was obsessed with swords, and started lifting weights.",
            );
          }
        case 5:
          move(2, 0);
          addText("Things were getting really bad...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - when I stole my first car.  I got a few blocks before I totaled it.",
            );
          }
          // SKILL_DRIVING 1
          // SKILL_SECURITY 1
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - and I went to live with my dad.  He had been in Nam and he still drank.",
            );
          }
          // SKILL_SHOTGUN 1
          // SKILL_RIFLE 1
          // SKILL_PSYCHOLOGY 1
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - and I went completely goth.  I had no friends and made costumes by myself.",
            );
          }
          // SKILL_TAILORING 2
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - when I was sent to religious counseling, just stressing me out more.",
            );
          }
          // SKILL_RELIGION 1
          // SKILL_PSYCHOLOGY 1
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - and I tried being a teacher's assistant.  It just made me a target.",
            );
          }
        case 6:
          move(2, 0);
          addText("Well, I knew it had reached a crescendo when...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - I stole a cop car when I was only 14.  I went to juvie for 6 months.",
            );
          }
          // SKILL_DRIVING 1
          // SKILL_SECURITY 1
          // ATTRIBUTE_INTELLIGENCE 1
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - my step mom shot her ex-husband, my dad, with a shotgun.  She got off.",
            );
          }
          // SKILL_SHOTGUN 2
          // ATTRIBUTE_AGILITY 1
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - I tried wrestling for a quarter, desperate to fit in.",
            );
          }
          // ATTRIBUTE_STRENGTH 1
          // SKILL_HANDTOHAND 2
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - I got caught making out, and now I needed to be 'cured' of homosexuality.",
            );
          }
          // SKILL_SEDUCTION 1
          // SKILL_RELIGION 1
          // ATTRIBUTE_HEART 1
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - I resorted to controlling people.  Had my own clique of outcasts.",
            );
          }
        case 7:
          move(2, 0);
          addText("I was only 15 when I ran away, and...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - I started robbing houses:  rich people only.  I was fed up with their crap.",
            );
          }
          // SKILL_SECURITY 1
          // SKILL_STEALTH 1
          // ATTRIBUTE_AGILITY 1
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - I hung out with thugs and beat the shit out of people.",
            );
          }
          // ATTRIBUTE_STRENGTH 1
          // SKILL_HANDTOHAND 2
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - I got a horrible job working fast food, smiling as people fed the man.",
            );
          }
          // ATTRIBUTE_CHARISMA 1
          // SKILL_BUSINESS 2
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - I let people pay me for sex.  I needed the money to survive.",
            );
          }
          // ATTRIBUTE_HEART -1
          // ATTRIBUTE_CHARISMA 2
          // SKILL_SEDUCTION 2
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - I volunteered for a left-wing candidate. It wasn't *real*, though, you know?",
            );
          }
        case 8:
          move(2, 0);
          addText("Life went on.  On my 18th birthday...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - I got my hands on a sports car. The owner must have been pissed.",
            );
          }
          move(7, 0);
          if (choices || selection == 1) {
            addText("B - I bought myself an assault rifle.");
          }
          move(9, 0);
          if (choices || selection == 2) {
            addText("C - I celebrated.  I'd saved a thousand bucks!");
          }
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - I went to a party and met a cool law student.  We've been dating since.",
            );
          }
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - I managed to acquire secret maps of several major buildings downtown.",
            );
          }
        case 9:
          move(2, 0);
          addText("For the past few years, I've been...");
          move(5, 0);
          if (choices || selection == 0) {
            addText(
              "A - stealing from Corporations.  I know they're still keeping more secrets.",
            );
          }
          // ATTRIBUTE_AGILITY 2
          // SKILL_SECURITY 2
          // SKILL_STEALTH 2
          // +Downtown apartment
          // +$500 (one month rent)
          move(7, 0);
          if (choices || selection == 1) {
            addText(
              "B - a violent criminal.  Nothing can change me, or stand in my way.",
            );
          }
          // ATTRIBUTE_AGILITY 2
          // ATTRIBUTE_HEALTH 2
          // ATTRIBUTE_STRENGTH 2
          // +Crack house (with stockpiled rations)
          // +A crew (four gang members with knives and pistols)
          move(9, 0);
          if (choices || selection == 2) {
            addText(
              "C - taking college courses.  I can see how much the country needs help.",
            );
          }
          // SKILL_BUSINESS 1
          // SKILL_LAW 1
          // ATTRIBUTE_INTELLIGENCE 4
          // +University apartment
          // +$200 (one month rent)
          move(11, 0);
          if (choices || selection == 3) {
            addText(
              "D - surviving alone, just like anyone.  But we can't go on like this.",
            );
          }
          // ATTRIBUTE_INTELLIGENCE 1
          // ATTRIBUTE_AGILITY 1
          // ATTRIBUTE_HEALTH 2
          // +Homeless shelter
          // +1 all stats (except Wisdom)
          move(13, 0);
          if (choices || selection == 4) {
            addText(
              "E - writing my manifesto and refining my image.  I'm ready to lead.",
            );
          }
          // SKILL_PERSUASION 2
          // SKILL_WRITING 1
          // +Industrial apartment
          // +$100 (one month rent)
          // +50 juice
          move(17, 0);
          addText("I live in ");
          if (!multipleCityMode) {
            addText(localCityName);
          } else {
            addText("Seattle, WA");
          }
          addText(", and it's about to experience real change.");
      }
      do {
        c = await getKey();
        if (!choices) {
          c = Key.a + selection;
        }
      } while (c < Key.a || c > Key.e);
      switch (q) {
        case 0:
          // Oct. 19, 1984
          if (c == Key.a) {
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 2);
            newcr.birthdayMonth = 10;
            newcr.birthdayDay = 19;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_SPY,
              VIEW_RELIGION,
              VIEW_INTELLIGENCE,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          // Mar. 3, 1984
          if (c == Key.b) {
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 2);
            newcr.birthdayMonth = 3;
            newcr.birthdayDay = 3;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_SPY,
              VIEW_INTELLIGENCE,
              VIEW_TAXES,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          // Jan. 24, 1984
          if (c == Key.c) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 2);
            newcr.birthdayMonth = 1;
            newcr.birthdayDay = 24;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_SCIFI,
              VIEW_CEOSALARY,
              VIEW_CORPORATECULTURE,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          // Oct. 16, 1984
          if (c == Key.d) {
            newcr.adjustAttribute(ATTRIBUTE_HEART, 2);
            newcr.birthdayMonth = 10;
            newcr.birthdayDay = 16;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_DRAMA,
              VIEW_CIVILRIGHTS,
              VIEW_MILITARY,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          // Sep. 4, 1984
          if (c == Key.e) {
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 2);
            newcr.birthdayMonth = 9;
            newcr.birthdayDay = 4;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_SPY,
              VIEW_CIVILRIGHTS,
              VIEW_ELECTIONS,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          newcr.age = year - 1984;
          // Don't count this year in founder's age if starting before birthday
          if (month < newcr.birthdayMonth ||
              month == newcr.birthdayMonth && day < newcr.birthdayDay) {
            newcr.age--;
          }
        case 1:
          if (c == Key.a) {
            newcr.setSkill(SKILL_SECURITY, newcr.getSkill(SKILL_SECURITY) + 1);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_SPY,
              VIEW_LIBERALCRIMESQUAD,
              VIEW_INTELLIGENCE,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(
              SKILL_HANDTOHAND,
              newcr.getSkill(SKILL_HANDTOHAND) + 1,
            );
            newcr.adjustAttribute(ATTRIBUTE_HEALTH, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_WESTERN,
              VIEW_GUNCONTROL,
              VIEW_WOMEN,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 1);
            newcr.setSkill(SKILL_WRITING, newcr.getSkill(SKILL_WRITING) + 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_SCIFI,
              VIEW_NUCLEARPOWER,
              VIEW_FREESPEECH,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.setSkill(
              SKILL_PERSUASION,
              newcr.getSkill(SKILL_PERSUASION) + 1,
            );
            newcr.adjustAttribute(ATTRIBUTE_HEART, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_WOMEN,
              VIEW_SEXUALFREEDOM,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.setSkill(
              SKILL_PSYCHOLOGY,
              newcr.getSkill(SKILL_PSYCHOLOGY) + 1,
            );
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_PATRIOTISM,
              VIEW_FREESPEECH,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 2:
          if (c == Key.a) {
            newcr.setSkill(SKILL_DISGUISE, newcr.getSkill(SKILL_DISGUISE) + 1);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_SPY,
              VIEW_RELIGION,
              VIEW_FREESPEECH,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(
              SKILL_PSYCHOLOGY,
              newcr.getSkill(SKILL_PSYCHOLOGY) + 1,
            );
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            newcr.adjustAttribute(ATTRIBUTE_HEART, -1);
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_HORROR,
              VIEW_ANIMALRESEARCH,
              VIEW_GUNCONTROL,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 1);
            newcr.setSkill(SKILL_WRITING, newcr.getSkill(SKILL_WRITING) + 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_SPY,
              VIEW_FREESPEECH,
              VIEW_INTELLIGENCE,
              ALIGN_STALINIST,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 1);
            newcr.setSkill(
              SKILL_HANDTOHAND,
              newcr.getSkill(SKILL_HANDTOHAND) + 1,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              VIEW_PRISONS,
              VIEW_GUNCONTROL,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.setSkill(
              SKILL_PERSUASION,
              newcr.getSkill(SKILL_PERSUASION) + 1,
            );
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_SCIFI,
              VIEW_POLLUTION,
              VIEW_NUCLEARPOWER,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 3:
          if (c == Key.a) {
            newcr.setSkill(SKILL_STEALTH, newcr.getSkill(SKILL_STEALTH) + 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FREESPEECH,
              VIEW_WOMEN,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(
              SKILL_HANDTOHAND,
              newcr.getSkill(SKILL_HANDTOHAND) + 1,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_WOMEN,
              VIEW_SEXUALFREEDOM,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.setSkill(SKILL_LAW, newcr.getSkill(SKILL_LAW) + 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_WOMEN,
              VIEW_JUSTICES,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.setSkill(
              SKILL_SEDUCTION,
              newcr.getSkill(SKILL_SEDUCTION) + 1,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_ROMANCE,
              VIEW_WOMEN,
              VIEW_SEXUALFREEDOM,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.setSkill(SKILL_WRITING, newcr.getSkill(SKILL_WRITING) + 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FREESPEECH,
              VIEW_WOMEN,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 4:
          if (c == Key.a) {
            newcr.setSkill(SKILL_SCIENCE, newcr.getSkill(SKILL_SCIENCE) + 2);
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_SCIFI,
              VIEW_GENETICS,
              VIEW_SUPERHUMANS,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(SKILL_MUSIC, newcr.getSkill(SKILL_MUSIC) + 2);
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FREESPEECH,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.setSkill(SKILL_ART, newcr.getSkill(SKILL_ART) + 2);
            newcr.adjustAttribute(ATTRIBUTE_HEART, 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FREESPEECH,
              VIEW_PATRIOTISM,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.setSkill(
              SKILL_COMPUTERS,
              newcr.getSkill(SKILL_COMPUTERS) + 2,
            );
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_ACTION,
              VIEW_GUNCONTROL,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 2);
            newcr.setSkill(SKILL_SWORD, newcr.getSkill(SKILL_SWORD) + 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_FANTASY,
              -1,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 5:
          if (c == Key.a) {
            newcr.setSkill(SKILL_DRIVING, newcr.getSkill(SKILL_DRIVING) + 1);
            newcr.setSkill(SKILL_SECURITY, newcr.getSkill(SKILL_SECURITY) + 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              -1,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(SKILL_SHOTGUN, newcr.getSkill(SKILL_SHOTGUN) + 1);
            newcr.setSkill(SKILL_RIFLE, newcr.getSkill(SKILL_RIFLE) + 1);
            erase();
            newcr.setSkill(
              SKILL_PSYCHOLOGY,
              newcr.getSkill(SKILL_PSYCHOLOGY) + 1,
            );
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_WAR,
              VIEW_MILITARY,
              VIEW_DRUGS,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.setSkill(
              SKILL_TAILORING,
              newcr.getSkill(SKILL_TAILORING) + 2,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FREESPEECH,
              VIEW_RELIGION,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.setSkill(SKILL_RELIGION, newcr.getSkill(SKILL_RELIGION) + 1);
            newcr.setSkill(
              SKILL_PSYCHOLOGY,
              newcr.getSkill(SKILL_PSYCHOLOGY) + 1,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_RELIGION,
              VIEW_FREESPEECH,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.setSkill(SKILL_TEACHING, newcr.getSkill(SKILL_TEACHING) + 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FREESPEECH,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 6:
          if (c == Key.a) {
            newcr.setSkill(SKILL_DRIVING, newcr.getSkill(SKILL_DRIVING) + 1);
            newcr.setSkill(SKILL_SECURITY, newcr.getSkill(SKILL_SECURITY) + 1);
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              VIEW_PRISONS,
              VIEW_POLICEBEHAVIOR,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(SKILL_SHOTGUN, newcr.getSkill(SKILL_SHOTGUN) + 2);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              VIEW_GUNCONTROL,
              VIEW_WOMEN,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 1);
            newcr.setSkill(
              SKILL_HANDTOHAND,
              newcr.getSkill(SKILL_HANDTOHAND) + 2,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              -1,
              VIEW_DRUGS,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.setSkill(
              SKILL_SEDUCTION,
              newcr.getSkill(SKILL_SEDUCTION) + 1,
            );
            newcr.setSkill(SKILL_RELIGION, newcr.getSkill(SKILL_RELIGION) + 1);
            newcr.adjustAttribute(ATTRIBUTE_HEART, 1);
            gaylawyer = true;
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_ROMANCE,
              VIEW_GAY,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.setSkill(
              SKILL_PERSUASION,
              newcr.getSkill(SKILL_PERSUASION) + 2,
            );
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              -1,
              VIEW_PATRIOTISM,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 7:
          if (c == Key.a) {
            newcr.setSkill(SKILL_SECURITY, newcr.getSkill(SKILL_SECURITY) + 1);
            newcr.setSkill(SKILL_STEALTH, newcr.getSkill(SKILL_STEALTH) + 1);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              VIEW_TAXES,
              VIEW_CEOSALARY,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 1);
            newcr.setSkill(
              SKILL_HANDTOHAND,
              newcr.getSkill(SKILL_HANDTOHAND) + 2,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              -1,
              VIEW_DRUGS,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 1);
            newcr.setSkill(SKILL_BUSINESS, newcr.getSkill(SKILL_BUSINESS) + 2);
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_FOOD,
              VIEW_CORPORATECULTURE,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.adjustAttribute(ATTRIBUTE_HEART, -1);
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 2);
            newcr.setSkill(
              SKILL_SEDUCTION,
              newcr.getSkill(SKILL_SEDUCTION) + 2,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_NOIR,
              VIEW_SEXUALFREEDOM,
              VIEW_CORPORATECULTURE,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 1);
            newcr.setSkill(SKILL_LAW, newcr.getSkill(SKILL_LAW) + 1);
            newcr.setSkill(
              SKILL_PERSUASION,
              newcr.getSkill(SKILL_PERSUASION) + 1,
            );
            erase();
            await checkMovieInspiration(
              movieodds ~/ 2,
              GENRE_DRAMA,
              VIEW_ELECTIONS,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 8:
          if (c == Key.a) {
            startcar = Vehicle(
              this,
              vehicleTypes[vehicleTypeIndex("SPORTSCAR")],
            );
            // Add heat to the starting vehicle because it is stolen.
            // This is so that you can't immediately sell it at full price.
            startcar.addHeat(10);
            vehicles.add(startcar);
            newcr.prefCarid = startcar.id();
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_NOIR,
              VIEW_POLICEBEHAVIOR,
              VIEW_CEOSALARY,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            final neww = Weapon(
              this,
              weaponTypes[weaponTypeIndex("WEAPON_AUTORIFLE_AK47")],
              1,
            );
            final newc = Clip(
              this,
              clipTypes[clipTypeIndex("CLIP_ASSAULT")],
              9,
            );
            newcr.giveWeapon(neww, null);
            newcr.takeClips(newc, 9);
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_ACTION,
              VIEW_GUNCONTROL,
              -1,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            ledger.forceFunds(1000);
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_NOIR,
              VIEW_TAXES,
              VIEW_CEOSALARY,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            makelawyer = true;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_ROMANCE,
              VIEW_SEXUALFREEDOM,
              VIEW_JUSTICES,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            hasmaps = true;
            erase();
            await checkMovieInspiration(
              movieodds,
              GENRE_SPY,
              VIEW_LIBERALCRIMESQUAD,
              VIEW_JUSTICES,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
        case 9:
          if (c == Key.a) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 2);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 2);
            newcr.setSkill(SKILL_SECURITY, newcr.getSkill(SKILL_SECURITY) + 2);
            newcr.setSkill(SKILL_STEALTH, newcr.getSkill(SKILL_STEALTH) + 2);
            newcr.type = CREATURE_THIEF;
            newcr.typeIdname = "CREATURE_THIEF";
            base = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
            ledger.forceFunds(ledger.getFunds() + 500);
            final newa = Armor(
              this,
              armorTypes[armorTypeIndex("ARMOR_BLACKCLOTHES")],
              1,
              1,
            );
            newcr.giveArmor(newa, null);
            erase();
            await checkMovieInspiration(
              movieodds * 4 ~/ 2,
              GENRE_SPY,
              VIEW_CEOSALARY,
              VIEW_CORPORATECULTURE,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.b) {
            newcr.setSkill(SKILL_RIFLE, newcr.getSkill(SKILL_RIFLE) + 2);
            newcr.setSkill(SKILL_PISTOL, newcr.getSkill(SKILL_PISTOL) + 2);
            newcr.setSkill(
              SKILL_STREETSENSE,
              newcr.getSkill(SKILL_STREETSENSE) + 2,
            );
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 2);
            newcr.adjustAttribute(ATTRIBUTE_HEALTH, 2);
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 2);
            newcr.type = CREATURE_GANGMEMBER;
            newcr.typeIdname = "CREATURE_GANGMEMBER";
            base = SITE_BUSINESS_CRACKHOUSE;
            recruits = RECRUITS_GANG;
            erase();
            await checkMovieInspiration(
              movieodds * 4 ~/ 2,
              GENRE_NOIR,
              VIEW_GUNCONTROL,
              VIEW_PRISONS,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.c) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 4);
            newcr.setSkill(SKILL_SCIENCE, newcr.getSkill(SKILL_SCIENCE) + 2);
            newcr.setSkill(
              SKILL_COMPUTERS,
              newcr.getSkill(SKILL_COMPUTERS) + 2,
            );
            newcr.setSkill(SKILL_WRITING, newcr.getSkill(SKILL_WRITING) + 2);
            newcr.setSkill(SKILL_TEACHING, newcr.getSkill(SKILL_TEACHING) + 2);
            newcr.setSkill(SKILL_BUSINESS, newcr.getSkill(SKILL_BUSINESS) + 1);
            newcr.setSkill(SKILL_LAW, newcr.getSkill(SKILL_LAW) + 1);
            newcr.type = CREATURE_COLLEGESTUDENT;
            newcr.typeIdname = "CREATURE_COLLEGESTUDENT";
            base = SITE_RESIDENTIAL_APARTMENT;
            ledger.forceFunds(ledger.getFunds() + 200);
            erase();
            await checkMovieInspiration(
              movieodds * 4 ~/ 2,
              GENRE_SPACEOPERA,
              VIEW_GENETICS,
              VIEW_PATRIOTISM,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.d) {
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 1);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            newcr.adjustAttribute(ATTRIBUTE_HEALTH, 2);
            newcr.setSkill(SKILL_FIRSTAID, newcr.getSkill(SKILL_FIRSTAID) + 2);
            newcr.setSkill(
              SKILL_STREETSENSE,
              newcr.getSkill(SKILL_STREETSENSE) + 2,
            );
            newcr.type = CREATURE_HSDROPOUT;
            newcr.typeIdname = "CREATURE_HSDROPOUT";
            base = SITE_RESIDENTIAL_SHELTER;
            newcr.adjustAttribute(ATTRIBUTE_HEART, 1);
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 1);
            newcr.adjustAttribute(ATTRIBUTE_AGILITY, 1);
            newcr.adjustAttribute(ATTRIBUTE_STRENGTH, 1);
            newcr.adjustAttribute(ATTRIBUTE_HEALTH, 1);
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 1);
            erase();
            await checkMovieInspiration(
              movieodds * 4 ~/ 2,
              GENRE_NOIR,
              VIEW_SEXUALFREEDOM,
              VIEW_PATRIOTISM,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
          if (c == Key.e) {
            newcr.adjustAttribute(ATTRIBUTE_CHARISMA, 2);
            newcr.adjustAttribute(ATTRIBUTE_INTELLIGENCE, 2);
            newcr.setSkill(SKILL_LAW, newcr.getSkill(SKILL_LAW) + 1);
            newcr.setSkill(SKILL_WRITING, newcr.getSkill(SKILL_WRITING) + 1);
            newcr.setSkill(
              SKILL_PERSUASION,
              newcr.getSkill(SKILL_PERSUASION) + 2,
            );
            newcr.type = CREATURE_POLITICALACTIVIST;
            newcr.typeIdname = "CREATURE_POLITICALACTIVIST";
            base = SITE_RESIDENTIAL_TENEMENT;
            ledger.forceFunds(ledger.getFunds() + 50);
            newcr.juice += 50;
            erase();
            await checkMovieInspiration(
              movieodds * 4 ~/ 2,
              GENRE_WAR,
              VIEW_FREESPEECH,
              VIEW_ELECTIONS,
              ALIGN_ARCHCONSERVATIVE,
              INSPIRATION_BEGINNING,
              q,
              1,
            );
          }
      }
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(2, 2);
    addText("A NEW CONSERVATIVE ERA", gameLog);
    gameLog.newline();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(4, 2);
    addText("The Year is ", gameLog);
    addText(year, gameLog);
    addText(".", gameLog);
    move(6, 2);
    gameLog.newline();
    addText("Conservative President ", gameLog);
    final president = FixedText(80);
    generateName(president, GENDER_WHITEMALEPATRIARCH);
    addText(president, gameLog);
    addText(" ends his second term with approval", gameLog);
    move(7, 2);
    gameLog.newline();
    addText(
      "ratings in the high 70s, and is succeeded by hardcore Arch-Conservative",
      gameLog,
    );
    move(8, 2);
    gameLog.newline();
    addText(execName[EXEC_PRESIDENT], gameLog);
    addText(".", gameLog);
    gameLog.nextMessage();
    move(10, 2);
    addText(
      "With Conservatives sweeping into power in the House of Representatives",
      gameLog,
    );
    move(11, 2);
    gameLog.newline();
    addText(
      "and Senate, and a Conservative majority in the Supreme Court of the",
      gameLog,
    );
    move(12, 2);
    gameLog.newline();
    addText(
      "United States, commentators are hailing it as the beginning of a new",
      gameLog,
    );
    move(13, 2);
    gameLog.newline();
    addText("Conservative era.", gameLog);
    gameLog.nextMessage();
    move(15, 2);
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    addText("President ", gameLog);
    addText(execName[EXEC_PRESIDENT], gameLog);
    addText(" has asked the new Congress to move quickly", gameLog);
    move(16, 2);
    gameLog.newline();
    addText("to rubber stamp his radical Arch-Conservative agenda. ", gameLog);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("The left seems", gameLog);
    gameLog.newline();
    move(17, 2);
    addText(
      "powerless to stop this imminent trampling of Liberal Sanity and Justice.",
      gameLog,
    );
    gameLog.nextMessage();
    move(19, 2);
    addText("In this dark time, the Liberal Crime Squad is born...", gameLog);
    gameLog.nextMessage();
    await getKey();
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText("What is your name to the People?");
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(1, 0);
    addText("Press enter to be known by your real name instead.");
    await enterName(
      2,
      0,
      newcr.name,
      CREATURE_NAMELEN,
      newcr.properName.toString(),
    );
    pool.add(newcr);
    makeWorld(hasmaps);
    if (endGameState != 0 && laws[LAW_BIODIVERSITY] == -2) {
      for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
        if (locations[l].type == SITE_INDUSTRY_WAREHOUSE) {
          locations[l].renting = RENTING_CCS;
        }
      }
    }
    if (civilwarcherry > 0) {
      await initializeRevolutionaryArmies("Revolutionary_Armies.txt");
    }
    final newsq = Squad();
    newsq.id = 0;
    nextSquadId++;
    newsq.squad[0] = newcr;
    newcr.squadId = 0;
    newsq.name.setText("The Liberal Crime Squad");
    for (int l = 0; l < locations.length; l++) {
      if (locations[l].type == base) {
        newcr.base = l;
        newcr.location = l;
        if (startcar != null) {
          startcar.setLocation(l);
        }
        switch (base) {
          case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
            locations[l].renting = 500;
          case SITE_RESIDENTIAL_APARTMENT:
            locations[l].renting = 200;
          case SITE_RESIDENTIAL_TENEMENT:
            locations[l].renting = 100;
          case SITE_BUSINESS_CRACKHOUSE:
            locations[l].renting = RENTING_PERMANENT;
            locations[l].compoundStores += 100;
        }
        locations[l].newrental = 1;
        switch (recruits) {
          case RECRUITS_GANG:
            for (int i = 0; i < 4; i++) {
              final recruit = Creature(this);
              await makeCreature(recruit, CREATURE_GANGMEMBER);
              if (recruit.getWeapon().getItemtypename() ==
                      "WEAPON_AUTORIFLE_AK47" ||
                  recruit.getWeapon().getItemtypename() == "WEAPON_SMG_MP5" ||
                  !recruit.isArmed()) {
                final w = Weapon(
                  this,
                  weaponTypes[weaponTypeIndex("WEAPON_SEMIPISTOL_9MM")],
                  1,
                );
                recruit.giveWeapon(w, null);
                final c = Clip(this, clipTypes[clipTypeIndex("CLIP_9")], 4);
                recruit.takeClips(c, 4);
                recruit.reload(false);
              }
              recruit.align = ALIGN_LIBERAL;
              recruit.setAttribute(
                ATTRIBUTE_HEART,
                recruit.getAttribute(ATTRIBUTE_HEART, false) +
                    recruit.getAttribute(ATTRIBUTE_WISDOM, false) ~/ 2,
              );
              recruit.setAttribute(
                ATTRIBUTE_WISDOM,
                recruit.getAttribute(ATTRIBUTE_WISDOM, false) ~/ 2,
              );
              recruit.nameCreature();
              recruit.name.setText(recruit.properName.toString());
              recruit.location = l;
              recruit.base = l;
              recruit.hireId = newcr.id;
              newsq.squad[i + 1] = recruit;
              recruit.squadId = newsq.id;
              pool.add(recruit);
            }
        }
        break;
      }
    }
    squads.add(newsq);
    activeSquad = newsq;
    if (makelawyer) {
      final lawyer = Creature(this);
      await makeCreature(lawyer, CREATURE_LAWYER);
      // opposite sex by default, same sex if the option was chosen that mentions
      // homosexuality
      if (gaylawyer) {
        lawyer.genderConservative = lawyer.genderLiberal =
            newcr.genderConservative;
      } else {
        if (newcr.genderConservative == GENDER_MALE) {
          lawyer.genderLiberal = lawyer.genderConservative = GENDER_FEMALE;
        }
        if (newcr.genderConservative == GENDER_FEMALE) {
          lawyer.genderLiberal = lawyer.genderConservative = GENDER_MALE;
        }
      }
      // Ensure the lawyer has good heart/wisdom stats
      if (lawyer.getAttribute(ATTRIBUTE_HEART, false) <
          newcr.getAttribute(ATTRIBUTE_HEART, false) - 2) {
        lawyer.setAttribute(
          ATTRIBUTE_HEART,
          newcr.getAttribute(ATTRIBUTE_HEART, false) - 2,
        );
      }
      lawyer.setAttribute(ATTRIBUTE_WISDOM, 1);
      lawyer.nameCreature();
      lawyer.flag |= CREATUREFLAG_SLEEPER;
      lawyer.flag |= CREATUREFLAG_LOVESLAVE;
      lawyer.align = ALIGN_LIBERAL;
      lawyer.infiltration = 0.300000012;
      lawyer.age = 28;
      locations[lawyer.workLocation].mapped = true;
      lawyer.hireId = newcr.id;
      pool.add(lawyer);
      lawyer.location = lawyer.base = lawyer.workLocation;
    }
    await uniqueCreatures.initialize();
    terraVitaeJuice = 0;
  }

  Future<void> initializeLobbies(String filename) async {
    final line = FixedText(10000);
    final currentName = FixedText(200);
    int i = 0;
    int j = 0;
    int k = 0;
    int lobbystarted = 0;
    int currentid = -1;
    int hascreatures = 0;
    int haslocations = 0;
    int haslaws = 0;
    int hasmaxliberal = 0;
    int hasspectrum = 0;
    int hasmaxcons = 0;
    int nightmarelobbies = 0;
    int alignsteps = 0;
    int conssteps = 0;
    int linelength = 0;
    Lobby? newLobby;
    final path = 'art/$filename';
    if (!content.containsKey(path)) {
      return;
    }
    for (final row in _dataLines(readText(path))) {
      line.setText(row);
      linelength = line.length;
      for (i = 0; i < 200; i++) {
        currentName[i] = 0;
      }
      i = 0;
      j = 0;
      lobbystarted = 0;
      for (; i < linelength; i++) {
        if (line[i] != Key.space && line[i] != Key.tab) {
          currentName[j] = line[i];
          j++;
        } else {
          currentName[j] = 0;
          j = 0;
          if (lobbystarted == 0) {
            newLobby = Lobby();
            newLobby.lobbyName.setText(currentName.toString());
            lobbystarted = 1;
            hascreatures = 0;
            haslocations = 0;
            haslaws = 0;
            hasmaxliberal = 0;
            hasmaxcons = 0;
            hasspectrum = 0;
            // Removing underscores from lobby names
            for (k = 0; k < CREATURE_NAMELEN; k++) {
              if (newLobby.lobbyName[k] == 95) {
                newLobby.lobbyName[k] = Key.space;
              }
            }
            // Housekeeping
            for (k = 0; k < CREATURENUM; k++) {
              newLobby.lobbyCreatures[k] = 0;
            }
            for (k = 0; k < SITENUM; k++) {
              newLobby.lobbyLocations[k] = 0;
            }
            for (k = 0; k < LAWNUM; k++) {
              newLobby.lobbyLaws[k] = 0;
            }
          } else {
            if (currentName.toString().compareTo("L+") == 0) {
              if (hasmaxliberal == 0) {
                newLobby!.alignmentMaxLiberal = ALIGN_ELITELIBERAL;
                hasmaxliberal = 1;
              } else if (hasmaxcons == 0 &&
                  newLobby!.alignmentMaxLiberal == ALIGN_ELITELIBERAL) {
                newLobby.alignmentMaxConservative = ALIGN_ELITELIBERAL;
                hasmaxcons = 1;
              } else {
                newLobby!.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              }
            } else if (currentName.toString().compareTo("L") == 0) {
              if (hasmaxliberal == 0) {
                newLobby!.alignmentMaxLiberal = ALIGN_LIBERAL;
                hasmaxliberal = 1;
                newLobby.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              } else if (hasmaxcons == 0 &&
                  newLobby!.alignmentMaxLiberal >= ALIGN_LIBERAL) {
                newLobby.alignmentMaxConservative = ALIGN_LIBERAL;
                hasmaxcons = 1;
                newLobby.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              } else {
                newLobby!.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              }
            } else if (currentName.toString().compareTo("m") == 0) {
              if (hasmaxliberal == 0) {
                newLobby!.alignmentMaxLiberal = ALIGN_MODERATE;
                hasmaxliberal = 1;
                newLobby.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              } else if (hasmaxcons == 0 &&
                  newLobby!.alignmentMaxLiberal >= ALIGN_MODERATE) {
                newLobby.alignmentMaxConservative = ALIGN_MODERATE;
                hasmaxcons = 1;
                newLobby.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              } else {
                newLobby!.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              }
            } else if (currentName.toString().compareTo("C") == 0) {
              if (hasmaxliberal == 0) {
                newLobby!.alignmentMaxLiberal = ALIGN_CONSERVATIVE;
                hasmaxliberal = 1;
                newLobby.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              } else if (hasmaxcons == 0 &&
                  newLobby!.alignmentMaxLiberal >= ALIGN_CONSERVATIVE) {
                newLobby.alignmentMaxConservative = ALIGN_CONSERVATIVE;
                hasmaxcons = 1;
                newLobby.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              } else {
                newLobby!.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              }
            } else if (currentName.toString().compareTo("C+") == 0) {
              if (hasmaxliberal == 0) {
                newLobby!.alignmentMaxLiberal = ALIGN_ARCHCONSERVATIVE;
                hasmaxliberal = 1;
              } else if (hasmaxcons == 0) {
                newLobby!.alignmentMaxConservative = ALIGN_ARCHCONSERVATIVE;
                hasmaxcons = 1;
              } else {
                newLobby!.spectrum = SPECTRUM_MODERATE;
                hasspectrum = 1;
              }
            } else if (currentName.toString().compareTo("S") == 0) {
              if (hasmaxliberal == 0) {
                newLobby!.alignmentMaxLiberal = ALIGN_STALINIST;
                hasmaxliberal = 1;
                newLobby.spectrum = SPECTRUM_STALINIST;
                hasspectrum = 1;
              } else if (hasmaxcons == 0 &&
                  newLobby!.alignmentMaxLiberal != ALIGN_ARCHCONSERVATIVE) {
                newLobby.alignmentMaxConservative = ALIGN_STALINIST;
                hasmaxcons = 1;
                newLobby.spectrum = SPECTRUM_STALINIST;
                hasspectrum = 1;
              } else {
                newLobby!.spectrum = SPECTRUM_STALINIST;
                hasspectrum = 1;
              }
            } else if (currentName.contains("CREATURE")) {
              currentid = creaturetypeStringToEnum(currentName.toString());
              if (currentid < 0) {
                addText("Bug alert! initialize_lobbies: bad creature type ");
                addText(currentName);
                addText(" for lobby ");
                addText(newLobby!.lobbyName);
                await readKey();
              } else {
                newLobby!.lobbyCreatures[currentid] = 1;
                hascreatures = 1;
              }
            } else if (currentName.contains("SITE") ||
                currentName.contains("Site") ||
                currentName.contains("Location")) {
              currentid = -1;
              if (currentName.contains("RESIDENTIAL_SHELTER") ||
                  currentName.contains("Homeless") ||
                  currentName.contains("Homeless")) {
                currentid = SITE_RESIDENTIAL_SHELTER;
              } else if (currentName.contains("RESIDENTIAL_TENEMENT") ||
                  currentName.contains("Projects")) {
                currentid = SITE_RESIDENTIAL_TENEMENT;
              } else if (currentName.contains("RESIDENTIAL_APARTMENT") ||
                  currentName.contains("University") ||
                  currentName.contains("Apartment") &&
                      !currentName.contains("Upscale")) {
                currentid = SITE_RESIDENTIAL_APARTMENT;
              } else if (currentName.contains(
                    "RESIDENTIAL_APARTMENT_UPSCALE",
                  ) ||
                  currentName.contains("Upscale")) {
                currentid = SITE_RESIDENTIAL_APARTMENT_UPSCALE;
              } else if (currentName.contains("RESIDENTIAL_BOMBSHELTER") ||
                  currentName.contains("Fallout")) {
                currentid = SITE_RESIDENTIAL_BOMBSHELTER;
              } else if (currentName.contains("LABORATORY_COSMETICS") ||
                  currentName.contains("Cosmetics")) {
                currentid = SITE_LABORATORY_COSMETICS;
              } else if (currentName.contains("LABORATORY_GENETIC") ||
                  currentName.contains("Genetics")) {
                currentid = SITE_LABORATORY_GENETIC;
              } else if (currentName.contains("GOVERNMENT_POLICESTATION") ||
                  currentName.contains("Police")) {
                currentid = SITE_GOVERNMENT_POLICESTATION;
              } else if (currentName.contains("GOVERNMENT_COURTHOUSE") ||
                  currentName.contains("Courthouse")) {
                currentid = SITE_GOVERNMENT_COURTHOUSE;
              } else if (currentName.contains("GOVERNMENT_PRISON") ||
                  currentName.contains("Prison")) {
                currentid = SITE_GOVERNMENT_PRISON;
              } else if (currentName.contains("GOVERNMENT_INTELLIGENCEHQ") ||
                  currentName.contains("Intelligence")) {
                currentid = SITE_GOVERNMENT_INTELLIGENCEHQ;
              } else if (currentName.contains("GOVERNMENT_FIRESTATION") ||
                  currentName.contains("Fire")) {
                currentid = SITE_GOVERNMENT_FIRESTATION;
              } else if (currentName.contains("INDUSTRY_SWEATSHOP") ||
                  currentName.contains("Sweatshop")) {
                currentid = SITE_INDUSTRY_SWEATSHOP;
              } else if (currentName.contains("INDUSTRY_POLLUTER") ||
                  currentName.contains("Factory")) {
                currentid = SITE_INDUSTRY_POLLUTER;
              } else if (currentName.contains("INDUSTRY_NUCLEAR") ||
                  currentName.contains("Nuclear")) {
                currentid = SITE_INDUSTRY_NUCLEAR;
              } else if (currentName.contains("INDUSTRY_WAREHOUSE") ||
                  currentName.contains("Warehouse")) {
                currentid = SITE_INDUSTRY_WAREHOUSE;
              } else if (currentName.contains("CORPORATE_HEADQUARTERS") ||
                  currentName.contains("Corporate")) {
                currentid = SITE_CORPORATE_HEADQUARTERS;
              } else if (currentName.contains("CORPORATE_HOUSE") ||
                  currentName.contains("CEO")) {
                currentid = SITE_CORPORATE_HOUSE;
              } else if (currentName.contains("MEDIA_AMRADIO") ||
                  currentName.contains("AM Radio")) {
                currentid = SITE_MEDIA_AMRADIO;
              } else if (currentName.contains("MEDIA_CABLENEWS") ||
                  currentName.contains("Cable") ||
                  currentName.contains("News")) {
                currentid = SITE_MEDIA_CABLENEWS;
              } else if (currentName.contains("BUSINESS_CRACKHOUSE") ||
                  currentName.contains("Crack")) {
                currentid = SITE_BUSINESS_CRACKHOUSE;
              } else if (currentName.contains("BUSINESS_JUICEBAR") ||
                  currentName.contains("Juice")) {
                currentid = SITE_BUSINESS_JUICEBAR;
              } else if (currentName.contains("BUSINESS_CIGARBAR") ||
                  currentName.contains("Gentlemen")) {
                currentid = SITE_BUSINESS_CIGARBAR;
              } else if (currentName.contains("BUSINESS_LATTESTAND") ||
                  currentName.contains("Latte")) {
                currentid = SITE_BUSINESS_LATTESTAND;
              } else if (currentName.contains("BUSINESS_VEGANCOOP") ||
                  currentName.contains("Vegan") ||
                  currentName.contains("Coop") ||
                  currentName.contains("Co-op")) {
                currentid = SITE_BUSINESS_VEGANCOOP;
              } else if (currentName.contains("BUSINESS_INTERNETCAFE") ||
                  currentName.contains("Internet")) {
                currentid = SITE_BUSINESS_INTERNETCAFE;
              } else if (currentName.contains("BUSINESS_BARANDGRILL") ||
                  currentName.contains("Desert")) {
                currentid = SITE_BUSINESS_BARANDGRILL;
              } else if (currentName.contains("OUTDOOR_PUBLICPARK") ||
                  currentName.contains("Park")) {
                currentid = SITE_OUTDOOR_PUBLICPARK;
              } else if (currentName.contains("OUTDOOR_BUNKER") ||
                  currentName.contains("Bunker")) {
                currentid = SITE_OUTDOOR_BUNKER;
              } else if (currentName.contains("GOVERNMENT_ARMYBASE") ||
                  currentName.contains("Army") ||
                  currentName.contains("Military")) {
                currentid = SITE_GOVERNMENT_ARMYBASE;
              } else if (currentName.contains("BUSINESS_BANK") ||
                  currentName.contains("Bank")) {
                currentid = SITE_BUSINESS_BANK;
              } else if (currentName.contains("GOVERNMENT_LIBERAL_PARTY_HQ") ||
                  currentName.contains("Liberal")) {
                currentid = SITE_GOVERNMENT_LIBERAL_PARTY_HQ;
              } else if (currentName.contains("GOVERNMENT_WHITE_HOUSE") ||
                  currentName.contains("White")) {
                currentid = SITE_GOVERNMENT_WHITE_HOUSE;
              } else if (currentName.contains("LABORATORY_SUPERHERO") ||
                  currentName.contains("Super")) {
                currentid = SITE_LABORATORY_SUPERHERO;
              } else if (currentName.contains("RESIDENTIAL_RESERVATION") ||
                  currentName.contains("Reservation") ||
                  currentName.contains("Native") ||
                  currentName.contains("Amerindian") ||
                  currentName.contains("Indian")) {
                currentid = SITE_RESIDENTIAL_RESERVATION;
              } else if (currentName.contains("RESIDENTIAL_MAFIA") ||
                  currentName.contains("Mafia")) {
                currentid = SITE_RESIDENTIAL_MAFIA;
              } else if (currentName.contains("RESIDENTIAL_TERRAVITAE") ||
                  currentName.contains("Vivian") ||
                  currentName.contains("Pines") ||
                  currentName.contains("Terra") &&
                      currentName.contains("House")) {
                currentid = SITE_RESIDENTIAL_TERRAVITAE;
              } else if (currentName.contains("BUSINESS_CHURCH") ||
                  currentName.contains("Church")) {
                currentid = SITE_BUSINESS_CHURCH;
              } else if (currentName.contains("BUSINESS_TERRAVITAE") ||
                  currentName.contains("Office")) {
                currentid = SITE_BUSINESS_TERRAVITAE;
              } else if (currentName.contains("OUTDOOR_PLAZA") ||
                  currentName.contains("Plaza")) {
                currentid = SITE_OUTDOOR_PLAZA;
              } else if (currentName.contains("OUTDOOR_WILDERNESS") ||
                  currentName.contains("Wilderness")) {
                currentid = SITE_OUTDOOR_WILDERNESS;
              } else if (currentName.contains("EVIL_SUPERVILLAIN") ||
                  currentName.contains("Supervillain")) {
                currentid = SITE_EVIL_SUPERVILLAIN;
              } else if (currentName.contains("MEDIA_MOVIES") ||
                  currentName.contains("Movies")) {
                currentid = SITE_MEDIA_MOVIES;
              } else {
                currentid = -1;
              }
              if (currentid < 0) {
                addText("Bug alert! initialize_lobbies: bad location type ");
                addText(currentName);
                addText(" for lobby ");
                addText(newLobby!.lobbyName);
                await readKey();
              } else {
                newLobby!.lobbyLocations[currentid] = 1;
                haslocations = 1;
              }
            } else if (currentName.toString().compareTo("End") == 0) {
              break;
            } else {
              if (haslaws == 0) {
                haslaws = -1;
              }
              if (currentName.contains("SEXUALFREEDOM") ||
                  currentName.contains("Sex")) {
                newLobby!.lobbyLaws[LAW_SEXUALFREEDOM] = 1;
              } else if (currentName.contains("ANIMALRESEARCH") ||
                  currentName.contains("Animal")) {
                newLobby!.lobbyLaws[LAW_ANIMALRESEARCH] = 1;
              } else if (currentName.contains("POLICEBEHAVIOR") ||
                  currentName.contains("Police")) {
                newLobby!.lobbyLaws[LAW_POLICEBEHAVIOR] = 1;
              } else if (currentName.contains("PRIVACY") ||
                  currentName.contains("Privacy")) {
                newLobby!.lobbyLaws[LAW_PRIVACY] = 1;
              } else if (currentName.contains("DEATHPENALTY") ||
                  currentName.contains("Death")) {
                newLobby!.lobbyLaws[LAW_DEATHPENALTY] = 1;
              } else if (currentName.contains("NUCLEARPOWER") ||
                  currentName.contains("Nuclear")) {
                newLobby!.lobbyLaws[LAW_NUCLEARPOWER] = 1;
              } else if (currentName.contains("POLLUTION") ||
                  currentName.contains("Pollution")) {
                newLobby!.lobbyLaws[LAW_POLLUTION] = 1;
              } else if (currentName.contains("LABOR") ||
                  currentName.contains("Labor")) {
                newLobby!.lobbyLaws[LAW_LABOR] = 1;
              } else if (currentName.contains("GAY") ||
                  currentName.contains("LGBT") ||
                  currentName.contains("Gay")) {
                newLobby!.lobbyLaws[LAW_GAY] = 1;
              } else if (currentName.contains("CORPORATE") ||
                  currentName.contains("Corporate")) {
                newLobby!.lobbyLaws[LAW_CORPORATE] = 1;
              } else if (currentName.contains("FREESPEECH") ||
                  currentName.contains("Speech")) {
                newLobby!.lobbyLaws[LAW_FREESPEECH] = 1;
              } else if (currentName.contains("FLAGBURNING") ||
                  currentName.contains("Flag")) {
                newLobby!.lobbyLaws[LAW_FLAGBURNING] = 1;
              } else if (currentName.contains("GUNCONTROL") ||
                  currentName.contains("Gun")) {
                newLobby!.lobbyLaws[LAW_GUNCONTROL] = 1;
              } else if (currentName.contains("TAX") ||
                  currentName.contains("Tax")) {
                newLobby!.lobbyLaws[LAW_TAX] = 1;
              } else if (currentName.contains("WOMEN") ||
                  currentName.contains("Women")) {
                newLobby!.lobbyLaws[LAW_WOMEN] = 1;
              } else if (currentName.contains("CIVILRIGHTS") ||
                  currentName.contains("Civil")) {
                newLobby!.lobbyLaws[LAW_CIVILRIGHTS] = 1;
              } else if (currentName.contains("DRUGS") ||
                  currentName.contains("Drug")) {
                newLobby!.lobbyLaws[LAW_DRUGS] = 1;
              } else if (currentName.contains("IMMIGRATION") ||
                  currentName.contains("Immigration")) {
                newLobby!.lobbyLaws[LAW_IMMIGRATION] = 1;
              } else if (currentName.contains("ELECTIONS") ||
                  currentName.contains("Election")) {
                newLobby!.lobbyLaws[LAW_ELECTIONS] = 1;
              } else if (currentName.contains("MILITARY") ||
                  currentName.contains("Military")) {
                newLobby!.lobbyLaws[LAW_MILITARY] = 1;
              } else if (currentName.contains("UNITEDNATIONS") ||
                  currentName.contains("United") ||
                  currentName.contains("UN")) {
                newLobby!.lobbyLaws[LAW_UNITEDNATIONS] = 1;
              } else if (currentName.contains("PRISONS") ||
                  currentName.contains("Prison")) {
                newLobby!.lobbyLaws[LAW_PRISONS] = 1;
              } else if (currentName.contains("TORTURE") ||
                  currentName.contains("Human")) {
                newLobby!.lobbyLaws[LAW_TORTURE] = 1;
              } else if (currentName.contains("BIODIVERSITY") ||
                  currentName.contains("Biodiversity")) {
                newLobby!.lobbyLaws[LAW_BIODIVERSITY] = 1;
              } else if (currentName.contains("RELIGION") ||
                  currentName.contains("Religi")) {
                newLobby!.lobbyLaws[LAW_RELIGION] = 1;
              } else if (currentName.contains("AMERINDIANS") ||
                  currentName.contains("Amerindian") ||
                  currentName.contains("Native") ||
                  currentName.contains("Indian")) {
                newLobby!.lobbyLaws[LAW_AMERINDIANS] = 1;
              } else if (currentName.contains("SUPERHUMANS") ||
                  currentName.contains("Super")) {
                newLobby!.lobbyLaws[LAW_SUPERHUMANS] = 1;
              } else {
                addText(
                  "Bug alert! initialize_lobbies: bad law (or other command) ",
                );
                addText(currentName);
                addText(" for lobby ");
                addText(newLobby!.lobbyName);
                await readKey();
                if (haslaws == -1) {
                  haslaws = 0;
                }
              }
              if (haslaws == -1) {
                haslaws = 1;
              }
            }
          }
        }
      }
      if ((hascreatures != 0 || haslocations != 0) &&
          haslaws != 0 &&
          hasmaxliberal != 0 &&
          hasmaxcons != 0 &&
          hasspectrum != 0 &&
          lobbystarted != 0) {
        lobbies.add(newLobby!);
      } else if (lobbystarted != 0) {
        addText("Bug alert! initialize_lobbies: lobby ");
        addText(newLobby!.lobbyName);
        addText(" is missing the following elements: ");
        if (hascreatures == 0) {
          addText("creatures, ");
        }
        if (haslocations == 0) {
          addText("locations, ");
        }
        if (haslaws == 0) {
          addText("laws, ");
        }
        if (hasmaxliberal == 0) {
          addText("max liberal alignment, ");
        }
        if (hasmaxcons == 0) {
          addText("max conservative alignment ");
        }
        if (hasspectrum == 0) {
          addText("alignment spectrum ");
        }
        await readKey();
      }
    }
    // First, determine if we are playing in nightmare mode
    nightmarelobbies = 1;
    for (i = 0; i < LAWNUM; i++) {
      if (laws[i] != ALIGN_ARCHCONSERVATIVE) {
        nightmarelobbies = 0;
        break;
      }
    }
    // Initialize the lobbies!
    for (i = 0; i.toUnsigned(32) < lobbies.length; i++) {
      // If nightmare, then everything is max conservative
      if (nightmarelobbies != 0) {
        lobbies[i].alignmentCurrent = lobbies[i].alignmentMaxConservative;
        lobbies[i].influence = 0;
      } else {
        lobbies[i].influence = 20 + rng.draw(40);
        if (lobbies[i].spectrum == SPECTRUM_MODERATE) {
          alignsteps =
              lobbies[i].alignmentMaxLiberal -
              lobbies[i].alignmentMaxConservative;
          j = 0;
          conssteps = 0;
          for (; j < alignsteps; j++) {
            conssteps += rng.draw(4) == 0 ? 1 : 0;
          }
          lobbies[i].alignmentCurrent =
              lobbies[i].alignmentMaxLiberal - conssteps;
        } else {
          int localmax = -1;
          int localmin = -1;
          int localtarget = -1;
          int localresult = -1;
          for (j = 0; j < 2; j++) {
            if (j == 0) {
              localtarget = lobbies[i].alignmentMaxLiberal;
            } else {
              localtarget = lobbies[i].alignmentMaxConservative;
            }
            switch (localtarget) {
              case ALIGN_ELITELIBERAL:
                localresult = 2;
              case ALIGN_STALINIST:
                localresult = 1;
              case ALIGN_ARCHCONSERVATIVE:
                localresult = 0;
              default:
                addText("initialize_lobbies: lobby ");
                addText(lobbies[i].lobbyName);
                addText(
                  " is of L+ - S - C+ spectrum, but a max or min aligment not on this spectrum!",
                );
                await readKey();
                endGame(1);
            }
            if (j == 0) {
              localmax = localresult;
            } else {
              localmin = localresult;
            }
          }
          alignsteps = localmax - localmin;
          j = 0;
          conssteps = 0;
          for (; j < alignsteps; j++) {
            conssteps += rng.draw(4) == 0 ? 1 : 0;
          }
          switch (localmax - conssteps) {
            case 2:
              lobbies[i].alignmentCurrent = ALIGN_ELITELIBERAL;
            case 1:
              lobbies[i].alignmentCurrent = ALIGN_STALINIST;
            case 0:
              lobbies[i].alignmentCurrent = ALIGN_ARCHCONSERVATIVE;
            default:
              addText("initialize_lobbies: lobby ");
              addText(lobbies[i].lobbyName);
              addText(
                " is of L+ - S - C+ spectrum, but a max or min aligment not on this spectrum!",
              );
              endGame(1);
          }
        }
      }
    }
  }

  Future<void> initializeRevolutionaryArmies(String filename) async {
    final line = FixedText(10000);
    RevolutionaryArmy? newArmy;
    int errorcount = 0;
    int a = 0;
    int totalpercent = 0;
    final path = 'art/$filename';
    if (!content.containsKey(path)) {
      addText("Civil War mode armies cannot be initialized. Army file ");
      addText(filename);
      addText(" not found!");
      endGame(1);
    }
    // If we're still here, then there are softcoded armies
    for (final row in _dataLines(readText(path))) {
      line.setText(row);
      if (line[0] == 35) {
        continue;
      } else if (line.toString().compareTo("") == 0) {
        continue;
      } else if (line.contains("NewArmy ")) {
        int l = 0;
        newArmy = RevolutionaryArmy();
        final armyName = line.toString().substring("NewArmy XX ".length);
        final length = armyName.indexOf(RegExp(r'[\r\n]'));
        final name = textSlice(armyName, 0, length);
        if (name.isEmpty || name.length >= 40) {
          addText("Bad revolutionary army name.");
          endGame(EXIT_FAILURE);
        }
        newArmy.name.setText(name);
        if (line.contains("C+")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE;
          }
          newArmy.lcsAlignment = -1;
          newArmy.ccsAlignment = 1;
          newArmy.tvAlignment = -1;
        } else if (line.contains("C=")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_CONSERVATIVE;
          }
        } else if (line.contains("m=")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_MODERATE;
          }
        } else if (line.contains("L=")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_LIBERAL;
          }
        } else if (line.contains("L+")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_ELITELIBERAL;
          }
          newArmy.lcsAlignment = 1;
          newArmy.ccsAlignment = -1;
        } else if (line.contains("S+")) {
          for (l = 0; l < LAWNUM; l++) {
            if (stalinView(l, true)) {
              newArmy.laws[l] = ALIGN_ELITELIBERAL;
            } else {
              newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE;
            }
          }
          newArmy.lcsAlignment = -1;
          newArmy.ccsAlignment = -1;
          newArmy.tvAlignment = -1;
        } else if (line.contains("S=")) {
          for (l = 0; l < LAWNUM; l++) {
            if (stalinView(l, true)) {
              newArmy.laws[l] = ALIGN_LIBERAL;
            } else {
              newArmy.laws[l] = ALIGN_CONSERVATIVE;
            }
          }
        } else if (line.contains("S-")) {
          for (l = 0; l < LAWNUM; l++) {
            if (stalinView(l, true)) {
              newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE;
            } else {
              newArmy.laws[l] = ALIGN_ELITELIBERAL;
            }
          }
        } else if (line.contains("C/")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_CONSERVATIVE;
          }
          if ((l = LAW_FREESPEECH) != 0 ||
              (l = LAW_FLAGBURNING) != 0 ||
              l == LAW_RELIGION) {
            newArmy.laws[l]++;
          } else if (l == LAW_GUNCONTROL) {
            newArmy.laws[l]--;
          }
        } else if (line.contains("m/")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_MODERATE;
          }
          if ((l = LAW_FREESPEECH) != 0 ||
              (l = LAW_FLAGBURNING) != 0 ||
              l == LAW_RELIGION) {
            newArmy.laws[l]++;
          } else if (l == LAW_GUNCONTROL) {
            newArmy.laws[l]--;
          }
        } else if (line.contains("L/")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_LIBERAL;
          }
          if ((l = LAW_FREESPEECH) != 0 ||
              (l = LAW_FLAGBURNING) != 0 ||
              l == LAW_RELIGION) {
            newArmy.laws[l]++;
          } else if (l == LAW_GUNCONTROL) {
            newArmy.laws[l]--;
          }
        } else if (line.contains("N+")) {
          for (l = 0; l < LAWNUM; l++) {
            if (l == LAW_GUNCONTROL ||
                l == LAW_MILITARY ||
                l == LAW_NUCLEARPOWER) {
              newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE;
            } else {
              newArmy.laws[l] = ALIGN_ELITELIBERAL;
            }
          }
          newArmy.ccsAlignment = -1;
          newArmy.corpAlignment = -1;
          newArmy.tvAlignment = 1;
        } else if (line.contains("N=")) {
          for (l = 0; l < LAWNUM; l++) {
            if (l == LAW_GUNCONTROL ||
                l == LAW_MILITARY ||
                l == LAW_NUCLEARPOWER) {
              newArmy.laws[l] = ALIGN_CONSERVATIVE;
            } else {
              newArmy.laws[l] = ALIGN_LIBERAL;
            }
          }
        } else if (line.contains("N-")) {
          for (l = 0; l < LAWNUM; l++) {
            if (l == LAW_GUNCONTROL ||
                l == LAW_MILITARY ||
                l == LAW_NUCLEARPOWER) {
              newArmy.laws[l] = ALIGN_ELITELIBERAL;
            } else {
              newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE;
            }
          }
          newArmy.ccsAlignment = 1;
          newArmy.corpAlignment = 1;
          newArmy.tvAlignment = -1;
        } else if (line.contains("R=")) {
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE + rng.draw(5);
          }
        } else if (line.contains("R+")) {
          for (l = 0; l < LAWNUM; l++) {
            if (rng.draw(2) != 0) {
              newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE;
            } else {
              newArmy.laws[l] = ALIGN_ELITELIBERAL;
            }
          }
        } else {
          addText("NewArmy command ");
          addText(line);
          addText(" has bad starting alignment.");
          errorcount++;
          await readKey();
          for (l = 0; l < LAWNUM; l++) {
            newArmy.laws[l] = ALIGN_ARCHCONSERVATIVE + rng.draw(5);
          }
        }
      } else if (line.contains("LAW_")) {
        int newlaw = -1;
        int lawvalue = LAWNUM + 666;
        if (line.contains("LAW_SEXUALFREEDOM")) {
          newlaw = LAW_SEXUALFREEDOM;
        } else if (line.contains("LAW_ANIMALRESEARCH")) {
          newlaw = LAW_ANIMALRESEARCH;
        } else if (line.contains("LAW_POLICEBEHAVIOR")) {
          newlaw = LAW_POLICEBEHAVIOR;
        } else if (line.contains("LAW_PRIVACY")) {
          newlaw = LAW_PRIVACY;
        } else if (line.contains("LAW_DEATHPENALTY")) {
          newlaw = LAW_DEATHPENALTY;
        } else if (line.contains("LAW_NUCLEARPOWER")) {
          newlaw = LAW_NUCLEARPOWER;
        } else if (line.contains("LAW_POLLUTION")) {
          newlaw = LAW_POLLUTION;
        } else if (line.contains("LAW_LABOR")) {
          newlaw = LAW_LABOR;
        } else if (line.contains("LAW_GAY")) {
          newlaw = LAW_GAY;
        } else if (line.contains("LAW_CORPORATE")) {
          newlaw = LAW_CORPORATE;
        } else if (line.contains("LAW_FREESPEECH")) {
          newlaw = LAW_FREESPEECH;
        } else if (line.contains("LAW_FLAGBURNING")) {
          newlaw = LAW_FLAGBURNING;
        } else if (line.contains("LAW_GUNCONTROL")) {
          newlaw = LAW_GUNCONTROL;
        } else if (line.contains("LAW_TAX")) {
          newlaw = LAW_TAX;
        } else if (line.contains("LAW_WOMEN")) {
          newlaw = LAW_WOMEN;
        } else if (line.contains("LAW_CIVILRIGHTS")) {
          newlaw = LAW_CIVILRIGHTS;
        } else if (line.contains("LAW_DRUGS")) {
          newlaw = LAW_DRUGS;
        } else if (line.contains("LAW_IMMIGRATION")) {
          newlaw = LAW_IMMIGRATION;
        } else if (line.contains("LAW_ELECTIONS")) {
          newlaw = LAW_ELECTIONS;
        } else if (line.contains("LAW_MILITARY")) {
          newlaw = LAW_MILITARY;
        } else if (line.contains("LAW_UNITEDNATIONS")) {
          newlaw = LAW_UNITEDNATIONS;
        } else if (line.contains("LAW_PRISONS")) {
          newlaw = LAW_PRISONS;
        } else if (line.contains("LAW_TORTURE")) {
          newlaw = LAW_TORTURE;
        } else if (line.contains("LAW_BIODIVERSITY")) {
          newlaw = LAW_BIODIVERSITY;
        } else if (line.contains("LAW_RELIGION")) {
          newlaw = LAW_RELIGION;
        } else if (line.contains("LAW_AMERINDIANS")) {
          newlaw = LAW_AMERINDIANS;
        } else if (line.contains("LAW_SUPERHUMANS")) {
          newlaw = LAW_SUPERHUMANS;
        } else {
          addText("Revolutionary_Armies.txt has bad law name in ");
          addText(line);
          errorcount++;
          await readKey();
        }
        if (line.contains("C+")) {
          lawvalue = ALIGN_ARCHCONSERVATIVE;
        } else if (line.contains("C=")) {
          lawvalue = ALIGN_CONSERVATIVE;
        } else if (line.contains("m=")) {
          lawvalue = ALIGN_MODERATE;
        } else if (line.contains("L=")) {
          lawvalue = ALIGN_LIBERAL;
        } else if (line.contains("L+")) {
          lawvalue = ALIGN_ELITELIBERAL;
        } else {
          addText("Revolutionary_Armies.txt has bad law alignment in ");
          addText(line);
          errorcount++;
          await readKey();
        }
        if (newlaw < 0 || lawvalue >= LAWNUM) {
          continue;
        } else {
          newArmy!.laws[newlaw] = lawvalue;
        }
      } else if (line.contains("CREATURE_")) {
        final creatureName = FixedText(10000);
        int i = 0;
        int creatureid = -1;
        for (i = 0; line[i] != Key.space && line[i] != 0; i++) {
          creatureName[i] = line[i];
        }
        creatureName[i] = 0;
        creatureid = creaturetypeStringToEnum(creatureName.toString());
        if (creatureid < 0 || creatureid >= CREATURENUM) {
          addText("Revolutionary_Armies.txt has bad creature type in ");
          addText(line);
          errorcount++;
          await readKey();
          continue;
        }
        if (line.contains(String.fromCharCode(Key.plus))) {
          newArmy!.creatures[creatureid] = 1;
        } else if (line.contains(String.fromCharCode(Key.minus))) {
          newArmy!.creatures[creatureid] = 0;
        } else {
          addText("Revolutionary_Armies.txt has bad creature influence in ");
          addText(line);
          errorcount++;
          await readKey();
          continue;
        }
      } else if (line.contains("FACTION_")) {
        int direction = 666;
        if (line.contains(String.fromCharCode(Key.plus))) {
          direction = 1;
        } else if (line.contains(String.fromCharCode(61))) {
          direction = 0;
        } else if (line.contains(String.fromCharCode(Key.minus))) {
          direction = -1;
        } else {
          addText("Revolutionary_Armies.txt has bad faction influence in ");
          addText(line);
          errorcount++;
          await readKey();
          continue;
        }
        if (line.contains("LCS")) {
          newArmy!.lcsAlignment = direction;
          newArmy.movieViews[VIEW_LIBERALCRIMESQUAD] = 1;
          newArmy.movieViews[VIEW_LIBERALCRIMESQUADPOS] = 1;
        } else if (line.contains("CCS")) {
          newArmy!.ccsAlignment = direction;
          newArmy.creatures[CREATURE_CCS_VIGILANTE] = 1;
          newArmy.creatures[CREATURE_CCS_MOLOTOV] = 1;
          newArmy.creatures[CREATURE_CCS_SNIPER] = 1;
          newArmy.movieViews[VIEW_GUNCONTROL] = 1;
          newArmy.movieViews[VIEW_CONSERVATIVECRIMESQUAD] = 1;
          newArmy.movieViews[VIEW_INTELLIGENCE] = 1;
        } else if (line.contains("CHURCH")) {
          newArmy!.churchAlignment = direction;
          newArmy.creatures[CREATURE_HICK] = 1;
          newArmy.creatures[CREATURE_BRIDE] = 1;
          newArmy.creatures[CREATURE_GROOM] = 1;
          newArmy.movieViews[VIEW_GAY] = 1;
          newArmy.movieViews[VIEW_RELIGION] = 1;
        } else if (line.contains("CIA")) {
          newArmy!.ciaAlignment = direction;
          newArmy.creatures[CREATURE_AGENT] = 1;
          newArmy.movieViews[VIEW_INTELLIGENCE] = 1;
          newArmy.movieViews[VIEW_TORTURE] = 1;
          newArmy.movieViews[VIEW_PATRIOTISM] = 1;
        } else if (line.contains("CORP")) {
          newArmy!.corpAlignment = direction;
          newArmy.creatures[CREATURE_MERC] = 1;
          newArmy.movieViews[VIEW_CORPORATECULTURE] = 1;
          newArmy.movieViews[VIEW_CEOSALARY] = 1;
          newArmy.movieViews[VIEW_TAXES] = 1;
        } else if (line.contains("FIRE")) {
          newArmy!.firemenAlignment = direction;
          newArmy.creatures[CREATURE_FIREFIGHTER] = 1;
          newArmy.movieViews[VIEW_FREESPEECH] = 1;
          newArmy.movieViews[VIEW_ELECTIONS] = 1;
        } else if (line.contains("GANG")) {
          newArmy!.gangAlignment = direction;
          newArmy.creatures[CREATURE_GANGMEMBER] = 1;
          newArmy.movieViews[VIEW_DRUGS] = 1;
          newArmy.movieViews[VIEW_GUNCONTROL] = 1;
          newArmy.movieViews[VIEW_CIVILRIGHTS] = 1;
        } else if (line.contains("RADIO")) {
          newArmy!.amradioAlignment = direction;
          newArmy.creatures[CREATURE_HICK] = 1;
          newArmy.movieViews[VIEW_FREESPEECH] = 1;
          newArmy.movieViews[VIEW_AMRADIO] = 1;
          newArmy.movieViews[VIEW_CIVILRIGHTS] = 1;
        } else if (line.contains("CABLE")) {
          newArmy!.cablenewsAlignment = direction;
          newArmy.creatures[CREATURE_HICK] = 1;
          newArmy.movieViews[VIEW_FREESPEECH] = 1;
          newArmy.movieViews[VIEW_CABLENEWS] = 1;
          newArmy.movieViews[VIEW_WOMEN] = 1;
        } else if (line.contains("ICA")) {
          newArmy!.icaAlignment = direction;
          newArmy.creatures[CREATURE_AGENCYASSASSIN] = 1;
          newArmy.movieViews[VIEW_CORPORATECULTURE] = 1;
          newArmy.movieViews[VIEW_GUNCONTROL] = 1;
          newArmy.movieViews[VIEW_DEATHPENALTY] = 1;
        } else if (line.contains("MAFIA")) {
          newArmy!.mafiaAlignment = direction;
          newArmy.creatures[CREATURE_MAFIA_GOON] = 1;
          newArmy.creatures[CREATURE_MAFIA_HITMAN] = 1;
          newArmy.creatures[CREATURE_MAFIA_YOYIMBO] = 1;
          newArmy.creatures[CREATURE_MAFIA_LADY] = 1;
          newArmy.movieViews[VIEW_ELECTIONS] = 1;
          newArmy.movieViews[VIEW_DRUGS] = 1;
          newArmy.movieViews[VIEW_CIVILRIGHTS] = 1;
        } else if (line.contains("POLICE")) {
          newArmy!.policeAlignment = direction;
          newArmy.creatures[CREATURE_SWAT] = 1;
          newArmy.creatures[CREATURE_SEAL] = 1;
          newArmy.creatures[CREATURE_SOLDIER] = 1;
          newArmy.movieViews[VIEW_POLICEBEHAVIOR] = 1;
          newArmy.movieViews[VIEW_JUSTICES] = 1;
          newArmy.movieViews[VIEW_PRISONS] = 1;
        } else if (line.contains("DEATH")) {
          newArmy!.deathsquadAlignment = direction;
          newArmy.creatures[CREATURE_DEATHSQUAD] = 1;
          newArmy.creatures[CREATURE_SEAL] = 1;
          newArmy.creatures[CREATURE_SOLDIER] = 1;
          newArmy.movieViews[VIEW_POLICEBEHAVIOR] = 1;
          newArmy.movieViews[VIEW_DEATHPENALTY] = 1;
          newArmy.movieViews[VIEW_JUSTICES] = 1;
        } else if (line.contains("SUPERHERO")) {
          newArmy!.superheroAlignment = direction;
          newArmy.creatures[CREATURE_SUPERHERO] = 1;
          newArmy.movieViews[VIEW_POLICEBEHAVIOR] = 1;
          newArmy.movieViews[VIEW_SUPERHUMANS] = 1;
          newArmy.movieViews[VIEW_PRISONS] = 1;
        } else if (line.contains("SUPERCRIME") ||
            line.contains("SUPERCRIMINAL")) {
          newArmy!.supercrookAlignment = direction;
          newArmy.creatures[CREATURE_SUPERCRIMINAL] = 1;
          newArmy.movieViews[VIEW_SUPERHUMANS] = 1;
          newArmy.movieViews[VIEW_GUNCONTROL] = 1;
        } else if (line.contains("SUPERVILLAIN")) {
          newArmy!.supervillainAlignment = direction;
          newArmy.creatures[CREATURE_SUPERCRIMINAL] = 1;
          newArmy.creatures[CREATURE_SUPERMINION] = 1;
          newArmy.movieViews[VIEW_SUPERHUMANS] = 1;
          newArmy.movieViews[VIEW_CONSERVATIVECRIMESQUAD] = 1;
          newArmy.movieViews[VIEW_GENETICS] = 1;
        } else if (line.contains("SPORT")) {
          newArmy!.sportsteamAlignment = direction;
          newArmy.creatures[CREATURE_COLLEGESTUDENT] = 1;
          newArmy.creatures[CREATURE_CHEERLEADER] = 1;
          newArmy.creatures[CREATURE_FOOTBALLCOACH] = 1;
          newArmy.creatures[CREATURE_MARTIALARTIST] = 1;
          newArmy.movieViews[VIEW_ATHLETICS] = 1;
          newArmy.movieViews[VIEW_GENETICS] = 1;
          newArmy.movieViews[VIEW_ANIMALRESEARCH] = 1;
        } else if (line.contains("TV")) {
          newArmy!.tvAlignment = direction;
          newArmy.creatures[CREATURE_TERRAVITAE_AGENT] = 1;
          newArmy.creatures[CREATURE_TERRAVITAE_SPOUSE] = 1;
          newArmy.creatures[CREATURE_TERRAVITAE_STUDENT] = 1;
          newArmy.movieViews[VIEW_TERRAVITAE] = 1;
          newArmy.movieViews[VIEW_BIODIVERSITY] = 1;
          newArmy.movieViews[VIEW_SEXUALFREEDOM] = 1;
          newArmy.movieViews[VIEW_AMERINDIANS] = 1;
        } else if (line.contains("MURDER")) {
          newArmy!.murdererAlignment = direction;
          newArmy.creatures[CREATURE_MURDERER] = 1;
          newArmy.movieViews[VIEW_GUNCONTROL] = 1;
          newArmy.movieViews[VIEW_SEXUALFREEDOM] = 1;
        } else {
          addText("Revolutionary_Armies.txt has bad faction name in ");
          addText(line);
          errorcount++;
          await readKey();
          continue;
        }
      } else if (line.contains("Lobby")) {
        int direction = 666;
        int lobbyid = -1;
        int c = 0;
        if (line.contains(String.fromCharCode(Key.plus))) {
          direction = 1;
        } else if (line.contains(String.fromCharCode(61))) {
          direction = 0;
        } else if (line.contains(String.fromCharCode(Key.minus))) {
          direction = -1;
        } else {
          addText("Revolutionary_Armies.txt has bad lobby influence in ");
          addText(line);
          errorcount++;
          await readKey();
          continue;
        }
        final name = line.length >= 8 ? line.slice(8).toString() : "";
        lobbyid = armyLobbyIndex(name);
        if (lobbyid < 0) {
          addText("Revolutionary_Armies.txt does not match lobby requested: ");
          addText(line);
          errorcount++;
          await readKey();
          continue;
        }
        newArmy!.lobbies.add(ArmyLobbyUse(lobbyid, direction));
        for (c = 0; c < CREATURENUM; c++) {
          if (lobbies[lobbyid].lobbyCreatures[c] != 0) {
            newArmy.creatures[c] = 1;
          }
        }
      } else if (line.contains("Mission") || line.contains("Skill")) {
        int targetskill = -1;
        int direction = 0;
        if (line.contains("Science")) {
          targetskill = SKILL_SCIENCE;
        } else if (line.contains("Teaching")) {
          targetskill = SKILL_TEACHING;
        } else if (line.contains("Computers")) {
          targetskill = SKILL_COMPUTERS;
        } else if (line.contains("Psychology")) {
          targetskill = SKILL_PSYCHOLOGY;
        } else if (line.contains("Seduction")) {
          targetskill = SKILL_SEDUCTION;
        } else if (line.contains("Persuasion")) {
          targetskill = SKILL_PERSUASION;
        } else if (line.contains("Security")) {
          targetskill = SKILL_SECURITY;
        } else if (line.contains("Religion")) {
          targetskill = SKILL_RELIGION;
        } else if (line.contains("Street Sense")) {
          targetskill = SKILL_STREETSENSE;
        } else if (line.contains("First Aid")) {
          targetskill = SKILL_FIRSTAID;
        } else if (line.contains("Business")) {
          targetskill = SKILL_BUSINESS;
        } else if (line.contains("Driving")) {
          targetskill = SKILL_DRIVING;
        } else if (line.contains("Stealth")) {
          targetskill = SKILL_STEALTH;
        } else if (line.contains("Tailoring")) {
          targetskill = SKILL_TAILORING;
        } else {
          addText("Revolutionary_Armies.txt secret mission command ");
          addText(line);
          addText(" does not match valid secret mission skill.");
          errorcount++;
          await readKey();
          continue;
        }
        if (line.contains(String.fromCharCode(Key.plus))) {
          direction = 1;
        } else if (line.contains(String.fromCharCode(Key.minus))) {
          direction = -1;
        } else {
          addText("Revolutionary_Armies.txt secret mission command ");
          addText(line);
          addText(" has no direction.");
          errorcount++;
          await readKey();
          continue;
        }
        newArmy!.missionSkills[targetskill] = direction;
      } else if (line.contains("EndArmy")) {
        int i = 0;
        int movieview = -1;
        Creature? localCreature;
        // Creature classes
        for (i = 0; i < CREATURENUM; i++) {
          if (newArmy!.creatures[i] != 0) {
            localCreature = Creature(this);
            await makeCreature(localCreature, i);
            movieview = await getMovieViewForCreature(localCreature);
            if (movieview >= 0) {
              newArmy.movieViews[movieview] = 1;
            }
          }
        }
        revolutionaryArmies.add(newArmy!);
      }
    }
    if (errorcount != 0) {
      int choice = 0;
      erase();
      move(6, 0);
      addText("There were ");
      addText(errorcount);
      addText(
        " errors in revolutionary army loading! Would you like to exit the game so that Revolutionary_Armies.txt can be corrected? (y/n)",
      );
      while (choice != Key.n) {
        choice = (await readKey()).toSigned(8);
        if (choice == Key.y) {
          endGame(1);
        }
      }
    }
    a = 0;
    totalpercent = 0;
    for (; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
      revolutionaryArmies[a].mapcoverage = 100 ~/ revolutionaryArmies.length;
      revolutionaryArmies[a].strength = revolutionaryArmies.length;
      totalpercent++;
    }
    while (totalpercent < 100) {
      revolutionaryArmies[rng.draw(revolutionaryArmies.length)].mapcoverage++;
      totalpercent++;
    }
    for (int f = 0; f.toUnsigned(32) < films.length; f++) {
      if (films[f].releasestage >= MOVIERELEASE_THEATERS) {
        await movieImpactArmies(films[f]);
      }
    }
    // Assign cities to armies
    for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
      switch (locations[l].type) {
        case SITE_CITY_MOBILE:
        case SITE_CITY_ANCHORAGE:
        case SITE_CITY_LITTLE_ROCK:
        case SITE_CITY_PHOENIX:
        case SITE_CITY_DENVER:
        case SITE_CITY_NEW_HAVEN:
        case SITE_CITY_WILMINGTON:
        case SITE_CITY_MIAMI:
        case SITE_CITY_ATLANTA:
        case SITE_CITY_HONOLULU:
        case SITE_CITY_BOISE:
        case SITE_CITY_CHICAGO:
        case SITE_CITY_INDIANAPOLIS:
        case SITE_CITY_DES_MOINES:
        case SITE_CITY_WICHITA:
        case SITE_CITY_LOUISVILLE:
        case SITE_CITY_NEW_ORLEANS:
        case SITE_CITY_AUGUSTA:
        case SITE_CITY_BALTIMORE:
        case SITE_CITY_BOSTON:
        case SITE_CITY_SAINT_LOUIS:
        case SITE_CITY_DETROIT:
        case SITE_CITY_MINNEAPOLIS:
        case SITE_CITY_JACKSON:
        case SITE_CITY_HELENA:
        case SITE_CITY_LINCOLN:
        case SITE_CITY_LAS_VEGAS:
        case SITE_CITY_CONCORD:
        case SITE_CITY_ALBUQUERQUE:
        case SITE_CITY_NEW_YORK:
        case SITE_CITY_CHARLOTTE:
        case SITE_CITY_BISMARCK:
        case SITE_CITY_CINCINNATI:
        case SITE_CITY_OKLAHOMA:
        case SITE_CITY_PORTLAND:
        case SITE_CITY_PHILADELPHIA:
        case SITE_CITY_PROVIDENCE:
        case SITE_CITY_CHARLESTON:
        case SITE_CITY_SIOUX_FALLS:
        case SITE_CITY_MEMPHIS:
        case SITE_CITY_HOUSTON:
        case SITE_CITY_SALT_LAKE:
        case SITE_CITY_BURLINGTON:
        case SITE_CITY_MORGANTOWN:
        case SITE_CITY_MILWAUKEE:
        case SITE_CITY_CASPER:
        case SITE_CITY_PAGO_PAGO:
        case SITE_CITY_DEDEDO:
        case SITE_CITY_SAIPAN:
        case SITE_CITY_SAN_JUAN:
        case SITE_CITY_CHARLOTTE_AMALIE:
          locations[l].armyController = rng.draw(revolutionaryArmies.length);
        case SITE_CITY_SEATTLE:
          if (globalDifficultyCounter == 0) {
            for (
              int a = 0;
              a.toUnsigned(32) < revolutionaryArmies.length;
              a++
            ) {
              if (revolutionaryArmies[a].lcsAlignment > 0) {
                locations[l].armyController = a;
                break;
              }
            }
            if (a == revolutionaryArmies.length) {
              locations[l].armyController = rng.draw(
                revolutionaryArmies.length,
              );
            }
          } else {
            locations[l].armyController = rng.draw(revolutionaryArmies.length);
          }
        case SITE_CITY_LOS_ANGELES:
          if (globalDifficultyCounter == 0) {
            for (
              int a = 0;
              a.toUnsigned(32) < revolutionaryArmies.length;
              a++
            ) {
              if (revolutionaryArmies[a].tvAlignment > 0) {
                locations[l].armyController = a;
                break;
              }
            }
            if (a == revolutionaryArmies.length) {
              locations[l].armyController = rng.draw(
                revolutionaryArmies.length,
              );
            }
          } else {
            locations[l].armyController = rng.draw(revolutionaryArmies.length);
          }
        case SITE_CITY_WASHINGTON_DC:
          {
            final misfit = <int>[];
            int minmisfit = LAWNUM * 5;
            resizeList(misfit, revolutionaryArmies.length, 0);
            for (
              int a = 0;
              a.toUnsigned(32) < revolutionaryArmies.length;
              a++
            ) {
              misfit[a] = 0;
              if (executive[0] != ALIGN_STALINIST) {
                for (int l2 = 0; l2 < LAWNUM; l2++) {
                  misfit[a] += (revolutionaryArmies[a].laws[l2] - executive[0])
                      .abs();
                }
              } else {
                for (int l2 = 0; l2 < LAWNUM; l2++) {
                  if (stalinView(l2, true)) {
                    misfit[a] +=
                        revolutionaryArmies[a].laws[l2].abs() -
                        ALIGN_ELITELIBERAL;
                  } else {
                    misfit[a] +=
                        revolutionaryArmies[a].laws[l2].abs() -
                        ALIGN_ARCHCONSERVATIVE;
                  }
                }
              }
            }
            for (
              int a = 0;
              a.toUnsigned(32) < revolutionaryArmies.length;
              a++
            ) {
              if (misfit[a] < minmisfit) {
                minmisfit = misfit[a];
              }
            }
            for (
              int a = 0;
              a.toUnsigned(32) < revolutionaryArmies.length;
              a++
            ) {
              if (misfit[a] == minmisfit) {
                locations[l].armyController = a;
                break;
              }
            }
            break;
          }
        default:
          break;
      }
    }
    await armyEndCheck(true);
  }
}
