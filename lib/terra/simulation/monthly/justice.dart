// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MonthlyJusticeRules on TerraSimulation {
  Future<void> trial(Creature g) async {
    music.play(MUSIC_TRIAL);
    // If their old base is no longer under LCS control, wander back to the
    // homeless shelter instead.
    if (!locations[g.base].lcsRenting()) {
      g.base = findHomelessShelterFor(g);
    }
    // Retain the arrest city's court through the verdict and any retrial.
    if (shouldCommuteDeathSentence(g)) {
      await commuteDeathSentence(g);
      erase();
    }
    final breaker = <bool>[false, ...List<bool>.filled(35, false)];
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(1, 1);
    // Terra Vitae auto-execution
    if (g.name.contains("Autoexecut")) {
      addText(g.properName, gameLog);
    } else {
      addText(g.name, gameLog);
    }
    addText(" is standing trial.", gameLog);
    gameLog.newline();
    await acknowledge();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    // Terra Vitae crimes
    if (laws[LAW_RELIGION] == -2 && g.getSkill(SKILL_MAGIC) > 0) {
      criminalize(g, LAWFLAG_MAGIC);
    }
    if (laws[LAW_SUPERHUMANS] == -2) {
      if (g.getSkill(SKILL_POWERS) > 0) {
        criminalize(g, LAWFLAG_SUPERHUMAN);
      } else if (g.type == CREATURE_SUPERHERO) {
        criminalize(g, LAWFLAG_SUPERHUMAN);
      } else if (g.type == CREATURE_SUPERCRIMINAL) {
        criminalize(g, LAWFLAG_SUPERHUMAN);
      } else if (g.type == CREATURE_SUPERMINION) {
        criminalize(g, LAWFLAG_SUPERHUMAN);
      } else if (g.type == CREATURE_SUPERVILLAIN) {
        criminalize(g, LAWFLAG_SUPERHUMAN);
      }
    }
    if (!isCriminal(g)) {
      criminalize(g, LAWFLAG_LOITERING);
    }
    int typenum = 0;
    int scarefactor = 0;
    for (int i = 0; i < LAWFLAGNUM; i++) {
      if (g.crimesSuspected[i] != 0) {
        typenum++;
        scarefactor += lawFlagHeat(i) * g.crimesSuspected[i];
        breaker[i] = true;
      }
    }
    // CHECK FOR SLEEPERS
    bool autoconvict = false;
    Creature? sleeperjudge;
    Creature? sleeperlawyer;
    int maxsleeperskill = 0;
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].alive &&
          pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
          pool[p].location >= 0 &&
          locations[pool[p].location].city == locations[g.location].city) {
        if (pool[p].type == CREATURE_JUDGE_CONSERVATIVE ||
            pool[p].type == CREATURE_JUDGE_LIBERAL) {
          if (float32(pool[p].infiltration * 100.0) >=
              rng.draw(100).toDouble()) {
            sleeperjudge = pool[p];
          }
        }
        if (pool[p].type == CREATURE_LAWYER) {
          if (pool[p].getSkill(SKILL_LAW) +
                  pool[p].getSkill(SKILL_PERSUASION) >=
              maxsleeperskill) {
            sleeperlawyer = pool[p];
            maxsleeperskill =
                pool[p].getSkill(SKILL_LAW) +
                sleeperlawyer.getSkill(SKILL_PERSUASION);
          }
        }
      }
    }
    if (g.name.contains("Autoexecut")) {
      autoconvict = true;
    }
    // STATE CHARGES
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(3, 1);
    if (sleeperjudge != null) {
      addText("Sleeper ", gameLog);
      addText(sleeperjudge.name, gameLog);
      addText(" reads the charges, trying to hide a smile:", gameLog);
      if (g.confessions != 0) {
        gameLog.newline();
        move(4, 1);
        addText(
          "The sleeper judge blocks the testimony of former LCS members.",
          gameLog,
        );
        g.confessions = 0;
      }
    } else {
      addText("The judge reads the charges:", gameLog);
    }
    gameLog.newline();
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(5, 1);
    addText("The defendant, ", gameLog);
    addText(g.properName, gameLog);
    addText(", is charged with ", gameLog);
    int x = 2;
    int y = 5;
    while (typenum-- > 0) {
      if (x++ >= 2) {
        x = 0;
        move(++y, 1);
      }
      // Oh, right. Forgot about that. Even if the law is L+?
      if (breaker[LAWFLAG_SEXUALTREASON]) {
        addText("sexual treason", gameLog);
        breaker[LAWFLAG_SEXUALTREASON] = false;
      } else if (breaker[LAWFLAG_TREASON]) {
        if (g.crimesSuspected[LAWFLAG_TREASON] > 1) {
          addText(g.crimesSuspected[LAWFLAG_TREASON], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("treason", gameLog);
        breaker[LAWFLAG_TREASON] = false;
      } else if (breaker[LAWFLAG_SUPERHUMAN]) {
        if (g.crimesSuspected[LAWFLAG_SUPERHUMAN] > 1) {
          addText(g.crimesSuspected[LAWFLAG_SUPERHUMAN], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("superhuman treason", gameLog);
        breaker[LAWFLAG_SUPERHUMAN] = false;
      } else if (breaker[LAWFLAG_TERRORISM]) {
        if (g.crimesSuspected[LAWFLAG_TERRORISM] > 1) {
          addText(g.crimesSuspected[LAWFLAG_TERRORISM], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("terrorism", gameLog);
        breaker[LAWFLAG_TERRORISM] = false;
      } else if (breaker[LAWFLAG_MURDER]) {
        // Well, I can't think of an instance of this in LCS besides fruit stand employees. -Fox
        // Possibly people you accidentally kill when shooting at conservatives. -- LK
        if (g.crimesSuspected[LAWFLAG_MURDER] > 1) {
          addText(g.crimesSuspected[LAWFLAG_MURDER], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("murder", gameLog);
        breaker[LAWFLAG_MURDER] = false;
      } else if (breaker[LAWFLAG_KIDNAPPING]) {
        if (g.crimesSuspected[LAWFLAG_KIDNAPPING] > 1) {
          addText(g.crimesSuspected[LAWFLAG_KIDNAPPING], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("kidnapping", gameLog);
        breaker[LAWFLAG_KIDNAPPING] = false;
      } else if (breaker[LAWFLAG_BANKROBBERY]) {
        if (g.crimesSuspected[LAWFLAG_BANKROBBERY] > 1) {
          addText(g.crimesSuspected[LAWFLAG_BANKROBBERY], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("bank robbery", gameLog);
        breaker[LAWFLAG_BANKROBBERY] = false;
      } else if (breaker[LAWFLAG_ARSON]) {
        if (g.crimesSuspected[LAWFLAG_ARSON] > 1) {
          addText(g.crimesSuspected[LAWFLAG_ARSON], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("arson", gameLog);
        breaker[LAWFLAG_ARSON] = false;
      } else if (breaker[LAWFLAG_MAGIC]) {
        if (g.crimesSuspected[LAWFLAG_MAGIC] > 1) {
          addText(g.crimesSuspected[LAWFLAG_MAGIC], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("witchcraft", gameLog);
        breaker[LAWFLAG_MAGIC] = false;
      } else if (breaker[LAWFLAG_BURNFLAG] && laws[LAW_FLAGBURNING] <= 0) {
        if (g.crimesSuspected[LAWFLAG_BURNFLAG] > 1) {
          addText(g.crimesSuspected[LAWFLAG_BURNFLAG]);
          addText(" counts of ", gameLog);
        }
        if (laws[LAW_FLAGBURNING] == -2) {
          addText("Flag Murder", gameLog);
        } else if (laws[LAW_FLAGBURNING] == -1) {
          addText("felony flag burning", gameLog);
        } else if (laws[LAW_FLAGBURNING] == 0) {
          addText("flag burning", gameLog);
        }
        breaker[LAWFLAG_BURNFLAG] = false;
      } else if (breaker[LAWFLAG_SPEECH]) {
        if (g.crimesSuspected[LAWFLAG_SPEECH] > 1) {
          addText(g.crimesSuspected[LAWFLAG_SPEECH], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("sedition", gameLog);
        breaker[LAWFLAG_SPEECH] = false;
      } else if (breaker[LAWFLAG_BROWNIES]) {
        if (g.crimesSuspected[LAWFLAG_BROWNIES] > 1) {
          addText(g.crimesSuspected[LAWFLAG_BROWNIES], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("drug dealing", gameLog);
        breaker[LAWFLAG_BROWNIES] = false;
      } else if (breaker[LAWFLAG_ESCAPED]) {
        if (g.crimesSuspected[LAWFLAG_ESCAPED] > 1) {
          addText(g.crimesSuspected[LAWFLAG_ESCAPED], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("escaping prison", gameLog);
        breaker[LAWFLAG_ESCAPED] = false;
      } else if (breaker[LAWFLAG_HELPESCAPE]) {
        if (g.crimesSuspected[LAWFLAG_HELPESCAPE] > 1) {
          addText(g.crimesSuspected[LAWFLAG_HELPESCAPE], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("aiding a prison escape", gameLog);
        breaker[LAWFLAG_HELPESCAPE] = false;
        x = 2;
      } else if (breaker[LAWFLAG_JURY]) {
        if (g.crimesSuspected[LAWFLAG_JURY] > 1) {
          addText(g.crimesSuspected[LAWFLAG_JURY], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("jury tampering", gameLog);
        breaker[LAWFLAG_JURY] = false;
      } else if (breaker[LAWFLAG_RACKETEERING]) {
        addText("racketeering", gameLog);
        breaker[LAWFLAG_RACKETEERING] = false;
      } else if (breaker[LAWFLAG_EXTORTION]) {
        if (g.crimesSuspected[LAWFLAG_EXTORTION] > 1) {
          addText(g.crimesSuspected[LAWFLAG_EXTORTION], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("extortion", gameLog);
        breaker[LAWFLAG_EXTORTION] = false;
      } else if (breaker[LAWFLAG_ARMEDASSAULT]) {
        if (g.crimesSuspected[LAWFLAG_ARMEDASSAULT] > 1) {
          addText(g.crimesSuspected[LAWFLAG_ARMEDASSAULT], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("felony assault", gameLog);
        breaker[LAWFLAG_ARMEDASSAULT] = false;
      } else if (breaker[LAWFLAG_ASSAULT]) {
        if (g.crimesSuspected[LAWFLAG_ASSAULT] > 1) {
          addText(g.crimesSuspected[LAWFLAG_ASSAULT], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("misdemeanor assault", gameLog);
        breaker[LAWFLAG_ASSAULT] = false;
      } else if (breaker[LAWFLAG_CARTHEFT]) {
        if (g.crimesSuspected[LAWFLAG_CARTHEFT] > 1) {
          addText(g.crimesSuspected[LAWFLAG_CARTHEFT], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("grand theft auto", gameLog);
        breaker[LAWFLAG_CARTHEFT] = false;
      } else if (breaker[LAWFLAG_CCFRAUD]) {
        if (g.crimesSuspected[LAWFLAG_CCFRAUD] > 1) {
          addText(g.crimesSuspected[LAWFLAG_CCFRAUD], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("credit card fraud", gameLog);
        breaker[LAWFLAG_CCFRAUD] = false;
      } else if (breaker[LAWFLAG_THEFT]) {
        if (g.crimesSuspected[LAWFLAG_THEFT] > 1) {
          addText(g.crimesSuspected[LAWFLAG_THEFT], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("petty larceny", gameLog);
        breaker[LAWFLAG_THEFT] = false;
      } else if (breaker[LAWFLAG_PROSTITUTION]) {
        if (g.crimesSuspected[LAWFLAG_PROSTITUTION] > 1) {
          addText(g.crimesSuspected[LAWFLAG_PROSTITUTION], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("prostitution", gameLog);
        breaker[LAWFLAG_PROSTITUTION] = false;
      } else if (breaker[LAWFLAG_ADULTERY]) {
        if (g.crimesSuspected[LAWFLAG_ADULTERY] > 1) {
          addText(g.crimesSuspected[LAWFLAG_ADULTERY], gameLog);
          addText(" counts of ", gameLog);
        }
        if (laws[LAW_SEXUALFREEDOM] == -2) {
          addText("felony adultery", gameLog);
        } else {
          addText("adultery", gameLog);
        }
        breaker[LAWFLAG_ADULTERY] = false;
      } else if (breaker[LAWFLAG_HOMOSEXUALITY]) {
        if (g.crimesSuspected[LAWFLAG_HOMOSEXUALITY] > 1) {
          addText(g.crimesSuspected[LAWFLAG_HOMOSEXUALITY], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("buggery", gameLog);
        breaker[LAWFLAG_HOMOSEXUALITY] = false;
      } else if (breaker[LAWFLAG_HIREILLEGAL]) {
        if (g.crimesSuspected[LAWFLAG_HIREILLEGAL] > 1) {
          addText(g.crimesSuspected[LAWFLAG_HIREILLEGAL], gameLog);
          addText(" counts of ", gameLog);
          addText(
            laws[LAW_IMMIGRATION] < 1
                ? "hiring illegal aliens"
                : "hiring undocumented workers",
            gameLog,
          );
        } else {
          addText(
            laws[LAW_IMMIGRATION] < 1
                ? "hiring an illegal alien"
                : "hiring an undocumented worker",
            gameLog,
          );
        }
        breaker[LAWFLAG_HIREILLEGAL] = false;
        x = 2;
      } else if (breaker[LAWFLAG_COMMERCE]) {
        if (g.crimesSuspected[LAWFLAG_COMMERCE] > 1) {
          addText(g.crimesSuspected[LAWFLAG_COMMERCE], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("interference with interstate commerce", gameLog);
        breaker[LAWFLAG_COMMERCE] = false;
        x = 2;
      } else if (breaker[LAWFLAG_INFORMATION]) {
        if (g.crimesSuspected[LAWFLAG_INFORMATION] > 1) {
          addText(g.crimesSuspected[LAWFLAG_INFORMATION], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("unlawful access of an information system", gameLog);
        breaker[LAWFLAG_INFORMATION] = false;
        x = 2;
      } else if (breaker[LAWFLAG_BURIAL]) {
        if (g.crimesSuspected[LAWFLAG_BURIAL] > 1) {
          addText(g.crimesSuspected[LAWFLAG_BURIAL], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("unlawful burial", gameLog);
        breaker[LAWFLAG_BURIAL] = false;
      } else if (breaker[LAWFLAG_BREAKING]) {
        if (g.crimesSuspected[LAWFLAG_BREAKING] > 1) {
          addText(g.crimesSuspected[LAWFLAG_BREAKING], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("breaking and entering", gameLog);
        breaker[LAWFLAG_BREAKING] = false;
      } else if (breaker[LAWFLAG_VANDALISM]) {
        if (g.crimesSuspected[LAWFLAG_VANDALISM] > 1) {
          addText(g.crimesSuspected[LAWFLAG_VANDALISM], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("vandalism", gameLog);
        breaker[LAWFLAG_VANDALISM] = false;
      } else if (breaker[LAWFLAG_RESIST]) {
        addText("resisting arrest", gameLog);
        breaker[LAWFLAG_RESIST] = false;
      } else if (breaker[LAWFLAG_DISTURBANCE]) {
        if (g.crimesSuspected[LAWFLAG_DISTURBANCE] > 1) {
          addText(g.crimesSuspected[LAWFLAG_DISTURBANCE], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("disturbing the peace", gameLog);
        breaker[LAWFLAG_DISTURBANCE] = false;
      } else if (breaker[LAWFLAG_PUBLICNUDITY]) {
        if (g.crimesSuspected[LAWFLAG_PUBLICNUDITY] > 1) {
          addText(g.crimesSuspected[LAWFLAG_PUBLICNUDITY], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("indecent exposure", gameLog);
        breaker[LAWFLAG_PUBLICNUDITY] = false;
      } else if (breaker[LAWFLAG_ATHLETICS]) {
        if (g.crimesSuspected[LAWFLAG_ATHLETICS] > 1) {
          addText(g.crimesSuspected[LAWFLAG_ATHLETICS], gameLog);
          addText(" counts of ", gameLog);
        }
        addText("athletic indecency", gameLog);
        breaker[LAWFLAG_ATHLETICS] = false;
      } else if (breaker[LAWFLAG_LOITERING]) {
        addText("loitering", gameLog);
        breaker[LAWFLAG_LOITERING] = false;
      }
      if (typenum > 1) {
        addText(", ", gameLog);
      }
      if (typenum == 1) {
        addText(" and ", gameLog);
      }
      if (typenum == 0) {
        addText(".", gameLog);
      }
      await acknowledge();
    }
    gameLog.newline();
    if (g.confessions != 0) {
      move(y += 2, 1);
      if (g.confessions > 1) {
        addText(g.confessions, gameLog);
        addText(" former LCS members will testify against ", gameLog);
      } else {
        addText("A former LCS member will testify against ", gameLog);
      }
      if (g.name.contains("Autoexecut")) {
        addText(g.properName, gameLog);
      } else {
        addText(g.name, gameLog);
      }
      addText(".", gameLog);
      gameLog.newline();
      await acknowledge();
    }
    // CHOOSE DEFENSE
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(y + 2, 1);
    addText("How will you conduct the defense?");
    final attorneyname = FixedText(200);
    final oldseed = List<int>.filled(4, 0);
    oldseed.setRange(0, 4, rng.words);
    rng.words.setRange(0, 4, attorneySeed);
    generateName(attorneyname, GENDER_NEUTRAL);
    rng.words.setRange(0, 4, oldseed);
    y += 4;
    move(y++, 1);
    addText("A - Use a court-appointed attorney.");
    move(y++, 1);
    addText("B - Defend self!");
    move(y++, 1);
    addText("C - Plead guilty.");
    if (ledger.getFunds() < 5000) {
      setColor(COLOR_BLACK, COLOR_BLACK, true, false);
    }
    move(y++, 1);
    addText("D - Pay \$5000 to hire ace Liberal attorney ");
    addText(attorneyname);
    addText(".");
    if (sleeperlawyer != null) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(y++, 1);
      addText("E - Accept sleeper ");
      addText(sleeperlawyer.name);
      addText("'s offer to assist pro bono.");
    }
    if (ledger.getFunds() < 5000) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    }
    // SAV - added in display of skills and relevant attributes to help
    // decide when to defend self.
    move(++y, 5);
    addText("Your attributes if you defend yourself: ");
    move(++y, 5);
    addText("Heart: ");
    addText(g.getAttribute(ATTRIBUTE_HEART, true));
    move(y, 25);
    addText("Persuasion: ");
    addText(g.getSkill(SKILL_PERSUASION));
    move(++y, 5);
    addText("Charisma: ");
    addText(g.getAttribute(ATTRIBUTE_CHARISMA, true));
    move(y++, 25);
    addText("Law: ");
    addText(g.getSkill(SKILL_LAW));
    move(y++, 5);
    addText("Intelligence: ");
    addText(g.getAttribute(ATTRIBUTE_INTELLIGENCE, true));
    int defense = 0;
    int c = 0;
    while (true) {
      c = await getKey();
      if (c == Key.a) {
        defense = 0;
        break;
      }
      if (c == Key.b) {
        defense = 1;
        break;
      }
      if (c == Key.c) {
        defense = 2;
        break;
      }
      if (c == Key.d && ledger.getFunds() >= 5000) {
        ledger.subtractFunds(5000, EXPENSE_LEGAL);
        defense = 3;
        break;
      }
      if (c == Key.e && sleeperlawyer != null) {
        defense = 4;
        attorneyname.setText(sleeperlawyer.name.toString());
        break;
      }
    }
    // TRIAL
    if (defense != 2) {
      int prosecution = 0;
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(1, 1);
      if (g.name.contains("Autoexecut")) {
        addText(g.properName, gameLog);
      } else {
        addText(g.name, gameLog);
      }
      addText(" is standing trial.");
      // TRIAL MESSAGE
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(3, 1);
      addText("The trial proceeds.  Jury selection is first.", gameLog);
      gameLog.newline();
      await acknowledge();
      // JURY MAKEUP MESSAGE
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(5, 1);
      int jury = rng.draw(61) - 60 * publicMood(-1) ~/ 100;
      if (sleeperjudge != null) {
        jury -= 20;
      }
      if (defense == 3) {
        if (rng.draw(10) != 0) {
          addText(attorneyname, gameLog);
          addText(" ensures the jury is stacked in ", gameLog);
          addText(g.name, gameLog);
          addText("'s favor!", gameLog);
          gameLog.newline();
          if (jury > 0) {
            jury = 0;
          }
          jury -= 30;
        } else {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText(attorneyname, gameLog);
          addText(
            "'s CONSERVATIVE ARCH-NEMESIS will represent the prosecution!!!",
            gameLog,
          );
          gameLog.newline();
          jury = 0;
          prosecution += 100;
        }
      } else if (jury <= -29) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        switch (rng.draw(4)) {
          case 0:
            addText(g.properName);
            addText("'s best friend from childhood is a juror.", gameLog);
          case 1:
            addText("The jury is Flaming Liberal.", gameLog);
          case 2:
            addText("A few of the jurors are closet Socialists.", gameLog);
          case 3:
            addText(
              "One of the jurors flashes a SECRET LIBERAL HAND SIGNAL when no one is looking.",
              gameLog,
            );
        }
        gameLog.newline();
      } else if (jury <= -15) {
        addText("The jury is fairly Liberal.", gameLog);
      } else if (jury < 15) {
        addText("The jury is quite moderate.", gameLog);
      } else if (jury < 29) {
        addText("The jury is a bit Conservative.", gameLog);
      } else {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        switch (rng.draw(4)) {
          case 0:
            addText(
              "Such a collection of Conservative jurors has never before been assembled.",
              gameLog,
            );
          case 1:
            addText(
              "One of the accepted jurors is a Conservative activist.",
              gameLog,
            );
          case 2:
            addText("A few of the jurors are members of the KKK.", gameLog);
          case 3:
            addText("The jury is frighteningly Conservative.", gameLog);
        }
      }
      gameLog.newline();
      await acknowledge();
      prosecution += 40 + rng.draw(101) + scarefactor + 20 * g.confessions;
      if (sleeperjudge != null) {
        prosecution >>= 1;
      }
      if (defense == 3) {
        prosecution -= 60;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(7, 1);
      if (autoconvict) {
        addText("There is no question of ", gameLog);
        if (g.name.contains("Autoexecut")) {
          addText(g.properName, gameLog);
        } else {
          addText(g.name, gameLog);
        }
        addText("'s guilt.", gameLog);
        gameLog.newline();
      } else {
        if (prosecution <= 50) {
          addText("The prosecution's presentation is terrible.", gameLog);
        } else if (prosecution <= 75) {
          addText("The prosecution gives a standard presentation.", gameLog);
        } else if (prosecution <= 125) {
          addText("The prosecution's case is solid.", gameLog);
        } else if (prosecution <= 175) {
          addText("The prosecution makes an airtight case.", gameLog);
        } else {
          addText("The prosecution is incredibly strong.", gameLog);
        }
        gameLog.newline();
      }
      await acknowledge();
      jury += rng.draw(prosecution ~/ 2 + 1) + prosecution ~/ 2;
      // DEFENSE MESSAGE
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(9, 1);
      int defensepower = 0;
      if (defense == 0 || defense == 3 || defense == 4) {
        if (autoconvict) {
          addText(
            "The defense makes a noble attempt, but the outcome is inevitable.",
            gameLog,
          );
          gameLog.newline();
        } else {
          if (defense == 0) {
            defensepower = rng.draw(71);
          } else if (defense == 3) {
            defensepower = rng.draw(71) + 80;
          } else if (defense == 4) {
            // Sleeper attorney
            defensepower =
                rng.draw(71) +
                sleeperlawyer!.getSkill(SKILL_LAW) * 2 +
                sleeperlawyer.getSkill(SKILL_PERSUASION) * 2;
            sleeperlawyer.train(SKILL_LAW, prosecution ~/ 4, 99);
            sleeperlawyer.train(SKILL_PERSUASION, prosecution ~/ 4, 99);
          }
          if (defensepower <= 5) {
            addText("The defense attorney rarely showed up.", gameLog);
          } else if (defensepower <= 15) {
            addText(
              "The defense attorney accidentally said \"My client is GUILTY!\" during closing.",
              gameLog,
            );
          } else if (defensepower <= 25) {
            addText("The defense is totally lame.", gameLog);
          } else if (defensepower <= 50) {
            addText("The defense was lackluster.", gameLog);
          } else if (defensepower <= 75) {
            addText("Defense arguments were pretty good.", gameLog);
          } else if (defensepower <= 100) {
            addText("The defense was really slick.", gameLog);
          } else if (defensepower <= 145) {
            if (prosecution < 100) {
              addText(
                "The defense makes the prosecution look like amateurs.",
                gameLog,
              );
            } else {
              addText("The defense is extremely compelling.", gameLog);
            }
          } else {
            if (prosecution < 100) {
              addText(attorneyname, gameLog);
              addText(
                "'s arguments made several of the jurors stand up ",
                gameLog,
              );
              move(10, 1);
              addText(
                "and shout \"NOT GUILTY!\" before deliberations even began.",
                gameLog,
              );
              if (defense == 4) {
                addJuice(sleeperlawyer!, 10, 500);
              }
            } else {
              addText(attorneyname, gameLog);
              addText(" conducts an incredible defense.", gameLog);
            }
          }
          gameLog.newline();
        }
      }
      if (defense == 1) {
        // If either your persuasion or your law roll is too low, you'll end up getting a negative
        // result that will drag down your defense. So try not to suck in either area.
        defensepower =
            5 * (g.skillRoll(SKILL_PERSUASION) - 3) +
            10 * (g.skillRoll(SKILL_LAW) - 3);
        g.train(SKILL_PERSUASION, 50, 99);
        g.train(SKILL_LAW, 50, 99);
        addText(g.name, gameLog);
        if (defensepower <= 0) {
          addText(" makes one horrible mistake after another.", gameLog);
          gameLog.newline();
          addJuice(g, -10, -50);
        } else if (defensepower <= 25) {
          addText("'s case really sucked.", gameLog);
        } else if (defensepower <= 50) {
          addText(" did all right, but made some mistakes.", gameLog);
        } else if (defensepower <= 75) {
          addText("'s arguments were pretty good.", gameLog);
        } else if (defensepower <= 100) {
          addText(" worked the jury very well.", gameLog);
        } else if (defensepower <= 150) {
          addText(" made a very powerful case.", gameLog);
        } else {
          addText(
            " had the jury, judge, and prosecution crying for freedom.",
            gameLog,
          );
          addJuice(g, 50, 1000);
        }
        gameLog.newline();
      }
      await acknowledge();
      // DELIBERATION MESSAGE
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(12, 1);
      addText("The jury leaves to consider the case.", gameLog);
      gameLog.newline();
      await acknowledge();
      // JURY RETURN MESSAGE
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 1);
      addText("The jury has returned from deliberations.", gameLog);
      gameLog.newline();
      await acknowledge();
      // HUNG JURY
      if (defensepower == jury) {
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        move(3, 1);
        addText("But they can't reach a verdict!", gameLog);
        gameLog.newline();
        await acknowledge();
        // RE-TRY
        if (rng.draw(2) != 0 || scarefactor >= 10 || g.confessions != 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(5, 1);
          addText("The case will be re-tried next month.", gameLog);
          gameLog.newline();
          await checkLiberalForCourtroomMovies(g, ALIGN_MODERATE);
          await acknowledge("${g.name} faces a retrial next month.");
          // No disposition yet. Keep the pending charges, testimony,
          // prison clothes and court placement even for an escapee.
          return;
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(5, 1);
          addText("The prosecution declines to re-try the case.", gameLog);
          gameLog.newline();
          if (g.sentence == 0) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            move(7, 1);
            addText(g.name, gameLog);
            addText(" is free!", gameLog);
            await checkLiberalForCourtroomMovies(g, ALIGN_LIBERAL);
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            move(7, 1);
            addText(g.name, gameLog);
            addText(
              " will be returned to prison to resume an earlier sentence",
              gameLog,
            );
            if (g.deathPenalty == 0 &&
                g.sentence > 1 &&
                (rng.draw(2) != 0 || sleeperjudge != null)) {
              g.sentence--;
              addText(", less a month for time already served.", gameLog);
              await checkLiberalForCourtroomMovies(g, ALIGN_CONSERVATIVE);
            } else {
              addText(".", gameLog);
            }
            if (g.deathPenalty != 0) {
              g.sentence = 3;
              move(9, 1);
              addText(
                "The execution is scheduled to occur three months from now.",
                gameLog,
              );
              if (g.name.contains("Autoexecut")) {
                await checkLiberalForCourtroomMovies(g, ALIGN_LIBERAL);
              } else {
                await checkLiberalForCourtroomMovies(g, ALIGN_STALINIST);
              }
            }
          }
          gameLog.nextMessage();
          await acknowledge(screen.text(5, 8));
        }
      } else if (!autoconvict && defensepower > jury) {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        move(3, 1);
        addText("NOT GUILTY!", gameLog);
        gameLog.newline();
        await acknowledge();
        if (g.sentence == 0) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
          move(5, 1);
          addText(g.name, gameLog);
          addText(" is free!", gameLog);
          await checkLiberalForCourtroomMovies(g, ALIGN_ELITELIBERAL);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(5, 1);
          addText(g.name, gameLog);
          addText(
            " will be returned to prison to resume an earlier sentence",
            gameLog,
          );
          if (g.deathPenalty == 0 &&
              g.sentence > 1 &&
              (rng.draw(2) != 0 || sleeperjudge != null)) {
            g.sentence--;
            addText(", less a month for time already served.", gameLog);
            await checkLiberalForCourtroomMovies(g, ALIGN_LIBERAL);
          } else {
            addText(".", gameLog);
          }
          if (g.deathPenalty != 0) {
            g.sentence = 3;
            move(7, 1);
            addText(
              "The execution is scheduled to occur three months from now.",
              gameLog,
            );
            await checkLiberalForCourtroomMovies(g, ALIGN_MODERATE);
          }
        }
        gameLog.nextMessage();
        // Juice sleeper
        if (defense == 4) {
          addJuice(sleeperlawyer!, 10, 100);
        }
        // Juice for self-defense
        if (defense == 1) {
          addJuice(g, 10, 100);
        }
        await acknowledge(screen.text(5, 8));
      } else {
        // De-Juice sleeper
        if (defense == 4 && !g.name.contains("Autoexecut")) {
          addJuice(sleeperlawyer!, -5, 0);
        }
        // Juice for getting convicted of something :)
        addJuice(g, 25, 200);
        if (defensepower ~/ 3 >= jury ~/ 4 || sleeperjudge != null) {
          await penalize(g, 1);
        } else {
          await penalize(g, 0);
        }
      }
      // CLEAN UP LAW FLAGS
      for (int i = 0; i < LAWFLAGNUM; i++) {
        g.crimesSuspected[i] = 0;
      }
      // Clean up heat, confessions
      g.heat = 0;
      g.confessions = 0;
      // PLACE PRISONER
      if (g.sentence != 0) {
        imprison(g);
      } else {
        g.location = g.base;
        final clothes = Armor(
          this,
          armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
          1,
          1,
        );
        g.giveArmor(clothes, null);
      }
    } else {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 1);
      addText("The court accepts the plea.", gameLog);
      gameLog.nextMessage();
      await acknowledge();
      if (sleeperjudge != null || rng.draw(2) != 0) {
        await penalize(g, 1);
      } else {
        await penalize(g, 0);
      }
      // CLEAN UP LAW FLAGS
      for (int i = 0; i < LAWFLAGNUM; i++) {
        g.crimesSuspected[i] = 0;
      }
      // Clean up heat, confessions
      g.heat = 0;
      g.confessions = 0;
      // PLACE PRISONER
      if (g.sentence != 0) {
        imprison(g);
      } else {
        g.location = g.base;
        final clothes = Armor(
          this,
          armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
          1,
          1,
        );
        g.giveArmor(clothes, null);
      }
    }
  }

  Future<void> penalize(Creature g, int lenient) async {
    setColor(COLOR_RED, COLOR_BLACK, true, false);
    move(3, 1);
    addText("GUILTY!", gameLog);
    gameLog.newline();
    await acknowledge();
    final oldsentence = g.sentence;
    final olddeathpenalty = g.deathPenalty;
    g.sentence = 0;
    g.deathPenalty = 0;
    if (lenient == 0 &&
        (g.crimesSuspected[LAWFLAG_MURDER] != 0 ||
            g.crimesSuspected[LAWFLAG_TREASON] != 0 ||
            g.crimesSuspected[LAWFLAG_BURNFLAG] != 0 &&
                laws[LAW_FLAGBURNING] == -2 ||
            g.crimesSuspected[LAWFLAG_MAGIC] != 0 ||
            g.crimesSuspected[LAWFLAG_SUPERHUMAN] != 0 ||
            g.crimesSuspected[LAWFLAG_SEXUALTREASON] != 0 ||
            g.crimesSuspected[LAWFLAG_ADULTERY] != 0 &&
                laws[LAW_SEXUALFREEDOM] == -2 ||
            g.crimesSuspected[LAWFLAG_HOMOSEXUALITY] != 0 &&
                laws[LAW_GAY] == -2 ||
            laws[LAW_DEATHPENALTY] == -2)) {
      if (laws[LAW_DEATHPENALTY] == -2) {
        g.deathPenalty = 1;
      }
      if (laws[LAW_DEATHPENALTY] == -1) {
        g.deathPenalty = rng.draw(3);
      }
      if (laws[LAW_DEATHPENALTY] == 0) {
        g.deathPenalty = rng.draw(2);
      }
      if (laws[LAW_DEATHPENALTY] == 1) {
        g.deathPenalty = rng.draw(5) == 0 ? 1 : 0;
      }
      if (laws[LAW_DEATHPENALTY] == 2) {
        g.deathPenalty = 0;
      }
    }
    // Terra Vitae: Death penalty is automatic for sexual treason if LAW_DEATHPENALTY is not elite liberal
    if (g.crimesSuspected[LAWFLAG_SEXUALTREASON] != 0 &&
        laws[LAW_DEATHPENALTY] != 2) {
      g.deathPenalty = 1;
    }
    // Terra Vitae: if autoexecution is on, death penalty is also automatic.
    if (g.name.contains("Autoexecut")) {
      g.deathPenalty = 1;
    }
    if (rules[CampaignRule.capitalAllowed] == 0) g.deathPenalty = 0;
    for (int l = 0; l < LAWFLAGNUM; l++) {
      if (g.crimesSuspected[l] > 10) {
        g.crimesSuspected[l] = 10;
      }
    }
    // CALC TIME
    if (g.deathPenalty == 0) {
      if (!(g.sentence < 0)) {
        g.sentence +=
            (36 + rng.draw(18)) * g.crimesSuspected[LAWFLAG_KIDNAPPING];
        g.sentence += (1 + rng.draw(4)) * g.crimesSuspected[LAWFLAG_THEFT];
        g.sentence += (6 + rng.draw(7)) * g.crimesSuspected[LAWFLAG_CARTHEFT];
        g.sentence +=
            (1 + rng.draw(13)) * g.crimesSuspected[LAWFLAG_INFORMATION];
        g.sentence += (1 + rng.draw(13)) * g.crimesSuspected[LAWFLAG_COMMERCE];
        g.sentence += (6 + rng.draw(25)) * g.crimesSuspected[LAWFLAG_CCFRAUD];
        g.sentence += (3 + rng.draw(12)) * g.crimesSuspected[LAWFLAG_BURIAL];
        g.sentence +=
            (1 + rng.draw(6)) * g.crimesSuspected[LAWFLAG_PROSTITUTION];
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_DISTURBANCE];
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_PUBLICNUDITY];
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_ATHLETICS];
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_HIREILLEGAL];
        g.sentence +=
            (12 + rng.draw(100)) * g.crimesSuspected[LAWFLAG_RACKETEERING];
        // How illegal is marijuana?
        if (laws[LAW_DRUGS] == -2) {
          g.sentence +=
              (3 + rng.draw(360)) * g.crimesSuspected[LAWFLAG_BROWNIES];
        } else if (laws[LAW_DRUGS] == -1) {
          g.sentence +=
              (3 + rng.draw(120)) * g.crimesSuspected[LAWFLAG_BROWNIES];
        } else if (laws[LAW_DRUGS] == 0) {
          g.sentence +=
              (3 + rng.draw(12)) * g.crimesSuspected[LAWFLAG_BROWNIES];
        }
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_BREAKING];
        g.sentence +=
            (60 + rng.draw(181)) * g.crimesSuspected[LAWFLAG_TERRORISM];
        g.sentence +=
            (30 + rng.draw(61)) * g.crimesSuspected[LAWFLAG_BANKROBBERY];
        g.sentence += (30 + rng.draw(61)) * g.crimesSuspected[LAWFLAG_JURY];
        g.sentence +=
            (30 + rng.draw(61)) * g.crimesSuspected[LAWFLAG_HELPESCAPE];
        g.sentence += (3 + rng.draw(16)) * g.crimesSuspected[LAWFLAG_ESCAPED];
        g.sentence += (1 + rng.draw(1)) * g.crimesSuspected[LAWFLAG_RESIST];
        g.sentence += (6 + rng.draw(1)) * g.crimesSuspected[LAWFLAG_EXTORTION];
        g.sentence += (4 + rng.draw(3)) * g.crimesSuspected[LAWFLAG_SPEECH];
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_VANDALISM];
        g.sentence += (12 + rng.draw(12)) * g.crimesSuspected[LAWFLAG_ARSON];
        g.sentence +=
            (12 + rng.draw(1)) * g.crimesSuspected[LAWFLAG_ARMEDASSAULT];
        g.sentence += (3 + rng.draw(1)) * g.crimesSuspected[LAWFLAG_ASSAULT];
        if (laws[LAW_SEXUALFREEDOM] == -2) {
          g.sentence +=
              (40 + rng.draw(81)) * g.crimesSuspected[LAWFLAG_ADULTERY];
        } else {
          g.sentence +=
              (5 + rng.draw(16)) * g.crimesSuspected[LAWFLAG_ADULTERY];
        }
        if (laws[LAW_GAY] == -2) {
          g.sentence +=
              (40 + rng.draw(81)) * g.crimesSuspected[LAWFLAG_HOMOSEXUALITY];
        } else {
          g.sentence +=
              (5 + rng.draw(16)) * g.crimesSuspected[LAWFLAG_HOMOSEXUALITY];
        }
      }
      if (laws[LAW_FLAGBURNING] == -2) {
        if (rng.draw(2) == 0) {
          g.sentence +=
              (120 + rng.draw(241)) * g.crimesSuspected[LAWFLAG_BURNFLAG];
        } else if (g.crimesSuspected[LAWFLAG_BURNFLAG] != 0) {
          g.sentence = (-1 * g.crimesSuspected[LAWFLAG_BURNFLAG]).toSigned(16);
        }
      } else if (laws[LAW_FLAGBURNING] == -1) {
        g.sentence += 36 * g.crimesSuspected[LAWFLAG_BURNFLAG];
      } else if (laws[LAW_FLAGBURNING] == 0) {
        g.sentence += 1 * g.crimesSuspected[LAWFLAG_BURNFLAG];
      }
      if (rng.draw(4) - g.crimesSuspected[LAWFLAG_MURDER] > 0) {
        if (!(g.sentence < 0)) {
          g.sentence +=
              (120 + rng.draw(241)) * g.crimesSuspected[LAWFLAG_MURDER];
        }
      } else {
        if (g.sentence < 0) {
          g.sentence -= -1 * g.crimesSuspected[LAWFLAG_MURDER];
        } else if (g.crimesSuspected[LAWFLAG_MURDER] != 0) {
          g.sentence = (-1 * g.crimesSuspected[LAWFLAG_MURDER]).toSigned(16);
        }
      }
      if (g.sentence < 0) {
        g.sentence -= 1 * g.crimesSuspected[LAWFLAG_TREASON];
      } else if (g.crimesSuspected[LAWFLAG_TREASON] != 0) {
        g.sentence = (-1 * g.crimesSuspected[LAWFLAG_TREASON]).toSigned(16);
      }
      if (g.sentence > 0) {
        g.sentence = rules.scale(CampaignRule.sentencePercent, g.sentence);
      }
      if (lenient != 0 && g.sentence != -1) {
        g.sentence ~/= 2;
      }
      if (lenient != 0 && g.sentence == -1) {
        g.sentence = (240 + rng.draw(120)).toSigned(16);
      }
      if (rng.draw(2) == 0) {
        g.sentence += rules.scale(
          CampaignRule.sentencePercent,
          (120 + rng.draw(241)) * g.crimesSuspected[LAWFLAG_MAGIC],
        );
      } else if (g.crimesSuspected[LAWFLAG_MAGIC] != 0) {
        g.sentence = (-1 * g.crimesSuspected[LAWFLAG_MAGIC]).toSigned(16);
      }
      if (g.sentence < 0) {
        g.sentence -= 1 * g.crimesSuspected[LAWFLAG_SUPERHUMAN];
      } else if (g.crimesSuspected[LAWFLAG_SUPERHUMAN] != 0) {
        g.sentence = (-1 * g.crimesSuspected[LAWFLAG_SUPERHUMAN]).toSigned(16);
      }
      if (g.sentence < 0) {
        g.sentence -= 1 * g.crimesSuspected[LAWFLAG_SEXUALTREASON];
      } else if (g.crimesSuspected[LAWFLAG_SEXUALTREASON] != 0) {
        g.sentence = (-1 * g.crimesSuspected[LAWFLAG_SEXUALTREASON]).toSigned(
          16,
        );
      }
    } else if (!g.name.contains("Autoexecut") &&
        g.deathPenalty != 0 &&
        lenient != 0) {
      g.deathPenalty = 0;
      g.sentence = -1;
    }
    // MENTION LENIENCY
    if (lenient != 0 && !g.name.contains("Autoexecut")) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(5, 1);
      addText("During sentencing, the judge grants some leniency.", gameLog);
      gameLog.newline();
      await acknowledge();
    }
    // MENTION SENTENCE
    if (olddeathpenalty != 0) {
      g.deathPenalty = 1;
      g.sentence = 3;
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      move(7, 1);
      addText(g.properName, gameLog);
      addText(
        ", you will be returned to prison to carry out your death sentence.",
        gameLog,
      );
      gameLog.newline();
      await getKey();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(9, 1);
      addText(
        "The execution is scheduled to occur three months from now.",
        gameLog,
      );
      await getKey();
      await checkLiberalForCourtroomMovies(g, ALIGN_STALINIST);
    } else if (g.deathPenalty != 0) {
      g.sentence = 3;
      setColor(COLOR_YELLOW, COLOR_RED, true, false);
      move(7, 1);
      addText(g.properName, gameLog);
      addText(", you are sentenced to DEATH!", gameLog);
      gameLog.newline();
      await getKey();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(9, 1);
      addText(
        "The execution is scheduled to occur three months from now.",
        gameLog,
      );
      await getKey();
      if (g.name.contains("Autoexecut")) {
        await checkLiberalForCourtroomMovies(g, ALIGN_LIBERAL);
      } else {
        await checkLiberalForCourtroomMovies(g, ALIGN_ARCHCONSERVATIVE);
      }
    } else if (g.sentence >= 0 && oldsentence < 0 ||
        g.sentence == 0 && oldsentence > 0) {
      g.sentence = oldsentence;
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(7, 1);
      addText(g.properName, gameLog);
      addText(
        ", the court sees no need to add to your existing sentence.",
        gameLog,
      );
      move(8, 1);
      addText("You will be returned to prison to resume it", gameLog);
      if (g.sentence > 1 && lenient != 0) {
        g.sentence--;
        addText(", less a month for time already served.", gameLog);
      } else {
        addText(".", gameLog);
      }
      await acknowledge(screen.text(7, 9));
      await checkLiberalForCourtroomMovies(g, ALIGN_CONSERVATIVE);
    } else if (g.sentence == 0) {
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(7, 1);
      addText(g.properName, gameLog);
      addText(", consider this a warning.  You are free to go.", gameLog);
      await acknowledge(screen.text(7, 8));
      await checkLiberalForCourtroomMovies(g, ALIGN_CONSERVATIVE);
    } else {
      if (g.sentence >= 36) {
        g.sentence -= g.sentence.remainder(12);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(7, 1);
      addText(g.properName, gameLog);
      addText(", you are sentenced to ", gameLog);
      if (g.sentence > 1200) {
        g.sentence ~/= -1200;
      }
      if (g.sentence <= -1) {
        if (g.sentence < -1) {
          addText(-g.sentence, gameLog);
          addText(" consecutive life terms in prison", gameLog);
          gameLog.newline();
          // Don't bother saying this if the convicted already has one or
          // more life sentences. Makes the 'consecutively' and 'concurrently'
          // statements later easier to tack on.
          if (oldsentence >= 0) {
            addText(".", gameLog);
            await acknowledge();
            move(9, 1);
            addText("Have a nice day, ", gameLog);
            addText(g.properName, gameLog);
          }
        } else {
          addText("life in prison", gameLog);
        }
      } else if (g.sentence >= 36) {
        addText(g.sentence ~/ 12, gameLog);
        addText(" years in prison", gameLog);
      } else {
        addText(g.sentence, gameLog);
        addText(" month", gameLog);
        if (g.sentence > 1) {
          addText("s", gameLog);
        }
        addText(" in prison", gameLog);
      }
      // Mash together compatible sentences.
      if (g.sentence > 0 && oldsentence > 0 ||
          g.sentence < 0 && oldsentence < 0) {
        addText(",", gameLog);
        move(8, 1);
        if (lenient != 0) {
          if ((oldsentence < 0
                  ? -oldsentence
                  : oldsentence > (g.sentence < 0 ? 1 : 0)
                  ? -g.sentence
                  : g.sentence) !=
              0) {
            g.sentence = oldsentence;
          }
          addText("to be served concurrently", gameLog);
        } else {
          g.sentence += oldsentence;
          addText("to be served consecutively", gameLog);
        }
      }
      addText(".", gameLog);
      if (!g.name.contains("Autoexecut")) {
        // dejuice boss
        final boss = getPoolCreature(g.hireId);
        if (boss != -1 && pool[boss].juice > 50) {
          int juice = g.juice ~/ 10;
          if (juice < 5) {
            juice = 5;
          }
          addJuice(pool[boss], -juice, 0);
        }
      }
      await getKey();
      await checkLiberalForCourtroomMovies(g, ALIGN_CONSERVATIVE);
    }
    gameLog.nextMessage();
  }

  void imprison(Creature g) {
    g.location = findSiteIndexInCity(
      SITE_GOVERNMENT_PRISON,
      locations[g.location].city,
    );
  }

  bool shouldCommuteDeathSentence(Creature g) =>
      g.deathPenalty != 0 &&
      laws[LAW_DEATHPENALTY] == 2 &&
      !g.name.contains("Autoexecut");

  Future<void> commuteDeathSentence(Creature g) async {
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(8, 1);
    addText(g.name, gameLog);
    addText("'s death sentence has been commuted to life, ", gameLog);
    move(9, 1);
    addText("due to the abolition of the death penalty.", gameLog);
    gameLog.nextMessage();
    await acknowledge("${g.name}'s death sentence was commuted to life.");
    g.sentence = -1;
    g.deathPenalty = 0;
  }

  // RETURNS IF SCREEN WAS ERASED
  Future<int> prison(Creature g) async {
    const List<String> cruelAndUnusualExecutionMethods = <String>[
      "beheading",
      "drawing and quartering",
      "disemboweling",
      "one thousand cuts",
      "feeding the lions",
      "repeated gladiatorial death matches",
      "burning",
      "crucifixion",
      "head-squishing",
      "piranha tank swimming exhibition",
      "forced sucking of Ronald Reagan's ass",
      "covering with peanut butter and letting rats eat",
      "burying up to the neck in a fire ant nest",
      "running truck over the head",
      "drowning in a sewage digester vat",
      "chipper-shredder",
      "use in lab research",
      "blood draining",
      "chemical weapons test",
      "sale to a furniture maker",
      "sale to a CEO as a personal pleasure toy",
      "sale to foreign slave traders",
      "exposure to degenerate Bay 12 Curses games",
    ];
    const List<String> standardExecutionMethods = <String>[
      "lethal injection",
      "hanging",
      "firing squad",
      "electrocution",
    ];
    const String supposedlyPainlessExecutionMethod = "lethal injection";
    const String stalinistExecutionMethod = "shooting in the back of the head";
    const String militaryExecutionMethod = "firing squad";
    const String cinematicExecutionMethod = "shooting between the eyes";
    const List<String> wildwestExecutionMethods = <String>[
      "hanging high",
      "tying to railroad tracks",
      "being staked out in Injun country",
      "unceremonious shooting in chest",
      "unceremonious shooting in stomach",
      "unceremonious shooting in back",
      "high noon duel",
      "set against a man armed with a rifle, given only a pistol",
      "stabbing with a stiletto",
    ];
    const List<String> allShootExecutionMethods = <String>[
      "shooting in the back of the head",
      "shooting in the side of the head",
      "firing squad",
      "shooting between the eyes",
      "unceremonious shooting in chest",
      "unceremonious shooting in stomach",
      "unceremonious shooting in back",
    ];
    int isstalinst =
        (laws[LAW_FREESPEECH] == -2 ? 1 : 0) +
        (laws[LAW_LABOR] == 2 ? 1 : 0) +
        4 * (laws[LAW_FREESPEECH] == -2 && laws[LAW_LABOR] == 2 ? 1 : 0);
    int ismilitary =
        3 * (laws[LAW_MILITARY] == -2 ? 1 : 0) +
        (laws[LAW_MILITARY] == -1 ? 1 : 0);
    int ispainful =
        2 * (laws[LAW_DEATHPENALTY] == -2 ? 1 : 0) +
        8 * (laws[LAW_TORTURE] == -2 ? 1 : 0);
    int iscinematic =
        ((laws[LAW_DRUGS] == -2 ? 1 : 0) +
            (laws[LAW_WOMEN].abs() == 2 ? 1 : 0)) *
        (1 + (g.genderLiberal == GENDER_FEMALE ? 1 : 0));
    int isstandard =
        (laws[LAW_DEATHPENALTY] == -1 ? 1 : 0) +
        (laws[LAW_DEATHPENALTY] == 0 ? 1 : 0);
    int ishumane = laws[LAW_DEATHPENALTY] > 0 ? 1 : 0;
    int iswildwest =
        (0 < -2 - laws[LAW_RELIGION] ? -2 - laws[LAW_RELIGION] : 0) +
        (0 < -2 - laws[LAW_GAY] ? -2 - laws[LAW_GAY] : 0);
    int isallshoot =
        0 <
            -laws[LAW_GUNCONTROL] +
                (laws[LAW_DRUGS] < 0 ? 1 : 0) +
                (laws[LAW_ELECTIONS] < 0 ? 1 : 0)
        ? -laws[LAW_GUNCONTROL] +
              (laws[LAW_DRUGS] < 0 ? 1 : 0) +
              (laws[LAW_ELECTIONS] < 0 ? 1 : 0)
        : 0;
    final executioncounter = rng.draw(
      isallshoot +
          isstalinst +
          ismilitary +
          ispainful +
          iscinematic +
          isstandard +
          ishumane,
    );
    int movieevil = ALIGN_CONSERVATIVE;
    int movieexecutionstyle = -1;
    // More Terra Vitae code: if the victim is to be autoexecuted, then determine the method.
    if (g.name.contains("Autoexecut")) {
      if (g.name.contains("All")) {
        isallshoot = 66536;
      } else if (g.name.contains("Cruel")) {
        ispainful = 66536;
      } else if (g.name.contains("Standard")) {
        isstandard = 66536;
      } else if (g.name.contains("Humane")) {
        ishumane = 66536;
      } else if (g.name.contains("Stalin")) {
        isstalinst = 66536;
      } else if (g.name.contains("Military")) {
        ismilitary = 66536;
      } else if (g.name.contains("Cinema")) {
        iscinematic = 66536;
      } else if (g.name.contains("West")) {
        iswildwest = 66536;
      } else if (g.name.contains("Shoot")) {
        isstalinst *= 4;
        ismilitary *= 4;
        iscinematic *= 4;
        isallshoot *= 8;
        isstalinst++;
        ismilitary++;
        iscinematic++;
        isallshoot += 2;
        ispainful = 0;
        isstandard = 0;
        ishumane = 0;
        iswildwest = 0;
      }
    }
    int showed = 0;
    // People not on death row or about to be released can have a scene in prison
    if (g.deathPenalty == 0 &&
        g.sentence != 1 &&
        !g.name.contains("Autoexecut")) {
      if (laws[LAW_PRISONS] == 2) {
        // Liberal therapy.
        if (rng.draw(5) == 0) {
          await reeducation(g);
        }
      } else if (laws[LAW_PRISONS] == -2) {
        // Labor camp.
        if (rng.draw(5) == 0) {
          await laborCamp(g);
        }
      } else {
        // Normal prison.
        if (rng.draw(5) == 0) {
          await prisonScene(g);
        }
      }
    }
    // A prison scene may have killed, converted or freed the inmate.
    if (!g.alive ||
        g.location < 0 ||
        locations[g.location].type != SITE_GOVERNMENT_PRISON) {
      return 1;
    }
    if (g.sentence > 0) {
      // COMMUTE DEATH IN RIGHT CLIMATE
      if (shouldCommuteDeathSentence(g)) {
        await commuteDeathSentence(g);
        movieevil = -2;
        return 1;
      }
      // ADVANCE SENTENCE
      g.sentence--;
      if (g.sentence <= 0) {
        // EXECUTE
        if (g.deathPenalty != 0 ||
            (rules[CampaignRule.capitalAllowed] != 0 &&
                g.name.contains("Autoexecut"))) {
          String localstr = '';
          erase();
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          move(8, 1);
          addText("FOR SHAME:", gameLog);
          gameLog.newline();
          move(9, 1);
          addText("Today, the Conservative Machine executed ", gameLog);
          if (g.name.contains("Autoexecut")) {
            addText(g.properName, gameLog);
          } else {
            addText(g.name, gameLog);
          }
          gameLog.record(" ");
          move(10, 1);
          addText("by ", gameLog);
          if (executioncounter < isallshoot) {
            localstr = rng.pick(allShootExecutionMethods);
            movieevil = ALIGN_ARCHCONSERVATIVE;
            if (rng.draw(3) == 0) {
              movieexecutionstyle = GENRE_HORROR;
            } else {
              movieexecutionstyle = GENRE_NOIR;
            }
          } else if (executioncounter < isstalinst + isallshoot) {
            localstr = stalinistExecutionMethod;
            movieevil = ALIGN_STALINIST;
            if (rng.draw(3) == 0) {
              movieexecutionstyle = GENRE_ROMANCE;
            } else {
              movieexecutionstyle = GENRE_SPY;
            }
          } else if (executioncounter < isstalinst + ismilitary + isallshoot) {
            localstr = militaryExecutionMethod;
            movieevil = ALIGN_CONSERVATIVE;
            movieexecutionstyle = GENRE_WAR;
          } else if (executioncounter <
              isstalinst + ismilitary + ispainful + isallshoot) {
            localstr = rng.pick(cruelAndUnusualExecutionMethods);
            movieevil = ALIGN_ARCHCONSERVATIVE;
            if (rng.draw(3) == 0) {
              movieexecutionstyle = GENRE_COMEDY;
            } else {
              movieexecutionstyle = GENRE_HORROR;
            }
          } else if (executioncounter <
              isstalinst + ismilitary + ispainful + iscinematic + isallshoot) {
            localstr = cinematicExecutionMethod;
            movieevil = ALIGN_CONSERVATIVE;
            if (rng.draw(3) == 0) {
              movieexecutionstyle = GENRE_PORNOGRAPHY;
            } else {
              movieexecutionstyle = GENRE_WESTERN;
            }
          } else if (executioncounter <
              isstalinst +
                  ismilitary +
                  ispainful +
                  iscinematic +
                  isstandard +
                  isallshoot) {
            localstr = rng.pick(standardExecutionMethods);
            movieevil = ALIGN_CONSERVATIVE;
            if (rng.draw(3) == 0) {
              movieexecutionstyle = GENRE_HORROR;
            } else {
              movieexecutionstyle = GENRE_DRAMA;
            }
          } else if (executioncounter <
              isstalinst +
                  ismilitary +
                  ispainful +
                  iscinematic +
                  isstandard +
                  iswildwest +
                  isallshoot) {
            localstr = rng.pick(wildwestExecutionMethods);
            movieevil = ALIGN_ARCHCONSERVATIVE;
            movieexecutionstyle = GENRE_WESTERN;
          } else {
            localstr = supposedlyPainlessExecutionMethod;
            movieevil = ALIGN_MODERATE;
            if (rng.draw(3) == 0) {
              movieexecutionstyle = GENRE_SPACEOPERA;
            } else {
              movieexecutionstyle = GENRE_DRAMA;
            }
          }
          addText(localstr, gameLog);
          addText(".", gameLog);
          await getKey();
          // dejuice boss
          final boss = getPoolCreature(g.hireId);
          if (boss != -1 && !g.name.contains("Autoexecut")) {
            gameLog.newline();
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            move(12, 1);
            addText(pool[boss].name, gameLog);
            addText(" has failed the Liberal Crime Squad.", gameLog);
            gameLog.newline();
            move(14, 1);
            addText(
              "If you can't protect your own people, who can you protect?",
              gameLog,
            );
            await getKey();
            addJuice(pool[boss], -50, -50);
          } else {
            movieevil = ALIGN_LIBERAL;
          }
          gameLog.nextMessage();
          await g.die();
          if (g.type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(tvLeaderDiesStory(g, TVDEATH_EXECUTED_JUSTICE)!);
          }
          statDead++;
          showed = 1;
        } else {
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(8, 1);
          addText(g.name, gameLog);
          addText(" has been released from prison.", gameLog);
          gameLog.newline();
          move(9, 1);
          addText(
            "No doubt there are some mental scars, but the Liberal is back.",
            gameLog,
          );
          gameLog.nextMessage();
          await acknowledge("${g.name} was released from prison.");
          final clothes = Armor(
            this,
            armorTypes[armorTypeIndex("ARMOR_CLOTHES")],
            1,
            1,
          );
          g.giveArmor(clothes, null);
          // If their old base is no longer under LCS control, wander back to the
          // homeless shelter instead.
          if (!locations[g.base].lcsRenting()) {
            g.base = findHomelessShelterFor(g);
          }
          g.location = g.base;
          showed = 1;
        }
      } else if (g.sentence == 1) {
        if (g.deathPenalty != 0) {
          erase();
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(8, 1);
          if (g.name.contains("Autoexecut")) {
            addText(g.properName, gameLog);
          } else {
            addText(g.name, gameLog);
          }
          addText(" is due to be executed next month.", gameLog);
          gameLog.nextMessage();
          await getKey();
          showed = 1;
        } else {
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(8, 1);
          addText(g.name, gameLog);
          addText(" is due to be released next month.", gameLog);
          gameLog.nextMessage();
          await acknowledge("${g.name} is due for release next month.");
          showed = 1;
        }
      } else {
        if (g.deathPenalty != 0) {
          erase();
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          move(8, 1);
          if (g.name.contains("Autoexecut")) {
            addText(g.properName, gameLog);
          } else {
            addText(g.name, gameLog);
          }
          addText(" is due to be executed in ", gameLog);
          addText(g.sentence, gameLog);
          addText(" months.", gameLog);
          gameLog.nextMessage();
          await acknowledge(
            "${g.name} faces execution in ${g.sentence} months.",
          );
          showed = 1;
        }
      }
    }
    if (movieexecutionstyle >= 0) {
      if (movieexecutionstyle == GENRE_HORROR) {
        await checkMovieInspiration(
          20,
          movieexecutionstyle,
          VIEW_TORTURE,
          await getMovieViewForCreature(g),
          movieevil,
          INSPIRATION_EXECUTION,
          -1,
          1,
        );
      } else {
        await checkMovieInspiration(
          20,
          movieexecutionstyle,
          VIEW_DEATHPENALTY,
          await getMovieViewForCreature(g),
          movieevil,
          INSPIRATION_EXECUTION,
          -1,
          1,
        );
      }
    }
    return showed;
  }

  Future<void> reeducation(Creature g) async {
    const List<String> reeducationExperiences = <String>[
      " is subjected to rehabilitative therapy in prison.",
      " works on a prison mural about political diversity.",
      " routinely sees a Liberal therapist in prison.",
      " participates in a group therapy session in prison.",
      " sings songs with prisoners of all political persuasions.",
      " is encouraged to befriend Conservatives in prison.",
      " puts on an anti-crime performance in prison.",
      " sees a video in prison by victims of political crime.",
    ];
    int rattedout = 0;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(8, 1);
    addText(g.name, gameLog);
    addText(rng.pick(reeducationExperiences), gameLog);
    gameLog.newline();
    await acknowledge();
    move(10, 1);
    if (!g.attributeCheck(ATTRIBUTE_HEART, DIFFICULTY_FORMIDABLE)) {
      if (g.juice > 0 && rng.draw(2) != 0) {
        addText(g.name, gameLog);
        addText(" feels bad about LCS actions, and loses juice!", gameLog);
        addJuice(g, -50, 0);
      } else if (rng.draw(15) > g.getAttribute(ATTRIBUTE_WISDOM, true) ||
          g.getAttribute(ATTRIBUTE_WISDOM, true) <
              g.getAttribute(ATTRIBUTE_HEART, true)) {
        addText(g.name, gameLog);
        addText(" silently grows Wiser...", gameLog);
        g.adjustAttribute(ATTRIBUTE_WISDOM, 1);
      } else if (g.align == ALIGN_LIBERAL &&
          g.flag & CREATUREFLAG_LOVESLAVE != 0 &&
          rng.draw(4) != 0) {
        addText(g.name, gameLog);
        addText(" only stays loyal to the LCS for ", gameLog);
        final boss = getPoolCreature(g.hireId);
        addText(
          boss >= 0 ? pool[boss].name.toString() : "a former contact",
          gameLog,
        );
        addText(".", gameLog);
      } else {
        addText(g.name, gameLog);
        addText(" abandons the Liberal Crime Squad!", gameLog);
        // Rat out contact
        final contact = getPoolCreature(g.hireId);
        if (contact >= 0) {
          criminalize(pool[contact], LAWFLAG_RACKETEERING);
          pool[contact].confessions++;
        }
        await g.die();
        if (g.type == CREATURE_TERRAVITAE_LEADER) {
          newsStories.add(tvLeaderDiesStory(g, TVDEATH_ABANDON_LCS)!);
        }
        g.location = -1;
        rattedout = 1;
      }
    } else {
      addText(g.name, gameLog);
      addText(" remains strong.", gameLog);
    }
    gameLog.nextMessage();
    await acknowledge(screen.text(8, 12));
    if (rattedout != 0) {
      await checkMovieInspiration(
        20,
        GENRE_DRAMA,
        await getMovieViewForCreature(g),
        VIEW_PRISONS,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_PRISON,
        -1,
        1,
      );
    }
    erase();
    return;
  }

  Future<void> laborCamp(Creature g) async {
    int escaped = 0;
    int escapegenre = -1;
    int numEscaped = 0;
    int isdead = 0;
    String experience = '';
    // Escape attempt!
    if (g.hireId == -1 && rng.draw(3) == 0) {
      escaped = 2;
      experience =
          " leads the oppressed prisoners and overwhelms the prison guards!";
      escapegenre = GENRE_ACTION;
    } else if (g.skillCheck(SKILL_DISGUISE, DIFFICULTY_HEROIC) &&
        rng.draw(5) == 0) {
      escaped = 1;
      experience =
          " wears an electrician's outfit and rides away with some contractors.";
      g.giveArmorType(armorTypes[armorTypeIndex("ARMOR_WORKCLOTHES")], null);
      escapegenre = GENRE_SPY;
    } else if (g.skillCheck(SKILL_SECURITY, DIFFICULTY_CHALLENGING) &&
        g.skillCheck(SKILL_STEALTH, DIFFICULTY_HARD) &&
        rng.draw(10) == 0) {
      escaped = 1;
      experience = " picks the lock on their leg chains and then sneaks away!";
      escapegenre = GENRE_NOIR;
    } else if (g.skillCheck(SKILL_SCIENCE, DIFFICULTY_HARD) &&
        rng.draw(10) == 0) {
      escaped = 1;
      experience =
          " consumes drugs that simulate death, and is thrown out with the trash!";
      escapegenre = GENRE_SCIFI;
    }
    const List<String> laborCampExperiences = <String>[
      " is forced to operate dangerous machinery in prison.",
      " is beaten by sadistic prison guards.",
      " carries heavy burdens back and forth in prison labor camp.",
      " does back-breaking work all month in prison.",
      " gets in a brutal fight with another prisoner.",
      " participates in a quickly-suppressed prison riot.",
      " participates in a quickly-suppressed prison riot.",
    ];
    if (escaped == 0) {
      experience = rng.pick(laborCampExperiences);
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(8, 1);
    addText(g.name, gameLog);
    addText(experience, gameLog);
    gameLog.newline();
    await acknowledge();
    move(10, 1);
    if (escaped != 0) {
      final prison = g.location;
      addText(g.name, gameLog);
      addText(" escaped from prison!", gameLog);
      addJuice(g, 50, 1000);
      criminalize(g, LAWFLAG_ESCAPED);
      g.location = findHomelessShelterFor(g);
      if (escaped == 2) {
        for (int p = 0; p < pool.length; p++) {
          if (pool[p].alive &&
              pool[p].location == prison &&
              pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
            criminalize(pool[p], LAWFLAG_ESCAPED);
            pool[p].location = g.location;
            numEscaped++;
          }
        }
        if (numEscaped == 1) {
          gameLog.nextMessage();
          textAt(
            11,
            1,
            "Another imprisoned LCS member also gets out!",
            gameLog,
          );
        } else if (numEscaped > 1) {
          gameLog.nextMessage();
          textAt(
            11,
            1,
            "The LCS will rise again! Multiple LCS members escape!",
            gameLog,
          );
        }
      }
    } else if (rng.draw(4) == 0) {
      if (g.getAttribute(ATTRIBUTE_HEALTH, true) > 1) {
        addText(g.name, gameLog);
        addText(" is badly hurt in the process.", gameLog);
        addJuice(g, -40, 0);
        addJuice(g, -10, -50);
      } else {
        addText(g.name, gameLog);
        addText(" is found dead.", gameLog);
        await g.die();
        if (g.type == CREATURE_TERRAVITAE_LEADER) {
          newsStories.add(tvLeaderDiesStory(g, TVDEATH_DEAD_IN_PRISON)!);
        }
        g.location = -1;
        isdead = 1;
      }
    } else {
      addText(g.name, gameLog);
      addText(" managed to avoid lasting injury.", gameLog);
    }
    gameLog.nextMessage();
    await acknowledge(screen.text(8, 12));
    if (isdead != 0) {
      await checkMovieInspiration(
        10,
        GENRE_NOIR,
        await getMovieViewForCreature(g),
        VIEW_PRISONS,
        ALIGN_ARCHCONSERVATIVE,
        INSPIRATION_PRISON,
        -1,
        1,
      );
    }
    if (escapegenre >= 0) {
      await checkMovieInspiration(
        5 * (1 + numEscaped),
        escapegenre,
        VIEW_LIBERALCRIMESQUAD,
        VIEW_PRISONS,
        ALIGN_ELITELIBERAL,
        INSPIRATION_PRISON,
        -1,
        1,
      );
    }
    erase();
    return;
  }

  Future<void> prisonScene(Creature g) async {
    int escaped = 0;
    int numEscaped = 0;
    int escapegenre = -1;
    int escapedview = VIEW_LIBERALCRIMESQUAD;
    int effect = 0;
    String experience = '';
    if (g.juice + (g.hireId == -1 ? 1 : 0) * 300 > 500) {
      // Escape attempt!
      if (g.hireId == -1 && rng.draw(10) == 0) {
        escaped = 2;
        escapegenre = GENRE_ACTION;
        escapedview = VIEW_LIBERALCRIMESQUADPOS;
        experience =
            " leads a riot with dozens of prisoners chanting the LCS slogan!";
      } else if (g.skillCheck(SKILL_COMPUTERS, DIFFICULTY_FORMIDABLE) &&
          rng.draw(5) == 0) {
        escaped = 2;
        escapegenre = GENRE_SPY;
        experience =
            " codes a virus on a smuggled phone that opens all the prison doors!";
      } else if (g.skillCheck(SKILL_DISGUISE, DIFFICULTY_FORMIDABLE) &&
          rng.draw(5) == 0) {
        escaped = 1;
        escapegenre = GENRE_COMEDY;
        experience =
            " puts on smuggled street clothes and calmly walks out of prison.";
        g.giveArmorType(armorTypes[armorTypeIndex("ARMOR_CLOTHES")], null);
      } else if (g.skillCheck(SKILL_SECURITY, DIFFICULTY_HARD) &&
          g.skillCheck(SKILL_STEALTH, DIFFICULTY_HARD) &&
          rng.draw(5) == 0) {
        escaped = 1;
        escapegenre = GENRE_NOIR;
        experience =
            " jimmies the cell door and cuts the outer fence in the dead of night!";
      } else if (g.skillCheck(SKILL_SCIENCE, DIFFICULTY_CHALLENGING) &&
          g.skillCheck(SKILL_HANDTOHAND, DIFFICULTY_CHALLENGING) &&
          rng.draw(5) == 0) {
        escaped = 1;
        escapegenre = GENRE_SCIFI;
        escapedview = VIEW_DRUGS;
        experience =
            " intentionally ODs on smuggled drugs, then breaks out of the medical ward!";
      }
    }
    const List<String> goodExperiences = <String>[
      " advertises the LCS every day to other inmates.",
      " organizes a group of inmates to beat up on a serial rapist.",
      " learns lots of little skills from other inmates.",
      " gets a prison tattoo with the letters L-C-S.",
      " thinks up new protest songs while in prison.",
    ];
    const List<String> badExperiences = <String>[
      " gets sick for a few days from nasty prison food.",
      " spends too much time working out at the prison gym.",
      " is raped by another prison inmate, repeatedly.",
      " writes a letter to the warden swearing off political activism.",
      " rats out one of the other inmates in exchange for benefits.",
    ];
    const List<String> generalExperiences = <String>[
      " mouths off to a prison guard and ends up in solitary.",
      " gets high off drugs smuggled into the prison.",
      " does nothing but read books at the prison library.",
      " gets into a fight and is punished with latrine duty.",
      " constantly tries thinking how to escape from prison.",
    ];
    if (escaped == 0) {
      if (g.attributeCheck(ATTRIBUTE_HEART, DIFFICULTY_HARD)) {
        effect = 1;
        if (rng.draw(2) > 0) {
          experience = rng.pick(goodExperiences);
        } else {
          experience = rng.pick(generalExperiences);
        }
      } else if (g.attributeCheck(ATTRIBUTE_HEART, DIFFICULTY_CHALLENGING)) {
        effect = 0;
        experience = rng.pick(generalExperiences);
      } else {
        effect = -1;
        if (rng.draw(2) > 0) {
          experience = rng.pick(badExperiences);
        } else {
          experience = rng.pick(generalExperiences);
        }
      }
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(8, 1);
    addText(g.name, gameLog);
    addText(experience, gameLog);
    gameLog.newline();
    await acknowledge();
    move(10, 1);
    if (escaped != 0) {
      final prison = g.location;
      addText(g.name, gameLog);
      addText(" escaped from prison!", gameLog);
      addJuice(g, 50, 1000);
      criminalize(g, LAWFLAG_ESCAPED);
      g.location = findHomelessShelterFor(g);
      if (escaped == 2) {
        for (int p = 0; p < pool.length; p++) {
          if (pool[p].alive &&
              pool[p].location == prison &&
              pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
            criminalize(pool[p], LAWFLAG_ESCAPED);
            pool[p].location = g.location;
            numEscaped++;
          }
        }
        if (numEscaped == 1) {
          gameLog.nextMessage();
          textAt(
            11,
            1,
            "Another imprisoned LCS member also gets out!",
            gameLog,
          );
        } else if (numEscaped > 1) {
          gameLog.nextMessage();
          textAt(
            11,
            1,
            "The LCS will rise again! Multiple LCS members escape!",
            gameLog,
          );
        }
      }
    } else if (effect > 0) {
      addText(g.name, gameLog);
      addText(" has become a more hardened, Juicier criminal.", gameLog);
      addJuice(g, 20, 1000);
    } else if (effect < 0) {
      addText(g.name, gameLog);
      addText(" is kinda losing it in here. Juice, that is.", gameLog);
      addJuice(g, -20, -30);
    } else {
      addText(g.name, gameLog);
      addText(" seems to be mostly fine, though.", gameLog);
    }
    gameLog.nextMessage();
    await acknowledge(screen.text(8, 12));
    if (escapegenre >= 0) {
      await checkMovieInspiration(
        5 * (1 + numEscaped),
        escapegenre,
        escapedview,
        VIEW_PRISONS,
        ALIGN_ELITELIBERAL,
        INSPIRATION_PRISON,
        -1,
        1,
      );
    }
    erase();
    return;
  }
}
