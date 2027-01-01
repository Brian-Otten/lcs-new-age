// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension NewspaperRules on TerraSimulation {
  Future<void> majorNewspaper(Value<int> clearformess, int canseethings) async {
    clearformess.value = 1;
    int n = 0;
    await generateRandomEventNewsStories();
    cleanUpEmptyNewsStories();
    if (canseethings != 0) {
      await runTelevisionNewsStories();
    }
    assignPageNumbersToNewspaperStories();
    if (canseethings != 0) {
      await displayNewspaper();
    }
    // DELETE STORIES
    for (n = 0; n < newsStories.length; n++) {
      await handlePublicOpinionImpact(newsStories[n], canseethings);
    }
    newsStories.clear();
  }

  Future<void> displayNewspaper() async {
    final writers = liberalGuardianWritingPower();
    if (writers != 0 &&
        newsStories.any((story) => story.type != NEWSSTORY_MAJOREVENT)) {
      // One charge per daily edition, never for a suppressed or major-only issue.
      for (final writer in pool.where(isGuardianWriter)) {
        criminalize(writer, LAWFLAG_SPEECH);
      }
    }
    for (int n = 0; n < newsStories.length; n++) {
      bool liberalguardian = false;
      int header = -1;
      if (writers != 0 && newsStories[n].type != NEWSSTORY_MAJOREVENT) {
        liberalguardian = true;
      }
      switch (newsStories[n].type) {
        case NEWSSTORY_SQUAD_SITE:
        case NEWSSTORY_SQUAD_KILLED_SITE:
          switch (locations[newsStories[n].loc].type) {
            case SITE_LABORATORY_COSMETICS:
              header = VIEW_ANIMALRESEARCH;
            case SITE_LABORATORY_GENETIC:
              header = VIEW_GENETICS;
            case SITE_GOVERNMENT_POLICESTATION:
              header = VIEW_POLICEBEHAVIOR;
            case SITE_GOVERNMENT_COURTHOUSE:
              header = VIEW_JUSTICES;
            case SITE_GOVERNMENT_PRISON:
              header = VIEW_DEATHPENALTY;
            case SITE_GOVERNMENT_INTELLIGENCEHQ:
              header = VIEW_INTELLIGENCE;
            case SITE_INDUSTRY_SWEATSHOP:
              header = VIEW_SWEATSHOPS;
            case SITE_INDUSTRY_POLLUTER:
              header = VIEW_POLLUTION;
            case SITE_INDUSTRY_NUCLEAR:
              header = VIEW_NUCLEARPOWER;
            case SITE_CORPORATE_HEADQUARTERS:
              header = VIEW_CORPORATECULTURE;
            case SITE_CORPORATE_HOUSE:
              header = VIEW_CEOSALARY;
            case SITE_MEDIA_AMRADIO:
              header = VIEW_AMRADIO;
            case SITE_MEDIA_CABLENEWS:
              header = VIEW_CABLENEWS;
            case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
            case SITE_BUSINESS_CIGARBAR:
            case SITE_BUSINESS_BANK:
              header = VIEW_TAXES;
          }
        case NEWSSTORY_SQUAD_ESCAPED:
        case NEWSSTORY_SQUAD_FLEDATTACK:
        case NEWSSTORY_SQUAD_DEFENDED:
        case NEWSSTORY_SQUAD_BROKESIEGE:
        case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
        case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
          break;
        case NEWSSTORY_CCS_NOBACKERS:
        case NEWSSTORY_CCS_DEFEATED:
          break;
      }
      if (liberalguardian) {
        if (newsStories[n].type == NEWSSTORY_CCS_SITE ||
            newsStories[n].type == NEWSSTORY_CCS_KILLED_SITE) {
          newsStories[n].positive = 0;
        }
        await displayStory(newsStories[n], liberalguardian, header);
        if (newsStories[n].positive != 0) {
          newsStories[n].positive += 1;
        }
      } else {
        await displayStory(newsStories[n], false, -1);
      }
    }
  }

  Future<void> generateRandomEventNewsStories() async {
    // Conservative Crime Squad Strikes!
    if (endGameState < ENDGAME_CCS_DEFEATED && rng.draw(30) < endGameState) {
      final strike = ccsStrikesStory();
      if (strike != null) newsStories.add(strike);
    }
    // The slow defeat of the conservative crime squad...
    if (endGameState < ENDGAME_CCS_DEFEATED &&
        ccsExposure >= CCSEXPOSURE_EXPOSED &&
        rng.draw(60) == 0) {
      await advanceCcsDefeatStoryline();
    }
    // Random major event news stories
    if (rng.draw(60) == 0) {
      newsStories.add(newMajorEvent()!);
    }
  }

  Future<void> advanceCcsDefeatStoryline() async {
    switch (ccsExposure) {
      case CCSEXPOSURE_EXPOSED:
        newsStories.add(ccsExposureStory()!);
      case CCSEXPOSURE_NOBACKERS:
        newsStories.add((await ccsFbiRaidStory())!);
      case CCSEXPOSURE_NONE:
      case CCSEXPOSURE_LCSGOTDATA:
      default:
        break;
    }
  }

  void cleanUpEmptyNewsStories() {
    // Delete stories that have no content or shouldn't be reported on
    for (int n = newsStories.length - 1; n >= 0; n--) {
      // Squad site action stories without crimes
      if (newsStories[n].type == NEWSSTORY_SQUAD_SITE &&
          newsStories[n].crime.isEmpty) {
        removeEntry(newsStories, n);
        continue;
      }
      // Police killed stories without police being killed
      if (newsStories[n].type == NEWSSTORY_CARTHEFT ||
          newsStories[n].type == NEWSSTORY_NUDITYARREST ||
          newsStories[n].type == NEWSSTORY_WANTEDARREST ||
          newsStories[n].type == NEWSSTORY_DRUGARREST ||
          newsStories[n].type == NEWSSTORY_GRAFFITIARREST ||
          newsStories[n].type == NEWSSTORY_BURIALARREST ||
          newsStories[n].type == NEWSSTORY_ATHLETICARREST ||
          newsStories[n].type == NEWSSTORY_JOGGERSFINDDEATH) {
        int conf = 0;
        for (int c = 0; c < newsStories[n].crime.length; c++) {
          if (newsStories[n].crime[c] == CRIME_KILLEDSOMEBODY) {
            conf = 1;
            break;
          }
        }
        if (conf == 0) {
          removeEntry(newsStories, n);
          continue;
        }
      }
      // Sieges that aren't police or superhero actions
      if ((newsStories[n].type == NEWSSTORY_SQUAD_ESCAPED ||
              newsStories[n].type == NEWSSTORY_SQUAD_FLEDATTACK ||
              newsStories[n].type == NEWSSTORY_SQUAD_DEFENDED ||
              newsStories[n].type == NEWSSTORY_SQUAD_BROKESIEGE ||
              newsStories[n].type == NEWSSTORY_SQUAD_KILLED_SIEGEATTACK ||
              newsStories[n].type == NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE) &&
          newsStories[n].siegetype != SIEGE_POLICE &&
          newsStories[n].siegetype != SIEGE_SUPERHEROES) {
        removeEntry(newsStories, n);
        continue;
      }
    }
  }

  void assignPageNumbersToNewspaperStories() {
    for (int n = newsStories.length - 1; n >= 0; n--) {
      setPriority(newsStories[n]);
      // Suppress squad actions that aren't worth a story
      if (newsStories[n].type == NEWSSTORY_SQUAD_SITE &&
          (newsStories[n].priority < 50 && newsStories[n].claimed == 0 ||
              newsStories[n].priority < 4)) {
        removeEntry(newsStories, n);
        continue;
      }
      newsStories[n].page = -1;
    }
    int curpage = 1;
    int curguardianpage = 1;
    // Keep presentation order and the original first-in tie breaker. The
    // old highest-priority scan never numbered negative priorities.
    final ranked = [
      for (int n = 0; n < newsStories.length; n++)
        if (newsStories[n].priority >= 0) n,
    ];
    ranked.sort((a, b) {
      final order = newsStories[b].priority.compareTo(newsStories[a].priority);
      return order != 0 ? order : a.compareTo(b);
    });
    for (final maxn in ranked) {
      if (newsStories[maxn].priority < 30 && curpage == 1) {
        curpage = 2;
      }
      if (newsStories[maxn].priority < 25 && curpage < 3) {
        curpage = 3 + rng.draw(2);
      }
      if (newsStories[maxn].priority < 20 && curpage < 5) {
        curpage = 5 + rng.draw(5);
      }
      if (newsStories[maxn].priority < 15 && curpage < 10) {
        curpage = 10 + rng.draw(10);
      }
      if (newsStories[maxn].priority < 10 && curpage < 20) {
        curpage = 20 + rng.draw(10);
      }
      if (newsStories[maxn].priority < 5 && curpage < 30) {
        curpage = 30 + rng.draw(20);
      }
      newsStories[maxn].page = curpage;
      newsStories[maxn].guardianpage = curguardianpage;
      curpage++;
      curguardianpage++;
    }
  }

  Future<void> handlePublicOpinionImpact(NewsStory ns, int canseethings) async {
    // Check if this function is meant to handle public opinion impact
    // for this type of news story (primarily deals with squad/site actions)
    final okayTypes = <int>[
      NEWSSTORY_SQUAD_SITE,
      NEWSSTORY_SQUAD_ESCAPED,
      NEWSSTORY_SQUAD_FLEDATTACK,
      NEWSSTORY_SQUAD_DEFENDED,
      NEWSSTORY_SQUAD_BROKESIEGE,
      NEWSSTORY_SQUAD_KILLED_SIEGEATTACK,
      NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE,
      NEWSSTORY_SQUAD_KILLED_SITE,
      NEWSSTORY_WANTEDARREST,
      NEWSSTORY_GRAFFITIARREST,
      NEWSSTORY_ATHLETICARREST,
      NEWSSTORY_CCS_SITE,
      NEWSSTORY_CCS_KILLED_SITE,
    ];
    final okayTypeNum = okayTypes.length;
    int moviealign = ALIGN_LIBERAL;
    int movieprotagonist = VIEW_LIBERALCRIMESQUAD;
    int i = 0;
    for (i = 0; i < okayTypeNum; i++) {
      if (okayTypes[i] == ns.type) {
        break;
      }
    }
    if (i == okayTypeNum) {
      return;
    }
    int impact = ns.priority;
    // Magnitude of impact will be affected by which page of the newspaper the story appears on
    if (ns.page == 1) {
      impact *= 5;
    } else if (ns.page == 2) {
      impact *= 3;
    } else if (ns.page == 3) {
      impact *= 2;
    }
    int maxpower = 1;
    if (ns.page == 1) {
      maxpower = 100;
    } else if (ns.page < 5) {
      maxpower = 100 - 10 * ns.page;
    } else if (ns.page < 10) {
      maxpower = 40;
    } else if (ns.page < 20) {
      maxpower = 20;
    } else if (ns.page < 30) {
      maxpower = 10;
    } else if (ns.page < 40) {
      maxpower = 5;
    } else {
      maxpower = 1;
    }
    int storyviolence = 0;
    switch (ns.type) {
      case NEWSSTORY_PRESIDENT_BELIEVED_DEAD:
      case NEWSSTORY_PRESIDENT_FOUND_DEAD:
      case NEWSSTORY_PRESIDENT_ASSASSINATED:
        storyviolence += 25;
      case NEWSSTORY_SQUAD_DEFENDED:
      case NEWSSTORY_SQUAD_BROKESIEGE:
      case NEWSSTORY_PRESIDENT_KIDNAPPED:
      case NEWSSTORY_MASSACRE:
        storyviolence += 10;
      case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
      case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
        storyviolence += 4;
      default:
        break;
    }
    // The original impact formula indexes the story's event list by position.
    // Short stories (especially early CCS actions) have no entry at some of
    // these positions. Treat missing slots as zero instead of reading past it.
    int crimeSlot(int position) => ns.crime.elementAtOrNull(position) ?? 0;
    storyviolence += minInt(crimeSlot(CRIME_ATTACKED_MISTAKE), 1);
    storyviolence += minInt(crimeSlot(CRIME_ATTACKED), 1);
    storyviolence += crimeSlot(CRIME_KILLEDSOMEBODY);
    storyviolence += minInt(crimeSlot(CRIME_ARSON), 1);
    // Twice effectiveness with the Liberal Guardian
    if (ns.positive == 2) {
      impact *= 2;
    }
    // Cap power
    if (impact > maxpower) {
      impact = maxpower;
    }
    impact ~/= 10;
    impact++;
    globalViolenceCounter += minInt(
      storyviolence * maxpower ~/ 25,
      maxpower ~/ 10,
    );
    if (storyviolence > 0) {
      globalViolenceCounter++;
    }
    // Account for squad responsible, rampages, and Liberal Guardian bias
    int impactDirection = ALIGN_LIBERAL;
    if (ns.type == NEWSSTORY_CCS_SITE || ns.type == NEWSSTORY_CCS_KILLED_SITE) {
      impactDirection = ALIGN_CONSERVATIVE;
      if (ns.positive != 0) {
        changePublicOpinion(VIEW_CONSERVATIVECRIMESQUAD, -impact, 0, 100);
      } else {
        changePublicOpinion(VIEW_CONSERVATIVECRIMESQUAD, impact, 0, 100);
      }
    } else {
      if (ns.godeeplong != 0) {
        changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 2 + impact, 1, 100);
        impactDirection = ALIGN_LIBERAL;
        if (ns.positive != 0) {
          changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, impact, 1, 100);
        } else {
          changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, -impact, 1, 100);
        }
      } else {
        changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 2 + impact, 1, 50);
        impactDirection = ALIGN_LIBERAL;
        if (ns.positive != 0) {
          changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, impact, 1, 50);
        } else {
          changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, -impact, 1, 100);
        }
      }
    }
    impact *= impactDirection;
    final squadResponsible = impactDirection;
    // Impact gun control issue
    changePublicOpinion(
      VIEW_GUNCONTROL,
      impact < 0 ? -impact : impact ~/ 10,
      0,
      (impact < 0 ? -impact : impact * 10).toSigned(8),
    );
    if (ns.loc == -1) {
      return;
    }
    // Location-specific issue impact
    final issues = <int>[];
    switch (locations[ns.loc].type) {
      case SITE_LABORATORY_COSMETICS:
        issues.add(VIEW_ANIMALRESEARCH);
        issues.add(VIEW_WOMEN);
      case SITE_LABORATORY_GENETIC:
        issues.add(VIEW_ANIMALRESEARCH);
        issues.add(VIEW_GENETICS);
      case SITE_GOVERNMENT_POLICESTATION:
        issues.add(VIEW_POLICEBEHAVIOR);
        issues.add(VIEW_PRISONS);
        issues.add(VIEW_DRUGS);
      case SITE_GOVERNMENT_FIRESTATION:
        if (laws[LAW_FREESPEECH] == -2) {
          issues.add(VIEW_FREESPEECH);
        }
      case SITE_GOVERNMENT_COURTHOUSE:
        issues.add(VIEW_DEATHPENALTY);
        issues.add(VIEW_JUSTICES);
        issues.add(VIEW_FREESPEECH);
        issues.add(VIEW_GAY);
        issues.add(VIEW_WOMEN);
        issues.add(VIEW_CIVILRIGHTS);
        issues.add(VIEW_SUPERHUMANS);
      case SITE_GOVERNMENT_PRISON:
        issues.add(VIEW_DEATHPENALTY);
        issues.add(VIEW_DRUGS);
        issues.add(VIEW_TORTURE);
        issues.add(VIEW_PRISONS);
      case SITE_GOVERNMENT_ARMYBASE:
        issues.add(VIEW_TORTURE);
        issues.add(VIEW_MILITARY);
        issues.add(VIEW_PATRIOTISM);
      case SITE_GOVERNMENT_WHITE_HOUSE:
        issues.add(VIEW_PATRIOTISM);
        issues.add(VIEW_ELECTIONS);
        issues.add(VIEW_UNITEDNATIONS);
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
        issues.add(VIEW_INTELLIGENCE);
        issues.add(VIEW_TORTURE);
        issues.add(VIEW_PRISONS);
      case SITE_INDUSTRY_SWEATSHOP:
        issues.add(VIEW_SWEATSHOPS);
        issues.add(VIEW_IMMIGRATION);
      case SITE_INDUSTRY_POLLUTER:
        issues.add(VIEW_SWEATSHOPS);
        issues.add(VIEW_POLLUTION);
      case SITE_INDUSTRY_NUCLEAR:
        issues.add(VIEW_NUCLEARPOWER);
      case SITE_CORPORATE_HEADQUARTERS:
        issues.add(VIEW_TAXES);
        issues.add(VIEW_CORPORATECULTURE);
        issues.add(VIEW_WOMEN);
      case SITE_CORPORATE_HOUSE:
        issues.add(VIEW_TAXES);
        issues.add(VIEW_CEOSALARY);
      case SITE_MEDIA_AMRADIO:
        issues.add(VIEW_AMRADIO);
        issues.add(VIEW_FREESPEECH);
        issues.add(VIEW_GAY);
        issues.add(VIEW_WOMEN);
        issues.add(VIEW_CIVILRIGHTS);
      case SITE_MEDIA_CABLENEWS:
        issues.add(VIEW_CABLENEWS);
        issues.add(VIEW_FREESPEECH);
        issues.add(VIEW_GAY);
        issues.add(VIEW_WOMEN);
        issues.add(VIEW_CIVILRIGHTS);
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        issues.add(VIEW_TAXES);
        issues.add(VIEW_CEOSALARY);
        issues.add(VIEW_GUNCONTROL);
      case SITE_RESIDENTIAL_APARTMENT:
        issues.add(VIEW_PATRIOTISM);
        issues.add(VIEW_SEXUALFREEDOM);
      case SITE_RESIDENTIAL_TENEMENT:
        issues.add(VIEW_PATRIOTISM);
        issues.add(VIEW_CIVILRIGHTS);
      case SITE_RESIDENTIAL_SHELTER:
        issues.add(VIEW_CIVILRIGHTS);
      case SITE_BUSINESS_CIGARBAR:
        issues.add(VIEW_TAXES);
        issues.add(VIEW_CEOSALARY);
        issues.add(VIEW_WOMEN);
      case SITE_BUSINESS_BANK:
        issues.add(VIEW_TAXES);
        issues.add(VIEW_CEOSALARY);
        issues.add(VIEW_CORPORATECULTURE);
      case SITE_BUSINESS_VEGANCOOP:
        issues.add(VIEW_FOOD);
      case SITE_BUSINESS_JUICEBAR:
        issues.add(VIEW_FOOD);
        issues.add(VIEW_ATHLETICS);
      case SITE_OUTDOOR_PUBLICPARK:
        issues.add(VIEW_ATHLETICS);
      case SITE_BUSINESS_LATTESTAND:
        issues.add(VIEW_FOOD);
      case SITE_LABORATORY_SUPERHERO:
        issues.add(VIEW_SUPERHUMANS);
        issues.add(VIEW_MILITARY);
        issues.add(VIEW_PATRIOTISM);
        issues.add(VIEW_POLICEBEHAVIOR);
        issues.add(VIEW_UNITEDNATIONS);
      case SITE_RESIDENTIAL_RESERVATION:
        issues.add(VIEW_AMERINDIANS);
        issues.add(VIEW_CIVILRIGHTS);
      case SITE_RESIDENTIAL_MAFIA:
        issues.add(VIEW_DRUGS);
        issues.add(VIEW_ELECTIONS);
      case SITE_RESIDENTIAL_TERRAVITAE:
        issues.add(VIEW_SEXUALFREEDOM);
        issues.add(VIEW_TERRAVITAE);
      case SITE_BUSINESS_CHURCH:
        issues.add(VIEW_GAY);
        issues.add(VIEW_WOMEN);
        issues.add(VIEW_RELIGION);
      case SITE_BUSINESS_TERRAVITAE:
        issues.add(VIEW_FREESPEECH);
        issues.add(VIEW_RELIGION);
        issues.add(VIEW_BIODIVERSITY);
        issues.add(VIEW_TERRAVITAE);
      case SITE_OUTDOOR_PLAZA:
        issues.add(VIEW_SUPERHUMANS);
      case SITE_OUTDOOR_WILDERNESS:
        issues.add(VIEW_CORPORATECULTURE);
        issues.add(VIEW_BIODIVERSITY);
      case SITE_MEDIA_MOVIES:
        issues.add(VIEW_FREESPEECH);
    }
    for (i = 0; i < issues.length; i++) {
      changePublicOpinion(
        issues[i],
        impact,
        squadResponsible,
        (impact * 10).toSigned(8),
      );
    }
    // Movies
    if (ns.positive != 0) {
      moviealign = impactDirection;
    } else {
      moviealign = -impactDirection;
    }
    if (ns.type == NEWSSTORY_SQUAD_DEFENDED ||
        ns.type == NEWSSTORY_SQUAD_SITE ||
        ns.type == NEWSSTORY_CCS_KILLED_SITE) {
      moviealign++;
    } else {
      moviealign--;
    }
    if ((ns.type == NEWSSTORY_SQUAD_ESCAPED ||
            ns.type == NEWSSTORY_SQUAD_SITE) &&
        ns.positive != 0) {
      movieprotagonist = VIEW_LIBERALCRIMESQUADPOS;
    } else if (ns.type == NEWSSTORY_CCS_SITE ||
        ns.type == NEWSSTORY_CCS_KILLED_SITE) {
      movieprotagonist = VIEW_CONSERVATIVECRIMESQUAD;
    } else {
      movieprotagonist = VIEW_LIBERALCRIMESQUAD;
    }
    for (i = 0; i < issues.length; i++) {
      await checkMovieInspiration(
        impact.abs() * 2,
        await movieGenreByLocationType(locations[ns.loc].type),
        movieprotagonist,
        issues[i],
        moviealign,
        INSPIRATION_NEWS,
        -1,
        canseethings,
      );
    }
  }

  void setPriority(NewsStory ns) {
    // Priority is set differently based on the type of the news story
    switch (ns.type) {
      case NEWSSTORY_MAJOREVENT:
      case NEWSSTORY_CIVILWAR_BATTLE:
        ns.priority = 30000;
      case NEWSSTORY_CIVILWAR_STARTED:
      case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
        ns.priority = 60000;
        continue fallThrough0To2;
      fallThrough0To2:
      case NEWSSTORY_SQUAD_SITE:
      case NEWSSTORY_SQUAD_ESCAPED:
      case NEWSSTORY_SQUAD_FLEDATTACK:
      case NEWSSTORY_SQUAD_DEFENDED:
      case NEWSSTORY_SQUAD_BROKESIEGE:
      case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
      case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
      case NEWSSTORY_SQUAD_KILLED_SITE:
      case NEWSSTORY_CARTHEFT:
      case NEWSSTORY_NUDITYARREST:
      case NEWSSTORY_WANTEDARREST:
      case NEWSSTORY_DRUGARREST:
      case NEWSSTORY_GRAFFITIARREST:
      case NEWSSTORY_BURIALARREST:
      case NEWSSTORY_ATHLETICARREST:
      case NEWSSTORY_JOGGERSFINDDEATH:
        {
          ns.priority = 0;
          final crime = List<int>.filled(32, 0);
          clearValues(crime);
          // Record all the crimes in this story
          for (int c = 0; c < ns.crime.length; c++) {
            crime[ns.crime[c]]++;
          }
          // Cap publicity for more than ten repeats of an action of some type
          if (crime[CRIME_STOLEGROUND] > 10) {
            crime[CRIME_STOLEGROUND] = 10;
          }
          if (crime[CRIME_BROKEDOWNDOOR] > 10) {
            crime[CRIME_BROKEDOWNDOOR] = 10;
          }
          if (crime[CRIME_ATTACKED_MISTAKE] > 10) {
            crime[CRIME_ATTACKED_MISTAKE] = 10;
          }
          if (crime[CRIME_ATTACKED] > 10) {
            crime[CRIME_ATTACKED] = 10;
          }
          if (crime[CRIME_BREAK_SWEATSHOP] > 10) {
            crime[CRIME_BREAK_SWEATSHOP] = 10;
          }
          if (crime[CRIME_BREAK_FACTORY] > 10) {
            crime[CRIME_BREAK_FACTORY] = 10;
          }
          if (crime[CRIME_FREE_RABBITS] > 10) {
            crime[CRIME_FREE_RABBITS] = 10;
          }
          if (crime[CRIME_FREE_BEASTS] > 10) {
            crime[CRIME_FREE_BEASTS] = 10;
          }
          if (crime[CRIME_TAGGING] > 10) {
            crime[CRIME_TAGGING] = 10;
          }
          // Unique site crimes
          ns.priority += crime[CRIME_BANKVAULTROBBERY] * 100;
          ns.priority += crime[CRIME_BANKSTICKUP] * 100;
          ns.priority += crime[CRIME_SHUTDOWNREACTOR] * 100;
          ns.priority += crime[CRIME_HACK_INTEL] * 100;
          ns.priority += crime[CRIME_ARMORY] * 100;
          ns.priority += crime[CRIME_HOUSE_PHOTOS] * 100;
          ns.priority += crime[CRIME_CORP_FILES] * 100;
          ns.priority += crime[CRIME_PRISON_RELEASE] * 50;
          ns.priority += crime[CRIME_JURYTAMPERING] * 30;
          ns.priority += crime[CRIME_POLICE_LOCKUP] * 30;
          ns.priority += crime[CRIME_COURTHOUSE_LOCKUP] * 30;
          ns.priority += crime[CRIME_BANKTELLERROBBERY] * 30;
          // Terra Vitae site crimes
          ns.priority += crime[CRIME_CHURCH_FILES] * 50;
          ns.priority += crime[CRIME_DISRUPT_WEDDING] * 25;
          ns.priority += crime[CRIME_MAFIA_PHOTOS] * 25;
          ns.priority += crime[CRIME_SAVE_TREES] * 50;
          // Common site crimes
          ns.priority += crime[CRIME_KILLEDSOMEBODY] * 30;
          ns.priority += crime[CRIME_FREE_BEASTS] * 12;
          ns.priority += crime[CRIME_BREAK_SWEATSHOP] * 8;
          ns.priority += crime[CRIME_BREAK_FACTORY] * 8;
          ns.priority += crime[CRIME_FREE_RABBITS] * 8;
          ns.priority += crime[CRIME_ATTACKED_MISTAKE] * 7;
          ns.priority += crime[CRIME_ATTACKED] * 4;
          ns.priority += crime[CRIME_TAGGING] * 2;
          ns.priority += crime[CRIME_VANDALISM] * 2;
          // Set story's political and violence levels for determining whether
          // a story becomes positive or negative
          if (ns.claimed != 0) {
            ns.politicsLevel = 5;
          } else {
            ns.politicsLevel = 0;
          }
          ns.politicsLevel += crime[CRIME_SHUTDOWNREACTOR] * 100;
          ns.politicsLevel += crime[CRIME_HACK_INTEL] * 100;
          ns.politicsLevel += crime[CRIME_HOUSE_PHOTOS] * 100;
          ns.politicsLevel += crime[CRIME_CORP_FILES] * 100;
          ns.politicsLevel += crime[CRIME_PRISON_RELEASE] * 50;
          ns.politicsLevel += crime[CRIME_POLICE_LOCKUP] * 30;
          ns.politicsLevel += crime[CRIME_COURTHOUSE_LOCKUP] * 30;
          ns.politicsLevel += crime[CRIME_FREE_BEASTS] * 10;
          ns.politicsLevel += crime[CRIME_BREAK_SWEATSHOP] * 10;
          ns.politicsLevel += crime[CRIME_BREAK_FACTORY] * 10;
          ns.politicsLevel += crime[CRIME_FREE_RABBITS] * 10;
          ns.politicsLevel += crime[CRIME_VANDALISM] * 5;
          ns.politicsLevel += crime[CRIME_TAGGING] * 3;
          ns.violenceLevel = 0;
          ns.violenceLevel += crime[CRIME_ARMORY] * 100;
          ns.violenceLevel += crime[CRIME_KILLEDSOMEBODY] * 20;
          ns.violenceLevel += crime[CRIME_ATTACKED_MISTAKE] * 12;
          ns.violenceLevel += crime[CRIME_ATTACKED] * 4;
          // Add additional priority based on the type of news story
          // and how high profile the LCS is
          switch (ns.type) {
            case NEWSSTORY_SQUAD_ESCAPED:
              ns.priority += 10 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            case NEWSSTORY_SQUAD_FLEDATTACK:
              ns.priority += 15 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            case NEWSSTORY_SQUAD_DEFENDED:
              ns.priority += 30 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            case NEWSSTORY_SQUAD_BROKESIEGE:
              ns.priority += 45 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
              ns.priority += 10 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
              ns.priority += 15 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            case NEWSSTORY_SQUAD_KILLED_SITE:
              ns.priority += 10 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
            default:
              // Suppress actions at CCS safehouses
              if (ns.loc != -1 && locations[ns.loc].renting == RENTING_CCS) {
                ns.priority = 0;
              }
          }
          // Double profile if the squad moved out in full battle colors
          if (ns.claimed == 2) {
            ns.priority *= 2;
          }
          // Modify notability by location
          if (ns.loc != -1) {
            switch (locations[ns.loc].type) {
              case SITE_BUSINESS_CRACKHOUSE:
              case SITE_EVIL_SUPERVILLAIN:
                if (ns.type == NEWSSTORY_SQUAD_KILLED_SITE ||
                    ns.type == NEWSSTORY_SQUAD_SITE) {
                  ns.priority = 0;
                  break;
                }
                continue fallThrough2To1;
              fallThrough2To1:
              case SITE_RESIDENTIAL_TENEMENT:
                ns.priority ~/= 8;
              case SITE_INDUSTRY_NUCLEAR:
              case SITE_GOVERNMENT_POLICESTATION:
              case SITE_GOVERNMENT_COURTHOUSE:
              case SITE_GOVERNMENT_PRISON:
              case SITE_GOVERNMENT_INTELLIGENCEHQ:
              case SITE_GOVERNMENT_ARMYBASE:
              case SITE_GOVERNMENT_FIRESTATION:
              case SITE_CORPORATE_HEADQUARTERS:
              case SITE_CORPORATE_HOUSE:
              case SITE_MEDIA_AMRADIO:
              case SITE_MEDIA_CABLENEWS:
              case SITE_BUSINESS_BANK:
              case SITE_GOVERNMENT_WHITE_HOUSE:
              case SITE_MEDIA_MOVIES:
                ns.priority *= 2;
              case SITE_RESIDENTIAL_SHELTER:
              case SITE_INDUSTRY_WAREHOUSE:
              case SITE_RESIDENTIAL_BOMBSHELTER:
              case SITE_DOWNTOWN:
              case SITE_COMMERCIAL:
              case SITE_UDISTRICT:
              case SITE_OUTOFTOWN:
              case SITE_INDUSTRIAL:
              case SITE_RESIDENTIAL_APARTMENT:
              case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
              case SITE_LABORATORY_COSMETICS:
              case SITE_LABORATORY_GENETIC:
              case SITE_HOSPITAL_CLINIC:
              case SITE_HOSPITAL_UNIVERSITY:
              case SITE_INDUSTRY_SWEATSHOP:
              case SITE_INDUSTRY_POLLUTER:
              case SITE_BUSINESS_PAWNSHOP:
              case SITE_BUSINESS_JUICEBAR:
              case SITE_BUSINESS_CIGARBAR:
              case SITE_BUSINESS_LATTESTAND:
              case SITE_BUSINESS_VEGANCOOP:
              case SITE_BUSINESS_INTERNETCAFE:
              case SITE_BUSINESS_DEPTSTORE:
              case SITE_BUSINESS_HALLOWEEN:
              case SITE_BUSINESS_BARANDGRILL:
              case SITE_BUSINESS_ARMSDEALER:
              case SITE_BUSINESS_CARDEALERSHIP:
              case SITE_OUTDOOR_PUBLICPARK:
              case SITE_OUTDOOR_BUNKER:
              default:
                break;
            }
          }
          // Cap news priority, in part so it can't displace major news stories
          if (ns.priority > 20000) {
            ns.priority = 20000;
          }
          break;
        }
      case NEWSSTORY_KIDNAPREPORT:
        // Kidnappings are higher priority if they're an archconservative or otherwise prominent
        ns.priority = 20;
        if (ns.cr!.type == CREATURE_CORPORATE_CEO ||
            ns.cr!.type == CREATURE_RADIOPERSONALITY ||
            ns.cr!.type == CREATURE_NEWSANCHOR ||
            ns.cr!.type == CREATURE_SCIENTIST_EMINENT ||
            ns.cr!.type == CREATURE_POLITICIAN ||
            ns.cr!.type == CREATURE_TERRAVITAE_LEADER ||
            ns.cr!.type == CREATURE_JUDGE_CONSERVATIVE) {
          ns.priority = 40;
        }
      case NEWSSTORY_MASSACRE:
        ns.priority = 10 + ns.crime[1] * 5;
      case NEWSSTORY_CCS_SITE:
      case NEWSSTORY_CCS_KILLED_SITE:
        // random site crimes to the story and increases the
        // priority accordingly
        ns.crime.add(CRIME_BROKEDOWNDOOR);
        ns.priority = 1;
        ns.politicsLevel += 20;
        if (ns.positive == 0) {
          ns.crime.add(CRIME_ATTACKED_MISTAKE);
          ns.priority += 7;
          ns.violenceLevel += 12;
        }
        ns.crime.add(CRIME_ATTACKED);
        ns.priority += 4 * (rng.draw(10) + 1);
        ns.violenceLevel += rng.draw(10) * 4;
        if (rng.draw(endGameState + 1) != 0) {
          ns.crime.add(CRIME_KILLEDSOMEBODY);
          ns.priority += rng.draw(10) * 30;
          ns.violenceLevel += rng.draw(10) * 20;
        }
        if (rng.draw(endGameState + 1) != 0) {
          ns.crime.add(CRIME_STOLEGROUND);
          ns.priority += rng.draw(10);
        }
        if (rng.draw(endGameState + 4) == 0) {
          ns.crime.add(CRIME_BREAK_FACTORY);
          ns.priority += rng.draw(10) * 2;
          ns.politicsLevel += rng.draw(10) * 10;
        }
        if (rng.draw(2) != 0) {
          ns.crime.add(CRIME_CARCHASE);
        }
      case NEWSSTORY_CCS_DEFENDED:
      case NEWSSTORY_CCS_KILLED_SIEGEATTACK:
        ns.priority = 40 + attitude[VIEW_LIBERALCRIMESQUAD] ~/ 3;
      case NEWSSTORY_TV_LEADER_KILLED:
        ns.priority = 100 + attitude[VIEW_TERRAVITAE];
    }
  }

  Future<void> displayStory(
    NewsStory ns,
    bool liberalguardian,
    int header,
  ) async {
    music.play(MUSIC_NEWSPAPER);
    final it2 = Value<int>(0);
    erase();
    preparePage(ns, liberalguardian);
    final story = FixedText(5000);
    final storyxS = List<int>.filled(25, 0);
    final storyxE = List<int>.filled(25, 0);
    for (it2.value = 0; it2.value < 25; it2.value++) {
      storyxS[it2.value] = 1;
    }
    for (it2.value = 0; it2.value < 25; it2.value++) {
      storyxE[it2.value] = 78;
    }
    displayAds(ns, liberalguardian, storyxS, storyxE, it2);
    int moviechance = 0;
    int moviegenre = -1;
    int movieprotagonist = -1;
    int moviesetting = -1;
    int moviealign = 0;
    int cleararmies = 0;
    String city = '';
    if (multipleCityMode && ns.loc != -1) {
      final Location? nsSite = findSiteInCity(locations[ns.loc].city, -1);
      switch (nsSite!.type) {
        case SITE_CITY_MOBILE:
          city = "Mobile, AL";
        case SITE_CITY_ANCHORAGE:
          city = "Anchorage, AK";
        case SITE_CITY_LITTLE_ROCK:
          city = "Little Rock, AR";
        case SITE_CITY_PHOENIX:
          city = "Phoenix, AZ";
        case SITE_CITY_LOS_ANGELES:
          city = "Los Angeles, CA";
        case SITE_CITY_DENVER:
          city = "Denver, CO";
        case SITE_CITY_NEW_HAVEN:
          city = "New Haven, CT";
        case SITE_CITY_WILMINGTON:
          city = "Wilmington, DE";
        case SITE_CITY_MIAMI:
          city = "Maimi, FL";
        case SITE_CITY_ATLANTA:
          city = "Atlanta, GA";
        case SITE_CITY_HONOLULU:
          city = "Honolulu, HI";
        case SITE_CITY_BOISE:
          city = "Boise, ID";
        case SITE_CITY_CHICAGO:
          city = "Chicago, IL";
        case SITE_CITY_INDIANAPOLIS:
          city = "Indianapolis, IN";
        case SITE_CITY_DES_MOINES:
          city = "Des Moines, IA";
        case SITE_CITY_WICHITA:
          city = "Witchita, KS";
        case SITE_CITY_LOUISVILLE:
          city = "Kentucky, KY";
        case SITE_CITY_NEW_ORLEANS:
          city = "New Orleans, LA";
        case SITE_CITY_AUGUSTA:
          city = "Augusta, ME";
        case SITE_CITY_BALTIMORE:
          city = "Baltimore, MD";
        case SITE_CITY_BOSTON:
          city = "Boston, MA";
        case SITE_CITY_SAINT_LOUIS:
          city = "Saint Louis, MO";
        case SITE_CITY_DETROIT:
          city = "Detroit, MI";
        case SITE_CITY_MINNEAPOLIS:
          city = "Minneapolis, MN";
        case SITE_CITY_JACKSON:
          city = "Jackson, MS";
        case SITE_CITY_HELENA:
          city = "Helena, MT";
        case SITE_CITY_LINCOLN:
          city = "Lincoln, NE";
        case SITE_CITY_LAS_VEGAS:
          city = "Las Vegas, NV";
        case SITE_CITY_CONCORD:
          city = "Concord, NH";
        case SITE_CITY_ALBUQUERQUE:
          city = "Albuquerque, NM";
        case SITE_CITY_NEW_YORK:
          city = "New York City, NY";
        case SITE_CITY_CHARLOTTE:
          city = "Charlotte, NC";
        case SITE_CITY_BISMARCK:
          city = "Bismarck, ND";
        case SITE_CITY_CINCINNATI:
          city = "Cincinnati, OH";
        case SITE_CITY_OKLAHOMA:
          city = "Oklahoma City, OK";
        case SITE_CITY_PORTLAND:
          city = "Portland, OR";
        case SITE_CITY_PHILADELPHIA:
          city = "Philadelphia, PA";
        case SITE_CITY_PROVIDENCE:
          city = "Providence, RI";
        case SITE_CITY_CHARLESTON:
          city = "Charleston, SC";
        case SITE_CITY_SIOUX_FALLS:
          city = "Sioux Falls, SD";
        case SITE_CITY_MEMPHIS:
          city = "Memphis, TN";
        case SITE_CITY_HOUSTON:
          city = "Houston, TX";
        case SITE_CITY_SALT_LAKE:
          city = "Salt Lake City, UT";
        case SITE_CITY_BURLINGTON:
          city = "Burlington, VT";
        case SITE_CITY_SEATTLE:
          city = "Seattle, WA";
        case SITE_CITY_MORGANTOWN:
          city = "Morgantown, WV";
        case SITE_CITY_MILWAUKEE:
          city = "Milwaukee, WI";
        case SITE_CITY_CASPER:
          city = "Casper, WY";
        case SITE_CITY_PAGO_PAGO:
          city = "Pago Pago, AS";
        case SITE_CITY_DEDEDO:
          city = "Dededo, GU";
        case SITE_CITY_SAIPAN:
          city = "Saipan, MP";
        case SITE_CITY_SAN_JUAN:
          city = "San Juan, PR";
        case SITE_CITY_CHARLOTTE_AMALIE:
          city = "Charlotte Amalie, VI";
        case SITE_CITY_WASHINGTON_DC:
          city = "Washington, DC";
        case SITE_CITY_NOCITY:
          city = "Rural America";
        default:
          city = localCityName.toString();
      }
    } else {
      city = localCityName.toString();
    }
    switch (ns.type) {
      case NEWSSTORY_MAJOREVENT:
        await displayMajorEventStory(ns, story, storyxS, storyxE);
      case NEWSSTORY_CCS_NOBACKERS:
      case NEWSSTORY_CCS_DEFEATED:
      case NEWSSTORY_SQUAD_SITE:
      case NEWSSTORY_SQUAD_ESCAPED:
      case NEWSSTORY_SQUAD_FLEDATTACK:
      case NEWSSTORY_SQUAD_DEFENDED:
      case NEWSSTORY_SQUAD_BROKESIEGE:
      case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
      case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
      case NEWSSTORY_SQUAD_KILLED_SITE:
      case NEWSSTORY_CCS_SITE:
      case NEWSSTORY_CCS_KILLED_SITE:
      case NEWSSTORY_CARTHEFT:
      case NEWSSTORY_NUDITYARREST:
      case NEWSSTORY_WANTEDARREST:
      case NEWSSTORY_DRUGARREST:
      case NEWSSTORY_GRAFFITIARREST:
      case NEWSSTORY_BURIALARREST:
      case NEWSSTORY_ATHLETICARREST:
      case NEWSSTORY_JOGGERSFINDDEATH:
      case NEWSSTORY_CIVILWAR_STARTED:
      case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
      case NEWSSTORY_CIVILWAR_CITYCAPTURED:
      case NEWSSTORY_CIVILWAR_BATTLE:
        {
          final y = Value<int>(2);
          if (!liberalguardian && ns.page == 1 ||
              liberalguardian && ns.guardianpage == 1) {
            y.value = 21;
            displayStoryHeader(ns, liberalguardian, y, header);
          }
          story.setText(city);
          story.append(" - ");
          switch (ns.type) {
            case NEWSSTORY_CCS_NOBACKERS:
              story.append(
                "The FBI investigation into the Conservative Crime Squad's government connections has led to the arrest of more than ",
              );
              story.append(
                "a dozen elected officials and revealed extensive corruption in law enforcement.",
              );
              story.append("&r");
              story.append(
                "  \"The uphevals in the police force, and arrest of corrupt officials, are only the beginning,\" FBI Chief ",
              );
              story.append(
                "Roberta T. Malton said during a news conference.  \"A major focus ",
              );
              story.append(
                "of our efforts will be on the complete destruction of the Conservative Crime Squad. Within six months, we'll have their ",
              );
              story.append(
                "entire leadership, dead or alive. I personally guarantee it.\"",
              );
              story.append("&r");
              moviechance = 100;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_ELECTIONS;
              moviealign = ALIGN_LIBERAL;
            case NEWSSTORY_CCS_DEFEATED:
              story.append("An elite FBI force conducted simultaneous ");
              story.append(
                "raids on several suspected Conservative Crime Squad safehouses in the early hours. Despite resistance from ",
              );
              story.append(
                "CCS terrorists armed with automatic weapons and body armor, no FBI agents were killed in the raids, and all ",
              );
              story.append(
                "three raids were successful. Seventeen suspects were killed in the fighting, and twenty-three are ",
              );
              story.append("now in custody.");
              story.append("&r");
              story.append(
                "  The Conservative Crime Squad fell on hard times when the alternative newspaper Liberal Guardian published ",
              );
              story.append(
                "1147 pages of documents showing extensive government support for the group. The ensuing scandal ",
              );
              story.append(
                "led to the arrest of twenty-five members of Congress, as well as several leadership figures in the ",
              );
              story.append("Conservative Party's National Committee.");
              story.append("&r");
              story.append(
                "  \"I want parents to rest easy tonight,\" FBI Chief ",
              );
              story.append(
                "Roberta T. Malton said during a news conference to announce the raids.  \"You don't need the Liberal Crime Squad ",
              );
              story.append("to protect you. The Government can handle it.\"");
              story.append("&r");
              moviechance = 100;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUADPOS;
              moviealign = ALIGN_MODERATE;
            case NEWSSTORY_WANTEDARREST:
            case NEWSSTORY_GRAFFITIARREST:
              {
                final crime = List<int>.filled(32, 0);
                clearValues(crime);
                for (int c = 0; c < ns.crime.length; c++) {
                  crime[ns.crime[c]]++;
                }
                if (crime[CRIME_KILLEDSOMEBODY] > 1) {
                  if (crime[CRIME_KILLEDSOMEBODY] == 2) {
                    story.append("Two");
                  } else {
                    story.append("Several");
                  }
                  story.append(" police officers were");
                } else {
                  story.append("A police officer was");
                }
                story.append(" killed in the line of duty yesterday, ");
                story.append(
                  "according to a spokesperson from the police department.",
                );
                story.append("&r");
                story.append(
                  "  A suspect, identified only as a member of the ",
                );
                story.append(
                  "radical political group known as the Liberal Crime Squad, is believed to have killed ",
                );
                if (crime[CRIME_KILLEDSOMEBODY] > 1) {
                  story.append(crime[CRIME_KILLEDSOMEBODY]);
                  story.append(" officers ");
                } else {
                  story.append("the police officer ");
                }
                story.append(
                  " while they were attempting to perform an arrest.  ",
                );
                story.append(
                  "The names of the officers have not been released pending notification of their families.",
                );
                story.append("&r");
                moviechance = crime[CRIME_KILLEDSOMEBODY] * 5;
                moviegenre = GENRE_MYSTERY;
                movieprotagonist = VIEW_POLICEBEHAVIOR;
                moviesetting = VIEW_LIBERALCRIMESQUAD;
                moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) ~/ 25;
                break;
              }
            case NEWSSTORY_NUDITYARREST:
            case NEWSSTORY_CARTHEFT:
            case NEWSSTORY_DRUGARREST:
            case NEWSSTORY_BURIALARREST:
            case NEWSSTORY_ATHLETICARREST:
              {
                final crime = List<int>.filled(32, 0);
                clearValues(crime);
                for (int c = 0; c < ns.crime.length; c++) {
                  crime[ns.crime[c]]++;
                }
                story.append(
                  "A routine arrest went horribly wrong yesterday, ",
                );
                story.append(
                  "according to a spokesperson from the police department.",
                );
                story.append("&r");
                story.append("  A suspect, whose identity is unclear, ");
                story.append("killed ");
                if (crime[CRIME_KILLEDSOMEBODY] > 1) {
                  story.append(crime[CRIME_KILLEDSOMEBODY]);
                  story.append(" police officers that were");
                } else {
                  story.append("a police officer that was");
                }
                story.append(" attempting to perform an arrest.  ");
                if (ns.type == NEWSSTORY_NUDITYARREST) {
                  story.append(
                    "The incident apparently occurred as a response to a public nudity complaint.  ",
                  );
                } else if (ns.type == NEWSSTORY_DRUGARREST) {
                  story.append(
                    "The suspect was allegedly selling \"pot brownies\".  ",
                  );
                } else if (ns.type == NEWSSTORY_BURIALARREST) {
                  story.append(
                    "A passerby allegedly called the authorities after seeing the suspect dragging what ",
                  );
                  story.append(
                    "appeared to be a corpse through an empty lot.  ",
                  );
                } else if (ns.type == NEWSSTORY_CARTHEFT) {
                  story.append(
                    "A passerby had allegedly spotted the suspect committing a car theft.  ",
                  );
                } else {
                  story.append(
                    "The suspect was allegedly committing sexual athletic indecency. ",
                  );
                }
                if (crime[CRIME_KILLEDSOMEBODY] > 1) {
                  story.append(
                    "The names of the officers have not been released pending notification of their families.",
                  );
                } else {
                  story.append(
                    "The name of the officer has not been released pending notification of the officer's family.",
                  );
                }
                story.append("&r");
                moviechance = crime[CRIME_KILLEDSOMEBODY] * 5;
                moviegenre = GENRE_MYSTERY;
                movieprotagonist = VIEW_POLICEBEHAVIOR;
                moviesetting = VIEW_LIBERALCRIMESQUAD;
                moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) ~/ 25;
                break;
              }
            case NEWSSTORY_JOGGERSFINDDEATH:
              {
                final crime = List<int>.filled(32, 0);
                clearValues(crime);
                for (int c = 0; c < ns.crime.length; c++) {
                  crime[ns.crime[c]]++;
                }
                story.append(
                  "A violent struggle between a street gang and local, ",
                );
                story.append(
                  "joggers erupted yesterday, according to a spokesperson ",
                );
                story.append("from the police department. ");
                if (lcsCherryBusted != 0) {
                  story.append(
                    "\"We believe that the athletes may have been members of the Liberal Crime Squad,\" ",
                  );
                } else {
                  story.append(
                    "\"The identities of the athletes and unclear, and they did not stick around,\" ",
                  );
                }
                story.append("said the police chief.");
                moviechance = crime[CRIME_KILLEDSOMEBODY] * 5;
                moviegenre = GENRE_NOIR;
                movieprotagonist = VIEW_ATHLETICS;
                moviesetting = -1;
                moviealign = ALIGN_LIBERAL + lcsCherryBusted;
                break;
              }
            case NEWSSTORY_SQUAD_ESCAPED:
              story.append("Members of the Liberal Crime Squad ");
              story.append("escaped from a police siege yesterday, according ");
              if (!liberalguardian) {
                story.append("to a spokesperson from the police department.");
              } else {
                story.append("to a Liberal Crime Squad spokesperson.");
              }
              story.append("&r");
              moviechance = 10;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) ~/ 25;
            case NEWSSTORY_SQUAD_FLEDATTACK:
              story.append("Members of the Liberal Crime Squad ");
              story.append(
                "escaped from police officers during a raid yesterday, according ",
              );
              if (!liberalguardian) {
                story.append("to a spokesperson from the police department.");
              } else {
                story.append("to a Liberal Crime Squad spokesperson.");
              }
              story.append("&r");
              moviechance = 10;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) ~/ 25;
            case NEWSSTORY_SQUAD_DEFENDED:
              story.append("Members of the Liberal Crime Squad ");
              story.append("fought off a police raid yesterday, according ");
              if (!liberalguardian) {
                story.append("to a spokesperson from the police department.");
              } else {
                story.append("to a Liberal Crime Squad spokesperson.");
              }
              story.append("&r");
              moviechance = 25;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 30) ~/ 25;
            case NEWSSTORY_SQUAD_BROKESIEGE:
              story.append("Members of the Liberal Crime Squad ");
              story.append(
                "violently broke a police siege yesterday, according ",
              );
              if (!liberalguardian) {
                story.append("to a spokesperson from the police department.");
              } else {
                story.append("to a Liberal Crime Squad spokesperson.");
              }
              story.append("&r");
              moviechance = 25;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 50) ~/ 25;
            case NEWSSTORY_SQUAD_KILLED_SIEGEATTACK:
              story.append("Members of the Liberal Crime Squad were ");
              if (!liberalguardian) {
                story.append(
                  "slain during a police raid yesterday, according ",
                );
                story.append("to a spokesperson from the police department.");
              } else {
                story.append(
                  "murdered during a police raid yesterday, according ",
                );
                story.append("to a Liberal Crime Squad spokesperson.");
              }
              story.append("&r");
              moviechance = 15;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 70) ~/ 25;
            case NEWSSTORY_SQUAD_KILLED_SIEGEESCAPE:
              story.append("Members of the Liberal Crime Squad were ");
              if (!liberalguardian) {
                story.append(
                  "slain trying to escape from a police siege yesterday, according ",
                );
                story.append("to a spokesperson from the police department.");
              } else {
                story.append(
                  "murdered trying to escape from a police siege yesterday, according ",
                );
                story.append("to a Liberal Crime Squad spokesperson.");
              }
              story.append("&r");
              moviechance = 10;
              moviegenre = GENRE_ACTION;
              movieprotagonist = VIEW_POLICEBEHAVIOR;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = (attitude[VIEW_LIBERALCRIMESQUADPOS] - 70) ~/ 25;
            case NEWSSTORY_CIVILWAR_STARTED:
              story.append("President ");
              story.append(execName[0].toString());
              story.append(
                " has declared a state of super-emergency, officially recognizing that the United States is now fighting a civil war. At this time, no fewer than ",
              );
              story.append(revolutionaryArmies.length.toString());
              story.append(
                " factions are currently recognized. Among them are the ",
              );
              for (
                int a = 0;
                a.toUnsigned(32) < revolutionaryArmies.length;
                a++
              ) {
                story.append(revolutionaryArmies[a].name.toString());
                if (a.toUnsigned(32) < revolutionaryArmies.length - 2) {
                  story.append(", ");
                } else if (a.toUnsigned(32) < revolutionaryArmies.length - 1) {
                  story.append(", and ");
                } else {
                  story.append(".");
                }
              }
            case NEWSSTORY_CIVILWAR_BATTLE:
              story.append(ns.attackerArmyName.toString());
              switch (ns.positive) {
                case -2:
                  story.append(
                    " has suffered a decisive defeat at the hands of ",
                  );
                case -1:
                  story.append(" has lost a minor battle against ");
                case 0:
                  story.append(" has reached a bloody stalemate with ");
                case 1:
                  story.append(" has made minor gains against ");
                case 2:
                  story.append(" has won a decisive victory over ");
              }
              story.append(ns.defenderArmyName.toString());
              story.append(". According to sources, ");
              if (ns.politicsLevel != 0) {
                story.setText(formatText("%s%d", [story, ns.violenceLevel]));
                story.append("% of America's land has changed hands.");
              } else {
                story.append(
                  "no territory changed hands, but casualties are significant.",
                );
              }
            case NEWSSTORY_CIVILWAR_CITYCAPTURED:
              story.append("In days of brutal fighting, ");
              story.append(ns.attackerArmyName.toString());
              story.append(" has captured the city of ");
              story.append(locations[ns.loc].name.toString());
              story.append(" from ");
              story.append(ns.defenderArmyName.toString());
              story.append(". According to sources, ");
              story.append(ns.attackerArmyName.toString());
              story.append(
                " has already begun repurposing law enforcement and local military facilities to suit its needs, while terrorist actions and mop-up remain in the background.",
              );
            case NEWSSTORY_CIVILWAR_ARMYVANQUISHED:
              story.append(ns.defenderArmyName.toString());
              story.append(
                " has been completely destroyed and its leadership executed by ",
              );
              story.append(ns.attackerArmyName.toString());
              story.append(
                ". Any hope its supporters had for their cause is lost. Many have now gone into hiding, fearing the imminent final solution.",
              );
              cleararmies = 1;
            default:
              {
                bool ccs = false;
                if (ns.type == NEWSSTORY_CCS_KILLED_SITE ||
                    ns.type == NEWSSTORY_CCS_SITE) {
                  ccs = true;
                }
                squadstoryTextOpening(ns, liberalguardian, ccs, story);
                final crime = List<int>.filled(32, 0);
                clearValues(crime);
                int typesum = 0;
                for (int c = 0; c < ns.crime.length; c++) {
                  // Count crimes of each type
                  crime[ns.crime[c]]++;
                  // others should be recorded in the body
                  if (ns.crime[c] == CRIME_HOUSE_PHOTOS) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_CORP_FILES) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_SHUTDOWNREACTOR) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_BANKVAULTROBBERY) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_BANKSTICKUP) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_POLICE_LOCKUP) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_COURTHOUSE_LOCKUP) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_PRISON_RELEASE) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_JURYTAMPERING) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_HACK_INTEL) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_ARMORY) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_HOUSE_PHOTOS) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_CORP_FILES) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_CARCHASE) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_CARCRASH) {
                    continue;
                  }
                  if (ns.crime[c] == CRIME_FOOTCHASE) {
                    continue;
                  }
                  if (crime[ns.crime[c]] == 1) {
                    typesum++;
                  }
                }
                if (crime[CRIME_SHUTDOWNREACTOR] != 0) {
                  if (laws[LAW_NUCLEARPOWER] == 2) {
                    if (!liberalguardian) {
                      story.append(
                        "  According to sources that were at the scene, ",
                      );
                      story.append(
                        "the Liberal Crime Squad contaminated the state's water supply",
                      );
                      story.append(
                        "yesterday by tampering with equipment on the site.",
                      );
                      story.append("&r");
                    } else {
                      story.append(
                        "  The Liberal Crime Squad tampered with the state's water supply yesterday, ",
                      );
                      story.append(
                        "demonstrating the extreme dangers of Nuclear Waste. ",
                      );
                      story.append("&r");
                    }
                  } else {
                    if (!liberalguardian) {
                      story.append(
                        "  According to sources that were at the scene, ",
                      );
                      story.append(
                        "the Liberal Crime Squad nearly caused a catastrophic meltdown of the nuclear ",
                      );
                      story.append("reactor.");
                      story.append("&r");
                    } else {
                      story.append(
                        "  The Liberal Crime Squad brought the reactor to the verge of a nuclear meltdown, ",
                      );
                      story.append(
                        "demonstrating the extreme vulnerability and danger of Nuclear Power Plants. ",
                      );
                      story.append("&r");
                    }
                  }
                }
                if (crime[CRIME_POLICE_LOCKUP] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to sources that were at the scene, ",
                    );
                    story.append(
                      "the Liberal Crime Squad allegedly freed or attempted to free prisoners from the police lockup.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad attempted to rescue innocent people from the police lockup, ",
                    );
                    story.append(
                      "saving them from torture and brutality at the hands of Conservative police interrogators.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_BANKVAULTROBBERY] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to sources that were at the scene, ",
                    );
                    story.append(
                      "the Liberal Crime Squad opened the bank vault, which held more than \$100,000 at the time.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad opened the bank vault, ",
                    );
                    story.append(
                      "showing the triumph of Liberal ideals over Conservative economics.",
                    );
                    story.append("&r");
                  }
                } else if (crime[CRIME_BANKSTICKUP] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to sources that were at the scene, ",
                    );
                    story.append(
                      "the Liberal Crime Squad threatened innocent bystanders in order to rob the bank vault.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad demanded access to the bank vault, ",
                    );
                    story.append(
                      "hoping to acquire the resources to overcome evil.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_COURTHOUSE_LOCKUP] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to sources that were at the scene, ",
                    );
                    story.append(
                      "the Liberal Crime Squad allegedly freed or attempted to free prisoners from the courthouse lockup.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad attempted to rescue innocent people from the courthouse lockup, ",
                    );
                    story.append(
                      "saving them from the highly corrupt Conservative justice system.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_PRISON_RELEASE] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to sources that were at the scene, ",
                    );
                    story.append(
                      "the Liberal Crime Squad allegedly freed prisoners while in the facility.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad attempted to rescue innocent people from the abusive Conservative conditions ",
                    );
                    story.append("at the prison.");
                    story.append("&r");
                  }
                }
                if (crime[CRIME_JURYTAMPERING] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to police sources that were at the scene, ",
                    );
                    story.append(
                      "the Liberal Crime Squad allegedly violated the sacred ",
                    );
                    story.append("trust and attempted to influence a jury.");
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad has apologized over reports that the operation ",
                    );
                    story.append(
                      "may have interfered with jury deliberations.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_HACK_INTEL] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to police sources that were at the scene, ",
                    );
                    story.append(
                      "intelligence officials seemed very nervous about something.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  Liberal Crime Squad computer specialists worked to liberate information from CIA computers.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_ARMORY] != 0) {
                  if (!liberalguardian) {
                    story.append("  According to sources, ");
                    story.append(
                      "the Liberal Crime Squad attempted to break into the armory.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  Liberal Crime Squad infiltration specialists worked to liberate weapons from the oppressors.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_HOUSE_PHOTOS] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to police sources that were at the scene, ",
                    );
                    story.append(
                      "the owner of the house seemed very frantic about some missing property.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad was attempting to uncover the CEO's Conservative corruption.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_CORP_FILES] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to police sources that were at the scene, ",
                    );
                    story.append(
                      "executives on the scene seemed very nervous about something.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad was attempting to uncover the company's Conservative corruption.",
                    );
                    story.append("&r");
                  }
                }
                // Terra Vitae crimes
                if (crime[CRIME_CHURCH_FILES] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      "  According to police sources that were at the scene, ",
                    );
                    story.append(
                      "church officials were very nervous about something.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad was attempting to expose corruption and hypocricy of religious leaders.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_DISRUPT_WEDDING] != 0) {
                  offendedChurch++;
                  factionArmyWeakening(SIEGE_CHURCH, 1);
                  if (!liberalguardian) {
                    story.append("  According to witnesses, ");
                    story.append(
                      "the LCS attack disrupted a wedding in progress.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad gallantly endeavored to save a traditional marriage from turning to sex-slavery.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_MAFIA_PHOTOS] != 0) {
                  if (!liberalguardian) {
                    story.append(
                      " The Don and his Family seemed more secretive even than usual.",
                    );
                    story.append("&r");
                  } else {
                    story.append(
                      "  The Liberal Crime Squad attempted to liberate evidence of political corruption at the Don's hands.",
                    );
                    story.append("&r");
                  }
                }
                if (crime[CRIME_SAVE_TREES] != 0) {
                  if (laws[LAW_BIODIVERSITY] == -2 && !liberalguardian) {
                    story.append(
                      " The LCS was trying to preserve obsolete life-forms, standing in the way of humanity's progress.",
                    );
                  } else if (!liberalguardian) {
                    story.append(
                      " The LCS engaged in vandalism of forestry equipment trying to save rare trees.",
                    );
                  } else {
                    story.append(
                      " The LCS was desperately trying to protect an endangered species from extinction before it is too late.",
                    );
                  }
                  story.append("&r");
                }
                if (liberalguardian && !ccs) {
                  if (crime[CRIME_ATTACKED_MISTAKE] != 0) {
                    typesum--;
                  }
                  if (crime[CRIME_KILLEDSOMEBODY] != 0) {
                    typesum--;
                  }
                }
                if (typesum > 0) {
                  if (typesum > 0) {
                    if (!ccs) {
                      if (!liberalguardian) {
                        story.append(
                          "  Further details are sketchy, but police sources suggest that the LCS ",
                        );
                        story.append("engaged in ");
                      } else {
                        story.append("  The Liberal Crime Squad ");
                      }
                    } else {
                      story.append(
                        "  Further details are sketchy, but police sources suggest that the CCS ",
                      );
                      story.append("engaged in ");
                    }
                    if (crime[CRIME_ARSON] != 0) {
                      if (!liberalguardian || ccs) {
                        story.append("arson");
                      } else {
                        story.append("set fire to Conservative property");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    if (!liberalguardian || ccs) {
                      if (crime[CRIME_KILLEDSOMEBODY] != 0) {
                        story.append("murder");
                        if (typesum >= 3) {
                          story.append(", ");
                        } else if (typesum == 2) {
                          story.append(" and ");
                        }
                        typesum--;
                      }
                      if (crime[CRIME_ATTACKED_MISTAKE] != 0) {
                        story.append("violence");
                        if (typesum >= 3) {
                          story.append(", ");
                        } else if (typesum == 2) {
                          story.append(" and ");
                        }
                        typesum--;
                      }
                      if (crime[CRIME_ATTACKED] != 0) {
                        if (crime[CRIME_ATTACKED_MISTAKE] != 0) {
                          story.append("more violence");
                        } else {
                          story.append("violence");
                        }
                        if (typesum >= 3) {
                          story.append(", ");
                        } else if (typesum == 2) {
                          story.append(" and ");
                        }
                        typesum--;
                      }
                    } else {
                      if (crime[CRIME_ATTACKED] != 0) {
                        story.append(
                          "engaged in combat with Conservative forces",
                        );
                        if (typesum >= 3) {
                          story.append(", ");
                        } else if (typesum == 2) {
                          story.append(" and ");
                        }
                        typesum--;
                      }
                    }
                    if (crime[CRIME_STOLEGROUND] != 0 ||
                        crime[CRIME_BANKTELLERROBBERY] != 0) {
                      if (!liberalguardian || ccs) {
                        story.append("theft");
                      } else {
                        story.append("liberated enemy resources");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    if (crime[CRIME_FREE_RABBITS] != 0 ||
                        crime[CRIME_FREE_BEASTS] != 0) {
                      if (!liberalguardian) {
                        story.append("tampering with lab animals");
                      } else {
                        story.append("liberated abused animals");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    if (crime[CRIME_BREAK_SWEATSHOP] != 0 ||
                        crime[CRIME_BREAK_FACTORY] != 0 ||
                        crime[CRIME_VANDALISM] != 0) {
                      if (!liberalguardian || ccs) {
                        story.append("destruction of private property");
                      } else {
                        story.append("damaged enemy infrastructure");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    if (crime[CRIME_TAGGING] != 0) {
                      if (!liberalguardian || ccs) {
                        story.append("vandalism");
                      } else {
                        story.append("marked the site for Liberation");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    if (crime[CRIME_BROKEDOWNDOOR] != 0) {
                      if (!liberalguardian || ccs) {
                        story.append("breaking and entering");
                      } else {
                        story.append("broke down doors");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    if (crime[CRIME_UNLOCKEDDOOR] != 0) {
                      if (!liberalguardian || ccs) {
                        story.append("unlawful entry");
                      } else {
                        story.append("picked locks");
                      }
                      if (typesum >= 3) {
                        story.append(", ");
                      } else if (typesum == 2) {
                        story.append(" and ");
                      }
                      typesum--;
                    }
                    story.append(".");
                  }
                  story.append("&r");
                }
                if (crime[CRIME_CARCHASE] != 0) {
                  if (!liberalguardian || ccs) {
                    story.append(
                      "  It is known that there was a high-speed chase ",
                    );
                    story.append("following the incident.  ");
                  } else {
                    story.append(
                      "  Conservative operatives engaged in a reckless ",
                    );
                    story.append("pursuit of the LCS.  ");
                  }
                  if (crime[CRIME_CARCRASH] != 0) {
                    if (crime[CRIME_CARCRASH] > 1) {
                      story.append(crime[CRIME_CARCRASH]);
                      story.append(" vehicles crashed.  ");
                    } else {
                      story.append("One vehicle crashed.  ");
                    }
                    if (!liberalguardian || ccs) {
                      story.append(
                        "Details about injuries were not released.  ",
                      );
                    }
                  }
                  if (crime[CRIME_FOOTCHASE] != 0) {
                    if (!liberalguardian || ccs) {
                      story.append(
                        "There was also a foot chase when the suspect or suspects bailed out after the high-speed pursuit.  ",
                      );
                    } else {
                      story.append(
                        "The Liberal Crime Squad ended the dangerous high-speed chase in order to protect the public, and attempted to escape on foot.  ",
                      );
                    }
                  }
                  story.append("&r");
                }
                if (!ccs) {
                  if (rng.draw(8) == 0) {
                    if (crime[CRIME_TAGGING] != 0) {
                      story.append("  The slogan, \"");
                      story.append(slogan.toString());
                      story.append("\" was found painted on the walls.");
                    } else {
                      switch (rng.draw(3)) {
                        case 0:
                          if (ns.type == NEWSSTORY_SQUAD_KILLED_SITE) {
                            story.append("  One uttered the words, \"");
                            story.append(slogan.toString());
                            story.append("\" before passing out.");
                          } else {
                            story.append("  As they left, they shouted, \"");
                            story.append(slogan.toString());
                            story.append("\"");
                          }
                        case 1:
                          story.append(
                            "  One of them was rumored to have cried out, \"",
                          );
                          story.append(slogan.toString());
                          story.append("\"");
                        case 2:
                          story.append(
                            "  Witnesses reported hearing the phrase, \"",
                          );
                          story.append(slogan.toString());
                          story.append("\"");
                      }
                    }
                    story.append("&r");
                  }
                }
                break;
              }
          }
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y.value);
          if (ns.type == NEWSSTORY_CCS_SITE ||
              ns.type == NEWSSTORY_CCS_KILLED_SITE) {
            ccsCherryBusted = 1;
          } else if (lcsCherryBusted == 0) {
            lcsCherryBusted = 1;
          }
          break;
        }
      case NEWSSTORY_MASSACRE:
        {
          int y = 3;
          if (ns.page == 1) {
            y = 21;
            if (ns.crime[0] == SIEGE_CCS) {
              displayCenteredNewsFont("CCS MASSACRE", 5);
            } else if (!liberalguardian) {
              displayCenteredNewsFont("MYSTERIOUS", 5);
              displayCenteredNewsFont("MASSACRE", 13);
            } else {
              displayCenteredNewsFont("CONSERVATIVE", 5);
              displayCenteredNewsFont("MASSACRE", 13);
            }
          }
          story.setText(city);
          story.append(" - ");
          if (ns.crime[1] > 2) {
            story.append(ns.crime[1]);
            story.append(" bodies were ");
          } else if (ns.crime[1] > 1) {
            story.append(" Two bodies were ");
          } else {
            story.append(" A body was ");
          }
          story.append(" found in the ");
          story.append(locations[ns.loc].name.toString());
          story.append(" yesterday.");
          if (!liberalguardian) {
            story.append("  According to a spokesperson for ");
            story.append(
              "the police department, the matter is under investigation as a homicide.",
            );
            story.append("&r");
            story.append(
              "  Privately, sources in the department confide that there aren't any leads.  ",
            );
            story.append("According to one person familiar with the case, \"");
          } else {
            story.append(
              "  The police have opened an investigation into the massacre, but seem ",
            );
            story.append(
              "unwilling to pursue the case with any serious effort.",
            );
            story.append("&r");
            story.append("  The Liberal Crime Squad has claimed that the ");
            if (ns.crime[1] > 1) {
              story.append("victims were members ");
            } else {
              story.append("victim was a member ");
            }
            story.append(
              "of the LCS targeted simply due to their political beliefs.  ",
            );
            story.append("According to an LCS spokesperson, \"");
          }
          switch (ns.crime[0]) {
            case SIEGE_CIA:
              if (!liberalguardian) {
                if (ns.crime[1] > 1) {
                  story.append("The bodies had no faces or ");
                } else {
                  story.append("The body had no face or ");
                }
                story.append("fingerprints.  Like, it was all smooth.  ");
                if (laws[LAW_FREESPEECH] == -2) {
                  story.append("[Craziest] thing I've ever seen");
                } else if (laws[LAW_FREESPEECH] == 2) {
                  story.append("Damnedest thing I've ever seen");
                } else {
                  story.append("D*mnd*st thing I've ever seen");
                }
              } else {
                story.append(
                  "We have strong evidence that this was an extra-judicial slaughter ",
                );
                story.append(
                  "carried out by the Central Intelligence Agency in retaliation for our ",
                );
                story.append(
                  "previous actions to uncover human rights abuses and corruption in the ",
                );
                story.append("intelligence community");
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_HORROR;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              moviesetting = VIEW_INTELLIGENCE;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_POLICE:
            case SIEGE_HICKS:
              if (!liberalguardian) {
                story.append(
                  "Burned...  stabbed with, maybe, pitchforks.  There may have ",
                );
                story.append(
                  "been bite marks.  Nothing recognizable left.  Complete carnage.",
                );
              } else {
                story.append(
                  "We have reason to believe that this brutal massacre was ",
                );
                story.append(
                  "inspired by the Conservative media's brainwashing propaganda",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_HORROR;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              if (rng.draw(2) != 0) {
                moviesetting = VIEW_AMRADIO;
              } else {
                moviesetting = VIEW_CABLENEWS;
              }
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_CORPORATE:
              if (!liberalguardian) {
                story.append(
                  "It was execution style.  Professional.  We've got nothing",
                );
                moviechance = ns.crime[1] * 5;
                moviegenre = GENRE_MYSTERY;
                movieprotagonist = VIEW_PATRIOTISM;
                moviesetting = VIEW_GUNCONTROL;
                moviealign = ALIGN_ARCHCONSERVATIVE;
              } else {
                story.append(
                  "This massacre has the signature mark of a group of mercenaries ",
                );
                story.append(
                  "known to work with several corporations we've had confrontations ",
                );
                story.append(
                  "with in the past.  *When* the police can't figure this one out, they're ",
                );
                story.append("just covering it up");
                moviechance = ns.crime[1] * 5;
                moviegenre = GENRE_WAR;
                movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                moviesetting = VIEW_CORPORATECULTURE;
                moviealign = ALIGN_CONSERVATIVE;
              }
            case SIEGE_CCS:
              if (!liberalguardian) {
                story.append(
                  "Look, it was a Conservative Crime Squad hit, that's all we know, ",
                );
                story.append(
                  "no names, no faces, not even where it happened really",
                );
              } else {
                story.append(
                  "This is the doing of the Conservative Crime Squad butchers.  ",
                );
                story.append("They have to be stopped before they kill again");
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_FIREMEN:
              if (!liberalguardian) {
                if (ns.crime[1] > 1) {
                  story.append("The recovered bodies were ");
                } else {
                  story.append("The recovered body was ");
                }
                story.append("burned unrecognizable.  ");
                story.append(
                  "Scorch marks throughout the site indicate that this was no accident; ",
                );
                story.append(
                  "we are working closely with the Fire Department to track down the arsonist.  ",
                );
                story.append(
                  "Fortunately, firemen were able to respond before the fire could spread to other buildings",
                );
                moviechance = ns.crime[1] * 5;
                moviegenre = GENRE_HORROR;
                movieprotagonist = VIEW_FREESPEECH;
                moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                moviealign = ALIGN_ARCHCONSERVATIVE;
              } else {
                if (ns.crime[1] > 1) {
                  story.append("The murdered were reporters ");
                } else {
                  story.append("The murdered was a reporter ");
                }
                story.append("working for this very paper. ");
                story.append(
                  "This is clearly the work of conservative butchers enforcing the prohibition on a free press",
                );
                moviechance = ns.crime[1] * 5;
                moviegenre = GENRE_SCIFI;
                movieprotagonist = VIEW_LIBERALCRIMESQUAD;
                moviesetting = VIEW_FREESPEECH;
                moviealign = ALIGN_CONSERVATIVE;
              }
            case SIEGE_ICA:
              if (!liberalguardian) {
                if (ns.crime[1] > 1) {
                  story.append("The bodies had been ");
                } else {
                  story.append("The body had been ");
                }
                story.append(
                  "killed apparently by complete surprise. The evidence bears the mark of ",
                );
                story.append(
                  "a legendary agency of secret assassins. Police have given up hope of ever ",
                );
                story.append("finding the culprit");
                moviechance = ns.crime[1] * 5;
                moviegenre = GENRE_SPY;
                movieprotagonist = VIEW_GUNCONTROL;
                moviesetting = VIEW_INTELLIGENCE;
                moviealign = ALIGN_ARCHCONSERVATIVE;
              } else {
                story.append("We strongly believe that the murder");
                if (ns.crime[1] > 1) {
                  story.append("s");
                }
                story.append(
                  " were the result of an international assassination company that was hired ",
                );
                story.append(
                  "for plausible deniability by the government, corporations, or the Mafia",
                );
                moviechance = ns.crime[1] * 5;
                moviegenre = GENRE_SPY;
                movieprotagonist = VIEW_LIBERALCRIMESQUADPOS;
                moviesetting = VIEW_INTELLIGENCE;
                moviealign = -1 - (!liberalguardian ? 1 : 0);
              }
            case SIEGE_CHURCH:
              if (!liberalguardian) {
                story.append(
                  "This is the strangest crime scene I have ever witnessed. Religious symbols ",
                );
                story.append(
                  "are everywhere. I can't figure out if it's the work of good Christians,",
                );
                story.append("liberal Satan-worshipers - or both!");
              } else {
                story.append(
                  "This is clearly the work of religious fanatics on American soil who hold ",
                );
                story.append(
                  "our Constitution's laws of freedom of religion in utter contempt. These ",
                );
                story.append(
                  "criminals threaten to crush all that America holds dear",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_HORROR;
              movieprotagonist = VIEW_PATRIOTISM;
              moviesetting = VIEW_RELIGION;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_MAFIA:
              if (!liberalguardian) {
                story.append("The victim");
                if (ns.crime[1] > 1) {
                  story.append("s");
                }
                story.append(
                  " were rounded up, and then shot, professionally, but brutally. There is some",
                );
                story.append(
                  " evidence that the perpetrators meant to dispose of the evidence using - ",
                );
                story.append(
                  "clich\u00c3\u00a9 as it sounds - cement shoes. Obviously a Mafia job",
                );
              } else {
                story.append(
                  "The perpetrators of the massacre were clearly Mafia, based on their brutal ",
                );
                story.append(
                  "but common criminal professionalism. Most likely, this was in retaliation for ",
                );
                story.append(
                  "exposing corruption in the political system that benefits the Mob's criminal ",
                );
                story.append("activities");
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_NOIR;
              movieprotagonist = VIEW_FREESPEECH;
              moviesetting = VIEW_DRUGS;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_GANGS:
              if (!liberalguardian) {
                story.append("The victim");
                if (ns.crime[1] > 1) {
                  story.append("s");
                }
                story.append(
                  " appear to have been raped and then sadistically murdered. Burn marks and ",
                );
                story.append(
                  "powder burns are everywhere, and bullets of various handgun calibres. It's ",
                );
                story.append(
                  "clear that the culprits were petty gang members eliminating a rival gang.",
                );
                story.append(" Nothing to see here, folks.");
              } else {
                story.append(
                  "The murderers were gang members from local city gangs. However, we believe ",
                );
                story.append(
                  "that the hit was carried out on behalf of another party, could be corporate, ",
                );
                story.append(
                  "maybe even government. Either way, there's more to this than appears.",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_NOIR;
              movieprotagonist = VIEW_DRUGS;
              moviesetting = VIEW_GUNCONTROL;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_SUPERHEROES:
            case SIEGE_SUPERCRIMINALS:
            case SIEGE_SUPERVILLAIN:
              if (!liberalguardian) {
                story.append(
                  "While we don't know who did this per se, we have a guess. The killers set up ",
                );
                story.append("an elaborate deathtrap for the victim");
                if (ns.crime[1] > 1) {
                  story.append("s");
                }
                story.append(
                  " to maximize the terror of oncoming death. But it could be the work of any ",
                );
                story.append(
                  "number of costumed lunatics that the good heroes of this city fight daily.",
                );
              } else {
                story.append(
                  "The killers were a group of super-powered 'heroes' who have fought for ",
                );
                story.append(
                  "the oppression of the meek for some time, now. The police know who they are, ",
                );
                story.append(
                  "because they're in cahoots with them. Don't believe their lies.",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_SUPERHERO;
              movieprotagonist = VIEW_SUPERHUMANS;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_TERRAVITAE:
              if (!liberalguardian) {
                story.append("Well, the killers wanted the victim");
                if (ns.crime[1] > 1) {
                  story.append("s");
                }
                story.append(
                  " dead, but weren't at all sadistic, just efficient, even dignified. I'm ",
                );
                story.append(
                  "reminded of some past Liberal Crime Squad hits, but we think the victim",
                );
                if (ns.crime[1] > 1) {
                  story.append("s were themselves ");
                } else {
                  story.append("was themself ");
                }
                story.append("LCS. Internal struggle, maybe?");
              } else {
                story.append(
                  "The civilian, yet dignified, nature of the attack leaves few possibilities. ",
                );
                story.append(
                  "They're not part of us. Three guesses who they could be.",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              moviesetting = VIEW_LIBERALCRIMESQUADPOS;
              moviealign = 1 - (!liberalguardian ? 1 : 0);
            case SIEGE_MURDERERS:
              if (!liberalguardian) {
                story.append(
                  "The killer or killers seem to have had the element of surprise, but their marksmanship was random. The victim",
                );
                if (ns.crime[1] > 1) {
                  story.append("s were");
                } else {
                  story.append("was");
                }
                story.append(
                  " shot repeatedly in the chest. This doesn't look professional. It looks personal.",
                );
              } else {
                story.append(
                  "The attack was unprofessional, probably carried out by random, sexist vigilantes. The killers did it because they'd been brainwashed into serving Conservative ideals.",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_MYSTERY;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              moviesetting = VIEW_GUNCONTROL;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
            case SIEGE_REVOLUTIONARYARMY:
              if (!liberalguardian) {
                story.append("The victim");
                if (ns.crime[1] > 1) {
                  story.append("s were");
                } else {
                  story.append("was");
                }
                story.append(
                  " shot five times in the chest and then in the head, as if by a firing squad.",
                );
              } else {
                story.append(
                  "This is clearly the work of the Conservative or Conservative-allied militia that has siezed our fair city.",
                );
              }
              moviechance = ns.crime[1] * 5;
              moviegenre = GENRE_WAR;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
              moviealign = -1 - (!liberalguardian ? 1 : 0);
          }
          story.append(".\"  ");
          story.append("&r");
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_KIDNAPREPORT:
        {
          int y = 2;
          int ccsblame = 0;
          int lcsblame = 0;
          int tvblame = 0;
          int gangblame = 0;
          int randomint = 0;
          moviechance = ns.priority ~/ 4;
          if (ccsCherryBusted == 0) {
            ccsblame = 0;
          } else if (endGameState == ENDGAME_CCS_DEFEATED) {
            ccsblame = 0;
          } else {
            ccsblame = 50 + attitude[VIEW_CONSERVATIVECRIMESQUAD] ~/ 2;
          }
          if (lcsCherryBusted == 0) {
            lcsblame = 0;
          } else {
            lcsblame =
                attitude[VIEW_LIBERALCRIMESQUAD] *
                (100 - attitude[VIEW_LIBERALCRIMESQUADPOS] ~/ 2) ~/
                50;
          }
          if (terraVitaeHealth == 0) {
            tvblame = 0;
          } else {
            tvblame = 50 - attitude[VIEW_TERRAVITAE] ~/ 4;
          }
          gangblame = 25;
          randomint = rng.draw(ccsblame + lcsblame + tvblame + gangblame);
          if (randomint < ccsblame) {
            moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
            moviealign = ALIGN_LIBERAL;
          } else if (randomint < ccsblame + lcsblame) {
            moviesetting = VIEW_LIBERALCRIMESQUAD;
            moviealign = ALIGN_CONSERVATIVE;
          } else if (randomint < ccsblame + lcsblame + tvblame) {
            moviesetting = VIEW_TERRAVITAE;
            moviealign = ALIGN_CONSERVATIVE;
          } else {
            moviealign = ALIGN_MODERATE;
            moviesetting = VIEW_PRISONS;
          }
          moviegenre = GENRE_NOIR;
          if (ns.page == 1) {
            y = 21;
            if (liberalguardian) {
              displayCenteredNewsFont("LCS DENIES", 5);
              displayCenteredNewsFont("KIDNAPPING", 13);
              moviechance = attitude[VIEW_LIBERALCRIMESQUAD] ~/ 10;
              break;
            } else {
              switch (ns.cr!.type) {
                case CREATURE_POLITICIAN:
                  displayCenteredNewsFont("POLITICIAN", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_ELECTIONS;
                  moviechance = 50;
                case CREATURE_CORPORATE_CEO:
                  displayCenteredNewsFont("CEO", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_CEOSALARY;
                  moviechance = 50;
                case CREATURE_RADIOPERSONALITY:
                  displayCenteredNewsFont("RADIO HOST", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_AMRADIO;
                  moviechance = 40;
                case CREATURE_NEWSANCHOR:
                  displayCenteredNewsFont("NEWS ANCHOR", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_CABLENEWS;
                  moviechance = 40;
                case CREATURE_TERRAVITAE_LEADER:
                  displayCenteredNewsFont("TV LEADER", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_TERRAVITAE;
                  moviechance = 40;
                case CREATURE_SCIENTIST_EMINENT:
                  displayCenteredNewsFont("SCIENTIST", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_GENETICS;
                  moviechance = 30;
                case CREATURE_JUDGE_CONSERVATIVE:
                  displayCenteredNewsFont("JUDGE", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_JUSTICES;
                  moviechance = 30;
                case CREATURE_COP:
                case CREATURE_GANGUNIT:
                case CREATURE_DEATHSQUAD:
                  displayCenteredNewsFont("COP", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_POLICEBEHAVIOR;
                  moviechance = 10;
                default:
                  displayCenteredNewsFont("SOMEONE", 5);
                  displayCenteredNewsFont("KIDNAPPED", 13);
                  movieprotagonist = VIEW_PRISONS;
                  moviechance = 5;
              }
            }
          }
          story.setText(city);
          story.append(" - The disappearance of ");
          story.append(ns.cr!.properName.toString());
          story.append(" is now considered a kidnapping, ");
          story.append("according to a police spokesperson.");
          if (moviesetting == VIEW_PRISONS) {
            story.append(
              " Police do not believe the crime to be politically motivated.",
            );
          } else {
            story.append(
              " Police suspect political motivations behind the crime.",
            );
            globalViolenceCounter += 1 + moviechance ~/ 10;
          }
          story.append("&r");
          final dstr = FixedText(200);
          final dstr2 = FixedText(200);
          story.append("  ");
          generateNameParts(dstr, dstr2, GENDER_NEUTRAL);
          story.append(dstr.toString());
          story.append(" ");
          story.append(dstr2.toString());
          story.append(
            ", speaking on behalf of the police department, stated ",
          );
          story.append("\"We now believe that ");
          story.append(ns.cr!.properName.toString());
          story.append(" was taken ");
          story.append(ns.cr!.joinDays - 1);
          story.append(
            " days ago, by a person or persons as yet undetermined.  ",
          );
          story.append("We have several leads and are confident that we will ");
          story.append("bring ");
          story.append(ns.cr!.properName.toString());
          story.append(" back home and bring the kidnappers to justice.  ");
          story.append(
            "As the investigation is ongoing, I cannot be more specific at this time.  ",
          );
          story.append(
            "To the citizens, please contact the department if you have any additional information.",
          );
          story.append("\"");
          story.append("&r");
          story.append("  According to sources, ");
          story.append(ns.cr!.properName.toString());
          story.append("'s last known location was the ");
          story.append(locations[ns.cr!.workLocation].name.toString());
          story.append(
            ".  Police were seen searching the surrounding area yesterday.",
          );
          story.append("&r");
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_POLICE:
        {
          const y = 2;
          story.setText(city);
          story.append(" ");
          if (ns.claimed == 1) {
            displayCenteredNewsFont("LCS", 5);
            displayCenteredNewsFont("PARDONED", 13);
            story.append("President ");
            story.append(execName[EXEC_PRESIDENT].toString());
            story.append(
              " has officially pardoned any and all members of the left-wing extremist group known as the Liberal Crime Squad. \"These patriots have been tirelessly fighting for America's freedom, upholding the Constitution against ALL enemies, foreign AND domestic!\" the President said at a press conference. Protests by audiences of AM Radio and Cable News have sprung up across the nation, but despite American conservatives exercising their First Amendment rights, nobody is paying attention to them.",
            );
          } else if (ns.claimed == 2) {
            displayCenteredNewsFont("LCS", 5);
            displayCenteredNewsFont("PARDONED", 13);
            story.append("President ");
            story.append(execName[EXEC_PRESIDENT].toString());
            story.append(
              " has officially pardoned any and all members of the left-wing terrorist group known as the Liberal Crime Squad. This shocking development follows the President coming under pressure from all sides. Protests by audiences of AM Radio and Cable News have sprung up in various locations, but are limited in scope due to concern about other, existing, Liberal terrorist organizations.",
            );
          } else if (ns.claimed == 3) {
            displayCenteredNewsFont("LCS", 5);
            displayCenteredNewsFont("LEGALIZED", 13);
            story.append(
              "After repeated triumphs of the Liberal Crime Squad and its allies (including similar organizations escaped from movies into the real world), FBI chief Roberta T. Malton has admitted that law enforcement will no longer be prosecuting the LCS, either at the federal or the state level. Public outcry has been silenced by other Liberal groups conducting their own activities. The LCS is off the hook.",
            );
          } else {
            displayCenteredNewsFont("BUGGY", 5);
            displayCenteredNewsFont("STORY!", 13);
            story.append(
              "The Liberal Crime Squad has been exonnerated of all crimes, thanks to a horde of software bugs infesting the legal system!",
            );
          }
          story.append("&r");
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          // Clean up pardons and jail sentences
          for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
            for (int c = 0; c < LAWFLAGNUM; c++) {
              pool[p].crimesSuspected[c] = 0;
            }
            if (locations[pool[p].location].type == SITE_GOVERNMENT_PRISON) {
              pool[p].sentence = 1;
            } else {
              pool[p].sentence = 0;
            }
            pool[p].confessions = 0;
            pool[p].deathPenalty = 0;
          }
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_CORPORATIONS:
        {
          final firstName = FixedText(40);
          final lastName = FixedText(40);
          const y = 2;
          displayCenteredNewsFont("CEO", 5);
          displayCenteredNewsFont("ARRESTED", 13);
          this.firstName(firstName, GENDER_MALE);
          this.lastName(lastName, true);
          story.setText(city);
          story.append(" ");
          story.append(firstName.toString());
          story.append(" ");
          story.append(lastName.toString());
          story.append(", owner of ");
          story.append(lastName.toString());
          story.append(
            " Industries, was arrested yesterday on charges of conspiracy to commit murder, bribery of politicians, and numerous other crimes. ",
          );
          if (ns.claimed == 2) {
            story.append("Mr. ");
            story.append(lastName.toString());
            story.append(
              " represent the last of a once-common breed of corporate executives. With ",
            );
            story.append(lastName.toString());
            story.append(
              " gone, American corporations are embracing a shift to ownership by their employees with exectuves elected by the workforce, and not by external shareholders who care only for their own investments.",
            );
          } else {
            story.append(
              "While this arrest marks a step in the direction of curtailing crime by big business in this country, there are many more executives where ",
            );
            story.append("Mr. ");
            story.append(lastName.toString());
            story.append(" came from.");
          }
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_CIA:
        {
          final evilFirstName = FixedText(40);
          final evilLastName = FixedText(40);
          final goodFirstName = FixedText(40);
          final goodLastName = FixedText(40);
          const y = 2;
          displayCenteredNewsFont("CIA CHIEF", 5);
          displayCenteredNewsFont("KILLED", 13);
          firstName(evilFirstName, GENDER_MALE);
          lastName(evilLastName, true);
          firstName(goodFirstName, GENDER_FEMALE);
          lastName(goodLastName, false);
          story.setText(city);
          story.append(" ");
          story.append(evilFirstName.toString());
          story.append(" ");
          story.append(evilLastName.toString());
          story.append(
            ", chief of the Central Intelligence Agency, was killed by a joint operation between the FBI and other CIA agents. \"We have damning evidence that Director ",
          );
          story.append(evilLastName.toString());
          story.append(
            " was operating the CIA as a 'deep state' in the service of the Conservative Party. His office was like the lair of a classic spy movie villain!\" The new CIA chief, ",
          );
          story.append(goodFirstName.toString());
          story.append(" ");
          story.append(goodLastName.toString());
          story.append("said in an interview. ");
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_CCS:
        {
          const y = 2;
          if (ns.claimed == 1) {
            displayCenteredNewsFont("CCS", 5);
            displayCenteredNewsFont("RAIDED", 13);
            story.setText(city);
            story.append(" ");
            story.append(
              "A joint raid by the FBI and state police have struck at a rural farmhouse compound suspected to have been in use by the Conservative Crime Squad. After a large firefight with heavily-armed insurgents, the SWAT team found an abundance of weapons, flags, and other paraphrenalia. However, all indications point to this CCS base being a small outpost of a much larger organization. Future CCS efforts have been weakened, but the heart of the CCS remains hidden.",
            );
          }
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_SUPERHEROES:
        {
          const y = 2;
          displayCenteredNewsFont("HEROES", 5);
          displayCenteredNewsFont("DEFEND LCS", 13);
          story.setText(city);
          story.append(" ");
          story.append(
            " Blue Wing, leader of a the Soaring Falcons, a superhero team based here in ",
          );
          story.setText(city);
          story.append(
            " has stepped forward and spoken in favor of the radical terrorist organization called the Liberal Crime Squad. \"Based on the newest investigations of numerous superhero teams, the Liberal Crime Squad are actually patriots trying to restore the Constitution that America was founded on from supervillains hidden in our government and industry,\", Blue Wing said in an interview. Although acceptable speech officers are now investigating the case, the Soaring Falcons are respected enough that it is unlikely that any of them will face prosecution.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_SUPERCRIMINALS:
        {
          const y = 2;
          displayCenteredNewsFont("COSTUMED", 5);
          displayCenteredNewsFont("THUGS DOWN", 13);
          story.setText(city);
          story.append(" ");
          story.append(
            " Yesterday marked the end of a generation of politically-Conservative superpowered criminals as multiple superhero teams coordinated an attack on the League of Injustice, the last remaining dedicated supercriminal team. Following this attack, the only criminal organizations thought to possess superpowers are the Liberal Crime Squad.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_MAFIA:
        {
          final firstName = FixedText(40);
          final lastName = FixedText(40);
          const y = 2;
          this.firstName(firstName, GENDER_MALE);
          this.lastName(lastName, true);
          displayCenteredNewsFont("MOB BOSS", 5);
          displayCenteredNewsFont("DEFEATED", 13);
          story.setText(city);
          story.append(" ");
          story.append(firstName.toString());
          story.append(" ");
          story.append(lastName.toString());
          story.append(
            ", a prominent Mafia Don, was killed by police along with most of his family in a shootout at his mansion. According to a spokeswoman for the police, ",
          );
          story.append(lastName.toString());
          if (ns.claimed == 1) {
            story.append(
              " had a list of kill orders implicating him for the deaths of dozens if not hundreds of political activists, downtrodden minorities, and had contracts out on all known members of the Liberal Crime Squad.",
            );
          } else if (ns.claimed == 2) {
            story.append(
              " was the last of the major Mafia Dons in the United States. Other members of the Mafia still exist, but are either in maximum-security prison or, best in the case of their children, have gone into legitimate, environmentally-friendly business.",
            );
          }
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_GANGS:
        {
          const y = 2;
          displayCenteredNewsFont("GANGS", 5);
          displayCenteredNewsFont("BROKEN", 13);
          story.setText(city);
          story.append(
            " With the widespread demise of racism throughout much of the United States, it is no secret that gang violence has also declined as more and more of the demographics responsible for gang membership have become absorbed into the law-abiding populus. Today, our city has been made largely clean of gang activity as a concerted effort between police negotiators and former gang-members arrested and convinced the remaining gangs to give up their gangland lifestyle. Other cites across the nation are following suit.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_AMRADIO:
        {
          const y = 2;
          displayCenteredNewsFont("AM RADIO", 5);
          displayCenteredNewsFont("BANKRUPT", 13);
          attitude[VIEW_AMRADIO] = 100;
          story.setText(city);
          story.append(
            " The AM Radio company has filed for bankruptsy, following an extended period of rock-bottom ratings and plummeting viewership. A new, politically liberal, news cooperative is currently in talks to purchase AM Radio, but what was once the bulwark of Conservative media is no more.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_CABLENEWS:
        {
          const y = 2;
          displayCenteredNewsFont("CABLE NEWS", 5);
          displayCenteredNewsFont("BANKRUPT", 13);
          attitude[VIEW_CABLENEWS] = 100;
          story.setText(city);
          story.append(
            " The Cable News company has filed for bankruptsy, following an extended period of rock-bottom ratings and plummeting viewership. A new, politically liberal, news cooperative is currently in talks to purchase Cable News, but what was once the bulwark of Conservative media is no more.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_CHURCH:
        {
          const y = 2;
          displayCenteredNewsFont("CHURCH", 5);
          displayCenteredNewsFont("BURNED", 13);
          attitude[VIEW_CABLENEWS] = 100;
          story.setText(city);
          story.append(
            " In recent years, conservative Christian churches across the nation have seen smaller and smaller worshiper turnout. Last night, it reached a cresendo, as the United Church of Bigotry was burned by an angry mob of ex-members. Despite this brazen attack by liberal Christians, no statement, official or otherwise, has emerged from the conservative side. It would appear that Christianity has ceased to be a bulwark of conservatism.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_FACTIONDEFEAT_MURDERERS:
        {
          const y = 2;
          displayCenteredNewsFont("MURDERERS", 5);
          displayCenteredNewsFont("ARRESTED", 13);
          attitude[VIEW_CABLENEWS] = 100;
          story.setText(city);
          story.append(
            " A string of multiple arrests around the city of suspected murderers and attempted murderers has been followed by a dramatic drop in the rate of domestic violence. It's as if the would-be criminals have all been caught - or are too scared of the law to commit wanton murders, even for personal reasons.",
          );
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
      case NEWSSTORY_TV_LEADER_KILLED:
        {
          const y = 2;
          displayCenteredNewsFont("TV LEADER", 5);
          displayCenteredNewsFont("KILLED", 13);
          story.setText(city);
          story.append(" ");
          switch (ns.deathType) {
            case TVDEATH_ABANDON_LCS:
              story.append(
                "According to police rehabilitation sources, Terra Vitae leader ",
              );
              story.append(ns.leaderName.toString());
              story.append(
                " has given up the cause of conservationism in order to aid humanitarian causes. According to sources, ",
              );
              story.append(ns.leaderName.toString());
              story.append(
                " was serving a term in prison and has opted to abandon ",
              );
              if (ns.leadersex == GENDER_MALE) {
                story.append("his ");
              } else {
                story.append("her ");
              }
              story.append("former compatriots who still remain at large.");
              moviechance = 25;
              moviegenre = GENRE_DRAMA;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_PRISONS;
              moviealign = ALIGN_STALINIST;
            case TVDEATH_AIRFORCE:
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " was killed yesterday when United States Navy fighter jets bombed ",
              );
              story.append(locations[ns.loc].name.toString());
              story.append(
                ". This happened after a multi-week confrontation between law enforcement, the military, and the Liberal Crime Squad.",
              );
              changePublicOpinion(
                VIEW_MILITARY,
                (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                1,
                75,
              );
              moviechance = 25;
              moviegenre = GENRE_WAR;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_MILITARY;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              globalViolenceCounter += 5;
            case TVDEATH_BLED_OUT:
            case TVDEATH_BURNED:
            case TVDEATH_COMBAT_SHOT_HEAD:
            case TVDEATH_COMBAT_SHOT_HEART:
              moviechance = 50;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = -1;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              globalViolenceCounter += 5;
              if (ns.siegetype < 0) {
                story.append(" died in an LCS raid at ");
                moviesetting = VIEW_LIBERALCRIMESQUADPOS;
              } else if (ns.siegetype == SIEGE_POLICE) {
                story.append(" was killed in a police siege at ");
                moviesetting = VIEW_POLICEBEHAVIOR;
              } else if (ns.siegetype == SIEGE_CIA ||
                  ns.siegetype == SIEGE_ICA) {
                story.append(" was assassinated by mysterious agents at ");
                moviesetting = VIEW_INTELLIGENCE;
              } else if (ns.siegetype == SIEGE_HICKS ||
                  ns.siegetype == SIEGE_CHURCH) {
                story.append(" was killed when an angry mob stormed ");
                moviesetting = VIEW_RELIGION;
              } else if (ns.siegetype == SIEGE_CORPORATE ||
                  ns.siegetype == SIEGE_CCS) {
                story.append(
                  " was killed in a violent struggle with well-armed gunmen at ",
                );
                moviesetting = VIEW_GUNCONTROL;
              } else if (ns.siegetype == SIEGE_FIREMEN) {
                story.append(" died in a major fire at ");
                moviesetting = VIEW_FREESPEECH;
              } else if (ns.siegetype == SIEGE_MAFIA ||
                  ns.siegetype == SIEGE_GANGS) {
                story.append(" was killed when armed gangsters attacked ");
                moviesetting = VIEW_GUNCONTROL;
              } else if (ns.siegetype == SIEGE_SUPERHEROES) {
                story.append(
                  " was killed when a well-known superhero team struck at ",
                );
                moviesetting = VIEW_SUPERHUMANS;
              } else if (ns.siegetype == SIEGE_SUPERCRIMINALS ||
                  ns.siegetype == SIEGE_SUPERVILLAIN) {
                story.append(
                  " was killed when super-powered criminals attacked ",
                );
                moviesetting = VIEW_SUPERHUMANS;
              } else if (ns.siegetype == SIEGE_TERRAVITAE) {
                story.append(" was apparently killed by ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("his ");
                } else {
                  story.append("her ");
                }
                story.append("own compatriots when they struck ");
                moviesetting = VIEW_TERRAVITAE;
              } else if (ns.siegetype == SIEGE_MURDERERS) {
                story.append(" was murdered by jealous civilians at ");
                moviesetting = VIEW_GUNCONTROL;
              } else if (ns.siegetype == SIEGE_SPORTSTEAMS) {
                story.append(
                  " was assassinated by a politically rival sports team ",
                );
                moviesetting = VIEW_ATHLETICS;
              } else {
                story.append(" died during a bug infestation at ");
              }
              story.append(locations[ns.loc].name.toString());
              story.append(" yesterday. ");
              story.append(ns.leaderName.toString());
              if (ns.crime.length == 2) {
                story.append(
                  "is thought to have been killed accidentally by LCS lunatics. ",
                );
              } else if (ns.crime.length == 1) {
                if (ns.positive != 0) {
                  story.append(
                    "was eliminated by the LCS as a dangerous influence on secular Liberalism. ",
                  );
                  moviesetting = VIEW_LIBERALCRIMESQUAD;
                } else {
                  story.append(
                    "was maliciously murdered by the LCS, probably to eliminate a rival movement. ",
                  );
                  moviesetting = VIEW_LIBERALCRIMESQUADPOS;
                }
                offendedTerravitae++;
              } else {
                story.append(
                  "fought valiantly for the LCS, tragically at the cost of ",
                );
                if (ns.leadersex == GENDER_MALE) {
                  story.append("his own life. ");
                } else {
                  story.append("her own life. ");
                }
                moviesetting = VIEW_LIBERALCRIMESQUADPOS;
              }
              if (ns.deathType == TVDEATH_BLED_OUT) {
                story.append("Medical examination indicates that ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he ");
                } else {
                  story.append("she ");
                }
                story.append(
                  "was shot repeatedly but finally bled to death on the scene.",
                );
                moviegenre = GENRE_WAR;
              } else if (ns.deathType == TVDEATH_BURNED) {
                story.append(ns.leaderName.toString());
                story.append(
                  " burned to death in a fire that was started during the fighting.",
                );
                moviegenre = GENRE_SPACEOPERA;
              } else if (ns.deathType == TVDEATH_COMBAT_SHOT_HEAD) {
                story.append("Witnesses report that ");
                story.append(ns.leaderName.toString());
                story.append(" was shot in the forehead in a firefight.");
                moviegenre = GENRE_SUPERHERO;
              } else if (ns.deathType == TVDEATH_COMBAT_SHOT_HEART) {
                story.append("According to witnesses at the scene ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he was shot through the heart in a firefight.");
                  moviegenre = GENRE_ACTION;
                } else {
                  story.append(
                    "she was shot between her breasts in the gun battle.",
                  );
                  moviegenre = GENRE_PORNOGRAPHY;
                }
              }
              if (ns.positive != 0) {
                changePublicOpinion(VIEW_TERRAVITAE, 20, 1, 75);
              } else {
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, -20, 1, 0);
              }
            case TVDEATH_SECRET_BLEDOUT:
            case TVDEATH_SECRET_BURNED:
            case TVDEATH_SECRET_SHOT_HEAD:
            case TVDEATH_SECRET_SHOT_HEART:
              moviechance = 50;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_BIODIVERSITY;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " was killed attempting a clandestine operation some days ago. ",
              );
              globalViolenceCounter += 2;
              if (ns.deathType == TVDEATH_SECRET_BLEDOUT) {
                story.append("Medical examination indicates that ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he ");
                } else {
                  story.append("she ");
                }
                story.append(
                  "was shot repeatedly but finally bled to death on the scene.",
                );
                moviegenre = GENRE_WAR;
              } else if (ns.deathType == TVDEATH_SECRET_BURNED) {
                story.append(ns.leaderName.toString());
                story.append(" was killed in an explosion during the climax.");
                moviegenre = GENRE_WAR;
              } else if (ns.deathType == TVDEATH_SECRET_SHOT_HEAD) {
                story.append("Witnesses report that ");
                story.append(ns.leaderName.toString());
                story.append(" was shot in the forehead in a firefight.");
                moviegenre = GENRE_SPY;
              } else if (ns.deathType == TVDEATH_SECRET_SHOT_HEART) {
                story.append("According to witnesses at the scene ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he was shot through the heart in a firefight.");
                  moviegenre = GENRE_ADVENTURE;
                } else {
                  story.append(
                    "she was shot between her breasts in the gun battle.",
                  );
                  moviegenre = GENRE_ROMANCE;
                }
              }
              changePublicOpinion(VIEW_TERRAVITAE, 20, 1, 75);
            case TVDEATH_CARBOMB:
              moviechance = 50;
              moviegenre = GENRE_MYSTERY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " was killed yesterday when by a mysterious terrorist attack at ",
              );
              story.append(locations[ns.loc].name.toString());
              story.append(
                ". \"Look, we know this was a CCS hit. We just don't know where it came from\", said a police spokesperson.",
              );
              changePublicOpinion(
                VIEW_CONSERVATIVECRIMESQUAD,
                (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                1,
                75,
              );
              globalViolenceCounter += 5;
            case TVDEATH_CONVERTED:
              moviechance = 50;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_PATRIOTISM;
              moviealign = ALIGN_STALINIST;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(" has abandoned the cause that");
              if (ns.leadersex == GENDER_MALE) {
                story.append(" he");
              } else {
                story.append(" she");
              }
              story.append(" started. Apparently, ");
              story.append(ns.leaderName.toString());
              story.append(
                " decided that it wasn't worth it in a scuffle with the Liberal Crime Squad yesterday.",
              );
              changePublicOpinion(VIEW_TERRAVITAE, -50, 1, 0);
            case TVDEATH_DEAD_IN_PRISON:
              moviechance = 50;
              moviegenre = GENRE_DRAMA;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_PRISONS;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " has died in prison under mysterious circumstances. According to sources, ",
              );
              story.append(ns.leaderName.toString());
              story.append(
                " was serving a term for crimes commited in the name of conservationist causes. The exact circumstances of the death, whether this was a murder, an accident, or necessary self-defense, is unclear. ",
              );
            case TVDEATH_EXECUTED_ELEGANT:
            case TVDEATH_EXECUTED_LCS:
              moviechance = 50;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_LIBERALCRIMESQUAD;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              offendedTerravitae++;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(" was executed by the LCS yesterday. ");
              globalViolenceCounter += 5;
              if (ns.deathType == TVDEATH_EXECUTED_ELEGANT) {
                if (ns.leadersex == GENDER_MALE) {
                  story.append(
                    "\"He stood calmly, and they shot him in the heart.",
                  );
                } else {
                  story.append(
                    "\"She stood calmly, and they shot her in the heart.",
                  );
                }
                moviegenre = GENRE_WAR;
              } else {
                if (ns.leadersex == GENDER_MALE) {
                  story.append(
                    "\"They stripped him naked, then shot him in the head!",
                  );
                } else {
                  story.append(
                    "\"They stripped her naked, then shot her in the head!",
                  );
                }
                moviegenre = GENRE_NOIR;
              }
              story.append("\", an LCS witness commented anonomously. ");
              if (ns.positive != 0) {
                story.append(
                  "When interviewed, citizens expressed gratitude to the LCS for helping dispose of this creepy biodiversity cult.",
                );
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 20, 1, 75);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 20, 1, 75);
                moviealign = ALIGN_MODERATE;
              } else {
                story.append(
                  "Public outcry is mounting against the LCS for the craven murder of such a dignified ",
                );
                if (ns.leadersex == GENDER_MALE) {
                  story.append("hero.");
                } else {
                  story.append("heroine.");
                }
                changePublicOpinion(VIEW_LIBERALCRIMESQUAD, 10, 1, 75);
                changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, -50, 1, 0);
                moviealign = ALIGN_STALINIST;
              }
            case TVDEATH_CAR_CRASH:
            case TVDEATH_KIDNAP_CAR_CRASH:
              moviechance = 50;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              offendedTerravitae++;
              globalViolenceCounter += 5;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " died yesterday in an automobile accident during a high-speed chase between the police and LCS. ",
              );
              if (ns.deathType == TVDEATH_CAR_CRASH) {
                story.append("Evidence indicates that ");
                story.append(ns.leaderName.toString());
                story.append(" was attempting to evade pursuers ");
              } else {
                story.append("Evidence indicates that ");
                story.append(ns.leaderName.toString());
                story.append(" being held hostage by the LCS ");
              }
              story.append(
                "when the car spun out of control and collided with a ",
              );
              switch (rng.draw(5)) {
                case 0:
                  story.append("cement truck.");
                  moviesetting = VIEW_POLLUTION;
                case 1:
                  story.append("Bradley fighting vehicle.");
                  moviesetting = VIEW_MILITARY;
                case 2:
                  story.append("multivortex EF5 wedge.");
                  moviesetting = VIEW_BIODIVERSITY;
                case 3:
                  story.append("crane.");
                  moviesetting = VIEW_CORPORATECULTURE;
                case 4:
                  story.append("freight train.");
                  moviegenre = GENRE_WESTERN;
              }
            case TVDEATH_EXECUTED_JUSTICE:
              moviechance = 50;
              moviegenre = GENRE_DRAMA;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_DEATHPENALTY;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              globalViolenceCounter += 2;
              story.append(
                " was put to death by the justice system yesterday, according to a spokesperson from the justice department. Details of the execution are forthcoming, and liberal and Terra Vitae protests are already being surpressed.",
              );
              changePublicOpinion(
                VIEW_DEATHPENALTY,
                (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                1,
                75,
              );
            case TVDEATH_INJURIES:
              moviechance = 50;
              moviegenre = GENRE_ADVENTURE;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = -1;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append(
                "According to an anonymous LCS informat, Terra Vitae leader ",
              );
              story.append(ns.leaderName.toString());
              story.append(" has died of ");
              globalViolenceCounter += 4;
              if (ns.leadersex == GENDER_MALE) {
                story.append(" his");
              } else {
                story.append(" her");
              }
              story.append(" injuries suffered in a previous fighting.");
              if (attitude[VIEW_TERRAVITAE] > 60) {
                if (ns.leadersex == GENDER_MALE) {
                  story.append(
                    " He will be missed by all well-thinking Americans.",
                  );
                } else {
                  story.append(
                    " She will be missed by all well-thinking Americans.",
                  );
                }
              }
            case TVDEATH_INTERROGATION:
            case TVDEATH_SUICIDE:
              moviechance = 50;
              moviegenre = GENRE_SPY;
              movieprotagonist = VIEW_LIBERALCRIMESQUAD;
              moviesetting = VIEW_TERRAVITAE;
              moviealign = ALIGN_STALINIST;
              offendedTerravitae++;
              story.append(
                "According to an anonymous LCS informat, Terra Vitae leader ",
              );
              story.append(ns.leaderName.toString());
              story.append(
                " died while being tortured by the Liberal Crime Squad.",
              );
              if (ns.deathType == TVDEATH_INTERROGATION) {
                story.append(" \"They thought ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he");
                } else {
                  story.append("she");
                }
                story.append(
                  " would be healthy enough to take whatever they gave ",
                );
                if (ns.leadersex == GENDER_MALE) {
                  story.append(" him,");
                } else {
                  story.append(" her,");
                }
                story.append(" but ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he");
                } else {
                  story.append("she");
                }
                story.append(
                  " suddenly died!\", the LCS informant said. Liberal activists outside of the LCS are demanding a formal apology from the Liberal Crime Squad for what has happened.",
                );
              } else {
                story.append(" \"They thought ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he");
                } else {
                  story.append("she");
                }
                story.append(" could take the mistreatment, but ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he");
                } else {
                  story.append("she");
                }
                story.append(" found a knife somewhere and stabbed ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("himself\",");
                } else {
                  story.append("herself\",");
                }
                story.append(
                  " the LCS informant said. Liberal activists outside of the LCS are demanding a formal apology from the Liberal Crime Squad for what has happened.",
                );
              }
              changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, -50, 0, 0);
            case TVDEATH_KILLED_DURING_ARREST:
              moviechance = 50;
              moviegenre = GENRE_NOIR;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              globalViolenceCounter += 5;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(" was killed resisting arrest yesterday. ");
              if (ns.leadersex == GENDER_MALE) {
                story.append(
                  "\"One witness on the scene exclaimed \"They forced him to the ground, then shot him in the head!\"",
                );
              } else {
                story.append(
                  "\"One witness on the scene exclaimed \"They forced her to the ground, then shot her in the head!\"",
                );
              }
              if (ns.positive != 0) {
                story.append(
                  "The police are being commended for their heroic actions in doing what needed to be done.",
                );
                changePublicOpinion(VIEW_POLICEBEHAVIOR, 25, 0, 75);
              } else {
                story.append(
                  "Public outcry is mounting against the police for the craven murder of such a dignified ",
                );
                if (ns.leadersex == GENDER_MALE) {
                  story.append("hero.");
                } else {
                  story.append("heroine.");
                }
                changePublicOpinion(VIEW_POLICEBEHAVIOR, -25, 0, 0);
              }
            case TVDEATH_OLD_AGE:
              moviechance = 50;
              moviegenre = GENRE_ADVENTURE;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = -1;
              moviealign = ALIGN_LIBERAL;
              story.append(
                "According to an anonymous LCS informant, Terra Vitae leader ",
              );
              story.append(ns.leaderName.toString());
              story.append("has died of natural causes.");
              // Reduce civil war probability if TV leader died of natural causes!
              if (globalViolenceCounter < 5) {
                globalViolenceCounter = 0;
              } else {
                globalViolenceCounter -= 5;
              }
              if (attitude[VIEW_TERRAVITAE] > 50) {
                if (ns.leadersex == GENDER_MALE) {
                  story.append(
                    " He will be missed by all well-thinking Americans.",
                  );
                } else {
                  story.append(
                    " She will be missed by all well-thinking Americans.",
                  );
                }
              }
            case TVDEATH_RECAPTURED:
              moviechance = 50;
              moviegenre = GENRE_MYSTERY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              globalViolenceCounter += 5;
              offendedTerravitae++;
              story.append("Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " was kidnapped by the LCS, but then recaptured by the police yesterday. However, ",
              );
              if (ns.leadersex == GENDER_MALE) {
                story.append("his ");
              } else {
                story.append("her ");
              }
              story.append("current whereabouts are now unknown. ");
              if (attitude[VIEW_POLICEBEHAVIOR] > 50) {
                story.append(
                  "Rumors already abound that the police engaged in extra-legal justice.",
                );
              } else if (attitude[VIEW_TERRAVITAE] < 25) {
                story.append(
                  "Perhaps the police did the right thing despite what the LCS tried.",
                );
              }
            case TVDEATH_SNIPER:
              moviechance = 50;
              moviegenre = GENRE_WAR;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              globalViolenceCounter += 5;
              story.append("An LCS source claims that Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(" was shot by a police sniper during a siege of ");
              story.append(locations[ns.loc].name.toString());
              story.append(
                " yesterday. An investigation is ongoing as to whether the sniper knew whom he was shooting, or if ",
              );
              story.append(ns.leaderName.toString());
              story.append(" was mistaken for another LCS member.");
              changePublicOpinion(
                VIEW_POLICEBEHAVIOR,
                (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                1,
                75,
              );
            case TVDEATH_STARVATION:
              moviechance = 50;
              moviegenre = GENRE_WESTERN;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              offendedTerravitae++;
              story.append("An LCS source claims that Terra Vitae leader ");
              story.append(ns.leaderName.toString());
              story.append(
                " died of complications from starvation yesterday during a police siege of ",
              );
              story.append(locations[ns.loc].name.toString());
              story.append(". ");
              changePublicOpinion(
                VIEW_POLICEBEHAVIOR,
                (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                1,
                75,
              );
            case TVDEATH_TRAP:
              moviechance = 50;
              moviegenre = GENRE_SUPERHERO;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_SUPERHUMANS;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              story.append("Our brave hero");
              if (ns.leadersex == GENDER_FEMALE) {
                story.append("ine");
              }
              story.append(" ");
              story.append(ns.leaderName.toString());
              story.append(
                " died valiantly in an attempt to defeat an evil supervillain today. Reports say that ",
              );
              if (ns.leadersex == GENDER_MALE) {
                story.append("he ");
              } else {
                story.append("she ");
              }
              story.append(
                "was caught in a vicious trap and killed. America is mourning ",
              );
              if (ns.leadersex == GENDER_MALE) {
                story.append("his ");
              } else {
                story.append("her ");
              }
              story.append("loss.");
              changePublicOpinion(VIEW_TERRAVITAE, 25, 1, 100);
            default:
              moviechance = 50;
              moviegenre = GENRE_MYSTERY;
              movieprotagonist = VIEW_TERRAVITAE;
              moviesetting = VIEW_POLICEBEHAVIOR;
              moviealign = ALIGN_ARCHCONSERVATIVE;
              if (ns.deathType >= TVDEATH_SIEGE_SURRENDER) {
                story.append("The body of Terra Vitae leader ");
                story.append(ns.leaderName.toString());
                story.append(" was found dead in ");
                story.append(locations[ns.loc].name.toString());
                story.append(" yesterday. Evidence indicates that ");
                if (ns.leadersex == GENDER_MALE) {
                  story.append("he ");
                } else {
                  story.append("she ");
                }
                story.append(
                  "was executed by enemies of the radical polital group known as the Liberal Crime Squad. ",
                );
                story.append(ns.leaderName.toString());
                switch (ns.deathType) {
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_POLICE):
                    story.append(
                      " and all of the other victims had been handcuffed and then shot in the back.",
                    );
                    moviesetting = VIEW_POLICEBEHAVIOR;
                    changePublicOpinion(
                      VIEW_POLICEBEHAVIOR,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_CIA):
                    story.append(
                      " and all of the other victims had been shot in the head. Most were unidentifiable as their facial features had been somehow removed. ",
                    );
                    moviesetting = VIEW_INTELLIGENCE;
                    story.append(locations[ns.loc].name.toString());
                    story.append(" was identified only because of ");
                    if (ns.leadersex == GENDER_MALE) {
                      story.append("his ");
                    } else {
                      story.append("her ");
                    }
                    story.append("body.");
                    changePublicOpinion(
                      VIEW_INTELLIGENCE,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_HICKS):
                    moviesetting = VIEW_AMRADIO;
                    story.append(
                      " was beaten, stabbed with multiple puncturing weapons, and mutilated. The weapons appear to have been various farm implments.",
                    );
                    changePublicOpinion(
                      VIEW_FOOD,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_CORPORATE):
                    moviesetting = VIEW_CORPORATECULTURE;
                    story.append(
                      " and all of the other victims had been shot in the back and then in the head with a medium-calibre assault rifle.",
                    );
                    changePublicOpinion(
                      VIEW_CORPORATECULTURE,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_CCS):
                    moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                    story.append(
                      " appears to have been raped, mutilated, and then shot in the head with a large-calibre pistol.",
                    );
                    changePublicOpinion(
                      VIEW_CONSERVATIVECRIMESQUAD,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_FIREMEN):
                    moviesetting = VIEW_FREESPEECH;
                    story.append(
                      " is unknown to have actually died in the event, because ",
                    );
                    if (ns.leadersex == GENDER_MALE) {
                      story.append("his ");
                    } else {
                      story.append("her ");
                    }
                    story.append(
                      "body was not identifiable, as all of the bodies were turned into charred meat by the fire.",
                    );
                    changePublicOpinion(
                      VIEW_FREESPEECH,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_ICA):
                    moviesetting = VIEW_CEOSALARY;
                    story.append(
                      " was shot in the forehead at point blank range. There appears to have been no indication of a struggle.",
                    );
                    changePublicOpinion(
                      VIEW_CORPORATECULTURE,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_CHURCH):
                    if (laws[LAW_RELIGION] == -2) {
                      moviesetting = VIEW_RELIGION;
                      story.append(
                        " appears to have been sacrificed to evil powers. Religious symbols are everywhere. It looks as if someone asked the good Lord to smite ",
                      );
                      if (ns.leadersex == GENDER_MALE) {
                        story.append("him, ");
                      } else {
                        story.append("her, ");
                      }
                      story.append(
                        "but, after He refused, the killer summoned up demons instead.",
                      );
                      changePublicOpinion(
                        VIEW_RELIGION,
                        (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                        1,
                        75,
                      );
                    } else {
                      moviesetting = VIEW_CABLENEWS;
                      story.append(
                        " was beaten, stabbed with multiple puncturing weapons, and mutilated. The weapons appear to have been various farm implments.",
                      );
                      changePublicOpinion(
                        VIEW_FOOD,
                        (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                        1,
                        75,
                      );
                    }
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_MAFIA):
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_GANGS):
                    moviesetting = VIEW_DRUGS;
                    story.append(
                      " and all of the other victims were kneeling and then shot in the back of the head repeatedly with pistols, then dumped.",
                    );
                    changePublicOpinion(
                      VIEW_DRUGS,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_SUPERHEROES):
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_SUPERCRIMINALS):
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_SUPERVILLAIN):
                    moviesetting = VIEW_SUPERHUMANS;
                    story.append(
                      " appears to have been beaten with superhuman strength and possibly also cooked by powerful energy.",
                    );
                    changePublicOpinion(
                      VIEW_SUPERHUMANS,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_TERRAVITAE):
                    moviesetting = VIEW_ATHLETICS;
                    story.append(
                      " was shot cleanly with a small-caliber pistol at close range, and was apparently standing.",
                    );
                  case const (TVDEATH_SIEGE_SURRENDER + SIEGE_MURDERERS):
                    moviesetting = VIEW_GUNCONTROL;
                    story.append(
                      " was shot twice in the chest, and then left dead along with the other victims.",
                    );
                    changePublicOpinion(
                      VIEW_GUNCONTROL,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                  case const (TVDEATH_SIEGE_SURRENDER +
                      SIEGE_REVOLUTIONARYARMY):
                    moviesetting = VIEW_CONSERVATIVECRIMESQUAD;
                    story.append(
                      " was shot five times in the chest, and once in the side of ",
                    );
                    if (ns.leadersex == GENDER_MALE) {
                      story.append("his ");
                    } else {
                      story.append("her ");
                    }
                    story.append("head.");
                    changePublicOpinion(
                      VIEW_CONSERVATIVECRIMESQUAD,
                      (attitude[VIEW_TERRAVITAE] - 50) ~/ 2,
                      1,
                      75,
                    );
                }
                break;
              }
          }
          generateFiller(story, 200);
          displayNewsStory(story, storyxS, storyxE, y);
          break;
        }
    }
    int c = 0;
    do {
      c = await getKey();
    } while (c != Key.x && c != ESC && c != ENTER && c != SPACEBAR);
    await checkMovieInspiration(
      moviechance,
      moviegenre,
      movieprotagonist,
      moviesetting,
      moviealign,
      INSPIRATION_NEWS,
      -1,
      1,
    );
    // Armies cleared here as they need to be announced!
    if (cleararmies != 0) {
      for (int a = 0; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
        if (revolutionaryArmies[a].mapcoverage == 0 &&
            revolutionaryArmies[a].strength <= 0) {
          removeEntry(revolutionaryArmies, a);
          a = -1;
        }
      }
      await armyEndCheck(false);
    }
  }

  void displayCenteredNewsFont(String str, int y) {
    int width = -1;
    int s = 0;
    for (s = 0; s < str.length; s++) {
      if (str.codeUnitAt(s) >= upperA && str.codeUnitAt(s) <= upperZ) {
        width += 6;
      } else if (str.codeUnitAt(s) == 39) {
        width += 4;
      } else {
        width += 3;
      }
    }
    int x = 39 - width ~/ 2;
    for (s = 0; s < str.length; s++) {
      if (str.codeUnitAt(s) >= upperA && str.codeUnitAt(s) <= upperZ ||
          str.codeUnitAt(s) == 39) {
        int p = 0;
        if (str.codeUnitAt(s) >= upperA && str.codeUnitAt(s) <= upperZ) {
          p = str.codeUnitAt(s) - upperA;
        } else {
          p = 26;
        }
        int lim = 6;
        if (str.codeUnitAt(s) == 39) {
          lim = 4;
        }
        if (s == str.length - 1) {
          lim--;
        }
        for (int x2 = 0; x2 < lim; x2++) {
          for (int y2 = 0; y2 < 7; y2++) {
            move(y + y2, x + x2);
            if (x2 == 5) {
              setColor(COLOR_WHITE, COLOR_WHITE, false, false);
              addChar(Key.space);
            } else {
              drawCell(bigLetters, p, x2, y2);
            }
          }
        }
        x += lim;
      } else {
        setColor(COLOR_WHITE, COLOR_WHITE, false, false);
        for (int x2 = 0; x2 < 3; x2++) {
          for (int y2 = 0; y2 < 7; y2++) {
            move(y + y2, x + x2);
            addChar(Key.space);
          }
        }
        x += 3;
      }
    }
  }

  void displayCenteredSmallNews(String str, int y) {
    final x = 39 - (str.length - 1 >> 1);
    move(y, x);
    setColor(COLOR_BLACK, COLOR_WHITE, false, false);
    addText(str);
  }

  void displayNewsPicture(int p, int y) {
    for (int x2 = 0; x2 < 78; x2++) {
      for (int y2 = 0; y2 < 15; y2++) {
        if (y + y2 > 24) {
          break;
        }
        move(y + y2, 1 + x2);
        drawCell(newsPic, p, x2, y2);
      }
    }
  }

  void displayNewsStory(
    FixedText story,
    List<int> storyxS,
    List<int> storyxE,
    int y,
  ) {
    final text = <FixedText>[];
    final centered = <int>[];
    final rows = <int>[];
    int totalwidth = 0;
    int curpos = 0;
    int addstrcur = 0;
    final addstring = FixedText(500);
    int localContent = 0;
    int cury = y;
    int length = 0;
    int endparagraph = 0;
    int iscentered = 0;
    int i = 0;
    while (curpos < story.length && cury < 25) {
      localContent = 0;
      totalwidth = 0;
      addstrcur = 0;
      length = storyxE[cury] - storyxS[cury] + 1;
      if (length <= 0) {
        cury++;
        if (endparagraph > 0) {
          endparagraph--;
        }
        continue;
      }
      for (i = curpos; i < story.length; i++) {
        if (story[i] == 38 && story[i + 1] != 38) {
          i++;
          if (story[i] == Key.c) {
            iscentered = 1;
          }
          if (story[i] == Key.r) {
            localContent = 1;
            i++;
            addstrcur += 1;
            addstring[addstrcur - 1] = Key.space;
            addstring[addstrcur] = 0;
            endparagraph = 1;
            break;
          }
        } else {
          localContent = 1;
          final charStart = i;
          if (story[i] == 38) {
            i++;
          }
          addstring[addstrcur] = story[i];
          addstring[addstrcur + 1] = 0;
          totalwidth++;
          if (totalwidth > length) {
            // The first word can be wider than a column beside an ad.
            // Carry its suffix forward, keeping escaped && pairs intact.
            final split = addstring.toString().lastIndexOf(' ');
            if (split <= 0) {
              i = charStart;
            } else {
              while (i > curpos && story[i] != Key.space) {
                i--;
              }
              addstrcur = split;
            }
            while (i < story.length && story[i] == Key.space) {
              i++;
            }
            addstring[addstrcur] = 0;
            break;
          }
          addstrcur++;
        }
      }
      if (i == story.length) {
        addstring[addstrcur] = 0;
      }
      if (addstring.length != 0 && localContent != 0) {
        int words = 0;
        int silent = 1;
        final spacex = <int>[];
        for (int s2 = 0; s2 < addstring.length; s2++) {
          if (addstring[s2] == Key.space) {
            if (silent == 0) {
              silent = 1;
              words++;
              spacex.add(s2);
            }
          } else {
            if (silent != 0) {
              words++;
              silent = 0;
            }
          }
        }
        while (endparagraph == 0 &&
            words > 1 &&
            addstring.length < length &&
            iscentered == 0) {
          final csp = rng.pick(spacex);
          for (int x = 0; x < spacex.length; x++) {
            if (spacex[x] > csp) {
              spacex[x]++;
            }
          }
          final l = addstring.length;
          for (int s = l + 1; s > csp; s--) {
            addstring[s] = addstring[s - 1];
          }
        }
        final news = FixedText(addstring.length + 1);
        news.setText(addstring.toString());
        text.add(news);
        centered.add(iscentered);
        rows.add(cury);
        cury++;
        if (endparagraph > 0) {
          endparagraph--;
          iscentered = 0;
        }
      }
      curpos = i;
    }
    setColor(COLOR_BLACK, COLOR_WHITE, false, false);
    for (int t = 0; t < text.length; t++) {
      if (rows[t] >= 25) {
        break;
      }
      if (text[t][text[t].length - 1] == Key.space) {
        text[t][text[t].length - 1] = 0;
      }
      if (centered[t] != 0) {
        move(
          rows[t],
          storyxS[rows[t]] + storyxE[rows[t]] - text[t].length + 1 >> 1,
        );
      } else {
        move(rows[t], storyxS[rows[t]]);
      }
      addText(text[t]);
    }
    text.clear();
  }

  void generateFiller(FixedText story, int amount) {
    story.append("&r${cityName()} - ");
    for (int par = 0; amount > 0; amount--) {
      par++;
      for (int i = 0; i < rng.draw(10) + 3; i++) {
        story.append("~");
      }
      if (amount > 1) {
        story.append(" ");
      }
      if (par >= 50 && rng.draw(5) == 0 && amount > 20) {
        par = 0;
        story.append("&r  ");
      }
    }
    story.append("&r");
  }

  NewsStory? newMajorEvent() {
    final ns = NewsStory();
    ns.type = NEWSSTORY_MAJOREVENT;
    while (true) {
      ns.view = rng.draw(VIEWNUM - 4);
      ns.positive = rng.draw(2);
      // Skip issues that we have no news stories for
      if (ns.view == VIEW_IMMIGRATION) {
        continue;
      }
      if (ns.view == VIEW_DRUGS) {
        continue;
      }
      if (ns.view == VIEW_MILITARY) {
        continue;
      }
      if (ns.view == VIEW_CIVILRIGHTS) {
        continue;
      }
      if (ns.view == VIEW_TORTURE) {
        continue;
      }
      // BEGIN Terra Vitae New Issues (none of these have news stories yet - we need both positive and negative)
      if (ns.view == VIEW_FOOD) {
        continue;
      }
      if (ns.view == VIEW_PATRIOTISM) {
        continue;
      }
      if (ns.view == VIEW_WOMEN) {
        continue;
      }
      if (ns.view == VIEW_ATHLETICS) {
        continue;
      }
      if (ns.view == VIEW_ELECTIONS) {
        continue;
      }
      if (ns.view == VIEW_BIODIVERSITY) {
        continue;
      }
      if (ns.view == VIEW_RELIGION) {
        continue;
      }
      if (ns.view == VIEW_AMERINDIANS) {
        continue;
      }
      if (ns.view == VIEW_SUPERHUMANS) {
        continue;
      }
      if (ns.view == VIEW_UNITEDNATIONS) {
        continue;
      }
      // News stories that don't apply when the law is extreme -- covering
      // nuclear power when it's banned, police corruption when it doesn't
      // exist, out of control pollution when it's under control, etc.
      if (ns.positive != 0) {
        if (ns.view == VIEW_SEXUALFREEDOM && laws[LAW_SEXUALFREEDOM] == -2) {
          continue;
        }
        if (ns.view == VIEW_DEATHPENALTY && laws[LAW_DEATHPENALTY] == 2) {
          continue;
        }
        if (ns.view == VIEW_NUCLEARPOWER && laws[LAW_NUCLEARPOWER] == 2) {
          continue;
        }
        if (ns.view == VIEW_ANIMALRESEARCH && laws[LAW_ANIMALRESEARCH] == 2) {
          continue;
        }
        if (ns.view == VIEW_POLICEBEHAVIOR && laws[LAW_POLICEBEHAVIOR] == 2) {
          continue;
        }
        if (ns.view == VIEW_INTELLIGENCE && laws[LAW_PRIVACY] == 2) {
          continue;
        }
        if (ns.view == VIEW_SWEATSHOPS && laws[LAW_LABOR] == 2) {
          continue;
        }
        if (ns.view == VIEW_POLLUTION && laws[LAW_POLLUTION] >= 1) {
          continue;
        }
        if (ns.view == VIEW_CORPORATECULTURE && laws[LAW_CORPORATE] == 2) {
          continue;
        }
        if (ns.view == VIEW_CEOSALARY && laws[LAW_CORPORATE] == 2) {
          continue;
        }
      } else {
        if (ns.view == VIEW_SEXUALFREEDOM && laws[LAW_SEXUALFREEDOM] < 2) {
          continue;
        }
        if (ns.view == VIEW_AMRADIO && laws[LAW_FREESPEECH] == -2) {
          continue;
        }
        if (ns.view == VIEW_ANIMALRESEARCH && laws[LAW_ANIMALRESEARCH] == 2) {
          continue;
        }
      }
      break;
    }
    if (ns.positive != 0) {
      changePublicOpinion(ns.view, 20, 0, 100);
    } else {
      changePublicOpinion(ns.view, -20, 0, 100);
    }
    publicInterest[ns.view] += 50;
    return ns;
  }

  bool isGuardianWriter(Creature writer) =>
      writer.activity.type == ACTIVITY_WRITE_GUARDIAN &&
      writer.location >= 0 &&
      writer.location < locations.length &&
      writer.isActiveLiberal() &&
      locations[writer.location].compoundWalls & COMPOUND_PRINTINGPRESS != 0;

  int liberalGuardianWritingPower() {
    int power = 0;
    for (int i = 0; i < pool.length; i++) {
      if (pool[i].alive && pool[i].activity.type == ACTIVITY_WRITE_GUARDIAN) {
        if (isGuardianWriter(pool[i])) {
          pool[i].train(SKILL_WRITING, rng.draw(3), 99);
          power += pool[i].skillRoll(SKILL_WRITING);
        } else {
          pool[i].activity.type = ACTIVITY_NONE;
        }
      }
    }
    return power;
  }

  NewsStory? ccsStrikesStory() {
    // Skip the attack if there is no eligible site. Keep the stock random
    // draws whenever there is a target.
    if (!locations.any((site) => site.renting == RENTING_NOCONTROL)) {
      return null;
    }
    final ns = NewsStory();
    // Chance of CCS squad wipe
    if (rng.draw(10) != 0) {
      ns.type = NEWSSTORY_CCS_SITE;
    } else {
      ns.type = NEWSSTORY_CCS_KILLED_SITE;
    }
    // Chance of positive CCS story
    ns.positive = 1;
    do {
      ns.loc = rng.draw(locations.length);
    } while (locations[ns.loc].renting != RENTING_NOCONTROL);
    return ns;
  }

  Future<NewsStory?> ccsStrikesPlotStory(
    int siteType,
    int city,
    int successful,
    int spin,
  ) async {
    final ns = NewsStory();
    int i = 0;
    for (i = 0; i.toUnsigned(32) < locations.length; i++) {
      if (locations[i].type == siteType && locations[i].city == city) {
        ns.loc = i;
        break;
      }
    }
    // Did not find the city
    if (i == locations.length) {
      addText(
        "Warning: site given for CCS plot story does not exist in city given.",
      );
      await readKey();
      ns.loc = rng.draw(locations.length);
    }
    if (successful != 0) {
      ns.type = NEWSSTORY_CCS_SITE;
    } else {
      ns.type = NEWSSTORY_CCS_KILLED_SITE;
    }
    if (spin > 0) {
      ns.positive = 1;
    } else if (spin < 0) {
      ns.positive = 0;
    }
    return ns;
  }

  NewsStory? ccsExposureStory() {
    final ns = NewsStory();
    ns.type = NEWSSTORY_CCS_NOBACKERS;
    ns.priority = 8000;
    ccsExposure = CCSEXPOSURE_NOBACKERS;
    // arrest seventeen representatives and eight senators
    int arrestsleft = 8;
    for (int i = 0; i < SENATENUM; i++) {
      if ((senate[i] == -2 || senate[i] == -1) && rng.draw(4) == 0) {
        senate[i] = ALIGN_ELITELIBERAL;
        arrestsleft--;
        if (arrestsleft <= 0) {
          break;
        }
      }
    }
    arrestsleft = 17;
    for (int i = 0; i < HOUSENUM; i++) {
      if ((house[i] == -2 || house[i] == -1) && rng.draw(4) == 0) {
        house[i] = ALIGN_ELITELIBERAL;
        arrestsleft--;
        if (arrestsleft <= 0) {
          break;
        }
      }
    }
    // change police regulation issue to be more liberal
    laws[LAW_POLICEBEHAVIOR] += 2;
    if (laws[LAW_POLICEBEHAVIOR] > ALIGN_ELITELIBERAL) {
      laws[LAW_POLICEBEHAVIOR] = ALIGN_ELITELIBERAL;
    }
    changePublicOpinion(VIEW_POLICEBEHAVIOR, 50, 1, 100);
    changePublicOpinion(VIEW_CONSERVATIVECRIMESQUAD, 50, 1, 100);
    return ns;
  }

  Future<NewsStory?> ccsFbiRaidStory() async {
    final ns = NewsStory();
    ns.type = NEWSSTORY_CCS_DEFEATED;
    ns.priority = 8000;
    endGameState = ENDGAME_CCS_DEFEATED;
    // arrest or kill ccs sleepers
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].flag & CREATUREFLAG_SLEEPER != 0) {
        if (pool[p].type == CREATURE_CCS_VIGILANTE ||
            pool[p].type == CREATURE_CCS_ARCHCONSERVATIVE ||
            pool[p].type == CREATURE_CCS_MOLOTOV ||
            pool[p].type == CREATURE_CCS_SNIPER) {
          pool[p].flag &= ~CREATUREFLAG_SLEEPER;
          criminalize(pool[p], LAWFLAG_RACKETEERING);
          await captureCreature(pool[p], arrestSite: pool[p].workLocation);
        }
      }
    }
    // hide ccs safehouses
    for (int l = 0; l < locations.length; l++) {
      if (locations[l].renting == RENTING_CCS) {
        locations[l].renting = RENTING_NOCONTROL;
        locations[l].hidden = true;
      }
    }
    // go militarized police
    changePublicOpinion(VIEW_POLICEBEHAVIOR, -20, 1, 100);
    return ns;
  }

  // new funtion for Terra Vitae mod, not in vanilla game
  NewsStory? tvLeaderDiesStory(Creature? leader, int circumstance) {
    final currentstory = NewsStory();
    int i = 0;
    currentstory.type = NEWSSTORY_TV_LEADER_KILLED;
    currentstory.view = VIEW_TERRAVITAE;
    currentstory.leadersex = leader!.genderConservative;
    currentstory.deathType = circumstance;
    currentstory.leaderName.setText(leader.properName.toString());
    currentstory.loc = curSite;
    // Cause of death determines spin on the story.
    switch (circumstance) {
      case TVDEATH_ABANDON_LCS:
      case TVDEATH_DEAD_IN_PRISON:
      case TVDEATH_EXECUTED_JUSTICE:
        break;
      case TVDEATH_AIRFORCE:
      case TVDEATH_CARBOMB:
      case TVDEATH_SNIPER:
      case TVDEATH_STARVATION:
        break;
      case TVDEATH_BURNED:
      case TVDEATH_BLED_OUT:
      case TVDEATH_COMBAT_SHOT_HEAD:
      case TVDEATH_COMBAT_SHOT_HEART:
        // Is TV leader an LCS member?
        for (i = 0; i.toUnsigned(32) < pool.length; i++) {
          if (pool[i].id == leader.id) {
            currentstory.positive = 1;
            break;
          }
        }
        if (i == pool.length) {
          if (leader.align == ALIGN_CONSERVATIVE) {
            currentstory.crime.add(CRIME_KILLEDSOMEBODY);
            currentstory.positive =
                attitude[VIEW_LIBERALCRIMESQUADPOS] + 25 >
                    attitude[VIEW_TERRAVITAE]
                ? 1
                : 0;
          } else {
            currentstory.crime.add(CRIME_ATTACKED_MISTAKE);
            currentstory.crime.add(CRIME_KILLEDSOMEBODY);
            currentstory.positive = 0;
          }
        }
        if (locations[curSite].siege.siege != 0) {
          currentstory.siegetype = locations[curSite].siege.siegetype;
        } else {
          currentstory.siegetype = -1;
        }
      case TVDEATH_SECRET_BURNED:
      case TVDEATH_SECRET_BLEDOUT:
      case TVDEATH_SECRET_SHOT_HEAD:
      case TVDEATH_SECRET_SHOT_HEART:
        currentstory.positive = 0;
      case TVDEATH_CAR_CRASH:
      case TVDEATH_KIDNAP_CAR_CRASH:
        break;
      case TVDEATH_CONVERTED:
        break;
      case TVDEATH_EXECUTED_ELEGANT:
      case TVDEATH_EXECUTED_LCS:
        currentstory.claimed = 1;
        currentstory.positive =
            attitude[VIEW_LIBERALCRIMESQUADPOS] - 50 > attitude[VIEW_TERRAVITAE]
            ? 1
            : 0;
      case TVDEATH_INJURIES:
        break;
      case TVDEATH_INTERROGATION:
      case TVDEATH_SUICIDE:
        break;
      case TVDEATH_KILLED_DURING_ARREST:
        currentstory.positive = attitude[VIEW_TERRAVITAE] > 30 ? 1 : 0;
      case TVDEATH_OLD_AGE:
        break;
      case TVDEATH_RECAPTURED:
        break;
    }
    return currentstory;
  }

  void civilWarPoliceDefeated(int defeattype) {
    final currentstory = NewsStory();
    currentstory.type = NEWSSTORY_FACTIONDEFEAT_POLICE;
    currentstory.claimed = defeattype;
    currentstory.priority = 7999;
    newsStories.add(currentstory);
  }

  Future<void> factionDefeatNewsStory(int factionid, int degree) async {
    final currentstory = NewsStory();
    if (factionid == NEWSSTORY_FACTIONDEFEAT_CCS && degree == 2) {
      newsStories.add((await ccsFbiRaidStory())!);
    } else {
      currentstory.type = factionid;
      currentstory.claimed = degree;
      currentstory.priority = (6 + degree) * 1000;
      newsStories.add(currentstory);
    }
  }
}
