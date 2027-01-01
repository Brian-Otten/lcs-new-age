// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

const _modeFlags = [
  ('classic', 'Classic Mode', 'No Conservative Crime Squad'),
  ('strong', 'Strong CCS', 'Start with an active and powerful rival'),
  ('nightmare', 'Nightmare Mode', 'Start under arch-conservative laws'),
  ('national', 'National LCS', 'Play across multiple cities'),
  ('marathon', 'Marathon Mode', 'Block Liberal constitutional amendments'),
  ('stalin', 'Stalinist Mode', 'Enable the Comrade Squad (experimental)'),
];
const _modeChoices = {
  'Y': ('agenda', 'Your Agenda', ['No Compromise', 'Democrat']),
  'W': (
    'war',
    'Civil War',
    ['Normal', 'Likely', 'Unlikely', 'Already started', 'Never'],
  ),
  'K': ('field', 'Field Learning', ['Fast', 'Classic', 'Hard']),
  'M': (
    'movies',
    'Movies',
    ['Frequent', 'Common', 'Uncommon', 'Rare', 'Exotic', 'Never'],
  ),
};

extension StartNewGameRules on TerraSimulation {
  // Always start these choices fresh. Only merge them with the gameplay
  // draft once the player confirms, before opening a new campaign.
  Future<Map<String, int>?> _newGameModes() async {
    final modes = <String, int>{};
    var draft = _gameplayDefaults();
    while (true) {
      _heading('NEW GAME   /   CAMPAIGN MODES');
      _center(
        4,
        'Choose modes for this campaign. Press a letter or click a row.',
      );
      for (final (i, flag) in _modeFlags.indexed) {
        final (id, label, help) = flag;
        final check = modes.containsKey(id) ? 'X' : ' ';
        _option(
          6 + i,
          3,
          String.fromCharCode(65 + i),
          '[$check] $label - $help',
        );
      }
      for (final (i, entry) in _modeChoices.entries.indexed) {
        final (id, label, values) = entry.value;
        final selected = values[modes[id] ?? 0];
        _option(13 + i ~/ 2, i.isEven ? 3 : 42, entry.key, '$label: $selected');
      }
      _option(17, 3, 'O', 'Gameplay options');
      setColor(COLOR_BLACK, COLOR_BLACK, true);
      textAt(
        20,
        3,
        loaded != 0
            ? 'Your existing campaign will remain available under Load & Manage Saves.'
            : 'Press Enter to continue with the selected modes.',
      );
      _option(22, 3, 'Enter', 'Create founder');
      _option(22, 49, 'Esc', 'Back to title');
      final key = await getKey();
      if (key == ESC) return null;
      if (_confirm(key)) return {...draft, ...modes};
      if (key >= Key.a && key < Key.a + _modeFlags.length) {
        final id = _modeFlags[key - Key.a].$1;
        if (modes.remove(id) == null) {
          modes[id] = 1;
          if (id == 'classic') modes.remove('strong');
          if (id == 'strong') modes.remove('classic');
        }
        continue;
      }
      final choice = key >= Key.a && key <= Key.z
          ? _modeChoices[String.fromCharCode(key).toUpperCase()]
          : null;
      if (choice != null) {
        final (id, _, values) = choice;
        final next = ((modes[id] ?? 0) + 1) % values.length;
        if (next == 0) {
          modes.remove(id);
        } else {
          modes[id] = next;
        }
      } else if (key == Key.o) {
        draft = await _campaignOptions(current: draft) ?? draft;
      } else if (key != Key.num5) {
        // Keep the other legacy shortcuts. Juice is under Gameplay Options.
        await _editCampaignChoice(key, draft);
      }
    }
  }

  Future<void> setupNewGame(Map<String, int> settings) async {
    rules = CampaignRules(settings);
    ledger.forceFunds(rules[CampaignRule.startingCash]);
    attitude[VIEW_LIBERALCRIMESQUAD] = rules[CampaignRule.startingFame];
    attitude[VIEW_LIBERALCRIMESQUADPOS] = rules[CampaignRule.startingApproval];
    music.play(MUSIC_NEWGAME);
    final classicmode = settings['classic'] == 1;
    final strongccs = settings['strong'] == 1;
    final nightmarelaws = settings['nightmare'] == 1;
    multipleCityMode = settings['national'] == 1;
    noCourtPurge = noTermLimit = settings['marathon'] == 1;
    stalinMode = settings['stalin'] == 1;
    winCondition = settings['agenda'] ?? WINCONDITION_ELITE;
    fieldSkillRate = settings['field'] ?? FIELDSKILLRATE_FAST;
    movieFrequency = settings['movies'] ?? MOVIENUMBER_FREQUENT;
    final war = settings['war'] ?? 0;
    globalViolenceThreshold = switch (war) {
      1 => VIOLENCE_CIVILWAR_LIKELY,
      2 => VIOLENCE_CIVILWAR_UNLIKELY,
      _ => VIOLENCE_CIVILWAR_NORMAL,
    };
    civilwarcherry = switch (war) {
      3 => 1,
      4 => -1,
      _ => 0,
    };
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
    if (winCondition == WINCONDITION_EASY) terraVitaeHealth -= 2;
    if (settings['field'] == FIELDSKILLRATE_FAST) terraVitaeHealth -= 2;
    if (fieldSkillRate == FIELDSKILLRATE_HARD) terraVitaeHealth += 4;
    for (int i = 0; i < LAWNUM; i++) {
      laws[i] = settings['law$i'] ?? laws[i];
    }
    for (int i = 0; i < VIEWNUM; i++) {
      attitude[i] = settings['opinion$i'] ?? attitude[i];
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

  Future<void> makeCharacter(Map<String, int> settings) async {
    final newcr = Creature(this);
    final movieodds = 10 * (endGameState + 4 - laws[LAW_FREESPEECH]);
    newcr.align = 1;
    newcr.medicalBills = rules[CampaignRule.startingDebt];
    newcr.juice = rules[CampaignRule.juiceFounderBonus];
    for (int id = 0; id < _baseStats.length; id++) {
      newcr.setAttribute(id, settings['stat$id'] ?? _baseStats[id]);
    }
    for (int sk = 0; sk < SKILLNUM; sk++) {
      newcr.setSkill(sk, settings['skill$sk'] ?? 0);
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
      addText("Enter - Begin your childhood");
      markChoice(screen.y, 4, screen.x - 4, 10);
      for (int i = 0; i < (multipleCityMode ? 4 : 5); i++) {
        markChoice(7 + 2 * i, 2, 74, Key.a + i);
      }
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
      if (_confirm(c)) break;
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
    for (int q = 0; q < _childhood.length; q++) {
      // Keep exactly one fate draw per question, even for manual choices.
      final selection = rng.draw(5);
      final preset = settings['answer$q'];
      if (preset == null) {
        do {
          _drawQuestion(q, newcr, choices ? null : selection);
          c = await getKey();
          if (!choices) c = Key.a + selection;
        } while (c < Key.a || c > Key.e);
      } else {
        c = Key.a + preset;
      }
      final answer = _childhood[q].$2[c - Key.a];
      answer.apply(newcr);
      switch (q) {
        case 0:
          const dates = [(10, 19), (3, 3), (1, 24), (10, 16), (9, 4)];
          final date = dates[c - Key.a];
          newcr.birthdayMonth = date.$1;
          newcr.birthdayDay = date.$2;
        case 6:
          if (c == Key.d) gaylawyer = true;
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
          }
          if (c == Key.c) {
            ledger.forceFunds(math.max(ledger.getFunds(), 1000));
          }
          if (c == Key.d) {
            makelawyer = true;
          }
          if (c == Key.e) {
            hasmaps = true;
          }
        case 9:
          if (c == Key.a) {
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
          }
          if (c == Key.b) {
            newcr.type = CREATURE_GANGMEMBER;
            newcr.typeIdname = "CREATURE_GANGMEMBER";
            base = SITE_BUSINESS_CRACKHOUSE;
            recruits = RECRUITS_GANG;
          }
          if (c == Key.c) {
            newcr.type = CREATURE_COLLEGESTUDENT;
            newcr.typeIdname = "CREATURE_COLLEGESTUDENT";
            base = SITE_RESIDENTIAL_APARTMENT;
            ledger.forceFunds(ledger.getFunds() + 200);
          }
          if (c == Key.d) {
            newcr.type = CREATURE_HSDROPOUT;
            newcr.typeIdname = "CREATURE_HSDROPOUT";
            base = SITE_RESIDENTIAL_SHELTER;
          }
          if (c == Key.e) {
            newcr.type = CREATURE_POLITICALACTIVIST;
            newcr.typeIdname = "CREATURE_POLITICALACTIVIST";
            base = SITE_RESIDENTIAL_TENEMENT;
            ledger.forceFunds(ledger.getFunds() + 50);
          }
      }
      erase();
      final (genre, firstView, secondView, alignment) = answer.movie;
      await checkMovieInspiration(
        switch (q) {
          0 || 8 => movieodds,
          9 => movieodds * 2,
          _ => movieodds ~/ 2,
        },
        genre,
        firstView,
        secondView,
        alignment,
        INSPIRATION_BEGINNING,
        q,
        1,
      );
      if (q == 0) {
        newcr.age = year - 1984;
        if (month < newcr.birthdayMonth ||
            month == newcr.birthdayMonth && day < newcr.birthdayDay) {
          newcr.age--;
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
            locations[l].renting = rules.scale(CampaignRule.rentPercent, 500);
          case SITE_RESIDENTIAL_APARTMENT:
            locations[l].renting = rules.scale(CampaignRule.rentPercent, 200);
          case SITE_RESIDENTIAL_TENEMENT:
            locations[l].renting = rules.scale(CampaignRule.rentPercent, 100);
          case SITE_BUSINESS_CRACKHOUSE:
            locations[l].renting = RENTING_PERMANENT;
            locations[l].compoundStores += 100;
        }
        locations[l].compoundStores += rules[CampaignRule.startingRations];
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
        } else if (line.contains("C/") ||
            line.contains("m/") ||
            line.contains("L/")) {
          final base = line.contains("C/")
              ? ALIGN_CONSERVATIVE
              : line.contains("L/")
              ? ALIGN_LIBERAL
              : ALIGN_MODERATE;
          newArmy.laws.fillRange(0, LAWNUM, base);
          for (final law in [LAW_FREESPEECH, LAW_FLAGBURNING, LAW_RELIGION]) {
            newArmy.laws[law]++;
          }
          newArmy.laws[LAW_GUNCONTROL]--;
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
        } else if (line.contains("R=") || line.contains("R0")) {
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
    if (revolutionaryArmies.isEmpty) {
      civilwarcherry = -1;
      return;
    }
    a = 0;
    totalpercent = 0;
    for (; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
      revolutionaryArmies[a].mapcoverage = 100 ~/ revolutionaryArmies.length;
      revolutionaryArmies[a].strength = revolutionaryArmies.length;
      totalpercent += revolutionaryArmies[a].mapcoverage;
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
        case SITE_CITY_LOS_ANGELES:
          final ally = globalDifficultyCounter == 0
              ? revolutionaryArmies.indexWhere(
                  (army) => locations[l].type == SITE_CITY_SEATTLE
                      ? army.lcsAlignment > 0
                      : army.tvAlignment > 0,
                )
              : -1;
          locations[l].armyController = ally >= 0
              ? ally
              : rng.draw(revolutionaryArmies.length);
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
                        (revolutionaryArmies[a].laws[l2] - ALIGN_ELITELIBERAL)
                            .abs();
                  } else {
                    misfit[a] +=
                        (revolutionaryArmies[a].laws[l2] -
                                ALIGN_ARCHCONSERVATIVE)
                            .abs();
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
