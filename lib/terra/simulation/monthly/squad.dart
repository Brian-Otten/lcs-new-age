// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MonthlySquadRules on TerraSimulation {
  Future<void> guardianUpdate(int size, int power) async {
    music.play(MUSIC_NEWSPAPER);
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(5, 2);
    if (size != 0) {
      addText("The monthly Liberal Guardian newspaper", gameLog);
    } else {
      addText("The monthly Liberal Guardian online newsletter", gameLog);
    }
    addText(" is published.", gameLog);
    gameLog.newline();
    move(7, 2);
    if (power < 0) {
      addText(
        "The only readers are Conservatives, who seem to think it's funny.",
        gameLog,
      );
    } else if (power == 0) {
      addText("Unfortunately, nobody seems interested.", gameLog);
    } else if (power < 5) {
      addText("Very few people seem to be interested.", gameLog);
    } else if (power < 50) {
      addText("A fair number of people are reading it.", gameLog);
    } else if (power < 100) {
      addText("Many people are reading it.", gameLog);
    } else if (power < 250) {
      addText(
        "The response is very strong. People are changing their minds.",
        gameLog,
      );
    } else {
      addText(
        "The response is electric. Everyone is talking about this month's ",
        gameLog,
      );
      move(8, 2);
      addText("Liberal Guardian.", gameLog);
    }
    gameLog.nextMessage();
    await getKey();
    return;
  }

  Future<int> chooseSpecialEdition(Value<int> clearformess) async {
    // Temporary, maybe put special edition definition into an xml file. -XML
    const List<String> documentTypes = <String>[
      "LOOT_AMRADIOFILES",
      "LOOT_CABLENEWSFILES",
      "LOOT_CCS_BACKERLIST",
      "LOOT_CEOLOVELETTERS",
      "LOOT_CEOPHOTOS",
      "LOOT_CEOTAXPAPERS",
      "LOOT_CHURCHFILES",
      "LOOT_CORPFILES",
      "LOOT_INTHQDISK",
      "LOOT_JUDGEFILES",
      "LOOT_MAFIAFILES",
      "LOOT_MAFIAPHOTOS",
      "LOOT_NEC_REPORTS",
      "LOOT_POLICERECORDS",
      "LOOT_PRISONFILES",
      "LOOT_RESEARCHFILES",
      "LOOT_SECRETDOCUMENTS",
      "LOOT_TERRAVITAESECRETS",
    ];
    int page = 0;
    final havetype = List<bool>.filled(lootTypes.length, false, growable: true);
    final loottypeindex = <int>[];
    // FIND ALL LOOT TYPES
    for (int loc = 0; loc < locations.length; loc++) {
      if (locations[loc].renting == RENTING_NOCONTROL) {
        continue;
      }
      consolidateLoot(locations[loc].loot);
      for (int l = 0; l < locations[loc].loot.length; l++) {
        if (!locations[loc].loot[l].isLoot()) {
          continue;
        }
        if (!documentTypes.contains(locations[loc].loot[l].getItemtypename())) {
          continue;
        }
        if (!havetype[lootTypeIndex(
          locations[loc].loot[l].getItemtypename(),
        )]) {
          loottypeindex.add(
            lootTypeIndex(locations[loc].loot[l].getItemtypename()),
          );
          havetype[lootTypeIndex(locations[loc].loot[l].getItemtypename())] =
              true;
        }
      }
    }
    for (int sq = 0; sq < squads.length; sq++) {
      consolidateLoot(squads[sq].loot);
      for (int l = 0; l < squads[sq].loot.length; l++) {
        if (!squads[sq].loot[l].isLoot()) {
          continue;
        }
        if (!documentTypes.contains(squads[sq].loot[l].getItemtypename())) {
          continue;
        }
        if (!havetype[lootTypeIndex(squads[sq].loot[l].getItemtypename())]) {
          loottypeindex.add(
            lootTypeIndex(squads[sq].loot[l].getItemtypename()),
          );
          havetype[lootTypeIndex(squads[sq].loot[l].getItemtypename())] = true;
        }
      }
    }
    if (loottypeindex.isEmpty) {
      return -1;
    }
    clearformess.value = 1;
    // PICK ONE
    while (true) {
      music.play(MUSIC_NEWSPAPER);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      addText("Do you want to run a special edition?");
      int x = 1;
      int y = 10;
      final str = FixedText(200);
      for (
        int l = page * 18;
        l < loottypeindex.length && l < page * 18 + 18;
        l++
      ) {
        str[0] = (l - page * 18 + upperA).toSigned(8);
        str[1] = 0;
        str.append(" - ");
        str.append(lootTypes[loottypeindex[l]].getName());
        move(y, x);
        addText(str);
        markChoice(y, x, math.min(26, str.length), Key.a + l - page * 18);
        x += 26;
        if (x > 53) {
          x = 1;
          y++;
        }
      }
      // PAGE UP
      if (page > 0) {
        move(17, 1);
        addPrevPageStr();
        markChoice(17, 1, screen.x - 1, pageUp);
      }
      // PAGE DOWN
      if ((page + 1) * 18 < loottypeindex.length) {
        move(17, 53);
        addNextPageStr();
        markChoice(17, 53, screen.x - 53, pageDown);
      }
      move(24, 1);
      addText("Enter - Not in this month's Liberal Guardian");
      markChoice(24, 1, screen.x - 1, ENTER);
      final c = await getKey();
      if (c >= Key.a && c <= Key.r) {
        final slot = c - Key.a + page * 18;
        if (slot >= 0 && slot < loottypeindex.length) {
          // DELETE THE ITEM
          for (int loc = 0; loc < locations.length; loc++) {
            if (locations[loc].renting == RENTING_NOCONTROL) {
              continue;
            }
            for (int l = 0; l < locations[loc].loot.length; l++) {
              if (!locations[loc].loot[l].isLoot()) {
                continue;
              }
              if (lootTypeIndex(locations[loc].loot[l].getItemtypename()) ==
                  loottypeindex[slot]) {
                locations[loc].loot[l].decreaseNumber(1);
                if (locations[loc].loot[l].empty()) {
                  removeEntry(locations[loc].loot, l);
                }
                return loottypeindex[slot];
              }
            }
          }
          for (int sq = 0; sq < squads.length; sq++) {
            for (int l = 0; l < squads[sq].loot.length; l++) {
              if (!squads[sq].loot[l].isLoot()) {
                continue;
              }
              if (lootTypeIndex(squads[sq].loot[l].getItemtypename()) ==
                  loottypeindex[slot]) {
                squads[sq].loot[l].decreaseNumber(1);
                if (squads[sq].loot[l].empty()) {
                  removeEntry(squads[sq].loot, l);
                }
                return loottypeindex[slot];
              }
            }
          }
          // WHOOPS!
          return loottypeindex[slot];
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return -1;
      }
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 18 < loottypeindex.length) {
        page++;
      }
    }
  }

  Future<void> printNews(int li, int newspaper) async {
    // Movie setup
    int i = 0;
    int j = 0;
    int k = 0;
    final genrelist = List<int>.filled(19, 0);
    final protagonistlist = List<int>.filled(38, 0);
    final settinglist = List<int>.filled(38, 0);
    for (i = 0; i < GENRENUM; i++) {
      genrelist[i] = 0;
    }
    for (i = 0; i < VIEWNUM; i++) {
      protagonistlist[i] = 0;
      settinglist[i] = 0;
    }
    // LCS is always involved
    protagonistlist[VIEW_LIBERALCRIMESQUAD] = 1;
    protagonistlist[VIEW_LIBERALCRIMESQUADPOS] = 1;
    // As is freedom of the press
    protagonistlist[VIEW_FREESPEECH] = 1;
    settinglist[VIEW_FREESPEECH] = 1;
    music.play(MUSIC_NEWSPAPER);
    if (laws[LAW_FREESPEECH] == -2) {
      offendedFiremen++;
    }
    factionArmyWeakening(SIEGE_FIREMEN, 1);
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    if (lootTypes[li].getIdname() == "LOOT_CEOPHOTOS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring photos of a major CEO ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(10)) {
        case 0:
          addText("engaging in lewd behavior with animals.", gameLog);
          changePublicOpinion(VIEW_ANIMALRESEARCH, 15, 1, 100);
          genrelist[GENRE_MONSTER] += 1;
          genrelist[GENRE_PORNOGRAPHY] += 1;
        case 1:
          addText("digging up graves and sleeping with the dead.", gameLog);
          genrelist[GENRE_HORROR] += 1;
          genrelist[GENRE_PORNOGRAPHY] += 1;
        case 2:
          addText("participating in a murder.", gameLog);
          changePublicOpinion(VIEW_POLICEBEHAVIOR, 15, 1, 100);
          changePublicOpinion(VIEW_JUSTICES, 10, 1, 100);
          genrelist[GENRE_MYSTERY] += 1;
          settinglist[VIEW_JUSTICES] += 1;
        case 3:
          addText(
            "engaging in heavy bondage.  A cucumber was involved in some way.",
            gameLog,
          );
          genrelist[GENRE_MARTIALARTS] += 1;
          genrelist[GENRE_PORNOGRAPHY] += 1;
        case 4:
          addText("tongue-kissing an infamous dictator.", gameLog);
          genrelist[GENRE_SPY] += 1;
          genrelist[GENRE_PORNOGRAPHY] += 1;
        case 5:
          addText(
            "making out with an FDA official overseeing the CEO's products.",
            gameLog,
          );
          changePublicOpinion(VIEW_GENETICS, 10, 1, 100);
          changePublicOpinion(VIEW_POLLUTION, 10, 1, 100);
          genrelist[GENRE_DISASTER] += 1;
          genrelist[GENRE_PORNOGRAPHY] += 1;
          settinglist[VIEW_POLICEBEHAVIOR] += 1;
          protagonistlist[VIEW_GENETICS]++;
          settinglist[VIEW_POLLUTION]++;
        case 6:
          addText("castrating himself.", gameLog);
          genrelist[GENRE_PORNOGRAPHY]++;
        case 7:
          addText("waving a Nazi flag at a supremacist rally.", gameLog);
          settinglist[VIEW_CIVILRIGHTS]++;
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_SUPERHERO]++;
        case 8:
          addText("torturing an employee with a hot iron.", gameLog);
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_MARTIALARTS]++;
          changePublicOpinion(VIEW_SWEATSHOPS, 10, 1, 100);
        case 9:
          addText("playing with feces and urine.", gameLog);
          genrelist[GENRE_PORNOGRAPHY]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_CEOSALARY, 50, 1, 100);
      changePublicOpinion(VIEW_CORPORATECULTURE, 50, 1, 100);
      protagonistlist[VIEW_CEOSALARY] += 2;
      settinglist[VIEW_CORPORATECULTURE] += 2;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <=
          0) {
        offendedCorps++;
        factionArmyWeakening(SIEGE_CORPORATE, 1);
        move(10, 1);
        addText(
          "This is bound to get the Corporations a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedCorps > 1) {
        offendedCorps--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_CEOLOVELETTERS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring love letters from a major CEO ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      genrelist[GENRE_ROMANCE]++;
      switch (rng.draw(9)) {
        case 0:
          addText("addressed to his pet dog.  Yikes.", gameLog);
          changePublicOpinion(VIEW_ANIMALRESEARCH, 15, 1, 100);
          genrelist[GENRE_COMEDY]++;
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_MONSTER]++;
          protagonistlist[VIEW_ANIMALRESEARCH]++;
        case 1:
          addText(
            "to the judge that acquit him in a corruption trial.",
            gameLog,
          );
          changePublicOpinion(VIEW_JUSTICES, 15, 1, 100);
          settinglist[VIEW_JUSTICES]++;
          genrelist[GENRE_MYSTERY]++;
        case 2:
          addText("to an illicit gay lover.", gameLog);
          changePublicOpinion(VIEW_GAY, 15, 1, 100);
          protagonistlist[VIEW_GAY]++;
        case 3:
          addText("to himself.  They're very steamy.", gameLog);
          genrelist[GENRE_COMEDY]++;
          genrelist[GENRE_HORROR]++;
        case 4:
          addText("implying that he has enslaved his houseservants.", gameLog);
          changePublicOpinion(VIEW_SWEATSHOPS, 10, 1, 100);
          settinglist[VIEW_CIVILRIGHTS]++;
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_MYSTERY]++;
          genrelist[GENRE_WESTERN]++;
        case 5:
          addText(
            "to the FDA official overseeing the CEO's products.",
            gameLog,
          );
          changePublicOpinion(VIEW_GENETICS, 10, 1, 100);
          changePublicOpinion(VIEW_POLLUTION, 10, 1, 100);
          settinglist[VIEW_POLICEBEHAVIOR] += 1;
          protagonistlist[VIEW_GENETICS]++;
          settinglist[VIEW_POLLUTION]++;
        case 6:
          addText("that seem to touch on every fetish known to man.", gameLog);
          genrelist[GENRE_PORNOGRAPHY]++;
        case 7:
          addText(
            "promising someone company profits in exchange for sexual favors.",
            gameLog,
          );
          genrelist[GENRE_DRAMA]++;
          protagonistlist[VIEW_WOMEN]++;
        case 8:
          addText(
            "demanding sexual favors from a Terra Vitae activist.",
            gameLog,
          );
          changePublicOpinion(VIEW_TERRAVITAE, 20, 1, 100);
          genrelist[GENRE_DRAMA]++;
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_SUPERHERO]++;
          protagonistlist[VIEW_WOMEN]++;
          protagonistlist[VIEW_TERRAVITAE] += 2;
          settinglist[VIEW_WOMEN]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_CEOSALARY, 50, 1, 100);
      changePublicOpinion(VIEW_CORPORATECULTURE, 50, 1, 100);
      settinglist[VIEW_CEOSALARY] += 2;
      protagonistlist[VIEW_CORPORATECULTURE] += 1;
      settinglist[VIEW_CORPORATECULTURE] += 1;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <=
          0) {
        offendedCorps++;
        factionArmyWeakening(SIEGE_CORPORATE, 1);
        move(10, 1);
        addText(
          "This is bound to get the Corporations a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedCorps > 1) {
        offendedCorps--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_CEOTAXPAPERS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring a major CEO's tax papers ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      genrelist[GENRE_COMEDY]++;
      switch (rng.draw(1)) {
        default:
          addText(
            "showing that he has engaged in consistent tax evasion.",
            gameLog,
          );
          changePublicOpinion(VIEW_TAXES, 25, 1, 100);
          protagonistlist[VIEW_TAXES]++;
          settinglist[VIEW_TAXES]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_CEOSALARY, 50, 1, 100);
      changePublicOpinion(VIEW_CORPORATECULTURE, 50, 1, 100);
      protagonistlist[VIEW_CEOSALARY] += 2;
      settinglist[VIEW_CORPORATECULTURE] += 2;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <=
          0) {
        offendedCorps++;
        factionArmyWeakening(SIEGE_CORPORATE, 1);
        move(10, 1);
        addText(
          "This is bound to get the Corporations a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedCorps > 1) {
        offendedCorps--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_CORPFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring Corporate files ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, newspaper * 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, newspaper * 10, 1, 100);
      genrelist[GENRE_NOIR]++;
      switch (rng.draw(8)) {
        case 0:
          addText("describing a genetic monster created in a lab.", gameLog);
          changePublicOpinion(VIEW_GENETICS, 50, 1, 100);
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_MONSTER]++;
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_SUPERHERO]++;
          settinglist[VIEW_GENETICS] += 2;
        case 1:
          addText(
            "with a list of gay employees entitled \"Homo-workers\".",
            gameLog,
          );
          changePublicOpinion(VIEW_GAY, 50, 1, 100);
          genrelist[GENRE_DRAMA]++;
          settinglist[VIEW_GAY] += 2;
        case 2:
          addText(
            "containing a memo: \"Terminate the pregnancy, I terminate you.\"",
            gameLog,
          );
          changePublicOpinion(VIEW_SEXUALFREEDOM, 50, 1, 100);
          genrelist[GENRE_MYSTERY]++;
          genrelist[GENRE_MONSTER]++;
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_SPY]++;
          protagonistlist[VIEW_SEXUALFREEDOM] += 2;
        case 3:
          addText(
            "cheerfully describing foreign corporate sweatshops.",
            gameLog,
          );
          changePublicOpinion(VIEW_SWEATSHOPS, 50, 1, 100);
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_WAR]++;
          genrelist[GENRE_SPACEOPERA]++;
          settinglist[VIEW_SWEATSHOPS] += 2;
        case 4:
          addText("describing an intricate tax scheme.", gameLog);
          changePublicOpinion(VIEW_TAXES, 50, 1, 100);
          genrelist[GENRE_COMEDY]++;
          genrelist[GENRE_SPY]++;
          settinglist[VIEW_TAXES] += 2;
        case 5:
          addText("describing a plan to log a national park.", gameLog);
          changePublicOpinion(VIEW_BIODIVERSITY, 50, 1, 100);
          genrelist[GENRE_ADVENTURE]++;
          genrelist[GENRE_DISASTER]++;
          genrelist[GENRE_WESTERN]++;
          settinglist[VIEW_BIODIVERSITY] += 2;
        case 6:
          addText("planning the murder of a Terra Vitae activist.", gameLog);
          changePublicOpinion(VIEW_TERRAVITAE, 50, 1, 100);
          genrelist[GENRE_NOIR]++;
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_SUPERHERO]++;
          protagonistlist[VIEW_TERRAVITAE] += 2;
        case 7:
          addText(
            "documenting the results of a secret supervillain creation program.",
            gameLog,
          );
          changePublicOpinion(VIEW_SUPERHUMANS, 50, 1, 100);
          genrelist[GENRE_SUPERHERO]++;
          settinglist[VIEW_SUPERHUMANS] += 2;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_CEOSALARY, 50, 1, 100);
      changePublicOpinion(VIEW_CORPORATECULTURE, 50, 1, 100);
      protagonistlist[VIEW_CEOSALARY]++;
      settinglist[VIEW_CORPORATECULTURE] += 3;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CORPORATIONS) <=
          0) {
        offendedCorps++;
        factionArmyWeakening(SIEGE_CORPORATE, 1);
        move(10, 1);
        addText(
          "This is bound to get the Corporations a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedCorps > 1) {
        offendedCorps--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_CCS_BACKERLIST") {
      move(5, 1);
      addText(
        "The Liberal Guardian runs more than one thousand pages of documents about ",
        gameLog,
      );
      gameLog.newline();
      move(6, 1);
      addText(
        "the CCS organization, also revealing in extreme detail the names and ",
        gameLog,
      );
      gameLog.newline();
      move(7, 1);
      addText(
        "responsibilities of Conservative Crime Squad sympathizers and supporters",
        gameLog,
      );
      gameLog.newline();
      move(8, 1);
      addText(
        "in the state and federal governments. Sections precisely document the",
        gameLog,
      );
      gameLog.newline();
      move(9, 1);
      addText(
        "extensive planning to create an extra-judicial death squad that would be",
        gameLog,
      );
      gameLog.newline();
      move(10, 1);
      addText(
        "above prosecution, and could hunt down law-abiding Liberals and act",
        gameLog,
      );
      gameLog.newline();
      move(11, 1);
      addText(
        "as a foil when no other enemies were present to direct public energy",
        gameLog,
      );
      gameLog.newline();
      move(12, 1);
      addText("against.", gameLog);
      move(14, 1);
      addText(
        "The scandal reaches into the heart of the Conservative leadership in the",
        gameLog,
      );
      gameLog.newline();
      move(15, 1);
      addText(
        "country, and the full ramifications of this revelation may not be felt",
        gameLog,
      );
      gameLog.newline();
      move(16, 1);
      addText(
        "for months. One thing is clear, however, from the immediate public reaction",
        gameLog,
      );
      gameLog.newline();
      move(17, 1);
      addText(
        "toward the revelations, and the speed with which even AM Radio and Cable",
        gameLog,
      );
      gameLog.newline();
      move(18, 1);
      addText("News denounce the CCS.", gameLog);
      gameLog.newline();
      move(20, 1);
      addText(
        "This is the beginning of the end for the Conservative Crime Squad.",
        gameLog,
      );
      gameLog.nextMessage();
      changePublicOpinion(VIEW_INTELLIGENCE, 50, 1, 100);
      changePublicOpinion(VIEW_CONSERVATIVECRIMESQUAD, 100, 1, 100);
      ccsExposure = CCSEXPOSURE_EXPOSED;
      genrelist[GENRE_ACTION] += 1;
      genrelist[GENRE_MARTIALARTS] += 1;
      genrelist[GENRE_SPY] += 2;
      genrelist[GENRE_WESTERN]++;
      protagonistlist[VIEW_LIBERALCRIMESQUAD] += 1;
      protagonistlist[VIEW_LIBERALCRIMESQUADPOS] += 1;
      settinglist[VIEW_INTELLIGENCE] += 2;
      settinglist[VIEW_CONSERVATIVECRIMESQUAD] += 3;
    } else if (lootTypes[li].getIdname() == "LOOT_INTHQDISK" ||
        lootTypes[li].getIdname() == "LOOT_SECRETDOCUMENTS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring CIA and other intelligence files ",
        gameLog,
      );
      move(7, 1);
      if (lootTypes[li].getIdname() == "LOOT_INTHQDISK") {
        genrelist[GENRE_SCIFI]++;
        genrelist[GENRE_SPY]++;
      } else {
        genrelist[GENRE_SPY]++;
      }
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(10)) {
        case 0:
          addText("documenting the overthrow of a government.", gameLog);
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_WAR]++;
          settinglist[VIEW_MILITARY]++;
        case 1:
          addText(
            "documenting the planned assassination of a Liberal federal judge.",
            gameLog,
          );
          changePublicOpinion(VIEW_JUSTICES, 50, 1, 100);
          protagonistlist[VIEW_JUSTICES]++;
          genrelist[GENRE_MYSTERY]++;
          genrelist[GENRE_NOIR]++;
        case 2:
          addText(
            "containing private information on innocent citizens.",
            gameLog,
          );
          genrelist[GENRE_MYSTERY]++;
        case 3:
          addText(
            "documenting \"harmful speech\" made by innocent citizens.",
            gameLog,
          );
          changePublicOpinion(VIEW_FREESPEECH, 50, 1, 100);
          protagonistlist[VIEW_FREESPEECH] += 2;
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_SPACEOPERA]++;
        case 4:
          addText("used to keep tabs on gay citizens.", gameLog);
          changePublicOpinion(VIEW_GAY, 50, 1, 100);
          protagonistlist[VIEW_GAY]++;
          genrelist[GENRE_ROMANCE]++;
        case 5:
          addText(
            "documenting the infiltration of a pro-choice group.",
            gameLog,
          );
          changePublicOpinion(VIEW_SEXUALFREEDOM, 50, 1, 100);
          protagonistlist[VIEW_SEXUALFREEDOM]++;
          genrelist[GENRE_SCIFI]++;
        case 6:
          addText(
            "describing plans for the extermination of Terra Vitae.",
            gameLog,
          );
          changePublicOpinion(VIEW_TERRAVITAE, 50, 1, 100);
          protagonistlist[VIEW_TERRAVITAE]++;
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_SUPERHERO]++;
        case 7:
          addText(
            "documenting the murders of ${amerindianName(false)} tribal leaders.",
            gameLog,
          );
          changePublicOpinion(VIEW_AMERINDIANS, 50, 1, 100);
          protagonistlist[VIEW_AMERINDIANS] += 2;
        case 8:
          addText(
            "describing a secret supervillain creation program.",
            gameLog,
          );
          changePublicOpinion(VIEW_SUPERHUMANS, 50, 1, 100);
          genrelist[GENRE_MONSTER]++;
          genrelist[GENRE_SUPERHERO]++;
          settinglist[VIEW_SUPERHUMANS]++;
        case 9:
          addText(
            "describing the \"genetic\" threat posed by the Terra Vitae founder.",
            gameLog,
          );
          changePublicOpinion(VIEW_TERRAVITAE, 50, 1, 100);
          changePublicOpinion(VIEW_SEXUALFREEDOM, 50, 1, 100);
          changePublicOpinion(VIEW_BIODIVERSITY, 20, 1, 100);
          changePublicOpinion(VIEW_GENETICS, 50, 1, 100);
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_SUPERHERO]++;
          protagonistlist[VIEW_GENETICS]++;
          protagonistlist[VIEW_SEXUALFREEDOM]++;
          protagonistlist[VIEW_TERRAVITAE] += 2;
          settinglist[VIEW_BIODIVERSITY]++;
          settinglist[VIEW_GENETICS]++;
          settinglist[VIEW_SEXUALFREEDOM]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_INTELLIGENCE, 50, 1, 100);
      settinglist[VIEW_INTELLIGENCE] += 2;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CIA) <= 0) {
        offendedCia++;
        factionArmyWeakening(SIEGE_CIA, 1);
        move(10, 1);
        addText(
          "This is bound to get the Government a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedCia > 1) {
        offendedCia--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_POLICERECORDS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring police records ",
        gameLog,
      );
      move(7, 1);
      genrelist[GENRE_NOIR]++;
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(8)) {
        case 0:
          addText("documenting human rights abuses by the force.", gameLog);
          changePublicOpinion(VIEW_TORTURE, 15, 1, 100);
          genrelist[GENRE_MARTIALARTS]++;
          genrelist[GENRE_WESTERN]++;
          settinglist[VIEW_JUSTICES]++;
        case 1:
          addText("documenting a police torture case.", gameLog);
          changePublicOpinion(VIEW_TORTURE, 50, 1, 100);
          genrelist[GENRE_MARTIALARTS]++;
          settinglist[VIEW_TORTURE] += 2;
        case 2:
          addText(
            "documenting a systematic invasion of privacy by the force.",
            gameLog,
          );
          changePublicOpinion(VIEW_INTELLIGENCE, 15, 1, 100);
          settinglist[VIEW_INTELLIGENCE]++;
        case 3:
          addText("documenting a forced confession.", gameLog);
          genrelist[GENRE_MYSTERY]++;
          settinglist[VIEW_JUSTICES]++;
        case 4:
          addText("documenting widespread corruption in the force.", gameLog);
          genrelist[GENRE_SUPERHERO]++;
          genrelist[GENRE_WESTERN]++;
        case 5:
          addText(
            "documenting gladiatorial matches held between prisoners by guards.",
            gameLog,
          );
          changePublicOpinion(VIEW_DEATHPENALTY, 50, 1, 100);
          changePublicOpinion(VIEW_PRISONS, 20, 1, 100);
          genrelist[GENRE_SCIFI]++;
          protagonistlist[VIEW_DEATHPENALTY] += 2;
          settinglist[VIEW_PRISONS]++;
        case 6:
          addText(
            "documenting harassment of ${amerindianName(false)}s by police.",
            gameLog,
          );
          changePublicOpinion(VIEW_AMERINDIANS, 20, 1, 100);
          genrelist[GENRE_DRAMA]++;
          protagonistlist[VIEW_AMERINDIANS]++;
        case 7:
          addText("planning the murder of Liberal religious figures.", gameLog);
          changePublicOpinion(VIEW_RELIGION, 20, 1, 100);
          genrelist[GENRE_MYSTERY]++;
          genrelist[GENRE_SUPERHERO]++;
          protagonistlist[VIEW_RELIGION]++;
      }
      move(9, 1);
      gameLog.newline();
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.nextMessage();
      changePublicOpinion(VIEW_POLICEBEHAVIOR, 50, 1, 100);
      protagonistlist[VIEW_POLICEBEHAVIOR]++;
      settinglist[VIEW_POLICEBEHAVIOR]++;
    } else if (lootTypes[li].getIdname() == "LOOT_JUDGEFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story with evidence of a Conservative judge ",
        gameLog,
      );
      move(7, 1);
      genrelist[GENRE_MYSTERY]++;
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(2)) {
        case 0:
          addText("taking bribes to acquit murderers.", gameLog);
          genrelist[GENRE_WESTERN]++;
        case 1:
          addText(
            "promising Conservative rulings in exchange for appointments.",
            gameLog,
          );
          genrelist[GENRE_NOIR]++;
      }
      gameLog.newline();
      move(8, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.nextMessage();
      changePublicOpinion(VIEW_JUSTICES, 50, 1, 100);
      settinglist[VIEW_JUSTICES] += 2;
    } else if (lootTypes[li].getIdname() == "LOOT_RESEARCHFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring research papers ",
        gameLog,
      );
      move(7, 1);
      genrelist[GENRE_SCIFI]++;
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(5)) {
        case 0:
          addText("documenting horrific animal rights abuses.", gameLog);
          changePublicOpinion(VIEW_ANIMALRESEARCH, 50, 1, 100);
          settinglist[VIEW_ANIMALRESEARCH]++;
          protagonistlist[VIEW_ANIMALRESEARCH]++;
          genrelist[GENRE_MONSTER]++;
        case 1:
          addText("studying the effects of torture on cats.", gameLog);
          changePublicOpinion(VIEW_ANIMALRESEARCH, 50, 1, 100);
          settinglist[VIEW_ANIMALRESEARCH]++;
          genrelist[GENRE_HORROR]++;
        case 2:
          addText(
            "covering up the accidental creation of a genetic monster.",
            gameLog,
          );
          changePublicOpinion(VIEW_GENETICS, 50, 1, 100);
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_MONSTER]++;
          genrelist[GENRE_SPACEOPERA]++;
          settinglist[VIEW_GENETICS]++;
        case 3:
          addText(
            "showing human test subjects dying under genetic research.",
            gameLog,
          );
          changePublicOpinion(VIEW_GENETICS, 50, 1, 100);
          genrelist[GENRE_NOIR]++;
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_SUPERHERO]++;
          settinglist[VIEW_GENETICS]++;
        case 4:
          addText(
            "about genetic data illegally taken from Terra Vitae members.",
            gameLog,
          );
          changePublicOpinion(VIEW_TERRAVITAE, 40, 1, 100);
          changePublicOpinion(VIEW_INTELLIGENCE, 40, 1, 100);
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_SPY]++;
          genrelist[GENRE_SUPERHERO]++;
          protagonistlist[VIEW_TERRAVITAE]++;
          settinglist[VIEW_INTELLIGENCE]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.nextMessage();
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_SPORTSTEAMS) <= 0) {
        offendedSportsteams++;
        factionArmyWeakening(SIEGE_SPORTSTEAMS, 1);
        move(10, 1);
        addText(
          "Conservative athletes rely on this research. This is sure to get them and their fans a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedSportsteams > 1) {
        offendedSportsteams--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_PRISONFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring prison documents ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      changePublicOpinion(VIEW_PRISONS, 50, 1, 100);
      genrelist[GENRE_DRAMA]++;
      protagonistlist[VIEW_PRISONS] += 2;
      settinglist[VIEW_PRISONS]++;
      switch (rng.draw(4)) {
        case 0:
          addText("documenting human rights abuses by prison guards.", gameLog);
          genrelist[GENRE_HORROR]++;
          settinglist[VIEW_TORTURE]++;
        case 1:
          addText("documenting a prison torture case.", gameLog);
          changePublicOpinion(VIEW_TORTURE, 50, 1, 100);
          settinglist[VIEW_TORTURE]++;
          genrelist[GENRE_HORROR]++;
        case 2:
          addText(
            "documenting widespread corruption among prison employees.",
            gameLog,
          );
          settinglist[VIEW_JUSTICES]++;
        case 3:
          addText(
            "documenting gladiatorial matches held between prisoners by guards.",
            gameLog,
          );
          changePublicOpinion(VIEW_DEATHPENALTY, 25, 1, 100);
          protagonistlist[VIEW_DEATHPENALTY]++;
          genrelist[GENRE_ACTION]++;
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_MARTIALARTS]++;
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_WESTERN]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.nextMessage();
      changePublicOpinion(VIEW_DEATHPENALTY, 25, 1, 100);
      settinglist[VIEW_DEATHPENALTY]++;
    } else if (lootTypes[li].getIdname() == "LOOT_CABLENEWSFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring cable news memos ",
        gameLog,
      );
      move(7, 1);
      genrelist[GENRE_DISASTER]++;
      genrelist[GENRE_SPY]++;
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(4)) {
        case 0:
          addText(
            "calling their news 'the vanguard of Conservative thought'.",
            gameLog,
          );
        case 1:
          addText(
            "mandating negative coverage of Liberal politicians.",
            gameLog,
          );
          protagonistlist[VIEW_ELECTIONS]++;
        case 2:
          addText(
            "planning to drum up a false scandal about a Liberal figure.",
            gameLog,
          );
          protagonistlist[VIEW_ELECTIONS]++;
        case 3:
          addText(
            "instructing a female anchor to 'get sexier or get a new job'.",
            gameLog,
          );
          changePublicOpinion(VIEW_WOMEN, 20, 1, 100);
          genrelist[GENRE_PORNOGRAPHY]++;
          protagonistlist[VIEW_WOMEN]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_CABLENEWS, 50, 1, 100);
      settinglist[VIEW_CABLENEWS] += 2;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CABLENEWS) <= 0) {
        offendedCablenews++;
        factionArmyWeakening(SIEGE_HICKS, 1);
        move(10, 1);
        addText(
          "This is bound to get the Conservative masses a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedCablenews > 1) {
        offendedCablenews--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_AMRADIOFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring AM radio plans ",
        gameLog,
      );
      move(7, 1);
      genrelist[GENRE_NOIR]++;
      genrelist[GENRE_SCIFI]++;
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      switch (rng.draw(4)) {
        case 0:
          addText(
            "calling listeners 'sheep to be told what to think'.",
            gameLog,
          );
        case 1:
          addText(
            "saying 'it's okay to lie, they don't need the truth'.",
            gameLog,
          );
        case 2:
          addText(
            "planning to drum up a false scandal about a Liberal figure.",
            gameLog,
          );
          protagonistlist[VIEW_ELECTIONS]++;
        case 3:
          addText("calling for the mass murder of non-Christians.", gameLog);
          changePublicOpinion(VIEW_RELIGION, 20, 1, 100);
          protagonistlist[VIEW_RELIGION]++;
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_WESTERN]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_AMRADIO, 50, 1, 100);
      settinglist[VIEW_AMRADIO] += 2;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_AMRADIO) <= 0) {
        offendedAmradio++;
        factionArmyWeakening(SIEGE_HICKS, 1);
        move(10, 1);
        addText(
          "This is bound to get the Conservative masses a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedAmradio > 1) {
        offendedAmradio--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_CHURCHFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring church records  ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      changePublicOpinion(VIEW_RELIGION, 50, 1, 100);
      genrelist[GENRE_FANTASY]++;
      genrelist[GENRE_HORROR]++;
      settinglist[VIEW_RELIGION] += 2;
      switch (rng.draw(7)) {
        case 0:
          addText("describing a priest's marital infidelity.", gameLog);
          genrelist[GENRE_PORNOGRAPHY]++;
          genrelist[GENRE_ROMANCE]++;
          settinglist[VIEW_WOMEN]++;
        case 1:
          addText("documenting a coverup in a pedophilia case.", gameLog);
          genrelist[GENRE_NOIR]++;
        case 2:
          addText(
            "including sermons directed at lynching homosexuals.",
            gameLog,
          );
          changePublicOpinion(VIEW_GAY, 30, 1, 100);
          genrelist[GENRE_WESTERN]++;
          protagonistlist[VIEW_GAY]++;
        case 3:
          addText(
            "of telling churchgoers to go ahead and rape female athletes who 'ask for it'.",
            gameLog,
          );
          changePublicOpinion(VIEW_ATHLETICS, 30, 1, 100);
          genrelist[GENRE_PORNOGRAPHY]++;
          protagonistlist[VIEW_ATHLETICS]++;
        case 4:
          addText(
            "accusing Vivian Pines of enjoying her marital bed too much.",
            gameLog,
          );
          changePublicOpinion(VIEW_SEXUALFREEDOM, 15, 1, 100);
          changePublicOpinion(VIEW_TERRAVITAE, 15, 1, 100);
          genrelist[GENRE_PORNOGRAPHY]++;
          settinglist[VIEW_SEXUALFREEDOM]++;
          protagonistlist[VIEW_TERRAVITAE]++;
        case 5:
          addText("depicting whites as the only race that God loves.", gameLog);
          changePublicOpinion(VIEW_CIVILRIGHTS, 10, 1, 100);
          changePublicOpinion(VIEW_IMMIGRATION, 10, 1, 100);
          changePublicOpinion(VIEW_AMERINDIANS, 10, 1, 100);
          protagonistlist[VIEW_CIVILRIGHTS]++;
          protagonistlist[VIEW_IMMIGRATION]++;
          protagonistlist[VIEW_AMERINDIANS]++;
          genrelist[GENRE_DISASTER]++;
          genrelist[GENRE_WESTERN]++;
        case 6:
          addText(
            "implying that the preachers don't themselves believe in God.",
            gameLog,
          );
          genrelist[GENRE_NOIR]++;
          genrelist[GENRE_SCIFI]++;
          settinglist[VIEW_FREESPEECH]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_CHURCH) <= 0) {
        offendedChurch++;
        factionArmyWeakening(SIEGE_CHURCH, 1);
        move(10, 1);
        addText(
          "This is bound to get the Conservative churches a little riled up.",
          gameLog,
        );
        gameLog.nextMessage();
      } else if (offendedChurch > 1) {
        offendedChurch--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_MAFIAFILES") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring record books of revealing a mob boss ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      genrelist[GENRE_MARTIALARTS]++;
      genrelist[GENRE_NOIR]++;
      switch (rng.draw(6)) {
        case 0:
          addText("consistently avoiding paying taxes.", gameLog);
          changePublicOpinion(VIEW_TAXES, 50, 1, 100);
          settinglist[VIEW_TAXES] += 2;
        case 1:
          addText(
            "abusing prostitutes and threatening his own daughter with sex-slavery.",
            gameLog,
          );
          changePublicOpinion(VIEW_WOMEN, 50, 1, 100);
          protagonistlist[VIEW_WOMEN]++;
          settinglist[VIEW_WOMEN]++;
          genrelist[GENRE_PORNOGRAPHY]++;
          genrelist[GENRE_WESTERN]++;
        case 2:
          addText(
            "bribing the entire legal system to execute a rival mobster.",
            gameLog,
          );
          changePublicOpinion(VIEW_DEATHPENALTY, 15, 1, 100);
          changePublicOpinion(VIEW_POLICEBEHAVIOR, 15, 1, 100);
          changePublicOpinion(VIEW_JUSTICES, 15, 1, 100);
          protagonistlist[VIEW_POLICEBEHAVIOR]++;
          settinglist[VIEW_JUSTICES]++;
          settinglist[VIEW_DEATHPENALTY]++;
          genrelist[GENRE_ACTION]++;
          genrelist[GENRE_WESTERN]++;
        case 3:
          addText(
            "fixing elections to keep drug laws opressive to narrow the market.",
            gameLog,
          );
          changePublicOpinion(VIEW_ELECTIONS, 40, 1, 100);
          changePublicOpinion(VIEW_DRUGS, 40, 1, 100);
          settinglist[VIEW_ELECTIONS] += 2;
          settinglist[VIEW_DRUGS] += 2;
        case 4:
          addText(
            "maintaining a strict racially-segregated gang hierarchy.",
            gameLog,
          );
          changePublicOpinion(VIEW_CIVILRIGHTS, 40, 1, 100);
          protagonistlist[VIEW_CIVILRIGHTS]++;
          settinglist[VIEW_CIVILRIGHTS]++;
          genrelist[GENRE_ACTION]++;
        case 5:
          addText(
            "smuggling U.S. military weapons to a foriegn government.",
            gameLog,
          );
          changePublicOpinion(VIEW_MILITARY, 40, 1, 100);
          settinglist[VIEW_MILITARY]++;
          genrelist[GENRE_WAR]++;
          genrelist[GENRE_SPY]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_ELECTIONS, 20, 1, 100);
      changePublicOpinion(VIEW_DRUGS, 20, 1, 100);
      changePublicOpinion(VIEW_PRISONS, 10, 1, 100);
      protagonistlist[VIEW_POLICEBEHAVIOR]++;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_MAFIA) <= 0) {
        offendedMafia++;
        factionArmyWeakening(SIEGE_MAFIA, 1);
        move(10, 1);
        addText("This is bound to get the Mafia a little riled up.", gameLog);
        gameLog.nextMessage();
      } else if (offendedMafia > 1) {
        offendedMafia--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_MAFIAPHOTOS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story photos of a prominent mobster ",
        gameLog,
      );
      move(7, 1);
      changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 100);
      changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 10, 1, 100);
      genrelist[GENRE_NOIR]++;
      genrelist[GENRE_PORNOGRAPHY]++;
      switch (rng.draw(5)) {
        case 0:
          addText("attending a dog-fighting ring.", gameLog);
          changePublicOpinion(VIEW_ANIMALRESEARCH, 25, 1, 100);
          protagonistlist[VIEW_ANIMALRESEARCH]++;
          genrelist[GENRE_MONSTER]++;
        case 1:
          addText("torturing prostitutes for fun.", gameLog);
          changePublicOpinion(VIEW_WOMEN, 30, 1, 100);
          protagonistlist[VIEW_WOMEN]++;
          genrelist[GENRE_HORROR]++;
          genrelist[GENRE_WESTERN]++;
        case 2:
          addText(
            "hunting endangered animals in African national parks.",
            gameLog,
          );
          changePublicOpinion(VIEW_BIODIVERSITY, 30, 1, 100);
          protagonistlist[VIEW_BIODIVERSITY]++;
          genrelist[GENRE_ADVENTURE]++;
          genrelist[GENRE_MONSTER]++;
        case 3:
          addText("offering lavish bribes to the city mayor.", gameLog);
          changePublicOpinion(VIEW_ELECTIONS, 40, 1, 100);
          settinglist[VIEW_ELECTIONS]++;
          genrelist[GENRE_NOIR]++;
        case 4:
          addText(
            "performing genetic experiments to give himself super-powers.",
            gameLog,
          );
          changePublicOpinion(VIEW_GENETICS, 30, 1, 100);
          changePublicOpinion(VIEW_SUPERHUMANS, 20, 1, 100);
          genrelist[GENRE_SUPERHERO]++;
          settinglist[VIEW_GENETICS]++;
          settinglist[VIEW_SUPERHUMANS]++;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      changePublicOpinion(VIEW_ELECTIONS, 20, 1, 100);
      changePublicOpinion(VIEW_DRUGS, 20, 1, 100);
      changePublicOpinion(VIEW_PRISONS, 10, 1, 100);
      protagonistlist[VIEW_GUNCONTROL]++;
      settinglist[VIEW_ELECTIONS]++;
      settinglist[VIEW_DRUGS]++;
      if (await factionMovieVictory(NEWSSTORY_FACTIONDEFEAT_MAFIA) <= 0) {
        offendedMafia++;
        factionArmyWeakening(SIEGE_MAFIA, 1);
        move(10, 1);
        addText("This is bound to get the Mafia a little riled up.", gameLog);
        gameLog.nextMessage();
      } else if (offendedMafia > 1) {
        offendedMafia--;
      }
    } else if (lootTypes[li].getIdname() == "LOOT_NEC_REPORTS") {
      move(5, 1);
      addText(
        "The Liberal Guardian runs more than one thousand pages of documents revealing ",
        gameLog,
      );
      gameLog.newline();
      move(6, 1);
      addText(
        "a vast conspiracy designed at transforming the Earth itself into a nightmare ",
        gameLog,
      );
      gameLog.newline();
      move(7, 1);
      addText(
        "whereby every scrap of individuality among humans and nature alike is replaced",
        gameLog,
      );
      gameLog.newline();
      move(8, 1);
      addText(
        "with a single, oppressive civilization run by super-powered beings who harvest",
        gameLog,
      );
      gameLog.newline();
      move(9, 1);
      addText(
        "the ignorance of ordinary humans to create their eternal super-state. Until now,",
        gameLog,
      );
      gameLog.newline();
      move(10, 1);
      addText(
        "the conservationist organization Terra Vitae has been the only force trying to",
        gameLog,
      );
      gameLog.newline();
      move(11, 1);
      addText(
        "stop this deliberate effort to cause the next great mass extinction borne out of",
        gameLog,
      );
      gameLog.newline();
      move(12, 1);
      addText("pure malice.", gameLog);
      move(14, 1);
      addText(
        "The conspiracy reaches into the very heart of nearly all aspects of Conservative",
        gameLog,
      );
      gameLog.newline();
      move(15, 1);
      addText(
        "society, using religion, business, politics, and even genetics to manipulate the",
        gameLog,
      );
      gameLog.newline();
      move(16, 1);
      addText(
        "future of both humans and the Earth. One thing is clear, however, from the immediate",
        gameLog,
      );
      gameLog.newline();
      move(17, 1);
      addText(
        "public outcry and the speed with which even the Conservative and Stalinist parties",
        gameLog,
      );
      gameLog.newline();
      move(18, 1);
      addText("denounce the NEC.", gameLog);
      gameLog.newline();
      move(20, 1);
      addText("No longer do good, honest Liberals stand alone.", gameLog);
      gameLog.nextMessage();
      changePublicOpinion(VIEW_TERRAVITAE, 100, 1, 100);
      changePublicOpinion(VIEW_SUPERHUMANS, 50, 1, 100);
      changePublicOpinion(VIEW_BIODIVERSITY, 50, 1, 100);
      offendedSupercriminals++;
      factionArmyWeakening(SIEGE_SUPERCRIMINALS, 1);
      necState = NEC_AWAKE;
      genrelist[GENRE_SUPERHERO] += 2;
      genrelist[GENRE_SPY] += 1;
      genrelist[GENRE_SCIFI] += 1;
      genrelist[GENRE_SPACEOPERA] += 1;
      protagonistlist[VIEW_TERRAVITAE] += 2;
      protagonistlist[VIEW_SUPERHUMANS] += 1;
      settinglist[VIEW_SUPERHUMANS] += 1;
      settinglist[VIEW_BIODIVERSITY] += 2;
    } else if (lootTypes[li].getIdname() == "LOOT_TERRAVITAESECRETS") {
      move(6, 1);
      addText(
        "The Liberal Guardian runs a story featuring files leaked by Terra Vitae agents ",
        gameLog,
      );
      move(7, 1);
      int enemyupset = -1;
      changePublicOpinion(VIEW_TERRAVITAE, 40, 1, 100);
      protagonistlist[VIEW_TERRAVITAE] += 2;
      genrelist[GENRE_SPY]++;
      switch (rng.draw(8)) {
        case 0:
          addText(
            "documenting a plot to control humanity's future by restricting reproductive choice.",
          );
          changePublicOpinion(VIEW_SEXUALFREEDOM, 50, 1, 100);
          enemyupset = 0;
          genrelist[GENRE_PORNOGRAPHY]++;
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_SPACEOPERA]++;
          settinglist[VIEW_SEXUALFREEDOM]++;
        case 1:
          addText(
            "illustrating the worldwide ecological consequences of enslaving women.",
          );
          changePublicOpinion(VIEW_WOMEN, 50, 1, 100);
          enemyupset = 1;
          genrelist[GENRE_DISASTER]++;
          genrelist[GENRE_WAR]++;
          settinglist[VIEW_WOMEN]++;
        case 2:
          addText(
            "revealing corporate plans to wipe out newly-discovered species before they can be protected.",
          );
          changePublicOpinion(VIEW_CORPORATECULTURE, 40, 1, 100);
          changePublicOpinion(VIEW_BIODIVERSITY, 25, 1, 100);
          enemyupset = 2;
          genrelist[GENRE_SPACEOPERA]++;
          settinglist[VIEW_CORPORATECULTURE]++;
          settinglist[VIEW_BIODIVERSITY]++;
          genrelist[GENRE_ADVENTURE]++;
        case 3:
          addText(
            "containing a list of American college students summarily executed for their beliefs.",
          );
          changePublicOpinion(VIEW_FREESPEECH, 30, 1, 100);
          changePublicOpinion(VIEW_DEATHPENALTY, 30, 1, 100);
          enemyupset = 0;
          genrelist[GENRE_SCIFI]++;
          protagonistlist[VIEW_FREESPEECH]++;
          settinglist[VIEW_DEATHPENALTY]++;
        case 4:
          addText(
            "describing a plot to summon super-soldiers from another reality.",
          );
          changePublicOpinion(VIEW_SUPERHUMANS, 40, 1, 100);
          changePublicOpinion(VIEW_MILITARY, 20, 1, 100);
          enemyupset = 3;
          genrelist[GENRE_DISASTER]++;
          genrelist[GENRE_FANTASY]++;
          genrelist[GENRE_SCIFI]++;
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_WAR]++;
          settinglist[VIEW_SUPERHUMANS]++;
        case 5:
          addText(
            "documenting empirical verification of Native American magic.",
          );
          changePublicOpinion(VIEW_RELIGION, 30, 1, 100);
          changePublicOpinion(VIEW_AMERINDIANS, 30, 1, 100);
          enemyupset = 1;
          genrelist[GENRE_DISASTER]++;
          genrelist[GENRE_FANTASY]++;
          genrelist[GENRE_WESTERN]++;
          protagonistlist[VIEW_AMERINDIANS]++;
          settinglist[VIEW_RELIGION]++;
        case 6:
          addText(
            "featuring examples of how humans can be in fact part of nature's beauty.",
          );
          changePublicOpinion(VIEW_SEXUALFREEDOM, 25, 1, 100);
          changePublicOpinion(VIEW_ATHLETICS, 25, 1, 100);
          changePublicOpinion(VIEW_BIODIVERSITY, 25, 1, 100);
          enemyupset = 1;
          protagonistlist[VIEW_ATHLETICS]++;
          settinglist[VIEW_SEXUALFREEDOM]++;
          genrelist[GENRE_ADVENTURE]++;
          genrelist[GENRE_MARTIALARTS]++;
          genrelist[GENRE_PORNOGRAPHY]++;
          genrelist[GENRE_SPACEOPERA]++;
          genrelist[GENRE_WESTERN]++;
        case 7:
          addText(
            "describing how a drug lord cut down rainforests to grow crops.",
          );
          changePublicOpinion(VIEW_DRUGS, 25, 1, 100);
          changePublicOpinion(VIEW_BIODIVERSITY, 50, 1, 100);
          genrelist[GENRE_ADVENTURE]++;
          genrelist[GENRE_WAR]++;
          protagonistlist[VIEW_DRUGS]++;
          settinglist[VIEW_BIODIVERSITY]++;
          enemyupset = 4;
      }
      gameLog.newline();
      move(9, 1);
      addText(
        "The major networks and publications take it up and run it for weeks.",
        gameLog,
      );
      gameLog.newline();
      move(10, 1);
      switch (enemyupset) {
        case 0:
          addText(
            "This is bound to get the Government a little riled up.",
            gameLog,
          );
          offendedCia++;
          factionArmyWeakening(SIEGE_CIA, 1);
        case 1:
          addText(
            "This is bound to get the Churches a little riled up.",
            gameLog,
          );
          offendedChurch++;
          factionArmyWeakening(SIEGE_CHURCH, 1);
        case 2:
          addText(
            "This is bound to get the Corporations a little riled up.",
            gameLog,
          );
          offendedCorps++;
          factionArmyWeakening(SIEGE_CORPORATE, 1);
        case 3:
          addText(
            "This is bound to get the Supervillains a little riled up.",
            gameLog,
          );
          offendedSuperheroes++;
          offendedSupercriminals++;
          factionArmyWeakening(SIEGE_SUPERHEROES, 1);
          factionArmyWeakening(SIEGE_SUPERCRIMINALS, 1);
        case 4:
          addText(
            "This is bound to get the Drug Lords a little riled up.",
            gameLog,
          );
          offendedMafia++;
          factionArmyWeakening(SIEGE_MAFIA, 1);
        default:
          break;
      }
      gameLog.nextMessage();
    }
    await getKey();
    // Movie making time!
    for (i = 0; i < GENRENUM; i++) {
      for (j = 0; j < VIEWNUM; j++) {
        for (k = 0; k < VIEWNUM; k++) {
          await checkMovieInspiration(
            5 * genrelist[i] * protagonistlist[j] * settinglist[k],
            i,
            j,
            k,
            ALIGN_ELITELIBERAL,
            INSPIRATION_NEWS,
            -1,
            1,
          );
        }
      }
    }
  }

  Future<void> fundReport(Value<int> clearformess) async {
    if (disbanding != 0) {
      return;
    }
    music.play(MUSIC_FINANCES);
    clearformess.value = 1;
    int page = 0;
    bool showledger = false;
    String num = '';
    final dotdotdot = FixedText.fromString(
      ". . . . . . . . . . . . . . . . . . . . . . . . . . . . . . ",
    );
    int expenselines = 0;
    for (int i = 0; i < EXPENSETYPENUM; i++) {
      if (ledger.expense[i] != 0) {
        expenselines++;
      }
    }
    while (true) {
      erase();
      int y = 2;
      int totalmoney = 0;
      int dailymoney = 0;
      int numpages = 1;
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      textAt(0, 0, "Liberal Crime Squad: Funding Report");
      for (int i = 0; i < INCOMETYPENUM; i++) {
        if (ledger.income[i] != 0) {
          showledger = true;
          if (page == numpages - 1) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            textAt(y, 0, dotdotdot);
            setColor(COLOR_GREEN, COLOR_BLACK, false, false);
            num = "+\$${ledger.income[i]}";
            textAt(y, 60 - num.length, num);
            if (ledger.dailyIncome[i] != 0) {
              num = " (+\$${ledger.dailyIncome[i]})";
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              num = " (\$0)";
            }
            textAt(y, 73 - num.length, num);
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            switch (i) {
              case INCOME_BROWNIES:
                textAt(y, 0, "Brownies");
              case INCOME_CARS:
                textAt(y, 0, "Car Sales");
              case INCOME_CCFRAUD:
                textAt(y, 0, "Credit Card Fraud");
              case INCOME_DONATIONS:
                textAt(y, 0, "Donations");
              case INCOME_SKETCHES:
                textAt(y, 0, "Drawing Sales");
              case INCOME_EMBEZZLEMENT:
                textAt(y, 0, "Embezzlement");
              case INCOME_EXTORTION:
                textAt(y, 0, "Extortion");
              case INCOME_HUSTLING:
                textAt(y, 0, "Hustling");
              case INCOME_PAWN:
                textAt(y, 0, "Pawning Goods");
              case INCOME_PROSTITUTION:
                textAt(y, 0, "Prostitution");
              case INCOME_BUSKING:
                textAt(y, 0, "Street Music");
              case INCOME_NOVELS:
                textAt(y, 0, "Novels");
              case INCOME_THIEVERY:
                textAt(y, 0, "Thievery");
              case INCOME_TSHIRTS:
                textAt(y, 0, "T-Shirt Sales");
              default:
                textAt(y, 0, "Other Income");
            }
          }
          totalmoney += ledger.income[i];
          dailymoney += ledger.dailyIncome[i];
          if (++y >= 23) {
            y = 2;
            numpages++;
          }
        }
      }
      // If expenses are too long to fit on this page, start them on the next page so it isn't broken in half unnecessarily
      if (y + expenselines >= 23 && y > 2) {
        y = 2;
        numpages++;
      }
      for (int i = 0; i < EXPENSETYPENUM; i++) {
        if (ledger.expense[i] != 0) {
          showledger = true;
          if (page == numpages - 1) {
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            textAt(y, 0, dotdotdot);
            setColor(COLOR_RED, COLOR_BLACK, false, false);
            num = "-\$${ledger.expense[i]}";
            textAt(y, 60 - num.length, num);
            if (ledger.dailyExpense[i] != 0) {
              num = " (-\$${ledger.dailyExpense[i]})";
            } else {
              setColor(COLOR_WHITE, COLOR_BLACK, false, false);
              num = " (\$0)";
            }
            textAt(y, 73 - num.length, num);
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            switch (i) {
              case EXPENSE_TROUBLEMAKING:
                textAt(y, 0, "Activism");
              case EXPENSE_CONFISCATED:
                textAt(y, 0, "Confiscated");
              case EXPENSE_DATING:
                textAt(y, 0, "Dating");
              case EXPENSE_SKETCHES:
                textAt(y, 0, "Drawing Materials");
              case EXPENSE_FOOD:
                textAt(y, 0, "Groceries");
              case EXPENSE_HOSTAGE:
                textAt(y, 0, "Hostage Tending");
              case EXPENSE_LEGAL:
                textAt(y, 0, "Legal Fees");
              case EXPENSE_MANUFACTURE:
                textAt(y, 0, "Manufacturing");
              case EXPENSE_CARS:
                textAt(y, 0, "New Cars");
              case EXPENSE_SHOPPING:
                textAt(y, 0, "Purchasing Goods");
              case EXPENSE_RECRUITMENT:
                textAt(y, 0, "Recruitment");
              case EXPENSE_RENT:
                textAt(y, 0, "Rent");
              case EXPENSE_COMPOUND:
                textAt(y, 0, "Safehouse Investments");
              case EXPENSE_TRAINING:
                textAt(y, 0, "Training");
              case EXPENSE_TRAVEL:
                textAt(y, 0, "Travel");
              case EXPENSE_TSHIRTS:
                textAt(y, 0, "T-Shirt Materials");
              default:
                textAt(y, 0, "Other Expenses");
            }
          }
          totalmoney -= ledger.expense[i];
          dailymoney -= ledger.dailyExpense[i];
          if (++y >= 23) {
            y = 2;
            numpages++;
          }
        }
      }
      if (showledger) {
        if (page == numpages - 1) {
          makeDelimiter(y, 0);
        }
        if (++y >= 23) {
          y = 2;
          numpages++;
        }
        if (page == numpages - 1) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          textAt(y, 0, "Net Change This Month (Day):");
          if (totalmoney > 0) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            num = "+";
          } else if (totalmoney < 0) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            num = "-";
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            num = "";
          }
          num += "\$${totalmoney.abs()}";
          textAt(y, 60 - num.length, num);
          if (dailymoney > 0) {
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            num = " (+\$${dailymoney.abs()})";
          } else if (dailymoney < 0) {
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            num = " (-\$${dailymoney.abs()})";
          } else {
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            num = " (\$0)";
          }
          textAt(y, 73 - num.length, num);
        }
        if (++y >= 23) {
          y = 2;
          numpages++;
        }
      }
      if (y > 2) {
        y++;
      }
      if (y + 7 >= 23) {
        y = 2;
        numpages++;
      }
      // tally up liquid assets
      int weaponValue = 0;
      int armorValue = 0;
      int clipValue = 0;
      int lootValue = 0;
      for (int j = 0; j < locations.length; j++) {
        if (!locations[j].lcsRenting()) continue;
        for (int i = 0; i < locations[j].loot.length; i++) {
          final Item item = locations[j].loot[i];
          if (item.empty() || !item.isGoodForSale()) continue;
          if (item.isWeapon()) {
            weaponValue += item.getFencevalue() * item.getNumber();
          }
          if (item.isArmor()) {
            armorValue += item.getFencevalue() * item.getNumber();
          }
          if (item.isClip()) {
            clipValue += item.getFencevalue() * item.getNumber();
          }
          if (item.isLoot()) {
            lootValue += item.getFencevalue() * item.getNumber();
          }
        }
      }
      if (page == numpages - 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(y, 0, dotdotdot);
        textAt(y, 0, "Cash");
        setColor(
          (ledger.getFunds() != 0 ? COLOR_GREEN : COLOR_WHITE).toSigned(16),
          COLOR_BLACK,
          false,
          false,
        );
        num = "\$${ledger.getFunds()}";
        textAt(y, 60 - num.length, num);
      }
      if (++y >= 23) {
        y = 2;
        numpages++;
      }
      if (page == numpages - 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(y, 0, dotdotdot);
        textAt(y, 0, "Tools and Weapons");
        setColor(
          (weaponValue != 0 ? COLOR_GREEN : COLOR_WHITE).toSigned(16),
          COLOR_BLACK,
          false,
          false,
        );
        num = "\$$weaponValue";
        textAt(y, 60 - num.length, num);
      }
      if (++y >= 23) {
        y = 2;
        numpages++;
      }
      if (page == numpages - 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(y, 0, dotdotdot);
        textAt(y, 0, "Clothing and Armor");
        setColor(
          (armorValue != 0 ? COLOR_GREEN : COLOR_WHITE).toSigned(16),
          COLOR_BLACK,
          false,
          false,
        );
        num = "\$$armorValue";
        textAt(y, 60 - num.length, num);
      }
      if (++y >= 23) {
        y = 2;
        numpages++;
      }
      if (page == numpages - 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(y, 0, dotdotdot);
        textAt(y, 0, "Ammunition");
        setColor(
          (clipValue != 0 ? COLOR_GREEN : COLOR_WHITE).toSigned(16),
          COLOR_BLACK,
          false,
          false,
        );
        num = "\$$clipValue";
        textAt(y, 60 - num.length, num);
      }
      if (++y >= 23) {
        y = 2;
        numpages++;
      }
      if (page == numpages - 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(y, 0, dotdotdot);
        textAt(y, 0, "Miscellaneous Loot");
        setColor(
          (lootValue != 0 ? COLOR_GREEN : COLOR_WHITE).toSigned(16),
          COLOR_BLACK,
          false,
          false,
        );
        num = "\$$lootValue";
        textAt(y, 60 - num.length, num);
      }
      if (++y >= 23) {
        y = 2;
        numpages++;
      }
      if (page == numpages - 1) {
        makeDelimiter(y, 0);
      }
      if (++y >= 23) {
        y = 2;
        numpages++;
      }
      if (page == numpages - 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        textAt(y, 0, "Total Liquid Assets:");
        final netWorth =
            ledger.getFunds() +
            weaponValue +
            armorValue +
            clipValue +
            lootValue;
        setColor(
          (netWorth != 0 ? COLOR_GREEN : COLOR_WHITE).toSigned(16),
          COLOR_BLACK,
          true,
          false,
        );
        num = "\$$netWorth";
        textAt(y, 60 - num.length, num);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (numpages > 1) {
        textAt(24, 0, "Press Enter to reflect on the report.  ");
        addPageStr();
        while (true) {
          final c = await getKey();
          if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
            music.play(MUSIC_PREVIOUS);
            return;
          }
          // PAGE UP
          if (c == pageUp || c == KEY_UP || c == KEY_LEFT) {
            page--;
            if (page < 0) {
              page = numpages - 1;
            }
            break;
          }
          // PAGE DOWN
          if (c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) {
            page++;
            if (page >= numpages) {
              page = 0;
            }
            break;
          }
        }
      } else {
        textAt(24, 0, "Press any key to reflect on the report.");
        await getKey();
        music.play(MUSIC_PREVIOUS);
        return;
      }
    }
  }
}
