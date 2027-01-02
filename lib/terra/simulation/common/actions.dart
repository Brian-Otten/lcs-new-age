// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonActionsRules on TerraSimulation {
  Future<int> endCheck(int cause) async {
    bool dead = true;
    for (int p = 0; p < pool.length && dead; p++) {
      if (pool[p].alive &&
          pool[p].align == 1 &&
          !(pool[p].flag & CREATUREFLAG_SLEEPER != 0 && pool[p].hireId != -1)) {
        dead = false;
      }
    }
    if (dead) {
      if (cause == -2) {
        music.play(MUSIC_DEFEAT);
        return 1;
      }
      // OK if we didn't return yet it's REALLY Game Over, right now, but we need to find out why
      if (cause == -1) {
        if (locations[curSite].siege.siege != 0) {
          switch (locations[curSite].siege.siegetype) {
            case SIEGE_POLICE:
              saveHighScore(END_POLICE);
            case SIEGE_CIA:
              saveHighScore(END_CIA);
            case SIEGE_HICKS:
              saveHighScore(END_HICKS);
            case SIEGE_CORPORATE:
              saveHighScore(END_CORP);
            case SIEGE_CCS:
              saveHighScore(END_CCS);
            case SIEGE_FIREMEN:
              saveHighScore(END_FIREMEN);
            case SIEGE_ICA:
              saveHighScore(END_ICA);
            case SIEGE_CHURCH:
              saveHighScore(END_CHURCH);
            case SIEGE_MAFIA:
              saveHighScore(END_MAFIA);
            case SIEGE_GANGS:
              saveHighScore(END_GANGS);
            case SIEGE_SUPERHEROES:
              saveHighScore(END_SUPERHEROES);
            case SIEGE_SUPERCRIMINALS:
              saveHighScore(END_SUPERCRIMINALS);
            case SIEGE_SUPERVILLAIN:
              saveHighScore(END_SUPERVILLAIN);
            case SIEGE_TERRAVITAE:
              saveHighScore(END_TERRAVITAE);
            case SIEGE_MURDERERS:
              saveHighScore(END_MURDERERS);
            case SIEGE_REVOLUTIONARYARMY:
              saveHighScore(END_REVOLUTION);
          }
        } else {
          saveHighScore(END_DEAD);
        }
      } else {
        saveHighScore(cause);
      }
      // You just lost the game!
      await resetGame();
      await viewHighScores(MUSIC_OFF);
      endGame(0);
    }
    // But first, we also need to find out if Terra Vitae got croaked.
    if (uniqueCreatures.tvLeaderState == UNIQUECREATURE_DEAD) {
      dead = true;
    } else {
      dead = false;
    }
    if (dead) {
      for (int i = 0; i.toUnsigned(32) < pool.length; i++) {
        if (pool[i].alive && pool[i].type == CREATURE_TERRAVITAE_LEADER) {
          dead = false;
          break;
        }
      }
    }
    if (dead && !tvLeaderAlreadyDied) {
      await uniqueCreatures.tvLeaderDeath();
      tvLeaderAlreadyDied = true;
    }
    return 0;
  }

  bool isCriminal(Creature cr) {
    for (int i = 0; i < LAWFLAGNUM; i++) {
      if (cr.crimesSuspected[i] != 0) {
        return true;
      }
    }
    return false;
  }

  Future<void> hospitalize(int loc, Creature patient) async {
    // He's dead, Jim
    if (!patient.alive) {
      return;
    }
    final time = clinicTime(patient);
    if (time > 0) {
      final patientsquad = squadById(patient.squadId);
      patient.clinic = time;
      patient.squadId = -1;
      patient.location = loc;
      // Inform about the hospitalization
      makeDelimiter(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(patient.name, gameLog);
      addText(" will be at ", gameLog);
      addText(locations[loc].name, gameLog);
      addText(" for ", gameLog);
      addText(time, gameLog);
      addText(" ", gameLog);
      if (time > 1) {
        addText("months", gameLog);
      } else {
        addText("month", gameLog);
      }
      addText(".", gameLog);
      gameLog.nextMessage();
      await acknowledge(screen.text(8, 8));
      patientsquad?.removeMember(patient);
    }
  }

  int clinicTime(Creature g) {
    int time = 0;
    for (int w = 0; w < BODYPARTNUM; w++) {
      if (g.wound[w] & WOUND_NASTYOFF != 0 && g.blood < 100) {
        time++;
      }
    }
    if (g.blood <= 10) {
      time++;
    }
    if (g.blood <= 50) {
      time++;
    }
    if (g.blood < 100) {
      time++;
    }
    if (g.special[SPECIALWOUND_RIGHTLUNG] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_LEFTLUNG] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_HEART] == 0) {
      time += 2;
    }
    if (g.special[SPECIALWOUND_LIVER] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_STOMACH] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_RIGHTKIDNEY] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_LEFTKIDNEY] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_SPLEEN] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_RIBS] < RIBNUM) {
      time++;
    }
    if (g.special[SPECIALWOUND_NECK] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_UPPERSPINE] == 0) {
      time++;
    }
    if (g.special[SPECIALWOUND_LOWERSPINE] == 0) {
      time++;
    }
    return time;
  }

  void criminalizeParty(int crime) {
    if (activeSquad == null) {
      return;
    }
    for (int p = 0; p < 6; p++) {
      if (activeSquad!.squad[p] != null) {
        if (!activeSquad!.squad[p]!.alive) {
          continue;
        }
        criminalize(activeSquad!.squad[p]!, crime);
      }
    }
  }

  void criminalizePool(int crime, int exclude, int loc) {
    for (int p = 0; p < pool.length; p++) {
      if (p == exclude) {
        continue;
      }
      if (loc != -1 && pool[p].location != loc) {
        continue;
      }
      criminalize(pool[p], crime);
    }
  }

  void criminalize(Creature cr, int crime) {
    if (globalDisableCriminalization != 0) {
      return;
    }
    if (mode == GAMEMODE_SITE) {
      if (locations[curSite].siege.siege != 0) {
        // Do not criminalize the LCS for self-defense against
        // extrajudicial raids (although superheroes are legal)
        if (locations[curSite].siege.siegetype != SIEGE_POLICE &&
            locations[curSite].siege.siegetype != SIEGE_SUPERHEROES) {
          return;
        }
      } else if (locations[curSite].renting == RENTING_CCS ||
          locations[curSite].type == SITE_EVIL_SUPERVILLAIN) {
        // Do not criminalize the LCS for crimes against the CCS or supervillains
        return;
      }
    }
    cr.crimesSuspected[crime]++;
    cr.heat += lawFlagHeat(crime);
  }

  void juiceParty(int juice, int cap) {
    if (activeSquad != null) {
      for (int p = 0; p < 6; p++) {
        if (activeSquad!.squad[p] != null) {
          if (activeSquad!.squad[p]!.alive) {
            addJuice(activeSquad!.squad[p]!, juice, cap);
          }
        }
      }
    }
  }

  void addJuice(Creature cr, int juice, int cap) {
    _applyJuice(cr, rules.juiceChange(juice), cap);
  }

  // Shares already include the modifier on the original award. Preserve
  // Terra Vitae's integer division, including for negative shares.
  void _applyJuice(Creature cr, int amount, int limit) {
    if (amount == 0 || (amount > 0 ? cr.juice >= limit : cr.juice <= limit)) {
      return;
    }
    final next = cr.juice + amount;
    cr.juice = (amount > 0 ? math.min(next, limit) : math.max(next, limit))
        .clamp(-50, 1000);
    final share = amount ~/ 5;
    if (share == 0 || cr.hireId == -1) return;
    for (final recruiter in pool) {
      if (recruiter.id == cr.hireId) {
        _applyJuice(recruiter, share, limit);
        break;
      }
    }
  }

  void removeSquadInfo(Creature cr) {
    squadById(cr.squadId)?.removeMember(cr);
    cr.squadId = -1;
  }

  void cleanGoneSquads() {
    for (int sq = squads.length - 1; sq >= 0; sq--) {
      final team = squads[sq];
      // Compact the actual slots. A dead member can already have its squad
      // ID cleared, in which case looking it up by ID never removes the slot.
      var count = 0;
      for (final member in team.squad) {
        if (member == null) continue;
        if (member.alive) {
          team.squad[count++] = member;
        } else if (member.squadId == team.id) {
          member.squadId = -1;
        }
      }
      team.squad.fillRange(count, team.squad.length, null);
      if (count == 0) {
        if (activeSquad == team) {
          activeSquad = null;
        }
        removeEntry(squads, sq);
      } else {
        final home = team.squad.first!.base;
        if (home >= 0 && home < locations.length) {
          locations[home].getloot(team.loot);
        }
      }
    }
  }

  void locateSquad(Squad? st, int loc) {
    for (int p = 0; p < 6; p++) {
      if (st!.squad[p] != null) {
        st.squad[p]!.location = loc;
        if (st.squad[p]!.carId != -1) {
          final v = idGetcar(st.squad[p]!.carId);
          if (v != -1) {
            vehicles[v].setLocation(loc);
          }
        }
      }
    }
  }

  // Picks a random option, based on the weights provided
  int chooseOne(List<int> weightList, int numberOfOptions, int defaultValue) {
    int weightTotal = 0;
    int option = 0;
    for (option = 0; option < numberOfOptions; option++) {
      weightTotal += weightList[option];
    }
    if (weightTotal < 1) {
      return defaultValue;
    }
    int choose = rng.draw(weightTotal);
    for (option = 0; option < numberOfOptions; option++) {
      choose -= weightList[option];
      if (choose < 0) {
        break;
      }
    }
    return option;
  }

  void baseSquad(Squad? st, int loc) {
    for (int p = 0; p < 6; p++) {
      if (st!.squad[p] != null) {
        st.squad[p]!.base = loc;
      }
    }
  }

  void changePublicOpinion(int v, int power, int affect, int cap) {
    // First note this in the liberal influence -- mostly for the
    // sake of the nice visual intelligence report entry
    if (v < VIEWNUM - 6) {
      backgroundLiberalInfluence[v] += power * 10;
    }
    if (v == VIEW_LIBERALCRIMESQUAD) {
      affect = 0;
    }
    if (v == VIEW_LIBERALCRIMESQUADPOS) {
      affect = 0;
    }
    if (v == VIEW_LIBERALCRIMESQUADPOS) {
      final mood = publicMood(-1);
      if (cap > mood + 40) {
        cap = (mood + 40).toSigned(8);
      }
    }
    int effpower = power;
    // Affect is whether the LCS is publicly known to be behind
    // the circumstances creating the public opinion change
    if (affect == 1) {
      // Aff is the % of people who know/care about the LCS
      final aff = attitude[VIEW_LIBERALCRIMESQUAD];
      // opinions
      final rawpower = float32(
        float32(power.toDouble() * (100 - aff).toDouble()) / 100.0,
      ).truncate();
      // Affected power is the remainder of the action besides
      // rawpower, the amount of the people who know of the LCS
      // and have it alter their opinion
      int affectedpower = power - rawpower;
      if (affectedpower > 0) {
        // Dist is a combination of the relative popularity of the LCS
        // to the issue and the absolute popularity of the LCS. Very
        // popular LCS on a very unpopular issue is very influential.
        // Very unpopular LCS on a very popular issue has the ability
        // to actually have a reverse effect.
        final dist =
            attitude[VIEW_LIBERALCRIMESQUADPOS] -
            attitude[v] +
            attitude[VIEW_LIBERALCRIMESQUADPOS] -
            50;
        // Affected power is then scaled by dist -- if the LCS is
        // equally popular as the issue, it's equally powerful as
        // the rawpower. For every 10% up or down past there, it's
        // 10% more or less powerful.
        affectedpower =
            (affectedpower.toDouble() * (100.0 + dist.toDouble()) / 100.0)
                .truncate();
      }
      // Effpower is then the sum of the rawpower (people who don't know
      // about the LCS) and the affectedpower (people who do know
      // about the LCS and had their judgment swayed by their opinion
      // of it).
      effpower = rawpower + affectedpower;
    } else if (affect == -1) {
      // Simplifed algorithm for affect by CCS respect
      effpower = power * (100 - attitude[VIEW_CONSERVATIVECRIMESQUAD]) ~/ 100;
    }
    if (v == VIEW_LIBERALCRIMESQUAD) {
      // Only half the country will ever hear about the LCS at one time,
      // and people will only grudgingly lose fear of it
      if (effpower < -5) {
        effpower = -5;
      }
      if (effpower > 50) {
        effpower = 50;
      }
    } else if (v == VIEW_LIBERALCRIMESQUADPOS) {
      // Only 50% of the country can be swayed at once in their views
      // of the LCS negatively, 5% positively
      if (effpower < -50) {
        effpower = -50;
      }
      if (effpower > 5) {
        effpower = 5;
      }
    }
    // Scale the magnitude of the effect based on how much
    // people are paying attention to the issue
    effpower = float32(
      effpower.toDouble() *
          float32(1.0 + float32(publicInterest[v].toDouble() / 50.0)),
    ).truncate();
    // Then affect public interest
    if (publicInterest[v] < cap ||
        v == VIEW_LIBERALCRIMESQUADPOS && publicInterest[v] < 100) {
      publicInterest[v] += effpower < 0 ? -effpower : effpower;
    }
    if (effpower > 0) {
      // Some things will never persuade the last x% of the population.
      // If there's a cap on how many people will be impressed, this
      // is where that's handled.
      if (attitude[v] + effpower > cap) {
        if (attitude[v] > cap) {
          effpower = 0;
        } else {
          effpower = cap - attitude[v];
        }
      }
    }
    // Finally, apply the effect.
    attitude[v] += effpower;
    if (attitude[v] < 0) {
      attitude[v] = 0;
    }
    if (attitude[v] > 100) {
      attitude[v] = 100;
    }
  }

  int lawFlagHeat(int lawflag) =>
      rules.scale(CampaignRule.chargeHeat, _baseChargeHeat(lawflag));

  int _baseChargeHeat(int lawflag) {
    // - Jonathan S. Fox
    switch (lawflag) {
      case LAWFLAG_TREASON:
        return 100;
      case LAWFLAG_TERRORISM:
        return 100;
      case LAWFLAG_MURDER:
        return 20;
      case LAWFLAG_KIDNAPPING:
        return 20;
      case LAWFLAG_BANKROBBERY:
        return 20;
      case LAWFLAG_ARSON:
        return 50;
      case LAWFLAG_BURNFLAG:
        return 0;
      case LAWFLAG_SPEECH:
        return 0;
      case LAWFLAG_BROWNIES:
        return 20;
      case LAWFLAG_ESCAPED:
        return 50;
      case LAWFLAG_HELPESCAPE:
        return 50;
      case LAWFLAG_JURY:
        return 0;
      case LAWFLAG_RACKETEERING:
        return 50;
      case LAWFLAG_EXTORTION:
        return 20;
      case LAWFLAG_ARMEDASSAULT:
        return 0;
      case LAWFLAG_ASSAULT:
        return 0;
      case LAWFLAG_CARTHEFT:
        return 0;
      case LAWFLAG_CCFRAUD:
        return 20;
      case LAWFLAG_THEFT:
        return 0;
      case LAWFLAG_PROSTITUTION:
        return 0;
      case LAWFLAG_HIREILLEGAL:
        return 10;
      case LAWFLAG_COMMERCE:
        return 20;
      case LAWFLAG_INFORMATION:
        return 50;
      case LAWFLAG_BURIAL:
        return 0;
      case LAWFLAG_BREAKING:
        return 0;
      case LAWFLAG_VANDALISM:
        return 0;
      case LAWFLAG_RESIST:
        return 10;
      case LAWFLAG_DISTURBANCE:
        return 0;
      case LAWFLAG_PUBLICNUDITY:
        return 5;
      case LAWFLAG_ATHLETICS:
        return 0;
      case LAWFLAG_LOITERING:
        return 0;
      case LAWFLAG_ADULTERY:
        return 20;
      case LAWFLAG_HOMOSEXUALITY:
        return 20;
      case LAWFLAG_MAGIC:
        return 50;
      case LAWFLAG_SUPERHUMAN:
        return 100;
      case LAWFLAG_SEXUALTREASON:
        return 100;
      default:
        return 0;
    }
  }

  // Determines the number of subordinates a creature may command
  int maxSubordinates(Creature cr) {
    // brainwashed recruits can't recruit normally
    if (cr.flag & CREATUREFLAG_BRAINWASHED != 0) {
      return 0;
    }
    final earned = math.min(cr.juice ~/ 25, cr.getSkill(SKILL_PERSUASION) ~/ 2);
    int recruitcap =
        rules.scale(CampaignRule.juiceRecruitPercent, earned) +
        rules[CampaignRule.recruitBonus];
    // Cap for founder
    if (cr.hireId == -1 && cr.align == 1) {
      recruitcap += 6;
    }
    return recruitcap < 0 ? 0 : recruitcap;
  }

  // Determines the number of subordinates a creature may recruit,
  // based on their max and the number they already command
  int subordinatesLeft(Creature cr) {
    int recruitcap = maxSubordinates(cr);
    for (int p = 0; p < pool.length; p++) {
      // ignore seduced and brainwashed characters
      if (pool[p].hireId == cr.id &&
          pool[p].alive &&
          pool[p].flag & (CREATUREFLAG_LOVESLAVE | CREATUREFLAG_BRAINWASHED) ==
              0) {
        recruitcap--;
      }
    }
    if (recruitcap > 0) {
      return recruitcap;
    } else {
      return 0;
    }
  }

  // Determines the number of love slaves a creature has
  int loveSlaves(Creature cr) {
    int loveSlaves = 0;
    for (int p = 0; p < pool.length; p++) {
      // If subordinate and a love slave
      if (pool[p].hireId == cr.id &&
          pool[p].alive &&
          pool[p].flag & CREATUREFLAG_LOVESLAVE != 0) {
        loveSlaves++;
      }
    }
    return loveSlaves;
  }

  // Determines the number of love slaves a creature may recruit,
  // based on max minus number they already command
  int loveSlavesLeft(Creature cr) {
    // Get maximum lovers
    final loveslaveseductioncap = cr.getSkill(SKILL_SEDUCTION) ~/ 2 + 1;
    final loveslavejuicecap = 1 + cr.juice ~/ 25;
    int betweenloveslavecap = 0;
    // Terra Vitae: sticky part, prevent the player from creating an infinite network of loveslaves!
    if (cr.hireId == -1 || cr.type == CREATURE_TERRAVITAE_LEADER) {
      betweenloveslavecap = loveslaveseductioncap;
    } else {
      betweenloveslavecap = math.min(loveslavejuicecap, loveslaveseductioncap);
    }
    // -1 if they're a love slave (their boss is a lover)
    if (cr.flag & CREATUREFLAG_LOVESLAVE != 0) {
      betweenloveslavecap--;
    }
    // Subtract number of love slaves they have
    betweenloveslavecap -= loveSlaves(cr);
    // If they can have more, return that number
    if (betweenloveslavecap > 0) {
      return betweenloveslavecap;
    } else {
      return 0;
    }
  }

  // Determines the number of recruitment meetings a creature has scheduled
  int scheduledMeetings(Creature cr) {
    int meetings = 0;
    for (int p = recruits.length - 1; p >= 0; p--) {
      // If meeting is with this creature
      if (recruits[p].recruiterId == cr.id) {
        meetings++;
      }
    }
    return meetings;
  }

  // Determines the number of dates a creature has scheduled
  int scheduledDates(Creature cr) {
    int dates = 0;
    for (int p = this.dates.length - 1; p >= 0; p--) {
      // Does this creature have a list of dates scheduled?
      if (this.dates[p].macId == cr.id) {
        dates = this.dates[p].date.length;
        break;
      }
    }
    return dates;
  }

  int randomIssue(bool coreOnly) {
    final interestArray = List<int>.filled(38, 0);
    int totalInterest = 0;
    final numviews = coreOnly
        ? VIEWNUM - 6
        : endGameState >= ENDGAME_CCS_DEFEATED || ccsCherryBusted == 0
        ? VIEWNUM - 1
        : VIEWNUM;
    for (int i = 0; i < numviews; i++) {
      interestArray[i] = publicInterest[i] + totalInterest + 25;
      totalInterest += publicInterest[i] + 25;
    }
    final roll = rng.draw(totalInterest);
    for (int i = 0; i < numviews; i++) {
      if (roll < interestArray[i]) {
        return i;
      }
    }
    return VIEW_MOOD;
  }

  // Prompt to turn new recruit into a sleeper
  Future<void> sleeperizePrompt(
    Creature converted,
    Creature recruiter,
    int y,
  ) async {
    bool selection = false;
    while (true) {
      move(y, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      addText("In what capacity will ");
      addText(converted.name);
      addText(" best serve the Liberal cause?");
      move(y + 2, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, !selection, false);
      addText(selection ? "   " : "-> ");
      addText("Come to ");
      addText(locations[recruiter.location].getName(-1, true));
      addText(" as a ");
      setColor(COLOR_GREEN, COLOR_BLACK, !selection, false);
      addText("regular member");
      setColor(COLOR_WHITE, COLOR_BLACK, !selection, false);
      addText(".");
      move(y + 3, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, selection, false);
      addText(selection ? "-> " : "   ");
      addText("Stay at ");
      addText(locations[converted.workLocation].getName(-1, true));
      addText(" as a ");
      setColor(COLOR_CYAN, COLOR_BLACK, selection, false);
      addText("sleeper agent");
      setColor(COLOR_WHITE, COLOR_BLACK, selection, false);
      addText(".");
      final c = await getKey();
      if ((c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) &&
          selection) {
        converted.flag |= CREATUREFLAG_SLEEPER;
        converted.location = converted.workLocation;
        locations[converted.workLocation].mapped = true;
        locations[converted.workLocation].hidden = false;
        converted.base = converted.workLocation;
        await liberalize(converted, false);
        await seekRecruitSpouse(converted, 1, y + 6);
        break;
      } else if ((c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) &&
          !selection) {
        converted.location = recruiter.location;
        converted.base = recruiter.base;
        await liberalize(converted, false);
        await seekRecruitSpouse(converted, 0, y + 6);
        break;
      } else if (c == pageUp ||
          c == KEY_UP ||
          c == KEY_LEFT ||
          c == pageDown ||
          c == KEY_DOWN ||
          c == KEY_RIGHT) {
        selection = !selection;
      }
    }
  }

  void sortLiberals(
    List<Creature> liberals,
    int sortingchoice,
    bool dosortnone,
  ) {
    if (!dosortnone && sortingchoice == SORTING_NONE) {
      return;
    }
    switch (sortingchoice) {
      case SORTING_NONE:
        sortByRule(liberals, sortNone);
      case SORTING_NAME:
        sortByRule(liberals, sortName);
      case SORTING_LOCATION_AND_NAME:
        sortByRule(liberals, sortLocationandname);
      case SORTING_SQUAD_OR_NAME:
        sortByRule(liberals, sortSquadorname);
    }
  }

  bool sortNone(Creature? first, Creature? second) {
    for (int j = 0; j < pool.length; j++) {
      if (pool[j] == first) {
        return true;
      } else if (pool[j] == second) {
        return false;
      }
    }
    return false;
  }

  bool sortLocationandname(Creature? first, Creature? second) {
    return first!.location < second!.location ||
        first.location == second.location && sortName(first, second);
  }

  bool sortSquadorname(Creature? first, Creature? second) {
    final team = squadById(first!.squadId);
    final firstInSquad = team != null;
    final secondInSquad = squadById(second!.squadId) != null;
    final a =
        firstInSquad && !secondInSquad ||
        firstInSquad && first.squadId < second.squadId ||
        !firstInSquad && !secondInSquad && sortName(first, second);
    // Sort members of same squad in the order they are in the squad.
    if (team != null && first.squadId == second.squadId) {
      for (final member in team.squad) {
        if (member?.id == first.id) {
          return true;
        } else if (member?.id == second.id) {
          return false;
        }
      }
    }
    return a;
  }

  Future<void> sortingPrompt(int listforsorting) async {
    erase();
    move(1, 1);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("Choose how to sort list of ");
    switch (listforsorting) {
      case SORTINGCHOICE_LIBERALS:
        addText("active Liberals.");
      case SORTINGCHOICE_HOSTAGES:
        addText("hostages.");
      case SORTINGCHOICE_CLINIC:
        addText("Liberals in hospital.");
      case SORTINGCHOICE_JUSTICE:
        addText("oppressed Liberals.");
      case SORTINGCHOICE_SLEEPERS:
        addText("sleepers.");
      case SORTINGCHOICE_DEAD:
        addText("dead people.");
      case SORTINGCHOICE_AWAY:
        addText("people away.");
      case SORTINGCHOICE_ACTIVATE:
        addText("Liberal activity.");
      case SORTINGCHOICE_ACTIVATESLEEPERS:
        addText("sleeper activity.");
      case SORTINGCHOICE_ASSEMBLESQUAD:
        addText("available Liberals.");
      case SORTINGCHOICE_BASEASSIGN:
        addText("squadless members.");
      default:
        addText("ERROR: INVALID VALUE FOR SORTINGCHOICE!");
    }
    move(3, 2);
    addText("A - No sorting.");
    move(4, 2);
    addText("B - Sort by name.");
    move(5, 2);
    addText("C - Sort by location and name.");
    move(6, 2);
    addText("D - Sort by squad or name.");
    while (true) {
      final c = await getKey();
      if (c == Key.a) {
        activeSortingChoice[listforsorting] = SORTING_NONE;
        break;
      } else if (c == Key.b) {
        activeSortingChoice[listforsorting] = SORTING_NAME;
        break;
      } else if (c == Key.c) {
        activeSortingChoice[listforsorting] = SORTING_LOCATION_AND_NAME;
        break;
      } else if (c == Key.d) {
        activeSortingChoice[listforsorting] = SORTING_SQUAD_OR_NAME;
        break;
      } else if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  int reviewmodeenumToSortingchoiceenum(int reviewmode) {
    switch (reviewmode) {
      case REVIEWMODE_LIBERALS:
        return SORTINGCHOICE_LIBERALS;
      case REVIEWMODE_HOSTAGES:
        return SORTINGCHOICE_HOSTAGES;
      case REVIEWMODE_CLINIC:
        return SORTINGCHOICE_CLINIC;
      case REVIEWMODE_JUSTICE:
        return SORTINGCHOICE_JUSTICE;
      case REVIEWMODE_SLEEPERS:
        return SORTINGCHOICE_SLEEPERS;
      case REVIEWMODE_DEAD:
        return SORTINGCHOICE_DEAD;
      case REVIEWMODE_AWAY:
        return SORTINGCHOICE_AWAY;
      default:
        return 0;
    }
  }

  Future<int> choicePrompt(
    String firstline,
    String secondline,
    List<String> option,
    String optiontypename,
    bool allowexitwochoice,
    String exitstring,
  ) async {
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText(firstline);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(secondline);
      // Write options
      for (
        int p = page * 19, y = 2;
        p < option.length && p < page * 19 + 19;
        p++, y++
      ) {
        charAt(y, 0, (upperA + y - 2).toSigned(8));
        addText(" - ");
        addText(option[p]);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      switch (optiontypename.codeUnitAt(0)) {
        case Key.a:
        case Key.e:
        case Key.i:
        case Key.o:
        case Key.u:
        case upperA:
        case upperE:
        case upperI:
        case upperO:
        case upperU:
          addText("Press a Letter to select an $optiontypename");
        default:
          addText("Press a Letter to select a $optiontypename");
      }
      move(23, 0);
      addPageStr();
      move(24, 0);
      if (allowexitwochoice) {
        addText("Enter - $exitstring");
      }
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < option.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < option.length) {
          return p;
        }
      }
      if (allowexitwochoice &&
          (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR)) {
        break;
      }
    }
    return -1;
  }

  Future<int> buyPrompt(
    String firstline,
    String secondline,
    List<(String, int)> nameprice,
    int namepaddedlength,
    String producttype,
    String exitstring,
  ) async {
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      addText(firstline);
      move(1, 0);
      addText(secondline);
      // Write wares and prices
      for (
        int p = page * 19, y = 2;
        p < nameprice.length && p < page * 19 + 19;
        p++
      ) {
        if (nameprice[p].$2 > ledger.getFunds()) {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        charAt(y, 0, (upperA + y - 2).toSigned(8));
        addText(" - ");
        addText(nameprice[p].$1);
        move(y++, namepaddedlength + 4);
        addText("\$${nameprice[p].$2}");
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      switch (producttype.codeUnitAt(0)) {
        case Key.a:
        case Key.e:
        case Key.i:
        case Key.o:
        case Key.u:
        case upperA:
        case upperE:
        case upperI:
        case upperO:
        case upperU:
          addText("Press a Letter to select an $producttype");
        default:
          addText("Press a Letter to select a $producttype");
      }
      move(23, 0);
      addPageStr();
      move(24, 0);
      addText("Enter - $exitstring");
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < nameprice.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < nameprice.length && nameprice[p].$2 <= ledger.getFunds()) {
          return p;
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
    return -1;
  }

  int squadSize(Squad? st) {
    int partysize = 0;
    if (st != null) {
      for (int p = 0; p < 6; p++) {
        if (st.squad[p] != null) {
          partysize++;
        }
      }
    }
    return partysize;
  }

  int squadAlive(Squad? st) {
    int partyalive = 0;
    if (st != null) {
      for (int p = 0; p < 6; p++) {
        if (st.squad[p] != null) {
          if (st.squad[p]!.alive) {
            partyalive++;
          }
        }
      }
    }
    return partyalive;
  }

  String tvLeaderHisher() {
    final localCreature = uniqueCreatures.tvLeader();
    if (localCreature.genderConservative == GENDER_MALE) {
      return "his";
    } else if (localCreature.genderConservative == GENDER_FEMALE) {
      return "her";
    } else {
      return "its";
    }
  }

  Future<void> checkForSexualCrimes(
    Creature master,
    Creature slave,
    int circumstance,
  ) async {
    int checktreason = 1;
    int checkaddultery = 1;
    int checkhomo = 1;
    int difficulty = 0;
    int chargetreason = 0;
    int chargeadultery = 0;
    int chargehomo = 0;
    // Step 1: if the slave is a sleeper, then the law is unaware of the existence of the relationship, and will ignore it. The exception is if they are both sleepers, in which case the law is well aware of it!
    if (slave.flag & CREATUREFLAG_SLEEPER != 0) {
      if (master.flag & CREATUREFLAG_SLEEPER == 0) {
        // Both sleepers, so any secret marital relationships not explored. However, can still be guilty of sexual treason or homosexuality.
        checkaddultery = 0;
      } else {
        return;
      }
    }
    // Step 2: determine the difficulty of the resulting skill checks to avoid being caught (assuming that you are doing anything criminal, that is).
    switch (circumstance) {
      case Key.v:
        difficulty = DIFFICULTY_VERYEASY;
      case upperL:
        difficulty = DIFFICULTY_EASY - laws[LAW_PRIVACY];
      case upperQ:
        difficulty = DIFFICULTY_EASY - laws[LAW_PRIVACY];
      case upperM:
        difficulty = DIFFICULTY_EASY - laws[LAW_PRIVACY];
      case upperA:
        difficulty = DIFFICULTY_AVERAGE;
      case upperF:
        difficulty = DIFFICULTY_AVERAGE;
      default:
        erase();
        move(14, 1);
        addText("Your sexual adventures have revealed that you have bed bugs!");
        move(15, 1);
        addText(
          "check_for_sexual_crimes is being called with circumstance type ",
        );
        addText(circumstance);
        addText(".");
        await readKey();
        difficulty = DIFFICULTY_EASY;
    }
    // Step 3: check for the impact of laws.
    if (laws[LAW_GAY] >= 0) {
      checkhomo = 0;
    }
    if (laws[LAW_SEXUALFREEDOM] >= 0) {
      checkaddultery = 0;
    }
    if (laws[LAW_SEXUALFREEDOM] > -2) {
      checktreason = 0;
    }
    // Step 4: start running through the possible crimes...
    // Homosexuality is defined as having a sexual relationship with a person of your gender. This is the gender that the conservatives see in you, not what you choose yourself!
    if (checkhomo != 0) {
      if (slave.genderConservative == master.genderConservative) {
        if (!slave.skillCheck(SKILL_STREETSENSE, difficulty) ||
            !master.skillCheck(SKILL_STREETSENSE, difficulty)) {
          // Failed to keep the cops from simply noticing
          if (!slave.skillCheck(SKILL_DISGUISE, difficulty) ||
              !master.skillCheck(SKILL_DISGUISE, difficulty)) {
            chargehomo = 1;
          }
        }
      }
    }
    // Adultery is defined as having a sexual relationship with more than one person. For now, only the master is capable of doing this, since the slave is freshly-recruited into the LCS.
    if (checkaddultery != 0) {
      if (master.flag & CREATUREFLAG_LOVESLAVE != 0 || loveSlaves(master) > 1) {
        if (!master.skillCheck(SKILL_STREETSENSE, difficulty)) {
          // Failed to keep the cops from noticing
          if (!master.skillCheck(SKILL_STEALTH, difficulty)) {
            chargeadultery = 1;
          }
        }
      }
    }
    if (checktreason != 0) {
      if (master.getAttribute(ATTRIBUTE_HEALTH, false) +
                  master.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >=
              18 ||
          slave.getAttribute(ATTRIBUTE_HEALTH, false) +
                  slave.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >=
              18) {
        // You are of sufficient quality to be capable of sexual treason. Now let's see about your mate.
        if (slave.align == ALIGN_CONSERVATIVE) {
          // Either your mate is still conservative and you're still dating (legal), or your mate is a sleeper (illegal, but nobody's going to notice because they think xe's still conservative).
          if (slave.getAttribute(ATTRIBUTE_HEALTH, false) +
                  slave.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >=
              10) {
            checktreason = 0;
          } else {
            switch (slave.type) {
              case CREATURE_CORPORATE_CEO:
              case CREATURE_CORPORATE_MANAGER:
              case CREATURE_JUDGE_CONSERVATIVE:
              case CREATURE_SCIENTIST_EMINENT:
              case CREATURE_NEWSANCHOR:
              case CREATURE_RADIOPERSONALITY:
              case CREATURE_POLITICIAN:
              case CREATURE_MILITARYOFFICER:
              case CREATURE_CCS_ARCHCONSERVATIVE:
                checktreason = 0;
              default:
                break;
            }
          }
          if (checktreason == 0) {
            chargeadultery = 0;
          }
        }
        if (checktreason != 0) {
          if (!master.skillCheck(SKILL_STREETSENSE, difficulty) ||
              !slave.skillCheck(SKILL_STREETSENSE, difficulty)) {
            // You weren't able to do it when nobody was looking
            if (!master.skillCheck(SKILL_STEALTH, difficulty)) {
              chargetreason = 1;
            }
          }
        }
      }
    }
    // Step 5: Charge anyone caught
    if (chargehomo != 0 || chargeadultery != 0 || chargetreason != 0) {
      erase();
      if (chargehomo != 0) {
        move(4, 1);
        addText(master.name, gameLog);
        addText(" and ", gameLog);
        addText(slave.name, gameLog);
        addText(" are now wanted for ", gameLog);
        move(5, 1);
        addText("homosexuality!", gameLog);
        criminalize(master, LAWFLAG_HOMOSEXUALITY);
        criminalize(slave, LAWFLAG_HOMOSEXUALITY);
        gameLog.newline();
      }
      if (chargeadultery != 0) {
        move(7, 1);
        addText(master.name, gameLog);
        addText(" is now wanted for adultery!", gameLog);
        criminalize(master, LAWFLAG_ADULTERY);
        gameLog.newline();
      }
      if (chargetreason != 0) {
        move(9, 1);
        if (master.getAttribute(ATTRIBUTE_HEALTH, false) +
                    master.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >=
                18 &&
            master.crimesSuspected[LAWFLAG_SEXUALTREASON] == 0) {
          addText(master.name, gameLog);
          addText(" is now wanted for sexual treason!", gameLog);
          criminalize(master, LAWFLAG_SEXUALTREASON);
          gameLog.newline();
        }
        move(10, 1);
        if (slave.getAttribute(ATTRIBUTE_HEALTH, false) +
                    slave.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >=
                18 &&
            slave.crimesSuspected[LAWFLAG_SEXUALTREASON] == 0) {
          addText(slave.name, gameLog);
          addText(" is now wanted for sexual treason!", gameLog);
          criminalize(slave, LAWFLAG_SEXUALTREASON);
          gameLog.newline();
        }
        await acknowledgeRaw();
      }
      await acknowledgeRaw(screen.text(4, 11));
    }
    // Step 6: Do murderers know who you are?
    switch (circumstance) {
      case Key.v:
        difficulty = DIFFICULTY_VERYEASY;
      case upperL:
        difficulty = DIFFICULTY_EASY;
      case upperQ:
        difficulty = DIFFICULTY_EASY;
      case upperM:
        difficulty = DIFFICULTY_EASY;
      case upperA:
        difficulty = DIFFICULTY_AVERAGE;
      case upperF:
        difficulty = DIFFICULTY_AVERAGE;
      default:
        erase();
        move(14, 1);
        addText("Your would-be murderer got sucked dry by bed bugs!");
        await readKey();
        difficulty = DIFFICULTY_EASY;
    }
    // Step 7: Do the murderers find you?
    if (!master.skillCheck(SKILL_STEALTH, difficulty)) {
      move(12, 1);
      addText(slave.name, gameLog);
      addText("'s jilted would-be lover is aware of you!", gameLog);
      offendedMurderers++;
    } else if (rng.draw(6) == 0) {
      factionArmyWeakening(SIEGE_MURDERERS, 1);
    }
  }

  void adjustLobbyInfluence(int creaturetype, int magnitude) {
    int l = 0;
    for (l = 0; l.toUnsigned(32) < lobbies.length; l++) {
      if (lobbies[l].lobbyCreatures[creaturetype] != 0) {
        lobbies[l].influence += magnitude;
      }
    }
  }

  Future<int> getSupervillainMinionProbabilityByCity(int city) async {
    int i = 0;
    for (i = 0; i < 3; i++) {
      if (await uniqueCreatures.getSupervillainType(i) ==
          SUPERVILLAIN_TYPE_NOVILLAIN) {
        continue;
      } else if (locations[uniqueCreatures.supervillain(i).location].city ==
          city) {
        return uniqueCreatures.recallEvilPlanStatus(i);
      }
    }
    return 0;
  }

  Future<int> factionMovieVictory(int factionstoryid) async {
    final genrelist = List<int>.filled(19, 0);
    final protagonistlist = List<int>.filled(38, 0);
    final settinglist = List<int>.filled(38, 0);
    int i = 0;
    int j = 0;
    int scoretally = 0;
    int reqtally = 0;
    int targetalignment = -1;
    int isprotagonist = -1;
    for (i = 0; i < GENRENUM; i++) {
      genrelist[i] = 0;
    }
    for (i = 0; i < VIEWNUM; i++) {
      protagonistlist[i] = 0;
      settinglist[i] = 0;
    }
    // Each enemy faction has its list of genres, protagonists, and settings
    switch (factionstoryid) {
      case NEWSSTORY_FACTIONDEFEAT_POLICE:
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_COMEDY]++;
        genrelist[GENRE_NOIR]++;
        protagonistlist[VIEW_DEATHPENALTY]++;
        protagonistlist[VIEW_POLICEBEHAVIOR]++;
        protagonistlist[VIEW_PRISONS]++;
        protagonistlist[VIEW_JUSTICES]++;
        settinglist[VIEW_DEATHPENALTY]++;
        settinglist[VIEW_POLICEBEHAVIOR]++;
        settinglist[VIEW_JUSTICES]++;
        settinglist[VIEW_DRUGS]++;
      case NEWSSTORY_FACTIONDEFEAT_CORPORATIONS:
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_ADVENTURE]++;
        genrelist[GENRE_SCIFI]++;
        protagonistlist[VIEW_SWEATSHOPS]++;
        protagonistlist[VIEW_POLLUTION]++;
        protagonistlist[VIEW_CORPORATECULTURE]++;
        protagonistlist[VIEW_CEOSALARY]++;
        settinglist[VIEW_FOOD]++;
        settinglist[VIEW_SWEATSHOPS]++;
        settinglist[VIEW_POLLUTION]++;
        settinglist[VIEW_CORPORATECULTURE]++;
        settinglist[VIEW_CEOSALARY]++;
        settinglist[VIEW_BIODIVERSITY]++;
      case NEWSSTORY_FACTIONDEFEAT_CIA:
        genrelist[GENRE_SPY]++;
        genrelist[GENRE_SPACEOPERA]++;
        protagonistlist[VIEW_TORTURE]++;
        protagonistlist[VIEW_INTELLIGENCE]++;
        protagonistlist[VIEW_FREESPEECH]++;
        protagonistlist[VIEW_PATRIOTISM]++;
        protagonistlist[VIEW_LIBERALCRIMESQUAD]++;
        protagonistlist[VIEW_LIBERALCRIMESQUADPOS]++;
        protagonistlist[VIEW_CONSERVATIVECRIMESQUAD]++;
        settinglist[VIEW_INTELLIGENCE]++;
        settinglist[VIEW_SEXUALFREEDOM]++;
        settinglist[VIEW_UNITEDNATIONS]++;
        settinglist[VIEW_LIBERALCRIMESQUAD]++;
        settinglist[VIEW_TERRAVITAE]++;
      case NEWSSTORY_FACTIONDEFEAT_CCS:
        genrelist[GENRE_COMEDY]++;
        genrelist[GENRE_SPY]++;
        genrelist[GENRE_WAR]++;
        protagonistlist[VIEW_ATHLETICS]++;
        protagonistlist[VIEW_CIVILRIGHTS]++;
        protagonistlist[VIEW_IMMIGRATION]++;
        protagonistlist[VIEW_AMERINDIANS]++;
        protagonistlist[VIEW_LIBERALCRIMESQUAD]++;
        protagonistlist[VIEW_LIBERALCRIMESQUADPOS]++;
        protagonistlist[VIEW_TERRAVITAE]++;
        protagonistlist[VIEW_CONSERVATIVECRIMESQUAD]++;
        settinglist[VIEW_FREESPEECH]++;
        settinglist[VIEW_ELECTIONS]++;
        settinglist[VIEW_LIBERALCRIMESQUADPOS]++;
        settinglist[VIEW_CONSERVATIVECRIMESQUAD]++;
      case NEWSSTORY_FACTIONDEFEAT_SUPERHEROES:
        genrelist[GENRE_ADVENTURE]++;
        genrelist[GENRE_SCIFI]++;
        genrelist[GENRE_SPACEOPERA]++;
        genrelist[GENRE_SUPERHERO]++;
        protagonistlist[VIEW_NUCLEARPOWER]++;
        protagonistlist[VIEW_PATRIOTISM]++;
        protagonistlist[VIEW_GENETICS]++;
        protagonistlist[VIEW_MILITARY]++;
        protagonistlist[VIEW_SUPERHUMANS]++;
        settinglist[VIEW_UNITEDNATIONS]++;
        settinglist[VIEW_AMRADIO]++;
        settinglist[VIEW_SUPERHUMANS]++;
        settinglist[VIEW_TERRAVITAE]++;
      case NEWSSTORY_FACTIONDEFEAT_SUPERCRIMINALS:
        genrelist[GENRE_DISASTER]++;
        genrelist[GENRE_FANTASY]++;
        genrelist[GENRE_HORROR]++;
        genrelist[GENRE_MONSTER]++;
        genrelist[GENRE_SUPERHERO]++;
        protagonistlist[VIEW_TORTURE]++;
        protagonistlist[VIEW_SUPERHUMANS]++;
        settinglist[VIEW_NUCLEARPOWER]++;
        settinglist[VIEW_ANIMALRESEARCH]++;
        settinglist[VIEW_GENETICS]++;
        settinglist[VIEW_TORTURE]++;
        settinglist[VIEW_CABLENEWS]++;
        settinglist[VIEW_CONSERVATIVECRIMESQUAD]++;
      case NEWSSTORY_FACTIONDEFEAT_MAFIA:
        genrelist[GENRE_DRAMA]++;
        genrelist[GENRE_MARTIALARTS]++;
        genrelist[GENRE_NOIR]++;
        genrelist[GENRE_ROMANCE]++;
        protagonistlist[VIEW_TAXES]++;
        protagonistlist[VIEW_GUNCONTROL]++;
        protagonistlist[VIEW_IMMIGRATION]++;
        protagonistlist[VIEW_ELECTIONS]++;
        settinglist[VIEW_POLICEBEHAVIOR]++;
        settinglist[VIEW_CIVILRIGHTS]++;
        settinglist[VIEW_PRISONS]++;
        settinglist[VIEW_ELECTIONS]++;
      case NEWSSTORY_FACTIONDEFEAT_GANGS:
        genrelist[GENRE_MARTIALARTS]++;
        genrelist[GENRE_NOIR]++;
        genrelist[GENRE_PORNOGRAPHY]++;
        protagonistlist[VIEW_TAXES]++;
        protagonistlist[VIEW_CIVILRIGHTS]++;
        protagonistlist[VIEW_DRUGS]++;
        protagonistlist[VIEW_PRISONS]++;
        settinglist[VIEW_DEATHPENALTY]++;
        settinglist[VIEW_TAXES]++;
        settinglist[VIEW_GUNCONTROL]++;
        settinglist[VIEW_IMMIGRATION]++;
      case NEWSSTORY_FACTIONDEFEAT_AMRADIO:
        genrelist[GENRE_ROMANCE]++;
        genrelist[GENRE_WAR]++;
        genrelist[GENRE_WESTERN]++;
        protagonistlist[VIEW_GAY]++;
        protagonistlist[VIEW_WOMEN]++;
        protagonistlist[VIEW_RELIGION]++;
        protagonistlist[VIEW_AMRADIO]++;
        settinglist[VIEW_PATRIOTISM]++;
        settinglist[VIEW_WOMEN]++;
        settinglist[VIEW_ATHLETICS]++;
        settinglist[VIEW_MILITARY]++;
        settinglist[VIEW_AMRADIO]++;
        settinglist[VIEW_LIBERALCRIMESQUADPOS]++;
      case NEWSSTORY_FACTIONDEFEAT_CABLENEWS:
        genrelist[GENRE_DISASTER]++;
        genrelist[GENRE_MONSTER]++;
        genrelist[GENRE_MYSTERY]++;
        genrelist[GENRE_WAR]++;
        protagonistlist[VIEW_CEOSALARY]++;
        protagonistlist[VIEW_MILITARY]++;
        protagonistlist[VIEW_UNITEDNATIONS]++;
        protagonistlist[VIEW_ELECTIONS]++;
        protagonistlist[VIEW_CABLENEWS]++;
        settinglist[VIEW_GAY]++;
        settinglist[VIEW_CORPORATECULTURE]++;
        settinglist[VIEW_CABLENEWS]++;
        settinglist[VIEW_LIBERALCRIMESQUADPOS]++;
      case NEWSSTORY_FACTIONDEFEAT_CHURCH:
        genrelist[GENRE_FANTASY]++;
        genrelist[GENRE_HORROR]++;
        genrelist[GENRE_WESTERN]++;
        protagonistlist[VIEW_GAY]++;
        protagonistlist[VIEW_ANIMALRESEARCH]++;
        protagonistlist[VIEW_BIODIVERSITY]++;
        protagonistlist[VIEW_RELIGION]++;
        protagonistlist[VIEW_AMERINDIANS]++;
        settinglist[VIEW_GAY]++;
        settinglist[VIEW_WOMEN]++;
        settinglist[VIEW_SEXUALFREEDOM]++;
        settinglist[VIEW_ATHLETICS]++;
        settinglist[VIEW_RELIGION]++;
        settinglist[VIEW_AMERINDIANS]++;
        settinglist[VIEW_CONSERVATIVECRIMESQUAD]++;
      case NEWSSTORY_FACTIONDEFEAT_MURDERERS:
        genrelist[GENRE_DRAMA]++;
        genrelist[GENRE_MYSTERY]++;
        genrelist[GENRE_ROMANCE]++;
        genrelist[GENRE_PORNOGRAPHY]++;
        protagonistlist[VIEW_FOOD]++;
        protagonistlist[VIEW_SEXUALFREEDOM]++;
        protagonistlist[VIEW_TERRAVITAE]++;
        protagonistlist[VIEW_WOMEN]++;
        settinglist[VIEW_ATHLETICS]++;
        settinglist[VIEW_GUNCONTROL]++;
        settinglist[VIEW_WOMEN]++;
      case NEWSSTORY_FACTIONDEFEAT_SPORTSTEAMS:
        genrelist[GENRE_ACTION]++;
        genrelist[GENRE_COMEDY]++;
        genrelist[GENRE_PORNOGRAPHY]++;
        protagonistlist[VIEW_ATHLETICS]++;
        protagonistlist[VIEW_SEXUALFREEDOM]++;
        protagonistlist[VIEW_WOMEN]++;
        protagonistlist[VIEW_TERRAVITAE]++;
        settinglist[VIEW_ATHLETICS]++;
        settinglist[VIEW_FREESPEECH]++;
        settinglist[VIEW_SEXUALFREEDOM]++;
        settinglist[VIEW_WOMEN]++;
        settinglist[VIEW_TERRAVITAE]++;
      default:
        erase();
        addText("faction_movie_victory(): defeatable faction index ");
        addText(factionstoryid);
        addText(" not recognized!");
        await readKey();
        return 0;
    }
    // Now set up movie requirement tally
    for (i = 0; i < GENRENUM; i++) {
      reqtally += genrelist[i];
    }
    for (i = 0; i < VIEWNUM; i++) {
      reqtally += protagonistlist[i];
      reqtally += settinglist[i];
    }
    switch (movieFrequency) {
      case MOVIENUMBER_FREQUENT:
        reqtally *= 64;
      case MOVIENUMBER_COMMON:
        reqtally *= 32;
      case MOVIENUMBER_UNCOMMON:
        reqtally *= 16;
      case MOVIENUMBER_RARE:
        reqtally *= 8;
      case MOVIENUMBER_EXOTIC:
        reqtally *= 4;
      case MOVIENUMBER_NEVER:
        return 0;
      default:
        erase();
        addText("faction_movie_victory(): movie frequency number ");
        addText(movieFrequency);
        addText(" not recognized!");
        await readKey();
        return 0;
    }
    // Now tally movie character scores!
    for (i = 0; i.toUnsigned(32) < movieActors.length; i++) {
      for (j = 0; j < 2; j++) {
        if (j == 0) {
          if (genrelist[movieActors[i].genre] != 0) {
            targetalignment = movieActors[i].alignment;
          } else {
            targetalignment = -1;
          }
        } else {
          if (movieActors[i].preferredrole ==
              CHARACTERROLE_PROTAGONIST_HENCHMAN) {
            isprotagonist = 1;
          } else if (movieActors[i].preferredrole ==
              CHARACTERROLE_LOVEINTEREST) {
            if (movieActors[movieActors[i].lover].preferredrole ==
                CHARACTERROLE_PROTAGONIST_HENCHMAN) {
              isprotagonist = 1;
            } else {
              isprotagonist = 0;
            }
          } else {
            isprotagonist = 0;
          }
          if (isprotagonist != 0) {
            if (protagonistlist[movieActors[i].issue] != 0) {
              targetalignment = movieActors[i].alignment;
            } else {
              targetalignment = -1;
            }
          } else {
            if (settinglist[movieActors[i].issue] != 0) {
              targetalignment = movieActors[i].alignment;
            } else {
              targetalignment = -1;
            }
          }
        }
        if (targetalignment >= 0) {
          if (movieActors[i].alive != 0) {
            switch (targetalignment) {
              case CHARACTERALIGN_HERO:
                scoretally += 16;
              case CHARACTERALIGN_ANTIHERO:
                scoretally += 8;
              case CHARACTERALIGN_ANTIVILLAIN:
                scoretally -= 2;
              case CHARACTERALIGN_VILLAIN:
                scoretally -= 8;
              default:
                erase();
                addText("faction_movie_victory(): alignment ");
                addText(movieActors[i].alignment);
                addText(" for movie character ");
                addText(i);
                addText(" (");
                addText(movieActors[i].name);
                addText(") not recognized!");
                await readKey();
            }
          } else {
            switch (targetalignment) {
              case CHARACTERALIGN_HERO:
                scoretally -= 4;
              case CHARACTERALIGN_ANTIHERO:
                scoretally -= 2;
              case CHARACTERALIGN_ANTIVILLAIN:
                scoretally++;
              case CHARACTERALIGN_VILLAIN:
                scoretally += 2;
              default:
                erase();
                addText("faction_movie_victory(): alignment ");
                addText(movieActors[i].alignment);
                addText(" for movie character ");
                addText(i);
                addText(" (");
                addText(movieActors[i].name);
                addText(") not recognized!");
                await readKey();
            }
          }
        }
      }
    }
    if (scoretally > reqtally * 4) {
      return 2;
    } else if (scoretally > reqtally) {
      return 1;
    } else if (scoretally < reqtally * -4) {
      return -2;
    } else if (scoretally < reqtally * -1) {
      return -1;
    } else {
      return 0;
    }
  }

  Future<int> getLawFromView(int view) async {
    switch (view) {
      case VIEW_GAY:
        return LAW_GAY;
      case VIEW_DEATHPENALTY:
        return LAW_DEATHPENALTY;
      case VIEW_TAXES:
        return LAW_TAX;
      case VIEW_NUCLEARPOWER:
        return LAW_NUCLEARPOWER;
      case VIEW_ANIMALRESEARCH:
      case VIEW_FOOD:
        return LAW_ANIMALRESEARCH;
      case VIEW_POLICEBEHAVIOR:
      case VIEW_JUSTICES:
        return LAW_POLICEBEHAVIOR;
      case VIEW_TORTURE:
        return LAW_TORTURE;
      case VIEW_INTELLIGENCE:
        return LAW_PRIVACY;
      case VIEW_FREESPEECH:
      case VIEW_AMRADIO:
      case VIEW_CABLENEWS:
      case VIEW_LIBERALCRIMESQUADPOS:
        return LAW_FREESPEECH;
      case VIEW_PATRIOTISM:
        return LAW_FLAGBURNING;
      case VIEW_GENETICS:
      case VIEW_SUPERHUMANS:
        return LAW_SUPERHUMANS;
      case VIEW_GUNCONTROL:
      case VIEW_LIBERALCRIMESQUAD:
      case VIEW_CONSERVATIVECRIMESQUAD:
        return LAW_GUNCONTROL;
      case VIEW_SWEATSHOPS:
        return LAW_LABOR;
      case VIEW_POLLUTION:
        return LAW_POLLUTION;
      case VIEW_CORPORATECULTURE:
      case VIEW_CEOSALARY:
        return LAW_CORPORATE;
      case VIEW_WOMEN:
        return LAW_WOMEN;
      case VIEW_ATHLETICS:
        return LAW_WOMEN;
      case VIEW_SEXUALFREEDOM:
        return LAW_SEXUALFREEDOM;
      case VIEW_CIVILRIGHTS:
        return LAW_CIVILRIGHTS;
      case VIEW_DRUGS:
        return LAW_DRUGS;
      case VIEW_IMMIGRATION:
        return LAW_IMMIGRATION;
      case VIEW_MILITARY:
        return LAW_MILITARY;
      case VIEW_UNITEDNATIONS:
        return LAW_UNITEDNATIONS;
      case VIEW_PRISONS:
        return LAW_PRISONS;
      case VIEW_ELECTIONS:
        return LAW_ELECTIONS;
      case VIEW_BIODIVERSITY:
      case VIEW_TERRAVITAE:
        return LAW_BIODIVERSITY;
      case VIEW_RELIGION:
        return LAW_RELIGION;
      case VIEW_AMERINDIANS:
        return LAW_AMERINDIANS;
      default:
        erase();
        addText("get_law_from_view(): view ");
        addText(view);
        addText(" bad!");
        await readKey();
        return -1;
    }
  }

  Future<void> checkMurdererOffense(int lawflag) async {
    int maxanger = 0;
    int maxforgiveness = 0;
    switch (lawflag) {
      case LAWFLAG_MURDER:
        maxanger = 10;
        maxforgiveness =
            attitude[VIEW_LIBERALCRIMESQUAD] *
            attitude[VIEW_LIBERALCRIMESQUADPOS] ~/
            100;
        maxforgiveness += 100 - attitude[VIEW_GUNCONTROL];
      case LAWFLAG_ADULTERY:
        maxanger = 15;
        maxforgiveness =
            attitude[VIEW_LIBERALCRIMESQUAD] *
            attitude[VIEW_LIBERALCRIMESQUADPOS] ~/
            100;
        maxforgiveness += attitude[VIEW_WOMEN];
        maxforgiveness += attitude[VIEW_SEXUALFREEDOM] * 2;
    }
    if (rng.draw(maxanger + maxforgiveness) < maxanger) {
      switch (lawflag) {
        case LAWFLAG_MURDER:
          addText("You may have angered the masses!");
          offendedMurderers++;
          await acknowledgeRaw("Public anger increased over a murder.");
          if (rng.draw(8) == 0) {
            factionArmyWeakening(SIEGE_MURDERERS, 1);
          }
        case LAWFLAG_ADULTERY:
          addText("You may have angered the masses!");
          offendedMurderers++;
          await acknowledgeRaw("Public anger increased over adultery.");
          if (rng.draw(8) == 0) {
            factionArmyWeakening(SIEGE_MURDERERS, 1);
          }
      }
    }
    return;
  }

  Future<int> findArmyStrength(int armyindex) async {
    int runningtotal = revolutionaryArmies[armyindex].strength;
    final armycolor = await getArmyAlignmentColor(armyindex);
    for (int l = 0; l < LAWNUM; l++) {
      runningtotal +=
          2 - (laws[l] - revolutionaryArmies[armyindex].laws[l]).abs();
    }
    for (int a = 0; a.toUnsigned(32) < movieActors.length; a++) {
      int scaleimpact = 0;
      switch (movieActors[a].preferredrole) {
        case CHARACTERROLE_PROTAGONIST_HENCHMAN:
          scaleimpact = 2;
        case CHARACTERROLE_MAJORANTAGONIST:
          scaleimpact = 4;
        case CHARACTERROLE_SIDEKICK:
          scaleimpact = 2;
        case CHARACTERROLE_LOVEINTEREST:
          scaleimpact = 1;
      }
      if (revolutionaryArmies[armyindex].movieViews[movieActors[a].issue] !=
          0) {
        scaleimpact *= 4;
      }
      if (movieActors[a].alive != 0) {
        scaleimpact *= 4;
      } else {
        scaleimpact *= -1;
      }
      switch (armycolor) {
        case COLOR_GREEN:
          if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
            scaleimpact *= 3;
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
            scaleimpact *= 1;
          } else {
            scaleimpact = 0;
          }
        case COLOR_CYAN:
          if (movieActors[a].alignment <= CHARACTERALIGN_ANTIHERO) {
            scaleimpact *= 2;
          } else {
            scaleimpact = 0;
          }
        case COLOR_BLUE:
          if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
            scaleimpact *= 1;
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
            scaleimpact *= 3;
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
            scaleimpact *= 1;
          } else {
            scaleimpact = 0;
          }
        case COLOR_WHITE:
          if (movieActors[a].alignment == CHARACTERALIGN_HERO) {
            scaleimpact *= 0;
          } else if (movieActors[a].alignment <= CHARACTERALIGN_ANTIVILLAIN) {
            scaleimpact *= 2;
          } else {
            scaleimpact = 0;
          }
        case COLOR_YELLOW:
          if (movieActors[a].alignment == CHARACTERALIGN_VILLAIN) {
            scaleimpact *= 1;
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
            scaleimpact *= 3;
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIHERO) {
            scaleimpact *= 1;
          } else {
            scaleimpact = 0;
          }
        case COLOR_MAGENTA:
          if (movieActors[a].alignment >= CHARACTERALIGN_ANTIVILLAIN) {
            scaleimpact *= 2;
          } else {
            scaleimpact = 0;
          }
        case COLOR_RED:
          if (movieActors[a].alignment == CHARACTERALIGN_VILLAIN) {
            scaleimpact *= 3;
          } else if (movieActors[a].alignment == CHARACTERALIGN_ANTIVILLAIN) {
            scaleimpact *= 1;
          } else {
            scaleimpact = 0;
          }
        default:
          scaleimpact = 0;
      }
      if (scaleimpact > 0) {
        runningtotal += (scaleimpact + rng.draw(16)) ~/ 16;
      } else {
        runningtotal += (scaleimpact - rng.draw(16)) ~/ 16;
      }
    }
    for (int s = 0; s < SKILLNUM; s++) {
      final localimpact = necDefeats[s] - globalDifficultyCounter ~/ 1000;
      if (localimpact < 0) {
        runningtotal +=
            revolutionaryArmies[armyindex].missionSkills[s] * localimpact;
      } else {
        runningtotal =
            (runningtotal +
                    revolutionaryArmies[armyindex].missionSkills[s].toDouble() *
                        math.sqrt(localimpact))
                .truncate();
      }
    }
    for (
      int l = 0;
      l.toUnsigned(32) < revolutionaryArmies[armyindex].lobbies.length;
      l++
    ) {
      switch (revolutionaryArmies[armyindex].lobbies[l].direction) {
        case -1:
          if (lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentCurrent ==
              lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentMaxLiberal) {
            runningtotal -= 4;
          } else if (lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentCurrent ==
              lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentMaxConservative) {
            runningtotal += minInt(
              20,
              (100 -
                      lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                          .influence) ~/
                  4,
            );
          }
        case 0:
          if (lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                      .alignmentCurrent !=
                  lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                      .alignmentMaxLiberal &&
              lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                      .alignmentCurrent !=
                  lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                      .alignmentMaxConservative) {
            runningtotal += 8;
          }
        case 1:
          if (lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentCurrent ==
              lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentMaxLiberal) {
            runningtotal +=
                minInt(
                  20,
                  lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                      .influence,
                ) ~/
                4;
          } else if (lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentCurrent ==
              lobbies[revolutionaryArmies[armyindex].lobbies[l].lobbyid]
                  .alignmentMaxConservative) {
            runningtotal -= 4;
          }
      }
    }
    for (int l = 0; l.toUnsigned(32) < locations.length; l++) {
      if (locations[l].renting == RENTING_CCS &&
          endGameState != ENDGAME_CCS_DEFEATED) {
        runningtotal += 4 * revolutionaryArmies[armyindex].ccsAlignment;
      } else if (locations[l].type == SITE_BUSINESS_CRACKHOUSE &&
          locations[l].renting == RENTING_NOCONTROL) {
        runningtotal += 4 * revolutionaryArmies[armyindex].gangAlignment;
      } else if (locations[l].type == SITE_BUSINESS_CRACKHOUSE &&
          locations[l].renting == RENTING_PERMANENT) {
        runningtotal += 2 * revolutionaryArmies[armyindex].lcsAlignment;
      } else if (locations[l].renting == RENTING_PERMANENT &&
          (locations[l].type == SITE_BUSINESS_BARANDGRILL ||
              locations[l].type == SITE_RESIDENTIAL_BOMBSHELTER ||
              locations[l].type == SITE_OUTDOOR_BUNKER)) {
        runningtotal += 4 * revolutionaryArmies[armyindex].lcsAlignment;
      }
    }
    return runningtotal;
  }

  Future<void> armyEndCheck(bool initial) async {
    int playercanwin = 0;
    int playercanlose = 0;
    int armycolor = -1;
    for (int a = 0; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
      armycolor = await getArmyAlignmentColor(a);
      switch (armycolor) {
        case COLOR_GREEN:
        case COLOR_CYAN:
          playercanwin++;
        case COLOR_BLUE:
        case COLOR_WHITE:
        case COLOR_YELLOW:
          playercanwin++;
          playercanlose++;
        case COLOR_MAGENTA:
        case COLOR_RED:
          playercanlose++;
      }
    }
    if (playercanwin != 0 && playercanlose != 0) {
      if (revolutionaryArmies.length > 1) {
        return;
      } else {
        erase();
        move(8, 0);
        addText(revolutionaryArmies[0].name);
        addText(
          " has defeated all of the rival armies and now reshapes America in its image!",
        );
        move(12, 0);
        addText(
          "After a period of chaos, the victorious revolutionaries install politicians of their alignment, and the laws are set to match their agenda. American democracy, such as it is, is restored.",
        );
        // Constitutional amendments are cleared.
        amendNum = 0;
        termLimits = false;
        reaganified = false;
        stalinized = false;
        // Politics set to match army
        final oldLaws = List<int>.of(laws);
        laws.setAll(0, revolutionaryArmies[0].laws);
        updateworldLaws(laws, oldLaws);
        // Now politicians
        // President must come first in order to set the party variables as appropriate.
        executive[EXEC_PRESIDENT] = armyGetPoliticianAlignment(0, true);
        execTerm = 1;
        switch (executive[EXEC_PRESIDENT]) {
          case ALIGN_ARCHCONSERVATIVE:
          case ALIGN_CONSERVATIVE:
            presParty = CONSERVATIVE_PARTY;
          case ALIGN_MODERATE:
            if (rng.draw(2) == 0) {
              presParty = CONSERVATIVE_PARTY;
            } else {
              presParty = LIBERAL_PARTY;
            }
          case ALIGN_LIBERAL:
          case ALIGN_ELITELIBERAL:
            presParty = LIBERAL_PARTY;
          case ALIGN_STALINIST:
            presParty = STALINIST_PARTY;
        }
        if (executive[EXEC_PRESIDENT] == ALIGN_ARCHCONSERVATIVE) {
          generateName(execName[EXEC_PRESIDENT], GENDER_WHITEMALEPATRIARCH);
        } else {
          generateName(execName[EXEC_PRESIDENT], GENDER_NEUTRAL);
        }
        invalidateFormerPresident();
        for (int e = EXEC_PRESIDENT + 1; e < EXECNUM; e++) {
          fillCabinetPost(e);
        }
        // Other politicians
        for (int h = 0; h < HOUSENUM; h++) {
          house[h] = armyGetPoliticianAlignment(0, false);
        }
        for (int s = 0; s < SENATENUM; s++) {
          senate[s] = armyGetPoliticianAlignment(0, false);
        }
        for (int c = 0; c < COURTNUM; c++) {
          court[c] = armyGetPoliticianAlignment(0, false);
          if (court[c] == ALIGN_ARCHCONSERVATIVE) {
            generateName(courtName[c], GENDER_WHITEMALEPATRIARCH);
          } else {
            generateName(courtName[c], GENDER_NEUTRAL);
          }
        }
        // The new government is permanent. Do not reroll it next month.
        revolutionaryArmies.clear();
        for (final site in locations) {
          site.armyController = -1;
          site.siege.timeuntilrevolutionaries = -1;
          if (site.siege.siegetype == SIEGE_REVOLUTIONARYARMY) {
            site.siege.siege = 0;
            site.siege.underattack = 0;
            site.siege.siegetype = -1;
          }
        }
        civilwarcherry = -1;
        await readKey();
      }
    } else {
      if (playercanwin != 0) {
        if (revolutionaryArmies.length > 1) {
          int endkey = -1;
          setColor(COLOR_GREEN, COLOR_BLACK, false, false);
          erase();
          move(8, 0);
          addText(
            "All surviving armies are friendly to the player. Unless you go out of your way to die, you can no longer lose.",
          );
          move(12, 0);
          addText(
            "Press E to end game and win now. Press any other key to continue and see which liberal agenda triumphs!",
          );
          endkey = await getKey();
          if (endkey == Key.e) {
            saveHighScore(END_WON);
            await resetGame();
            await viewHighScores(MUSIC_OFF);
            endGame(0);
          }
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, false, false);
          erase();
          move(8, 0);
          addText(revolutionaryArmies[0].name);
          addText(
            " has defeated all of the rival armies and now reshapes America in its image!",
          );
          move(12, 0);
          addText(
            "After a period of chaos, the victorious revolutionaries install politicians of their alignment, and the laws are set to match their agenda. Democracy has been restored, and ",
          );
          if (revolutionaryArmies[0].lcsAlignment <= 0) {
            addText("humanity enters a new future, coexisting with nature.");
          } else {
            addText("liberal sanity and justice along with it.");
          }
          await readKey();
          saveHighScore(END_WON);
          await resetGame();
          await viewHighScores(MUSIC_OFF);
          endGame(0);
        }
      } else {
        if (revolutionaryArmies.length > 1) {
          int endkey = -1;
          setColor(COLOR_RED, COLOR_BLACK, false, false);
          erase();
          move(8, 0);
          addText(
            "All surviving armies are hostile to the player. Victory is no longer possible.",
          );
          move(12, 0);
          addText(
            "Press E to end game and lose now. Press any other key to continue and see which non-liberal agenda triumphs!",
          );
          endkey = await getKey();
          if (endkey == Key.e) {
            saveHighScore(END_DEAD);
            await resetGame();
            await viewHighScores(MUSIC_OFF);
            endGame(0);
          }
        } else {
          setColor(COLOR_RED, COLOR_BLACK, false, false);
          erase();
          move(8, 0);
          addText(revolutionaryArmies[0].name);
          addText(
            " has defeated all of the rival armies and now reshapes America in its image!",
          );
          move(12, 0);
          addText(
            "After a period of chaos, the victorious revolutionaries install politicians of their alignment, and the laws are set to match their agenda. Democracy is destroyed forever.",
          );
          await readKey();
          if (revolutionaryArmies[0].ccsAlignment == 1) {
            saveHighScore(END_REAGAN);
          } else {
            saveHighScore(END_STALIN);
          }
          await resetGame();
          await viewHighScores(MUSIC_OFF);
          endGame(0);
        }
      }
    }
  }

  int armyGetPoliticianAlignment(int armynum, bool ispresident) {
    int stalincount = 0;
    int maxaverage = 0;
    int runningtotal = 0;
    final runtally = List<int>.filled(7, 0);
    if (ispresident) {
      maxaverage = 3 + rng.draw(4);
    } else {
      maxaverage = 1 + rng.draw(3);
    }
    for (int i = 0; i < maxaverage; i++) {
      final lawid = rng.draw(LAWNUM);
      int stalinlaw = 0;
      if (stalinView(lawid, true)) {
        stalinlaw = ALIGN_ELITELIBERAL;
      } else {
        stalinlaw = ALIGN_ARCHCONSERVATIVE;
      }
      runtally[i] = revolutionaryArmies[armynum].laws[lawid];
      if (runtally[i] == stalinlaw) {
        stalincount++;
      }
    }
    if (stalincount == maxaverage) {
      return ALIGN_STALINIST;
    } else {
      for (int i = 0; i < maxaverage; i++) {
        runningtotal += runtally[i];
      }
      return runningtotal ~/ maxaverage;
    }
  }

  Future<int> armyCanSiege(int factiontype, int factionmod, int siteid) async {
    final localarmy = getArmyForLocation(siteid);
    int factionalign = 0;
    int playeralign = 0;
    if (localarmy < 0) {
      return 1;
    } else {
      switch (factiontype) {
        case SIEGE_POLICE:
          if (factionmod != 0) {
            factionalign = revolutionaryArmies[localarmy].deathsquadAlignment;
          } else {
            factionalign = revolutionaryArmies[localarmy].policeAlignment;
          }
        case SIEGE_CIA:
          factionalign = revolutionaryArmies[localarmy].ciaAlignment;
        case SIEGE_HICKS:
          if (factionmod != 0) {
            factionalign = revolutionaryArmies[localarmy].cablenewsAlignment;
          } else {
            factionalign = revolutionaryArmies[localarmy].amradioAlignment;
          }
        case SIEGE_CORPORATE:
          factionalign = revolutionaryArmies[localarmy].corpAlignment;
        case SIEGE_CCS:
          factionalign = revolutionaryArmies[localarmy].ccsAlignment;
        case SIEGE_FIREMEN:
          factionalign = revolutionaryArmies[localarmy].firemenAlignment;
        case SIEGE_ICA:
          factionalign = revolutionaryArmies[localarmy].icaAlignment;
        case SIEGE_CHURCH:
          factionalign = revolutionaryArmies[localarmy].churchAlignment;
        case SIEGE_MAFIA:
          factionalign = revolutionaryArmies[localarmy].mafiaAlignment;
        case SIEGE_GANGS:
          factionalign = revolutionaryArmies[localarmy].gangAlignment;
        case SIEGE_SUPERHEROES:
          factionalign = revolutionaryArmies[localarmy].superheroAlignment;
        case SIEGE_SUPERCRIMINALS:
          factionalign = revolutionaryArmies[localarmy].supercrookAlignment;
        case SIEGE_SUPERVILLAIN:
          factionalign = revolutionaryArmies[localarmy].supervillainAlignment;
        case SIEGE_TERRAVITAE:
          factionalign = revolutionaryArmies[localarmy].tvAlignment;
        case SIEGE_MURDERERS:
          factionalign = revolutionaryArmies[localarmy].murdererAlignment;
        case SIEGE_SPORTSTEAMS:
          factionalign = revolutionaryArmies[localarmy].sportsteamAlignment;
        case SIEGE_REVOLUTIONARYARMY:
          if (locations[siteid].type == SITE_RESIDENTIAL_TERRAVITAE ||
              locations[siteid].type == SITE_BUSINESS_TERRAVITAE) {
            factionalign = -revolutionaryArmies[localarmy].tvAlignment;
          } else {
            factionalign = -revolutionaryArmies[localarmy].lcsAlignment;
          }
        default:
          addText("army_can_siege: bad faction ");
          addText(factiontype);
          await readKey();
          endGame(1);
      }
      if (factionalign > 0) {
        return 1;
      } else {
        if (locations[siteid].type == SITE_RESIDENTIAL_TERRAVITAE ||
            locations[siteid].type == SITE_BUSINESS_TERRAVITAE) {
          playeralign = revolutionaryArmies[localarmy].tvAlignment;
        } else {
          playeralign = revolutionaryArmies[localarmy].lcsAlignment;
        }
        if (playeralign > 0) {
          return 0;
        } else if (factionalign < 0) {
          return 0;
        } else {
          return 1;
        }
      }
    }
  }

  int getArmyForLocation(int siteid) {
    for (int depth = 0; depth < locations.length; depth++) {
      if (siteid < 0 || siteid >= locations.length) return -1;
      final site = locations[siteid];
      if (site.type <= SITE_CITY_NOCITY || site.city < 0) {
        final owner = site.armyController;
        return owner >= 0 && owner < revolutionaryArmies.length ? owner : -1;
      }
      siteid = site.parent;
    }
    return -1;
  }

  int minInt(int num1, int num2) {
    if (num1 > num2) {
      return num2;
    } else {
      return num1;
    }
  }

  int maxInt(int num1, int num2) {
    if (num1 > num2) {
      return num1;
    } else {
      return num2;
    }
  }
}
