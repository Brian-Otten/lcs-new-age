// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension MonthlyMoviesRules on TerraSimulation {
  Future<String> nameCreatureType(int creaturetype) async {
    localCreature ??= Creature(this);

    await makeCreature(localCreature!, creaturetype);
    switch (creaturetype) {
      case CREATURE_CORPORATE_CEO:
        return "CEO";
      case CREATURE_PRISONER:
        return "Prisoner";
      case CREATURE_AMERINDIAN_CITIZEN:
        return "Amerindian Citizen";
      case CREATURE_AMERINDIAN_POLICE:
        return "Amerindian Police";
      case CREATURE_AMERINDIAN_SHAMAN:
        return "Amerindian Shaman";
      case CREATURE_MAFIA_DON:
        return "Mafia Don";
      case CREATURE_MAFIA_HITMAN:
        return "Mafia Hitman";
      case CREATURE_MAFIA_YOYIMBO:
        return "Yakuza Enforcer";
      case CREATURE_AGENCYASSASSIN:
        return "Agency Assassin";
      case CREATURE_TERRAVITAE_STUDENT:
        return "Terra Vitae Student";
      case CREATURE_TERRAVITAE_AGENT:
        return "Terra Vitae Agent";
      case CREATURE_TERRAVITAE_SPOUSE:
        return "Terra Vitae Spouse";
      default:
        return localCreature!.name.toString();
    }
  }

  Future<void> recordMonth() async {
    int i = 0;
    int basecount = 0;
    // First, print the month and year
    terraVitaeRecord!.write(formatText("Pass Month:\t%d\t%d\n", [month, year]));
    // Second, print everybody in the LCS
    terraVitaeRecord!.write("BeginLCSMembers\n");
    for (i = 0; i.toUnsigned(32) < pool.length; i++) {
      terraVitaeRecord!.write(
        formatText("%s\n", [
          await recordCreature(pool[i], MEETING_TYPE_ALREADYLCS, 0),
        ]),
      );
    }
    for (i = 0; i < recruits.length; i++) {
      terraVitaeRecord!.write(
        formatText("%s\n", [
          await recordCreature(
            recruits[i].recruit!,
            MEETING_TYPE_RECRUITMEET,
            getPoolCreature(recruits[i].recruiterId),
          ),
        ]),
      );
    }
    for (i = 0; i < dates.length; i++) {
      for (int j = 0; j < dates[i].date.length; j++) {
        terraVitaeRecord!.write(
          formatText("%s\n", [
            await recordCreature(
              dates[i].date[j],
              MEETING_TYPE_DATE,
              getPoolCreature(dates[i].macId),
            ),
          ]),
        );
        terraVitaeRecord!.write("\n");
      }
    }
    terraVitaeRecord!.write("EndLCSMembers\n");
    // Laws
    terraVitaeRecord!.write("BeginLaws\n");
    for (i = 0; i < LAWNUM; i++) {
      terraVitaeRecord!.write(formatText("%s\t%d\n", [getLaw(i), laws[i]]));
    }
    terraVitaeRecord!.write("EndLaws\n");
    // Views
    terraVitaeRecord!.write("BeginViews\n");
    for (i = 0; i < VIEWNUM; i++) {
      if (i == VIEW_LIBERALCRIMESQUAD) {
        terraVitaeRecord!.write(formatText("LCS fame\t%d\n", [attitude[i]]));
      } else if (i == VIEW_LIBERALCRIMESQUADPOS) {
        terraVitaeRecord!.write(
          formatText("LCS position\t%d\n", [attitude[i]]),
        );
      } else if (i == VIEW_CONSERVATIVECRIMESQUAD) {
        if (endGameState == ENDGAME_NONE) {
          terraVitaeRecord!.write(formatText("%s\t0\n", [getView(i, true)]));
        } else if (endGameState == ENDGAME_CCS_DEFEATED) {
          terraVitaeRecord!.write(formatText("%s\t100\n", [getView(i, true)]));
        } else {
          terraVitaeRecord!.write(
            formatText("%s\t%d\n", [getView(i, true), attitude[i]]),
          );
        }
      } else {
        terraVitaeRecord!.write(
          formatText("%s\t%d\n", [getView(i, true), attitude[i]]),
        );
      }
    }
    terraVitaeRecord!.write("EndViews\n");
    // House
    terraVitaeRecord!.write("House\t");
    for (i = 0; i < HOUSENUM; i++) {
      switch (house[i]) {
        case ALIGN_ARCHCONSERVATIVE:
          terraVitaeRecord!.write("C");
        case ALIGN_CONSERVATIVE:
          terraVitaeRecord!.write("c");
        case ALIGN_MODERATE:
          terraVitaeRecord!.write("m");
        case ALIGN_LIBERAL:
          terraVitaeRecord!.write("l");
        case ALIGN_ELITELIBERAL:
          terraVitaeRecord!.write("L");
        case ALIGN_STALINIST:
          terraVitaeRecord!.write("S");
      }
    }
    // Senate
    terraVitaeRecord!.write("Senate\t");
    for (i = 0; i < SENATENUM; i++) {
      switch (senate[i]) {
        case ALIGN_ARCHCONSERVATIVE:
          terraVitaeRecord!.write("C");
        case ALIGN_CONSERVATIVE:
          terraVitaeRecord!.write("c");
        case ALIGN_MODERATE:
          terraVitaeRecord!.write("m");
        case ALIGN_LIBERAL:
          terraVitaeRecord!.write("l");
        case ALIGN_ELITELIBERAL:
          terraVitaeRecord!.write("L");
        case ALIGN_STALINIST:
          terraVitaeRecord!.write("S");
      }
    }
    terraVitaeRecord!.write("\n");
    // Executive
    terraVitaeRecord!.write("BeginExecutive\n");
    terraVitaeRecord!.write(
      formatText("President\t%d\t%s\t%d\n", [
        executive[0],
        execName[0],
        presParty,
      ]),
    );
    terraVitaeRecord!.write(
      formatText("VP\t%d\t%s\n", [executive[1], execName[1]]),
    );
    terraVitaeRecord!.write(
      formatText("Secretary of State\t%d\t%s\n", [executive[2], execName[2]]),
    );
    terraVitaeRecord!.write(
      formatText("Attorney General\t%d\t%s\n", [executive[3], execName[3]]),
    );
    terraVitaeRecord!.write("EndExecutive\n");
    // Supreme Court
    terraVitaeRecord!.write("BeginCourt\n");
    for (i = 0; i < COURTNUM; i++) {
      terraVitaeRecord!.write(formatText("%s\t%d\n", [courtName[i], court[i]]));
    }
    terraVitaeRecord!.write("EndCourt\n");
    // CCS
    terraVitaeRecord!.write(
      formatText("CCS Status\t%d\t%d\t%d\t", [
        endGameState,
        ccsKills,
        ccsExposure,
      ]),
    );
    i = 0;
    basecount = 0;
    for (; i.toUnsigned(32) < locations.length; i++) {
      basecount += locations[i].renting == RENTING_CCS ? 1 : 0;
    }
    terraVitaeRecord!.write(formatText("%d\n", [basecount]));
    terraVitaeRecord!.write(
      formatText("Terra Vitae Status\t%d%d\t", [
        terraVitaeHealth,
        terraVitaeJuice,
      ]),
    );
    terraVitaeRecord!.write(
      formatText("Wilderness Health\t%d\n", [wildernessHealth]),
    );
    terraVitaeRecord!.write("NEC Defeats");
    for (i = 0; i < SKILLNUM; i++) {
      terraVitaeRecord!.write(formatText("\t%d", [necDefeats[i]]));
    }
    terraVitaeRecord!.write("\n");
    // Movie characters
    terraVitaeRecord!.write("BeginMovieCharacters\n");
    for (i = 0; i.toUnsigned(32) < movieActors.length; i++) {
      terraVitaeRecord!.write(formatText("%s\t", [movieActors[i].name]));
      terraVitaeRecord!.write(formatText("%d\t", [movieActors[i].alignment]));
      terraVitaeRecord!.write(formatText("%d\t", [movieActors[i].issue]));
      terraVitaeRecord!.write(formatText("%d\t", [movieActors[i].gender]));
      terraVitaeRecord!.write(formatText("%d\t", [movieActors[i].alive]));
      terraVitaeRecord!.write(
        formatText("%d\t", [movieActors[i].preferredrole]),
      );
      terraVitaeRecord!.write(formatText("%d\t", [movieActors[i].genre]));
      terraVitaeRecord!.write(formatText("%d\n", [movieActors[i].lover]));
    }
    terraVitaeRecord!.write("EndMovieCharacters\n");
    terraVitaeRecord!.flush();
  }

  Future<String> recordCreature(
    Creature target,
    int meetingtype,
    int poolposition,
  ) async {
    int martialskill = 0;
    int i = 0;
    int mycontact = 0;
    String pointerList = '';
    Attack? usedattack;
    for (i = 0; i < 4096; i++) {
      myList[i] = 0;
    }
    myList.setText(formatText("%s\t:%s", [myList, target.name]));
    myList.setText(formatText("%s\t%d", [myList, target.genderLiberal]));
    if (meetingtype == MEETING_TYPE_ALREADYLCS) {
      i = 0;
      mycontact = -1;
      for (; i.toUnsigned(32) < pool.length; i++) {
        if (pool[i].id == target.hireId) {
          mycontact = i;
          break;
        }
      }
      if (mycontact < 0) {
        myList.setText(formatText("%s\tLeader\t-", [myList]));
      } else {
        if (target.flag & CREATUREFLAG_LOVESLAVE != 0) {
          myList.setText(formatText("%s\tLoveslave", [myList]));
        } else if (target.flag & CREATUREFLAG_BRAINWASHED != 0) {
          myList.setText(formatText("%s\tBrainwashed", [myList]));
        } else {
          myList.setText(formatText("%s\tRecruit", [myList]));
        }
        if (target.flag & CREATUREFLAG_SLEEPER != 0) {
          myList.setText(formatText("%sSleeper", [myList]));
        }
        myList.setText(formatText("%s\t%s", [myList, pool[mycontact].name]));
      }
    } else {
      // The meeting can outlive its contact until the next daily update.
      final contact = poolposition < 0 ? "-" : pool[poolposition].name;
      if (meetingtype == MEETING_TYPE_RECRUITMEET) {
        myList.setText(formatText("%s\tRecruit\t%s", [myList, contact]));
      } else if (meetingtype == MEETING_TYPE_DATE) {
        myList.setText(formatText("%s\tDate\t%s", [myList, contact]));
      } else {
        addText("TVRecordPrintCreature: bad input recruit type ");
        addText(meetingtype);
        await readKey();
        endGame(1);
      }
    }
    myList.setText(formatText("%s\t%d", [myList, target.align]));
    myList.setText(formatText("%s\t%s", [myList, target.getTypeName()]));
    myList.setText(formatText("%s\t%s", [myList, locations[target.base].name]));
    myList.setText(formatText("%s\t%s", [myList, target.getWeaponString(1)]));
    myList.setText(formatText("%s\t%s", [myList, target.getArmorString(true)]));
    for (i = 0; i < ATTNUM; i++) {
      myList.setText(
        formatText("%s\t%d", [myList, target.getAttribute(i, false)]),
      );
    }
    myList.setText(formatText("%s\t%d", [myList, target.juice]));
    myList.setText(formatText("%s\t%d", [myList, target.age]));
    usedattack = target.getWeapon().getAttack(false, false, false);
    martialskill = usedattack!.skill;
    myList.setText(formatText("%s\t%d", [myList, martialskill]));
    myList.setText(
      formatText("%s\t%d", [myList, target.getSkill(SKILL_DODGE)]),
    );
    myList.setText(
      formatText("%s\t%d", [
        myList,
        math.max(
          target.getSkill(SKILL_STEALTH),
          target.getSkill(SKILL_DISGUISE),
        ),
      ]),
    );
    myList.setText(
      formatText("%s\t%d", [myList, target.getSkill(SKILL_SEDUCTION)]),
    );
    myList.setText(
      formatText("%s\t%d", [
        myList,
        math.max(
          target.getSkill(SKILL_PERSUASION),
          target.getSkill(SKILL_PSYCHOLOGY),
        ),
      ]),
    );
    pointerList = myList.toString();
    return pointerList;
  }

  Future<void> advanceMovie(Movie? film, int canseethings) async {
    int advanceprob = 0;
    int i = 0;
    int targetopinion = 0;
    int momentaryview = 0;
    int viewdirection = 0;
    int currentoutputalignment = 0;
    int copymax = 0;
    int lcSdirector = -1;
    int lcSstar = -1;
    int violence = 0;
    int skillroll = 0;
    // Bigger budget movies take longer to produce
    if (film!.budget == 0) {
      film.budget = 1;
    }
    switch (movieFrequency) {
      case MOVIENUMBER_FREQUENT:
        advanceprob = films.length * 100000 ~/ film.budget;
      case MOVIENUMBER_COMMON:
        advanceprob = films.length * 200000 ~/ film.budget;
      case MOVIENUMBER_UNCOMMON:
        advanceprob = films.length * 400000 ~/ film.budget;
      case MOVIENUMBER_RARE:
        advanceprob = films.length * 800000 ~/ film.budget;
      case MOVIENUMBER_EXOTIC:
        advanceprob = films.length * 1600000 ~/ film.budget;
      case MOVIENUMBER_NEVER:
        advanceprob = films.length * 3200000 ~/ film.budget;
    }
    // Handle whether a movie moves on or not
    if (rng.draw(100) < advanceprob &&
        film.releasestage < MOVIERELEASE_THEATERS) {
      clearMessageArea(true);
      move(1, 0);
      gameLog.newline();
      film.releasestage++;
      if (film.releasestage < MOVIERELEASE_THEATERS) {
        addText("Movie ", gameLog);
        addText(film.identifier, gameLog);
        switch (film.releasestage) {
          case MOVIERELEASE_WRITING:
            addText(
              " has had a script writer hired and the script is now being drafted.",
              gameLog,
            );
            film.initialpublicopinion =
                publicMood(LAW_MOOD) > publicMood(LAW_STALIN)
                ? publicMood(LAW_STALIN)
                : publicMood(LAW_MOOD);
            await assignMovieDirectorAndStar(film, canseethings);
            if (canseethings != 0) {
              await acknowledgeRaw(
                "Movie #${film.identifier} entered production.",
              );
            }
          case MOVIERELEASE_SHOOTING:
            addText(" is now shooting film.", gameLog);
            if (canseethings != 0) {
              await acknowledgeRaw(
                "Movie #${film.identifier} started filming.",
              );
            }
          case MOVIERELEASE_EDITING:
            addText(
              " has finished shooting and film is now being edited.",
              gameLog,
            );
            if (canseethings != 0) {
              await acknowledgeRaw(
                "Movie #${film.identifier} entered editing.",
              );
            }
          default:
            addText(
              " Advance_Movie: a state that should not be possible called ",
              gameLog,
            );
            addText(film.releasestage, gameLog);
            addText(" has been reached! Report bug!", gameLog);
            await readKey();
            return;
        }
      } else {
        addText("This month, ", gameLog);
        switch (film.genre) {
          case GENRE_ACTION:
            addText("an action movie was released. ", gameLog);
            violence = 5;
          case GENRE_ADVENTURE:
            addText("an adventure movie was released. ", gameLog);
            violence = 2;
          case GENRE_COMEDY:
            addText("a comedy movie was released. ", gameLog);
            violence = 1;
          case GENRE_DISASTER:
            addText("a disaster movie was released. ", gameLog);
            violence = 1;
          case GENRE_DRAMA:
            addText("a dramatic movie was released. ", gameLog);
            violence = 1;
          case GENRE_FANTASY:
            addText("a fantasy movie was released. ", gameLog);
            violence = 2;
          case GENRE_HORROR:
            addText("a horror movie was released. ", gameLog);
            violence = 1;
          case GENRE_MARTIALARTS:
            addText("a martial arts film was released. ", gameLog);
            violence = 2;
          case GENRE_MONSTER:
            addText("a monster movie was released. ", gameLog);
            violence = 1;
          case GENRE_MYSTERY:
            addText("a mystery was released. ", gameLog);
            violence = 1;
          case GENRE_NOIR:
            addText("a film noir was released. ", gameLog);
            violence = 3;
          case GENRE_PORNOGRAPHY:
            addText("a pornographic movie was released. ", gameLog);
            violence = 0;
          case GENRE_ROMANCE:
            addText("a romantic movie was released. ", gameLog);
            violence = 0;
          case GENRE_SCIFI:
            addText("a science fiction movie was released. ", gameLog);
            violence = 4;
          case GENRE_SPACEOPERA:
            addText("a space opera was released. ", gameLog);
            violence = 4;
          case GENRE_SPY:
            addText("a spy thriller was released. ", gameLog);
            violence = 5;
          case GENRE_SUPERHERO:
            addText("a superhero movie was released. ", gameLog);
            violence = 4;
          case GENRE_WAR:
            addText("a war movie was released. ", gameLog);
            violence = 10;
          case GENRE_WESTERN:
            addText("a western was released. ", gameLog);
            violence = 3;
          default:
            host.log(
              formatText("Advance_Movie: genre %d not found!\n", [film.genre]),
            );
            violence = 0;
        }
        addText("This was movie #", gameLog);
        addText(film.identifier, gameLog);
        addText(", inspired by ", gameLog);
        addText(film.originDescription, gameLog);
        gameLog.newline();
        move(math.max(3, screen.nextRow), 0);
        switch (film.protagonistview) {
          case VIEW_GAY:
            addText(
              "It was about a gay person persecuted for xer orientation, ",
              gameLog,
            );
            violence++;
          case VIEW_DEATHPENALTY:
            addText(
              "It features a person wrongly condemned to death, ",
              gameLog,
            );
            violence += 3;
          case VIEW_TAXES:
            addText(
              "The protagonist is victimized by a regressive tax structure, ",
              gameLog,
            );
          case VIEW_NUCLEARPOWER:
            addText(
              "The plot is about a scientist who works on nuclear energy, ",
              gameLog,
            );
            violence += 3;
          case VIEW_ANIMALRESEARCH:
            addText(
              "One of the villains conducts unethical research on animals, ",
              gameLog,
            );
            violence++;
          case VIEW_FOOD:
            addText(
              "It was about a farmer forced to grow exploitative food products, ",
              gameLog,
            );
          case VIEW_POLICEBEHAVIOR:
            addText(
              "The protagonist was recruited into a major police force, ",
              gameLog,
            );
            violence += 4;
          case VIEW_TORTURE:
            addText(
              "It's about an agent who gets creative extracting information from prisoners, ",
              gameLog,
            );
            violence += 3;
          case VIEW_INTELLIGENCE:
            addText(
              "It's about a secret agent who has to spy on xer own people, ",
              gameLog,
            );
            violence++;
          case VIEW_FREESPEECH:
            addText(
              "It was about about a writer convicted of publishing inflamatory ideas, ",
              gameLog,
            );
            violence++;
          case VIEW_PATRIOTISM:
            addText(
              "The protagonist had to choose between loyalty to government and loyalty to nation, ",
              gameLog,
            );
            violence += 2;
          case VIEW_GENETICS:
            addText(
              "The hero's story focuses on the dangers of genetic modification, ",
              gameLog,
            );
          case VIEW_JUSTICES:
            addText(
              "It's about a judge who wrongfully convicted an innocent, ",
              gameLog,
            );
          case VIEW_GUNCONTROL:
            addText(
              "It features a dealer who sells guns to criminals, ",
              gameLog,
            );
            violence += 7;
          case VIEW_SWEATSHOPS:
            addText(
              "The protagonist's labor is exploited by xer employer, ",
              gameLog,
            );
          case VIEW_POLLUTION:
            addText(
              "One aspect of the villain's plot is that it causes the destruction the hero's hometown through pollution, ",
              gameLog,
            );
          case VIEW_CORPORATECULTURE:
            addText(
              "One of the protagonists tries to climb the corporate ladder, ",
              gameLog,
            );
          case VIEW_CEOSALARY:
            addText(
              "The wealthy CEO of a large corporation is a major character, ",
              gameLog,
            );
          case VIEW_WOMEN:
            addText(
              "It was about a woman in a male-dominated environment, ",
              gameLog,
            );
          case VIEW_SEXUALFREEDOM:
            addText(
              "It was about a woman pressured to marry against her will, ",
              gameLog,
            );
          case VIEW_ATHLETICS:
            addText(
              "One of the heroes was an athlete trying to promote awareness through xer sports persona, ",
              gameLog,
            );
          case VIEW_CIVILRIGHTS:
            addText(
              "It was about a family suffering from racial discrimination, ",
              gameLog,
            );
            violence++;
          case VIEW_DRUGS:
            addText(
              "A major character was featured using recreational drugs, ",
              gameLog,
            );
          case VIEW_IMMIGRATION:
            addText(
              "The hero was a recent immigrant from a foriegn country, ",
              gameLog,
            );
          case VIEW_MILITARY:
            addText(
              "It was about a soldier in a preemptive invasion, ",
              gameLog,
            );
            violence += 10;
          case VIEW_UNITEDNATIONS:
            addText(
              "It was about a soldier on a peacekeeping mission, ",
              gameLog,
            );
            violence += 8;
          case VIEW_PRISONS:
            addText(
              "The movie opens with a major character starting a prison riot, ",
              gameLog,
            );
            violence += 4;
          case VIEW_ELECTIONS:
            addText(
              "The villain is a politician trying to fix xer re-election, ",
              gameLog,
            );
          case VIEW_BIODIVERSITY:
            addText(
              "The hero was fighting to save endangered species, ",
              gameLog,
            );
          case VIEW_RELIGION:
            addText(
              "The hero was under threat for xer religious beliefs, ",
              gameLog,
            );
            violence++;
          case VIEW_AMERINDIANS:
            addText(
              "One of the heroes was hated for xer Native American heritage, ",
              gameLog,
            );
            violence += 2;
          case VIEW_SUPERHUMANS:
            addText(
              "The villain was a threat to society with xer superhuman powers, ",
              gameLog,
            );
            violence += 5;
          case VIEW_AMRADIO:
            addText(
              "It was about a radio personality who distorts news broadcasts, ",
              gameLog,
            );
          case VIEW_CABLENEWS:
            addText(
              "It was about a news editor who advocates wrongful Conservative thought ",
              gameLog,
            );
          case VIEW_LIBERALCRIMESQUAD:
            addText(
              "One of the main characters is a liberal terrorist, with a modus operandi not unlike that of the LCS, ",
              gameLog,
            );
            violence += 5;
          case VIEW_LIBERALCRIMESQUADPOS:
            addText(
              "One of the main characters is a liberal freedom fighter, with a viewpoint similar to that of the LCS, ",
              gameLog,
            );
            violence += 4;
          case VIEW_TERRAVITAE:
            addText(
              "One of the main characters is clearly inspired by Vivian Pines, ",
              gameLog,
            );
            violence += 3;
          case VIEW_CONSERVATIVECRIMESQUAD:
            addText(
              "One of the main characters is a conservative terrorist, ",
              gameLog,
            );
            violence += 10;
          default:
            addText("Advance Movie: protagonist view ");
            addText(film.protagonistview);
            addText(" not found!");
            await readKey();
        }
        switch (film.antagonistview) {
          case VIEW_GAY:
            addText(
              "while persons of non-standard sexual preference are routinely persecuted.",
              gameLog,
            );
            violence++;
          case VIEW_DEATHPENALTY:
            addText(
              "while one of the characters' friends awaits execution in prison.",
              gameLog,
            );
          case VIEW_TAXES:
            addText(
              "while working-class people are driven out of hearth and home by oppressive taxes.",
              gameLog,
            );
          case VIEW_NUCLEARPOWER:
            addText(
              "while lingering radioactivity causes health problems for many of the characters.",
              gameLog,
            );
            violence += 3;
          case VIEW_ANIMALRESEARCH:
            addText(
              "with a large part of the film set in an animal research facility.",
              gameLog,
            );
          case VIEW_FOOD:
            addText(
              "while all of the food available is horribly exploitative.",
              gameLog,
            );
          case VIEW_POLICEBEHAVIOR:
            addText(
              "with rampant brutality by law enforcement serving as a major theme.",
              gameLog,
            );
            violence += 5;
          case VIEW_TORTURE:
            addText(
              "while another character suffers the aftereffects of being tortured.",
              gameLog,
            );
            violence += 2;
          case VIEW_INTELLIGENCE:
            addText(
              "with a constant presence of government spying throughout.",
              gameLog,
            );
          case VIEW_FREESPEECH:
            addText(
              "and the movie pulls the stops loose at criticizing government and the media.",
              gameLog,
            );
          case VIEW_PATRIOTISM:
            addText(
              "with nationalistic expansion being a recurring theme in the film.",
              gameLog,
            );
            violence += 6;
          case VIEW_GENETICS:
            addText(
              "while much of the food in the movie is specially bred or genetically modified.",
              gameLog,
            );
          case VIEW_JUSTICES:
            addText(
              "while corruption in the legal system surfaces at many points in the movie.",
              gameLog,
            );
          case VIEW_GUNCONTROL:
            addText(
              "with nearly everyone in the film armed with insanely dangerous weapons.",
              gameLog,
            );
            violence += 8;
          case VIEW_SWEATSHOPS:
            addText(
              "while labor riots rage constantly in the background.",
              gameLog,
            );
          case VIEW_POLLUTION:
            addText(
              "while the environment is assaulted on all sides by pollution.",
              gameLog,
            );
          case VIEW_CORPORATECULTURE:
            addText("while being bombarded with corporate lies.", gameLog);
          case VIEW_CEOSALARY:
            addText(
              "with an obvious class structure dividing the rich from the poor.",
              gameLog,
            );
          case VIEW_WOMEN:
            addText(
              "while society relegates women to domestic and reproductive roles.",
              gameLog,
            );
          case VIEW_SEXUALFREEDOM:
            addText(
              "while freedom of reproductive choice is stifled by the villains.",
              gameLog,
            );
          case VIEW_ATHLETICS:
            addText(
              "all the while female athletes are forced out of their sport to preserve modesty.",
              gameLog,
            );
          case VIEW_CIVILRIGHTS:
            addText(
              "with racial discrimination a defining characteristic of the film's villains.",
              gameLog,
            );
          case VIEW_DRUGS:
            addText(
              "with a massive war on drugs being fought in the background.",
              gameLog,
            );
            violence += 5;
          case VIEW_IMMIGRATION:
            addText(
              "while foriegners are consistently mistreated by the villains.",
              gameLog,
            );
          case VIEW_MILITARY:
            addText("set in the midst of a major, uncessary, war.", gameLog);
            violence += 10;
          case VIEW_UNITEDNATIONS:
            addText(
              "with a dictator guity of crimes against humanity as one of the villains.",
              gameLog,
            );
            violence += 5;
          case VIEW_PRISONS:
            addText(
              "with prison-based gangs acting as footsoldiers for the villains.",
              gameLog,
            );
            violence += 3;
          case VIEW_ELECTIONS:
            addText(
              "with constant political and electoral corruption in the background.",
              gameLog,
            );
          case VIEW_BIODIVERSITY:
            addText(
              "with the rape of nature by humanity evident in almost every scene.",
              gameLog,
            );
          case VIEW_RELIGION:
            addText(
              "and in which religious dissidents are burned alive for their beliefs.",
              gameLog,
            );
          // The original comparison here did not assign a new violence rating.

          case VIEW_AMERINDIANS:
            addText(
              "and with Native American secondary characters being brutally mistreated.",
              gameLog,
            );
            violence += 3;
          case VIEW_SUPERHUMANS:
            addText(
              "while the government passes more and more legislation limiting the rights of superhumans.",
              gameLog,
            );
          case VIEW_AMRADIO:
            addText(
              "with major events in the story presented in the form of radio broadcasts and newspaper articles.",
              gameLog,
            );
          case VIEW_CABLENEWS:
            addText(
              "with major events in the story presented in the form of television talkshows and newspaper articles.",
              gameLog,
            );
          case VIEW_LIBERALCRIMESQUAD:
            addText(
              "with attacks by liberal terrorists responsible for some of the characters' motives.",
              gameLog,
            );
            violence += 5;
          case VIEW_LIBERALCRIMESQUADPOS:
            addText(
              "while the movie debates the merits of being politically active.",
              gameLog,
            );
          case VIEW_TERRAVITAE:
            addText(
              "with an organization clearly inspired by Terra Vitae providing support for the heroes.",
              gameLog,
            );
            violence += 2;
          case VIEW_CONSERVATIVECRIMESQUAD:
            addText(
              "with attacks by conservative terrorists responsible for some of the characters' motives.",
              gameLog,
            );
            violence += 10;
          default:
            host.log(
              formatText("Advance Movie: setting view %d not found\n", [
                film.antagonistview,
              ]),
            );
        }
        gameLog.newline();
        move(math.max(6, screen.nextRow), 0);
        // Determine the movie's political alignment
        if (film.inspirationalignment == ALIGN_STALINIST &&
            film.initialpublicopinion + film.liberalscriptediting < 75) {
          film.impactalignment = ALIGN_STALINIST;
        } else if (film.inspirationalignment == ALIGN_LIBERAL &&
            film.initialpublicopinion + film.liberalscriptediting < 25) {
          film.impactalignment = ALIGN_STALINIST;
        } else if (film.inspirationalignment == ALIGN_ELITELIBERAL &&
            film.initialpublicopinion + film.liberalscriptediting < 0) {
          film.impactalignment = ALIGN_STALINIST;
        } else {
          currentoutputalignment =
              25 +
              25 * film.inspirationalignment +
              film.initialpublicopinion +
              film.liberalscriptediting;
          for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (pool[p].id == film.leadid) {
              currentoutputalignment += 25;
              lcSstar = p;
            }
            if (pool[p].id == film.directorid) {
              currentoutputalignment += 25;
              lcSdirector = p;
            }
          }
          if (currentoutputalignment <= 25) {
            film.impactalignment = ALIGN_ARCHCONSERVATIVE;
          } else if (currentoutputalignment <= 75) {
            film.impactalignment = ALIGN_CONSERVATIVE;
          } else if (currentoutputalignment <= 125) {
            film.impactalignment = ALIGN_MODERATE;
          } else if (currentoutputalignment <= 175) {
            film.impactalignment = ALIGN_LIBERAL;
          } else {
            film.impactalignment = ALIGN_ELITELIBERAL;
          }
        }
        switch (film.impactalignment) {
          case ALIGN_ELITELIBERAL:
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            addText(
              "It was a shining example of progressive elite Liberalism!",
              gameLog,
            );
            violence += 0;
          case ALIGN_LIBERAL:
            setColor(COLOR_BLUE, COLOR_BLACK, true, false);
            addText(
              "While not perfect, the film had a pervasive Liberal viewpoint.",
              gameLog,
            );
            violence += 1;
          case ALIGN_MODERATE:
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            addText(
              "Both Liberal and Conservative political agendas were represented in this film.",
              gameLog,
            );
            violence += 2;
          case ALIGN_CONSERVATIVE:
            setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
            addText(
              "Though not wholly evil, there was a strong Conservative influence throughout.",
              gameLog,
            );
            violence += 3;
          case ALIGN_ARCHCONSERVATIVE:
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            addText(
              "It was a foul Conservative mockery of everything Liberal and decent!",
              gameLog,
            );
            violence += 4;
          case ALIGN_STALINIST:
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            addText(
              "The movie would have glorified the Revolution, but with wholly Stalinist lies!",
              gameLog,
            );
            violence += 4;
          default:
            host.log(
              formatText("Advance_Movie: alignment %d not found!\n", [
                film.genre,
              ]),
            );
        }
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        gameLog.newline();
        move(22, 0);
        // Determine the movie's impact
        for (
          film.impactquality = 0;
          rng.draw((1 + film.impactquality) * 10000) < film.budget;
          film.impactquality++
        ) {}
        // Impact of script editing
        film.impactquality += (film.liberalscriptediting ~/ 50).abs();
        // LCS actor and director skills increase movie quality
        if (lcSstar >= 0 && film.impactalignment >= ALIGN_MODERATE) {
          skillroll = pool[lcSstar].skillRoll(SKILL_DISGUISE);
          if (skillroll >= DIFFICULTY_HEROIC) {
            film.impactquality += 2;
          } else if (skillroll >= DIFFICULTY_HARD) {
            film.impactquality += 1;
          } else if (skillroll < DIFFICULTY_AVERAGE) {
            film.impactquality -= 1;
          }
          pool[lcSstar].train(SKILL_DISGUISE, 50, 99);
        } else if (lcSstar >= 0) {
          if (film.impactalignment <= ALIGN_MODERATE) {
            pool[lcSstar].infiltration = float32(
              pool[lcSstar].infiltration + 0.300000012,
            );
          } else {
            pool[lcSstar].infiltration = float32(
              pool[lcSstar].infiltration - 0.300000012,
            );
          }
          pool[lcSstar].train(SKILL_DISGUISE, 25, 99);
        }
        if (lcSdirector >= 0 && film.impactalignment >= ALIGN_MODERATE) {
          skillroll = pool[lcSdirector].skillRoll(SKILL_PSYCHOLOGY);
          if (skillroll >= DIFFICULTY_HEROIC) {
            film.impactquality += 2;
          } else if (skillroll >= DIFFICULTY_HARD) {
            film.impactquality += 1;
          } else if (skillroll < DIFFICULTY_AVERAGE) {
            film.impactquality -= 1;
          }
          pool[lcSdirector].train(SKILL_PSYCHOLOGY, 50, 99);
        } else if (lcSdirector >= 0) {
          if (film.impactalignment <= ALIGN_MODERATE) {
            pool[lcSdirector].infiltration = float32(
              pool[lcSdirector].infiltration + 0.300000012,
            );
          } else {
            pool[lcSdirector].infiltration = float32(
              pool[lcSdirector].infiltration - 0.300000012,
            );
          }
          pool[lcSdirector].train(SKILL_PSYCHOLOGY, 25, 99);
        }
        if (film.impactquality < 0) {
          film.impactquality = 0;
        }
        // Narrate movie here, before impact soon
        await narrateMovieEvents(
          film.genre,
          film.protagonistview,
          film.antagonistview,
          film.impactalignment,
          film.impactquality,
          canseethings,
        );
        gameLog.newline();
        // The last cast report can occupy more than one line.
        if (screen.nextRow > 22) erase();
        screen.paragraph(screen.nextRow + 1);
        if (film.impactquality == 0) {
          addText(
            "The movie was utterly forgettable, and might as well not have been released.",
            gameLog,
          );
          film.releasestage = MOVIERELEASE_FORGOTTEN;
          globalViolenceCounter += 0;
        } else if (film.impactquality == 1) {
          addText(
            "The movie had mediocre reviews, and probably won't stay in the theaters for long.",
            gameLog,
          );
          globalViolenceCounter += violence ~/ 13;
        } else if (film.impactquality == 2) {
          addText(
            "It was a seasonal blockbuster, with likely minor but non-zero lasting impression.",
            gameLog,
          );
          globalViolenceCounter += violence ~/ 8;
        } else if (film.impactquality < 5) {
          addText(
            "It was critically acclaimed, one of the significant movies of the year.",
            gameLog,
          );
          globalViolenceCounter += violence ~/ 5;
        } else if (film.impactquality < 7) {
          addText(
            "It was an amazing film, and will be remembered for some time.",
            gameLog,
          );
          globalViolenceCounter += violence ~/ 3;
        } else if (film.impactquality < 10) {
          addText(
            "This movie will become a true classic, to be watched and remembered for decades.",
            gameLog,
          );
          globalViolenceCounter += violence ~/ 2;
        } else {
          addText(
            "Verily, this movie will go down in history as one of the greatest films ever.",
            gameLog,
          );
          globalViolenceCounter += violence;
        }
        if (canseethings != 0) {
          await acknowledgeRaw("Movie #${film.identifier} premiered.");
        }
        gameLog.newline();
        move(23, 0);
        if (film.impactalignment >= ALIGN_MODERATE) {
          if (lcSdirector >= 0) {
            addJuice(
              pool[lcSdirector],
              film.impactquality * (1 + film.impactalignment),
              1000,
            );
          }
          if (lcSstar >= 0) {
            addJuice(
              pool[lcSstar],
              film.impactquality * (1 + film.impactalignment),
              1000,
            );
          }
        }
        erase();
        // Will there be a sequel?
        if (film.impactalignment == ALIGN_STALINIST) {
          await checkMovieInspiration(
            10 * film.impactquality,
            film.genre,
            -1,
            film.protagonistview,
            film.inspirationalignment,
            INSPIRATION_SEQUEL,
            -1,
            canseethings,
          );
        } else {
          await checkMovieInspiration(
            10 * film.impactquality,
            film.genre,
            film.protagonistview,
            -1,
            film.inspirationalignment,
            INSPIRATION_SEQUEL,
            -1,
            canseethings,
          );
        }
        // How about a copycat?
        i = 0;
        copymax = film.impactquality * 2;
        for (; i < copymax; i++) {
          int localgenre = 0;
          int localprotagonist = 0;
          int localantagonist = 0;
          if (rng.draw(4) == 0) {
            localgenre = rng.draw(GENRENUM);
          } else {
            localgenre = film.genre;
          }
          if (rng.draw(4) == 0) {
            localprotagonist = -1;
          } else {
            localprotagonist = film.protagonistview;
          }
          if (rng.draw(4) == 0) {
            localantagonist = -1;
          } else {
            localantagonist = film.antagonistview;
          }
          await checkMovieInspiration(
            i + 1,
            localgenre,
            localprotagonist,
            localantagonist,
            film.impactalignment,
            INSPIRATION_COPYCAT,
            -1,
            canseethings,
          );
        }
        erase();
        // Revolutionary armies
        await movieImpactArmies(film);
      }
    }
    // Movies that are released affect public opinion
    if (film.releasestage >= MOVIERELEASE_THEATERS) {
      for (i = 0; i < 2; i++) {
        if (i == 0) {
          momentaryview = film.protagonistview;
        } else {
          momentaryview = film.antagonistview;
        }
        // Determine where the movie wants public opinion to be
        switch (film.impactalignment) {
          case ALIGN_ARCHCONSERVATIVE:
            targetopinion = 0;
          case ALIGN_CONSERVATIVE:
            targetopinion = 25;
          case ALIGN_MODERATE:
            targetopinion = 50;
          case ALIGN_LIBERAL:
            targetopinion = 75;
          case ALIGN_ELITELIBERAL:
            targetopinion = 100;
          case ALIGN_STALINIST:
            if (stalinView(momentaryview, false)) {
              targetopinion = 100;
            } else {
              targetopinion = 0;
            }
          default:
            addText("Advance_Movie: movie ");
            addText(film.identifier);
            addText(" has bad alignment ");
            addText(film.impactalignment);
            await readKey();
            endGame(1);
        }
        // Determine the direction of public opinion shift and shift it directly if the movie is still in the theaters
        if (attitude[momentaryview] > targetopinion) {
          viewdirection = -1;
          if (film.releasestage == MOVIERELEASE_THEATERS) {
            if (attitude[momentaryview] - film.impactquality > targetopinion) {
              attitude[momentaryview] -= film.impactquality;
            } else {
              attitude[momentaryview] = targetopinion;
            }
          }
        } else if (attitude[momentaryview] < targetopinion) {
          viewdirection = 1;
          if (film.releasestage == MOVIERELEASE_THEATERS) {
            if (attitude[momentaryview] + film.impactquality < targetopinion) {
              attitude[momentaryview] += film.impactquality;
            } else {
              attitude[momentaryview] = targetopinion;
            }
          }
        } else {
          viewdirection = 0;
        }
        // All movies in theaters or post-theaters have background effects
        backgroundLiberalInfluence[momentaryview] +=
            20 * viewdirection * film.impactquality;
      }
      if (film.releasestage == MOVIERELEASE_THEATERS) {
        film.budget -= rng.draw(100000) ~/ (10 + film.impactquality);
        if (film.budget < 0) {
          move(17, 0);
          addText("Movie #", gameLog);
          addText(film.identifier, gameLog);
          addText(" has left the theaters.", gameLog);
          film.releasestage = MOVIERELEASE_VIDEO;
          if (canseethings != 0) {
            await acknowledgeRaw("Movie #${film.identifier} left theaters.");
          }
        }
      } else if (film.releasestage == MOVIERELEASE_VIDEO) {
        if (rng.draw(10 + film.impactquality) == 0) {
          film.impactquality--;
          if (film.impactquality <= 0) {
            film.releasestage = MOVIERELEASE_FORGOTTEN;
          }
        }
      }
    }
  }

  int assignLoverToMovieCharacter(int characterindex) {
    final MovieCharacter localCharacter = movieActors[characterindex];
    final loverCharacter = MovieCharacter();
    int gaychance = 0;
    // Determine gay lover probability
    if (localCharacter.issue == VIEW_GAY) {
      if (localCharacter.alignment <= CHARACTERALIGN_ANTIHERO) {
        gaychance = 100;
      } else {
        gaychance = 0;
      }
    } else if (localCharacter.issue == VIEW_TERRAVITAE &&
        localCharacter.gender == GENDER_FEMALE &&
        localCharacter.alignment <= CHARACTERALIGN_ANTIHERO) {
      gaychance = 0;
    } else {
      if (laws[LAW_GAY] == ALIGN_ELITELIBERAL) {
        gaychance = 10;
      } else if (laws[LAW_GAY] == ALIGN_LIBERAL) {
        gaychance = 8;
      } else if (laws[LAW_GAY] == ALIGN_MODERATE) {
        gaychance = 6;
      } else if (laws[LAW_GAY] == ALIGN_CONSERVATIVE) {
        gaychance = 4;
      } else {
        gaychance = 0;
      }
    }
    if (localCharacter.issue == VIEW_WOMEN) {
      if (localCharacter.alignment <= CHARACTERALIGN_ANTIHERO) {
        gaychance *= 2;
      } else {
        gaychance ~/= 2;
      }
    }
    // Cannot be more than 20%
    gaychance = 20 > gaychance ? gaychance : 20;
    // Determine lover's gender
    if (rng.draw(100) < gaychance) {
      loverCharacter.gender = localCharacter.gender;
    } else if (localCharacter.gender == GENDER_MALE) {
      loverCharacter.gender = GENDER_FEMALE;
    } else {
      loverCharacter.gender = GENDER_MALE;
    }
    // And everything else
    generateName(loverCharacter.name, loverCharacter.gender);
    loverCharacter.genre = movieActors[characterindex].genre;
    loverCharacter.alignment = localCharacter.alignment;
    loverCharacter.issue = localCharacter.issue;
    loverCharacter.alive = 1;
    loverCharacter.preferredrole = CHARACTERROLE_LOVEINTEREST;
    localCharacter.lover = movieActors.length;
    loverCharacter.lover = characterindex;
    movieActors.add(loverCharacter);
    return movieActors.length - 1;
  }

  Future<void> assignMovieDirectorAndStar(Movie film, int canseethings) async {
    int p = 0;
    int odds = 0;
    int leadp = -1;
    int directorp = -1;
    // Movie character variables
    int i = 0;
    int focalcharacter = -1;
    int lovercharacter = -1;
    int maxgood = -1;
    int maxevil = -1;
    int iamnamed = 0;
    for (p = 0; p.toUnsigned(32) < pool.length; p++) {
      if (pool[p].location < 0) {
        continue;
      }
      if (pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
          locations[pool[p].location].type == SITE_MEDIA_MOVIES) {
        if (pool[p].type == CREATURE_ACTOR && film.leadid < 0) {
          odds = float32(pool[p].infiltration * 100.0).truncate();
          if (rng.draw(100) < odds) {
            film.leadid = pool[p].id;
            leadp = p;
            if (canseethings != 0) {
              addText(" Sleeper ", gameLog);
              addText(pool[p].name, gameLog);
              addText(" has been chosen as the star! ", gameLog);
            }
            pool[p].infiltration = float32(pool[p].infiltration - 0.25);
            if (pool[p].infiltration < 0.0) {
              pool[p].infiltration = 0.0;
            }
          }
        }
        if (pool[p].type == CREATURE_DIRECTOR && film.directorid < 0) {
          odds = float32(pool[p].infiltration * 100.0).truncate();
          if (rng.draw(100) < odds) {
            film.directorid = pool[p].id;
            directorp = p;
            if (canseethings != 0) {
              addText(" Sleeper ", gameLog);
              addText(pool[p].name, gameLog);
              addText(" has been chosen as the director! ", gameLog);
            }
            pool[p].infiltration = float32(pool[p].infiltration - 0.125);
            if (pool[p].infiltration < 0.0) {
              pool[p].infiltration = 0.0;
            }
          }
        }
      }
    }
    for (i = 0; i < 4; i++) {
      // Bookkeeping
      focalcharacter = -1;
      lovercharacter = -1;
      maxgood = -1;
      maxevil = -1;
      iamnamed = 0;
      if (i == 0) {
        if (film.leadid >= 0) {
          maxgood = CHARACTERALIGN_HERO;
          if (pool[leadp].infiltration < 0.0) {
            maxevil = CHARACTERALIGN_ANTIVILLAIN;
          } else if (pool[leadp].infiltration < 0.25) {
            maxevil = CHARACTERALIGN_ANTIHERO;
          } else {
            maxevil = CHARACTERALIGN_HERO;
          }
        } else {
          maxgood = CHARACTERALIGN_ANTIHERO;
          maxevil = CHARACTERALIGN_VILLAIN;
        }
        focalcharacter = findMovieCharacter(
          film.genre,
          film.protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          maxgood,
          maxevil,
        );
        if (film.leadid >= 0) {
          if (pool[leadp].genderLiberal != movieActors[focalcharacter].gender) {
            if (movieActors[focalcharacter].lover >= 0) {
              lovercharacter = movieActors[focalcharacter].lover;
            } else {
              lovercharacter = assignLoverToMovieCharacter(focalcharacter);
            }
            if (pool[leadp].genderLiberal ==
                movieActors[lovercharacter].gender) {
              iamnamed = 1;
            }
          } else {
            iamnamed = 1;
          }
          if (iamnamed != 0) {
            addText(pool[leadp].name);
            addText(" will be playing the ");
            if (movieActors[focalcharacter].gender == GENDER_MALE &&
                movieActors[focalcharacter].alignment == CHARACTERALIGN_HERO) {
              addText("hero");
            } else if (movieActors[focalcharacter].gender == GENDER_MALE &&
                movieActors[focalcharacter].alignment ==
                    CHARACTERALIGN_ANTIHERO) {
              addText("antihero");
            } else if (movieActors[focalcharacter].gender == GENDER_FEMALE &&
                movieActors[focalcharacter].alignment == CHARACTERALIGN_HERO) {
              addText("heroine");
            } else if (movieActors[focalcharacter].gender == GENDER_FEMALE &&
                movieActors[focalcharacter].alignment ==
                    CHARACTERALIGN_ANTIHERO) {
              addText("antiheroine");
            } else {
              addText("antivillain protagonist");
            }
            if (lovercharacter < 0) {
              addText(" ");
              addText(movieActors[focalcharacter].name);
            } else {
              addText("'s ");
              addText(loverTypeName(lovercharacter));
              addText(" ");
              addText(movieActors[lovercharacter].name);
            }
            addText(".");
          } else {
            addText("The Conservative lead actor will play the ");
            if (movieActors[focalcharacter].gender == GENDER_MALE &&
                movieActors[focalcharacter].alignment == CHARACTERALIGN_HERO) {
              addText("hero");
            } else if (movieActors[focalcharacter].gender == GENDER_MALE &&
                movieActors[focalcharacter].alignment ==
                    CHARACTERALIGN_ANTIHERO) {
              addText("antihero");
            } else if (movieActors[focalcharacter].gender == GENDER_FEMALE &&
                movieActors[focalcharacter].alignment == CHARACTERALIGN_HERO) {
              addText("heroine");
            } else if (movieActors[focalcharacter].gender == GENDER_FEMALE &&
                movieActors[focalcharacter].alignment ==
                    CHARACTERALIGN_ANTIHERO) {
              addText("antiheroine");
            } else {
              addText("antivillain protagonist");
            }
            addText(", ");
            addText(movieActors[focalcharacter].name);
          }
        }
      } else if (i == 1) {
        if (film.directorid >= 0) {
          maxevil = CHARACTERALIGN_VILLAIN;
          if (pool[directorp].infiltration < 0.0) {
            maxgood = CHARACTERALIGN_ANTIHERO;
          } else if (pool[directorp].infiltration < 0.25) {
            maxgood = CHARACTERALIGN_ANTIVILLAIN;
          } else {
            maxgood = CHARACTERALIGN_VILLAIN;
          }
        } else {
          maxgood = CHARACTERALIGN_ANTIHERO;
          maxevil = CHARACTERALIGN_ANTIVILLAIN;
        }
        focalcharacter = findMovieCharacter(
          film.genre,
          film.antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          maxgood,
          maxevil,
        );
        if (film.directorid >= 0) {
          if (pool[directorp].genderLiberal !=
              movieActors[focalcharacter].gender) {
            if (movieActors[focalcharacter].lover >= 0) {
              lovercharacter = movieActors[focalcharacter].lover;
            } else {
              lovercharacter = assignLoverToMovieCharacter(focalcharacter);
            }
            if (pool[directorp].genderLiberal ==
                movieActors[lovercharacter].gender) {
              iamnamed = 1;
            }
          } else {
            iamnamed = 1;
          }
          if (iamnamed != 0) {
            addText(pool[directorp].name);
            addText(" will be playing the ");
            if (movieActors[focalcharacter].alignment ==
                CHARACTERALIGN_VILLAIN) {
              addText(" villain");
            } else if (movieActors[focalcharacter].alignment ==
                CHARACTERALIGN_ANTIVILLAIN) {
              addText(" antivillain");
            } else {
              addText(" sympathetic antagonist");
            }
            if (lovercharacter < 0) {
              addText(" ");
              addText(movieActors[focalcharacter].name);
            } else {
              addText("'s ");
              addText(loverTypeName(lovercharacter));
              addText(" ");
              addText(movieActors[lovercharacter].name);
            }
            addText(".");
          } else {
            addText("The Conservative director will xerself play the ");
            if (movieActors[focalcharacter].alignment ==
                CHARACTERALIGN_VILLAIN) {
              addText(" villain");
            } else if (movieActors[focalcharacter].alignment ==
                CHARACTERALIGN_ANTIVILLAIN) {
              addText(" antivillain");
            } else {
              addText(" sympathetic antagonist");
            }
            addText(", ");
            addText(movieActors[focalcharacter].name);
          }
        }
      } else if (i == 2) {
        switch (film.inspirationalignment) {
          case ALIGN_ARCHCONSERVATIVE:
            maxgood = CHARACTERALIGN_ANTIVILLAIN;
            maxevil = CHARACTERALIGN_VILLAIN;
          case ALIGN_CONSERVATIVE:
            maxgood = CHARACTERALIGN_ANTIHERO;
            maxevil = CHARACTERALIGN_VILLAIN;
          case ALIGN_MODERATE:
            maxgood = CHARACTERALIGN_ANTIHERO;
            maxevil = CHARACTERALIGN_ANTIVILLAIN;
          case ALIGN_LIBERAL:
            maxgood = CHARACTERALIGN_HERO;
            maxevil = CHARACTERALIGN_ANTIVILLAIN;
          case ALIGN_ELITELIBERAL:
            maxgood = CHARACTERALIGN_HERO;
            maxevil = CHARACTERALIGN_ANTIHERO;
          case ALIGN_STALINIST:
            maxgood = CHARACTERALIGN_HERO;
            maxevil = CHARACTERALIGN_VILLAIN;
          default:
            addText(
              "assign_movie_director_and_star: producer alignment error!",
            );
            await readKey();
            endGame(1);
        }
        focalcharacter = findMovieCharacter(
          film.genre,
          film.antagonistview,
          CHARACTERROLE_SIDEKICK,
          maxgood,
          maxevil,
        );
        addText("The producer will xerself play the sidekick, ");
        addText(movieActors[focalcharacter].name);
      } else if (i == 3) {
        if (film.inspirationalignment == ALIGN_STALINIST) {
          maxgood = ALIGN_ARCHCONSERVATIVE;
          maxevil = ALIGN_ARCHCONSERVATIVE;
        } else {
          maxgood = film.inspirationalignment;
          maxevil = film.inspirationalignment;
        }
        if (film.leadid >= 0) {
          maxgood = (maxgood + float32(pool[leadp].infiltration * 5.0))
              .truncate();
        } else {
          maxgood--;
        }
        if (film.directorid >= 0) {
          maxevil = (maxevil + float32(pool[directorp].infiltration * 5.0))
              .truncate();
        } else {
          maxevil--;
        }
        if (maxgood > 2) {
          maxgood = CHARACTERALIGN_HERO;
        } else if (maxgood < 0) {
          maxgood = CHARACTERALIGN_ANTIVILLAIN;
        } else {
          maxgood = CHARACTERALIGN_ANTIHERO;
        }
        if (maxevil < -2) {
          maxevil = CHARACTERALIGN_VILLAIN;
        } else if (maxevil > 0) {
          maxevil = CHARACTERALIGN_ANTIHERO;
        } else {
          maxevil = CHARACTERALIGN_ANTIVILLAIN;
        }
        if (maxgood > maxevil) {
          maxgood = maxevil;
        }
        if (rng.draw(2) != 0) {
          focalcharacter = findMovieCharacter(
            film.genre,
            film.antagonistview,
            CHARACTERROLE_PROTAGONIST_HENCHMAN,
            maxgood,
            maxevil,
          );
          addText("; ");
          addText(movieActors[focalcharacter].name);
          addText(" will be an additional protagonist.");
        } else {
          focalcharacter = findMovieCharacter(
            film.genre,
            film.antagonistview,
            CHARACTERROLE_SIDEKICK,
            maxgood,
            maxevil,
          );
          addText("; ");
          addText(movieActors[focalcharacter].name);
          addText(" will be an additional sidekick.");
        }
      }
    }
  }

  int checkDateForMovieProbability(
    Creature seducer,
    Creature target,
    int reciprocal,
  ) {
    int qualitycount = 0;
    int gaymultiplier = 4;
    int qualityresult = 0;
    int i = 0;
    int currenttype = -1;
    if (seducer.getAttribute(ATTRIBUTE_HEALTH, false) >= 10) {
      qualitycount++;
    }
    if (seducer.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >= 10) {
      qualitycount++;
    }
    if (target.getAttribute(ATTRIBUTE_HEALTH, false) >= 10) {
      qualitycount++;
    }
    if (target.getAttribute(ATTRIBUTE_INTELLIGENCE, false) >= 10) {
      qualitycount++;
    }
    for (i = 0; i < 2; i++) {
      if (i == 0) {
        currenttype = seducer.type;
      } else {
        currenttype = target.type;
      }
      switch (currenttype) {
        case CREATURE_CORPORATE_CEO:
        case CREATURE_CORPORATE_MANAGER:
        case CREATURE_JUDGE_CONSERVATIVE:
        case CREATURE_SCIENTIST_EMINENT:
        case CREATURE_POLITICIAN:
        case CREATURE_MAFIA_DON:
        case CREATURE_RADIOPERSONALITY:
        case CREATURE_NEWSANCHOR:
        case CREATURE_SUPERHERO:
        case CREATURE_SUPERCRIMINAL:
        case CREATURE_TERRAVITAE_LEADER:
        case CREATURE_TERRAVITAE_AGENT:
        case CREATURE_AGENT:
          qualitycount++;
        default:
          break;
      }
    }
    qualityresult = qualitycount * qualitycount * 2;
    if (laws[LAW_GAY] > 0) {
      gaymultiplier = 0;
    } else if (seducer.genderConservative == target.genderConservative) {
      gaymultiplier = 0;
    } else if (laws[LAW_GAY] == 0) {
      gaymultiplier = 2;
    } else if (laws[LAW_GAY] == -1) {
      gaymultiplier = 4;
    } else if (laws[LAW_GAY] == -2) {
      gaymultiplier = 8;
    }
    return (qualityresult + gaymultiplier * qualitycount) ~/ reciprocal;
  }

  int checkDateMovieAlignment(Creature seducer, Creature target) {
    if (seducer.crimesSuspected[LAWFLAG_SEXUALTREASON] > 0) {
      return ALIGN_LIBERAL;
    } else if (seducer.crimesSuspected[LAWFLAG_ADULTERY] > 0) {
      return ALIGN_LIBERAL;
    } else if (target.crimesSuspected[LAWFLAG_SEXUALTREASON] > 0) {
      return ALIGN_LIBERAL;
    } else if (target.crimesSuspected[LAWFLAG_HOMOSEXUALITY] > 0) {
      return ALIGN_LIBERAL;
    } else {
      return ALIGN_ELITELIBERAL;
    }
  }

  Future<void> checkLiberalForCourtroomMovies(
    Creature defendant,
    int alignment,
  ) async {
    int i = 0;
    int j = 0;
    int k = 0;
    int l = 0;
    int seriousness = 0;
    final genrelist = List<int>.filled(19, 0);
    final settinglist = List<int>.filled(38, 0);
    final protagonistlist = List<int>.filled(38, 0);
    for (j = 0; j < GENRENUM; j++) {
      genrelist[j] = 0;
    }
    for (j = 0; j < VIEWNUM; j++) {
      settinglist[j] = 0;
      protagonistlist[j] = 0;
    }
    final defendantView = await getMovieViewForCreature(defendant);
    if (defendantView >= 0) protagonistlist[defendantView]++;
    genrelist[GENRE_DRAMA]++;
    settinglist[VIEW_JUSTICES]++;
    if (defendant.deathPenalty != 0) {
      protagonistlist[VIEW_DEATHPENALTY]++;
    } else if (defendant.sentence != 0) {
      protagonistlist[VIEW_PRISONS]++;
    } else {
      settinglist[VIEW_POLICEBEHAVIOR]++;
    }
    for (i = 0; i < LAWFLAGNUM; i++) {
      if (defendant.crimesSuspected[i] > 0) {
        switch (i) {
          case LAWFLAG_KIDNAPPING:
            seriousness = 8;
          case LAWFLAG_THEFT:
            seriousness = 1;
          case LAWFLAG_CARTHEFT:
            seriousness = 3;
          case LAWFLAG_INFORMATION:
            seriousness = 3;
          case LAWFLAG_COMMERCE:
            seriousness = 3;
          case LAWFLAG_CCFRAUD:
            seriousness = 3;
          case LAWFLAG_BURIAL:
            seriousness = 3;
          case LAWFLAG_PROSTITUTION:
            seriousness = 1;
          case LAWFLAG_DISTURBANCE:
            seriousness = 1;
          case LAWFLAG_PUBLICNUDITY:
            seriousness = 1;
          case LAWFLAG_ATHLETICS:
            seriousness = 1;
          case LAWFLAG_HIREILLEGAL:
            seriousness = 1;
          case LAWFLAG_RACKETEERING:
            seriousness = 10;
          case LAWFLAG_BROWNIES:
            if (laws[LAW_DRUGS] == -2) {
              seriousness = 19;
            } else if (laws[LAW_DRUGS] == -1) {
              seriousness = 10;
            } else if (laws[LAW_DRUGS] == 0) {
              seriousness = 3;
            } else {
              seriousness = 1;
            }
          case LAWFLAG_BREAKING:
            seriousness = 1;
          case LAWFLAG_TERRORISM:
            seriousness = 25;
          case LAWFLAG_BANKROBBERY:
            seriousness = 7;
          case LAWFLAG_JURY:
            seriousness = 7;
          case LAWFLAG_HELPESCAPE:
            seriousness = 7;
          case LAWFLAG_ESCAPED:
            seriousness = 4;
          case LAWFLAG_RESIST:
            seriousness = 1;
          case LAWFLAG_EXTORTION:
            seriousness = 3;
          case LAWFLAG_SPEECH:
            seriousness = 2;
          case LAWFLAG_VANDALISM:
            seriousness = 1;
          case LAWFLAG_ARSON:
            seriousness = 4;
          case LAWFLAG_ARMEDASSAULT:
            seriousness = 4;
          case LAWFLAG_ASSAULT:
            seriousness = 2;
          case LAWFLAG_ADULTERY:
            if (laws[LAW_SEXUALFREEDOM] == -2) {
              seriousness = 25;
            } else if (laws[LAW_SEXUALFREEDOM] == -1) {
              seriousness = 5;
            } else {
              seriousness = 1;
            }
          case LAWFLAG_HOMOSEXUALITY:
            if (laws[LAW_GAY] == -2) {
              seriousness = 25;
            } else if (laws[LAW_GAY] == -1) {
              seriousness = 5;
            } else {
              seriousness = 1;
            }
          case LAWFLAG_BURNFLAG:
            if (laws[LAW_FLAGBURNING] == -2) {
              seriousness = 25;
            } else if (laws[LAW_FLAGBURNING] == -1) {
              seriousness = 6;
            } else {
              seriousness = 1;
            }
          case LAWFLAG_MURDER:
            seriousness = 25;
          case LAWFLAG_TREASON:
            seriousness = 50;
          case LAWFLAG_MAGIC:
            seriousness = 25;
          case LAWFLAG_SUPERHUMAN:
            seriousness = 50;
          case LAWFLAG_SEXUALTREASON:
            seriousness = 50;
          case LAWFLAG_LOITERING:
            seriousness = 0;
        }
        seriousness =
            (5.0 + math.sqrt(defendant.crimesSuspected[i] * seriousness))
                .truncate();
        switch (i) {
          case LAWFLAG_SEXUALTREASON:
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_ROMANCE]++;
            protagonistlist[VIEW_SEXUALFREEDOM]++;
            settinglist[VIEW_SEXUALFREEDOM]++;
          case LAWFLAG_TREASON:
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_WAR]++;
            protagonistlist[VIEW_PATRIOTISM]++;
            settinglist[VIEW_INTELLIGENCE]++;
            settinglist[VIEW_MILITARY]++;
            settinglist[VIEW_UNITEDNATIONS]++;
          case LAWFLAG_SUPERHUMAN:
            genrelist[GENRE_SUPERHERO]++;
            protagonistlist[VIEW_PATRIOTISM]++;
            protagonistlist[VIEW_SUPERHUMANS]++;
            settinglist[VIEW_INTELLIGENCE]++;
            settinglist[VIEW_SUPERHUMANS]++;
          case LAWFLAG_TERRORISM:
            genrelist[GENRE_SPY]++;
            genrelist[GENRE_WAR]++;
            protagonistlist[VIEW_LIBERALCRIMESQUAD]++;
            protagonistlist[VIEW_CONSERVATIVECRIMESQUAD]++;
            protagonistlist[VIEW_TERRAVITAE]++;
            settinglist[VIEW_INTELLIGENCE]++;
            settinglist[VIEW_TORTURE]++;
            settinglist[VIEW_UNITEDNATIONS]++;
          case LAWFLAG_MURDER:
            genrelist[GENRE_MYSTERY]++;
            settinglist[VIEW_GUNCONTROL]++;
          case LAWFLAG_KIDNAPPING:
            genrelist[GENRE_NOIR]++;
          case LAWFLAG_BANKROBBERY:
            genrelist[GENRE_NOIR]++;
            settinglist[VIEW_TAXES]++;
          case LAWFLAG_ARSON:
            genrelist[GENRE_HORROR]++;
          case LAWFLAG_MAGIC:
            genrelist[GENRE_HORROR]++;
            protagonistlist[VIEW_RELIGION]++;
          case LAWFLAG_BURNFLAG:
            settinglist[VIEW_MILITARY]++;
            protagonistlist[VIEW_PATRIOTISM]++;
          case LAWFLAG_SPEECH:
            settinglist[VIEW_PATRIOTISM]++;
            settinglist[VIEW_INTELLIGENCE]++;
            protagonistlist[VIEW_FREESPEECH]++;
          case LAWFLAG_BROWNIES:
            genrelist[GENRE_NOIR]++;
            protagonistlist[VIEW_DRUGS]++;
            settinglist[VIEW_POLICEBEHAVIOR]++;
          case LAWFLAG_ESCAPED:
            genrelist[GENRE_NOIR]++;
            protagonistlist[VIEW_PRISONS]++;
          case LAWFLAG_HELPESCAPE:
            genrelist[GENRE_NOIR]++;
            settinglist[VIEW_PRISONS]++;
          case LAWFLAG_JURY:
            break;
          case LAWFLAG_RACKETEERING:
            genrelist[GENRE_NOIR]++;
          case LAWFLAG_EXTORTION:
            genrelist[GENRE_NOIR]++;
          case LAWFLAG_ARMEDASSAULT:
            genrelist[GENRE_NOIR]++;
            protagonistlist[VIEW_GUNCONTROL]++;
          case LAWFLAG_ASSAULT:
            genrelist[GENRE_NOIR]++;
          case LAWFLAG_CARTHEFT:
            genrelist[GENRE_NOIR]++;
          case LAWFLAG_CCFRAUD:
            genrelist[GENRE_SPY]++;
          case LAWFLAG_THEFT:
            genrelist[GENRE_NOIR]++;
            settinglist[VIEW_TAXES]++;
          case LAWFLAG_PROSTITUTION:
            genrelist[GENRE_NOIR]++;
            genrelist[GENRE_PORNOGRAPHY]++;
            protagonistlist[VIEW_SEXUALFREEDOM]++;
            settinglist[VIEW_WOMEN]++;
          case LAWFLAG_ADULTERY:
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_ROMANCE]++;
            protagonistlist[VIEW_SEXUALFREEDOM]++;
            settinglist[VIEW_WOMEN]++;
          case LAWFLAG_HOMOSEXUALITY:
            genrelist[GENRE_PORNOGRAPHY]++;
            genrelist[GENRE_ROMANCE]++;
            protagonistlist[VIEW_GAY]++;
          case LAWFLAG_HIREILLEGAL:
            genrelist[GENRE_NOIR]++;
            settinglist[VIEW_IMMIGRATION]++;
          case LAWFLAG_COMMERCE:
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SPY]++;
          case LAWFLAG_INFORMATION:
            genrelist[GENRE_SCIFI]++;
            genrelist[GENRE_SPY]++;
          case LAWFLAG_BURIAL:
            genrelist[GENRE_NOIR]++;
            genrelist[GENRE_MYSTERY]++;
          case LAWFLAG_BREAKING:
            settinglist[VIEW_TAXES]++;
          case LAWFLAG_VANDALISM:
            genrelist[GENRE_NOIR]++;
          case LAWFLAG_RESIST:
            settinglist[VIEW_POLICEBEHAVIOR]++;
          case LAWFLAG_DISTURBANCE:
            break;
          case LAWFLAG_PUBLICNUDITY:
            genrelist[GENRE_PORNOGRAPHY]++;
            protagonistlist[VIEW_SEXUALFREEDOM]++;
          case LAWFLAG_ATHLETICS:
            genrelist[GENRE_PORNOGRAPHY]++;
            protagonistlist[VIEW_ATHLETICS]++;
          case LAWFLAG_LOITERING:
            break;
          default:
            break;
        }
        for (j = 0; j < GENRENUM; j++) {
          if (genrelist[j] != 0) {
            for (k = 0; k < VIEWNUM; k++) {
              if (protagonistlist[k] != 0) {
                for (l = 0; l < VIEWNUM; l++) {
                  if (settinglist[l] != 0) {
                    await checkMovieInspiration(
                      seriousness ~/ 5,
                      j,
                      k,
                      l,
                      alignment,
                      INSPIRATION_TRIAL,
                      i,
                      1,
                    );
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  Future<int> checkMovieInspiration(
    int percentilechance,
    int genre,
    int protagonistview,
    int settingview,
    int alignment,
    int inspirationtype,
    int inspirer,
    int canseethings,
  ) async {
    int p = 0;
    int i = 0;
    int s = 0;
    int b = 0;
    int moviereciprocal = 0;
    Movie? newMovie;
    if (preventnewmovies != 0) {
      return -1;
    }
    if (movieFrequency == MOVIENUMBER_FREQUENT) {
      moviereciprocal = 1;
    } else if (movieFrequency == MOVIENUMBER_COMMON) {
      moviereciprocal = 2;
    } else if (movieFrequency == MOVIENUMBER_UNCOMMON) {
      moviereciprocal = 4;
    } else if (movieFrequency == MOVIENUMBER_RARE) {
      moviereciprocal = 8;
    } else if (movieFrequency == MOVIENUMBER_EXOTIC) {
      moviereciprocal = 16;
    } else {
      return -1;
    }
    if (rng.draw(100 * moviereciprocal) >= percentilechance) {
      return -1;
    } else {
      newMovie = Movie();
    }
    // Indexing
    if (moviesCreated < 0) {
      moviesCreated = 0;
      for (i = 0; i.toUnsigned(32) < films.length; i++) {
        if (films[i].identifier >= moviesCreated) {
          moviesCreated = films[i].identifier + 1;
        }
      }
    }

    newMovie.releasestage = MOVIERELEASE_INSPIRED;
    newMovie.genre = genre;
    newMovie.protagonistview = protagonistview;
    newMovie.antagonistview = settingview;
    if (genre < 0) {
      newMovie.genre = rng.draw(GENRENUM);
    }
    if (protagonistview < 0) {
      newMovie.protagonistview = await randomMovieViewByGenre(newMovie.genre);
    }
    if (settingview < 0) {
      newMovie.antagonistview = await randomMovieViewByGenre(newMovie.genre);
    }
    newMovie.initialpublicopinion =
        publicMood(LAW_MOOD) > publicMood(LAW_STALIN)
        ? publicMood(LAW_STALIN)
        : publicMood(LAW_MOOD);
    newMovie.inspirationalignment = alignment;
    newMovie.liberalscriptediting = 0;
    newMovie.directorid = -1;
    newMovie.leadid = -1;
    newMovie.budget =
        100 *
        (1 +
            rng.draw(200) +
            (2 * percentilechance).abs() +
            20 * newMovie.inspirationalignment.abs());
    if (inspirationtype == INSPIRATION_SEQUEL) {
      newMovie.budget += 100 * (2 * percentilechance).abs();
    } else if (inspirationtype == INSPIRATION_COPYCAT) {
      newMovie.budget ~/= 2;
    }
    // Childhood announcements have their own screen. Later events can
    // still have a report above the movie notice, so leave those rows alone.
    final childhood = inspirationtype == INSPIRATION_BEGINNING;
    final inset = childhood ? 3 : 0;
    void nextParagraph() {
      screen.paragraph(screen.nextRow + (childhood ? 1 : 0), inset: inset);
    }

    screen.paragraph(childhood ? 4 : 12, inset: inset);
    gameLog.newline();
    switch (newMovie.genre) {
      case GENRE_ACTION:
        addText("An action movie has been inspired. ", gameLog);
      case GENRE_ADVENTURE:
        addText("An adventure movie has been inspired. ", gameLog);
      case GENRE_COMEDY:
        addText("A comedy movie has been inspired. ", gameLog);
      case GENRE_DISASTER:
        addText("A disaster movie has been inspired. ", gameLog);
      case GENRE_DRAMA:
        addText("A dramatic movie has been inspired. ", gameLog);
      case GENRE_FANTASY:
        addText("A fantasy movie has been inspired. ", gameLog);
      case GENRE_HORROR:
        addText("A horror movie has been inspired. ", gameLog);
      case GENRE_MARTIALARTS:
        addText("A martial arts flick has been inspired. ", gameLog);
      case GENRE_MONSTER:
        addText("A monster movie has been inspired. ", gameLog);
      case GENRE_MYSTERY:
        addText("A mystery has been inspired. ", gameLog);
      case GENRE_NOIR:
        addText("A film noir has been inspired. ", gameLog);
      case GENRE_PORNOGRAPHY:
        addText("A pornographic movie has been inspired. ", gameLog);
      case GENRE_ROMANCE:
        addText("A romantic movie has been inspired. ", gameLog);
      case GENRE_SCIFI:
        addText("A science fiction movie has been inspired. ", gameLog);
      case GENRE_SPACEOPERA:
        addText("A space opera has been inspired. ", gameLog);
      case GENRE_SPY:
        addText("A spy thriller has been inspired. ", gameLog);
      case GENRE_SUPERHERO:
        addText("A superhero movie has been inspired. ", gameLog);
      case GENRE_WAR:
        addText("A war movie has been inspired. ", gameLog);
      case GENRE_WESTERN:
        addText("A western has been inspired. ", gameLog);
      default:
        addText("Movie genre ");
        addText(newMovie.genre);
        addText(" bad!");
        await readKey();
        endGame(1);
    }
    addText("(index ");
    addText(films.length);
    addText(") ");
    nextParagraph();
    switch (newMovie.inspirationalignment) {
      case ALIGN_ELITELIBERAL:
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        addText(
          "The producer is a worthy Elite Liberal so rare in the film industry. ",
          gameLog,
        );
      case ALIGN_LIBERAL:
        setColor(COLOR_BLUE, COLOR_BLACK, true, false);
        addText(
          "The producer is decidedly Liberal, but could be more progressive. ",
          gameLog,
        );
      case ALIGN_MODERATE:
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        addText(
          "The producer in undecided on the political spectrum. ",
          gameLog,
        );
      case ALIGN_CONSERVATIVE:
        setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        addText(
          "The producer is a misguided Conservative, but is not quite evil. ",
          gameLog,
        );
      case ALIGN_ARCHCONSERVATIVE:
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        addText("The producer worships Ronald Reagan like a god. ", gameLog);
      case ALIGN_STALINIST:
        setColor(COLOR_RED, COLOR_BLACK, true, false);
        addText(
          "The producer will surely make a movie worthy of Joseph Stalin! ",
          gameLog,
        );
      default:
        addText("CheckMovieInspiration: alignment ");
        addText(genre);
        addText(" not found!");
    }
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    nextParagraph();
    switch (newMovie.protagonistview) {
      case VIEW_GAY:
        addText(
          "It will be about a gay person persecuted for xer orientation, ",
          gameLog,
        );
      case VIEW_DEATHPENALTY:
        addText(
          "It will feature a person wrongly condemned to death, ",
          gameLog,
        );
      case VIEW_TAXES:
        addText(
          "The protagonist will be victimized by a regressive tax structure, ",
          gameLog,
        );
      case VIEW_NUCLEARPOWER:
        addText(
          "The plot is about a scientist who works on nuclear energy, ",
          gameLog,
        );
      case VIEW_ANIMALRESEARCH:
        addText(
          "One of the villains will conduct unethical research on animals, ",
          gameLog,
        );
      case VIEW_FOOD:
        addText(
          "It will be about a farmer forced to grow exploitative food products, ",
          gameLog,
        );
      case VIEW_POLICEBEHAVIOR:
        addText(
          "The protagonist will be recruited into a major police force, ",
          gameLog,
        );
      case VIEW_TORTURE:
        addText(
          "It's about an agent who gets creative extracting information from prisoners, ",
          gameLog,
        );
      case VIEW_INTELLIGENCE:
        addText(
          "It's about a secret agent who has to spy on xer own people, ",
          gameLog,
        );
      case VIEW_FREESPEECH:
        addText(
          "It will be about about a writer convicted of publishing inflamatory ideas, ",
          gameLog,
        );
      case VIEW_PATRIOTISM:
        addText(
          "The protagonist will have to choose between loyalty to government and loyalty to nation, ",
          gameLog,
        );
      case VIEW_GENETICS:
        addText(
          "The hero's story focuses on the dangers of genetic modification, ",
          gameLog,
        );
      case VIEW_JUSTICES:
        addText(
          "It's about a judge who wrongfully convicted an innocent, ",
          gameLog,
        );
      case VIEW_GUNCONTROL:
        addText(
          "It features a dealer who sells guns to potential criminals, ",
          gameLog,
        );
      case VIEW_SWEATSHOPS:
        addText(
          "The protagonist's labor is exploited by xer employer, ",
          gameLog,
        );
      case VIEW_POLLUTION:
        addText(
          "One aspect of the villain's plot is that it will destroy the hero's hometown with pollution, ",
          gameLog,
        );
      case VIEW_CORPORATECULTURE:
        addText(
          "A major character will try to climb the corporate ladder, ",
          gameLog,
        );
      case VIEW_CEOSALARY:
        addText(
          "The wealthy CEO of a large corporation will be a major character, ",
          gameLog,
        );
      case VIEW_WOMEN:
        addText(
          "It will be about a woman in a male-dominated environment, ",
          gameLog,
        );
      case VIEW_SEXUALFREEDOM:
        addText(
          "It will be about a woman pressured to marry against her will, ",
          gameLog,
        );
      case VIEW_ATHLETICS:
        addText(
          "One of the heroes will be an athlete trying to promote awareness through xer sports persona, ",
          gameLog,
        );
      case VIEW_CIVILRIGHTS:
        addText(
          "It will be about a family suffering from racial discrimination, ",
          gameLog,
        );
      case VIEW_DRUGS:
        addText(
          "A major character will be featured using recreational drugs, ",
          gameLog,
        );
      case VIEW_IMMIGRATION:
        addText(
          "The hero will be a recent immigrant from a foriegn country, ",
          gameLog,
        );
      case VIEW_MILITARY:
        addText(
          "It will be about a soldier in a preemptive invasion, ",
          gameLog,
        );
      case VIEW_UNITEDNATIONS:
        addText(
          "It will be about a soldier on a peacekeeping mission, ",
          gameLog,
        );
      case VIEW_PRISONS:
        addText("It will start with a riot in a prison, ", gameLog);
      case VIEW_ELECTIONS:
        addText(
          "The villain is a politician trying to fix xer re-election, ",
          gameLog,
        );
      case VIEW_BIODIVERSITY:
        addText(
          "The hero will be fighting to save endangered species, ",
          gameLog,
        );
      case VIEW_RELIGION:
        addText(
          "The hero will be under threat for xer religious beliefs, ",
          gameLog,
        );
      case VIEW_AMERINDIANS:
        addText(
          "One of the heroes will be hated for xer Native American heritage, ",
          gameLog,
        );
      case VIEW_SUPERHUMANS:
        addText(
          "The villain will be a threat to society with xer superhuman powers, ",
          gameLog,
        );
      case VIEW_AMRADIO:
        addText(
          "It will be about a radio personality who distorts news broadcasts, ",
          gameLog,
        );
      case VIEW_CABLENEWS:
        addText(
          "It will be about a news editor who advocates wrongful Conservative thought ",
          gameLog,
        );
      case VIEW_LIBERALCRIMESQUAD:
        addText("One of the main characters is a liberal terrorist, ", gameLog);
      case VIEW_LIBERALCRIMESQUADPOS:
        addText(
          "One of the main characters is a liberal freedom fighter, ",
          gameLog,
        );
      case VIEW_TERRAVITAE:
        addText(
          "The producer remarked that one of the characters is inspired by Vivian Pines, ",
          gameLog,
        );
      case VIEW_CONSERVATIVECRIMESQUAD:
        addText(
          "One of the main characters is a conservative terrorist, ",
          gameLog,
        );
      default:
        host.log(
          formatText("CheckMovieInspiration: protagonist view %d not found\n", [
            newMovie.protagonistview,
          ]),
        );
    }
    switch (newMovie.antagonistview) {
      case VIEW_GAY:
        addText(
          "while persons of non-standard sexual preference are routinely persecuted.",
          gameLog,
        );
      case VIEW_DEATHPENALTY:
        addText(
          "while one of the characters' friends awaits execution in prison.",
          gameLog,
        );
      case VIEW_TAXES:
        addText(
          "while working-class people are driven out of hearth and home by oppressive taxes.",
          gameLog,
        );
      case VIEW_NUCLEARPOWER:
        addText(
          "while lingering radioactivity causes health problems for many of the characters.",
          gameLog,
        );
      case VIEW_ANIMALRESEARCH:
        addText(
          "with a large part of the film set in an animal research facility.",
          gameLog,
        );
      case VIEW_FOOD:
        addText(
          "while all of the food available is horribly exploitative.",
          gameLog,
        );
      case VIEW_POLICEBEHAVIOR:
        addText(
          "with rampant brutality by law enforcement serving as a major theme.",
          gameLog,
        );
      case VIEW_TORTURE:
        addText(
          "while another character suffers the aftereffects of being tortured.",
          gameLog,
        );
      case VIEW_INTELLIGENCE:
        addText(
          "with a constant presence of government spying throughout.",
          gameLog,
        );
      case VIEW_FREESPEECH:
        addText(
          "and the movie pulls the stops loose at criticizing government and the media.",
          gameLog,
        );
      case VIEW_PATRIOTISM:
        addText(
          "with nationalistic expansion being a recurring theme in the film.",
          gameLog,
        );
      case VIEW_GENETICS:
        addText(
          "while much of the food in the movie is specially bred or genetically modified.",
          gameLog,
        );
      case VIEW_JUSTICES:
        addText(
          "while corruption in the legal system surfaces at many points in the movie.",
          gameLog,
        );
      case VIEW_GUNCONTROL:
        addText(
          "with nearly everyone in the film armed with insanely dangerous weapons.",
          gameLog,
        );
      case VIEW_SWEATSHOPS:
        addText(
          "while labor riots rage constantly in the background.",
          gameLog,
        );
      case VIEW_POLLUTION:
        addText(
          "with the whole setting overshadowed by a pall of pollution.",
          gameLog,
        );
      case VIEW_CORPORATECULTURE:
        addText("while being bombarded with corporate lies.", gameLog);
      case VIEW_CEOSALARY:
        addText(
          "with an obvious class structure dividing the rich from the poor.",
          gameLog,
        );
      case VIEW_WOMEN:
        addText(
          "while society relegates women to domestic and reproductive roles.",
          gameLog,
        );
      case VIEW_SEXUALFREEDOM:
        addText(
          "while freedom of reproductive choice is stifled by the villains.",
          gameLog,
        );
      case VIEW_ATHLETICS:
        addText(
          "all the while female athletes are forced out of their sport to preserve modesty.",
          gameLog,
        );
      case VIEW_CIVILRIGHTS:
        addText(
          "with racial discrimination a defining characteristic of the film's villains.",
          gameLog,
        );
      case VIEW_DRUGS:
        addText(
          "with a massive war on drugs being fought in the background.",
          gameLog,
        );
      case VIEW_IMMIGRATION:
        addText(
          "while foriegners are consistently mistreated by the villains.",
          gameLog,
        );
      case VIEW_MILITARY:
        addText("set in the midst of a major, uncessary, war.", gameLog);
      case VIEW_UNITEDNATIONS:
        addText(
          "with a dictator who commits crimes against humanity as one of the villains.",
          gameLog,
        );
      case VIEW_PRISONS:
        addText(
          "with prison-based gangs acting as footsoldiers for the villains.",
          gameLog,
        );
      case VIEW_ELECTIONS:
        addText(
          "with constant political and electoral corruption in the background.",
          gameLog,
        );
      case VIEW_BIODIVERSITY:
        addText(
          "with the rape of nature by humanity evident in almost every scene.",
          gameLog,
        );
      case VIEW_RELIGION:
        addText(
          "and in which religious dissidents are burned alive for their beliefs.",
          gameLog,
        );
      case VIEW_AMERINDIANS:
        addText(
          "and with Native American secondary characters being brutally mistreated.",
          gameLog,
        );
      case VIEW_SUPERHUMANS:
        addText(
          "while the government passes more and more legislation limiting the rights of superhumans.",
          gameLog,
        );
      case VIEW_AMRADIO:
        addText(
          "with major events in the story presented in the form of radio broadcasts and newspaper articles.",
          gameLog,
        );
      case VIEW_CABLENEWS:
        addText(
          "with major events in the story presented in the form of television talkshows and newspaper articles.",
          gameLog,
        );
      case VIEW_LIBERALCRIMESQUAD:
        addText(
          "with attacks by liberal terrorists responsible for some of the characters' motives.",
          gameLog,
        );
      case VIEW_LIBERALCRIMESQUADPOS:
        addText(
          "while the movie debates the merits of being politically active.",
          gameLog,
        );
      case VIEW_TERRAVITAE:
        addText(
          "with an organization clearly inspired by Terra Vitae providing support for the heroes.",
          gameLog,
        );
      case VIEW_CONSERVATIVECRIMESQUAD:
        addText(
          "with attacks by conservative terrorists responsible for some of the characters' motives.",
          gameLog,
        );
      default:
        host.log(
          formatText("CheckMovieInspiration: setting view %d not found\n", [
            newMovie.antagonistview,
          ]),
        );
    }
    switch (inspirationtype) {
      case INSPIRATION_TSHIRTSALES:
      case INSPIRATION_ARTSALES:
      case INSPIRATION_MUSICSALES:
      case INSPIRATION_BOOKSALES:
      case INSPIRATION_TROUBLEFIGHT:
      case INSPIRATION_SLEEPERADVOCACY:
        for (p = 0; p.toUnsigned(32) < pool.length; p++) {
          if (pool[p].id == inspirer) {
            addText(" This movie was inspired by ", gameLog);
            addText(pool[p].name, gameLog);
            addText("'s activism.", gameLog);
            break;
          }
        }
      case INSPIRATION_REGULARLOVE:
        for (p = 0; p.toUnsigned(32) < pool.length; p++) {
          if (pool[p].id == inspirer) {
            addText(" This movie was inspired by ", gameLog);
            addText(pool[p].name, gameLog);
            addText("'s active sex life.", gameLog);
            break;
          }
        }
      case INSPIRATION_MONTHLY:
        if (inspirer == VIEW_AMRADIO) {
          addText(
            " This movie was inspired through AM Radio propaganda.",
            gameLog,
          );
        } else if (inspirer == VIEW_CABLENEWS) {
          addText(" This movie was inspired through Cable News lies.", gameLog);
        } else if (inspirer == VIEW_STALIN) {
          addText(
            " This movie was inspired through the secret machinations of Stalinist conspirators.",
            gameLog,
          );
        } else if (inspirer == VIEW_TERRAVITAE) {
          addText(
            " This movie was inspired by Terra Vitae's seduction-infiltration of the movie industry.",
            gameLog,
          );
        } else if (inspirer == VIEW_CONSERVATIVECRIMESQUAD) {
          addText(
            " This movie was inspired by the New Earth Conspiracy's clandestine activities.",
            gameLog,
          );
        } else {
          addText(
            " This movie is inspired by Software Bugs Unanimous.",
            gameLog,
          );
          addText(" incidntally the number is ");
          addText(inspirer);
        }
      case INSPIRATION_SEQUEL:
        addText(" This movie will be a sequel to a previous hit.", gameLog);
      case INSPIRATION_COPYCAT:
        addText(
          " This movie is another producer's attempt to cash in on the success of a classic.",
          gameLog,
        );
      case INSPIRATION_CONCEPTION:
        for (b = 0; b.toUnsigned(32) < pool.length; b++) {
          if (pool[b].id == children[inspirer].bearer) {
            break;
          }
        }
        for (s = 0; s.toUnsigned(32) < pool.length; s++) {
          if (pool[s].id == children[inspirer].sire) {
            break;
          }
        }
        addText(" This movie was inspired by ", gameLog);
        addText(pool[s].name, gameLog);
        addText(" impregnating ", gameLog);
        addText(pool[b].name, gameLog);
        addText(".", gameLog);
      case INSPIRATION_SUPERVILLAINDEFEAT:
        addText(
          " This movie is inspired by the LCS defeating a nefarious supervillain!",
          gameLog,
        );
        continue fallThrough4To7;
      fallThrough4To7:
      default:
        break;
    }
    nextParagraph();
    addText(" Note: this is movie ", gameLog);
    addText(moviesCreated, gameLog);
    addText(" to have been inspired. ", gameLog);
    gameLog.newline();
    final inspirerName = p < pool.length && pool[p].id == inspirer
        ? pool[p].name.toString()
        : "a Liberal";
    switch (inspirationtype) {
      case INSPIRATION_TSHIRTSALES:
        newMovie.originDescription.setText(
          formatText("%s's t-shirt sales.", [inspirerName]),
        );
      case INSPIRATION_ARTSALES:
        newMovie.originDescription.setText(
          formatText("%s's art sales.", [inspirerName]),
        );
      case INSPIRATION_MUSICSALES:
        newMovie.originDescription.setText(
          formatText("%s's music sales.", [inspirerName]),
        );
      case INSPIRATION_BOOKSALES:
        newMovie.originDescription.setText(
          formatText("%s's book sales.", [inspirerName]),
        );
      case INSPIRATION_HACKING:
        newMovie.originDescription.setText("your Liberal hacking.");
      case INSPIRATION_GRAFFITI:
        newMovie.originDescription.setText("your Liberal graffiti.");
      case INSPIRATION_TROUBLE:
        newMovie.originDescription.setText("your Liberal disobedience.");
      case INSPIRATION_TROUBLEFIGHT:
        newMovie.originDescription.setText(
          formatText("a fight in turn caused by %s causing trouble.", [
            inspirerName,
          ]),
        );
      case INSPIRATION_ATHLETICS:
        newMovie.originDescription.setText("your Liberal athletic activities.");
      case INSPIRATION_SECRETMISSION:
        newMovie.originDescription.setText("a Terra Vitae secret mission.");
      case INSPIRATION_DATING:
        newMovie.originDescription.setText("your Liberal love-recruitment.");
      case INSPIRATION_SIEGE:
        newMovie.originDescription.setText("a siege to a Liberal safehouse.");
      case INSPIRATION_NATUREDESTRUCTION:
        newMovie.originDescription.setText(
          "the rape of nature by Conservatives.",
        );
      case INSPIRATION_TRIAL:
        newMovie.originDescription.setText(
          formatText("one of your Liberal court cases about %s.", [
            getLawFlag(inspirer),
          ]),
        );
      case INSPIRATION_EXECUTION:
        newMovie.originDescription.setText(
          "one of your Liberals being put to death by the system!",
        );
      case INSPIRATION_PRISON:
        newMovie.originDescription.setText(
          "an event in prison involving one of your liberals.",
        );
      case INSPIRATION_NEWS:
        newMovie.originDescription.setText("a news story.");
      case INSPIRATION_MONTHLY:
        if (inspirer == VIEW_AMRADIO) {
          newMovie.originDescription.setText("AM Radio propaganda.");
        } else if (inspirer == VIEW_CABLENEWS) {
          newMovie.originDescription.setText("fake Cable News.");
        } else if (inspirer == VIEW_STALIN) {
          newMovie.originDescription.setText(
            "secret machinations of Stalinist conspirators.",
          );
        } else if (inspirer == VIEW_TERRAVITAE) {
          newMovie.originDescription.setText(
            "Terra Vitae's seduction-infiltration of the movie industry.",
          );
        } else if (inspirer == VIEW_CONSERVATIVECRIMESQUAD) {
          newMovie.originDescription.setText(
            "the New Earth Conspiracy's clandestine activities.",
          );
        } else {
          newMovie.originDescription.setText("Software Bugs Unanimous.");
        }
      case INSPIRATION_SLEEPERADVOCACY:
        newMovie.originDescription.setText("$inspirerName's sleeper advocacy.");
      case INSPIRATION_EVILPLAN:
        newMovie.originDescription.setText(
          "a supervillain pulling off an Evil Plan!",
        );
      case INSPIRATION_MAJORNEWS:
        newMovie.originDescription.setText("a major news event.");
      case INSPIRATION_BEGINNING:
        newMovie.originDescription.setText(
          "the LCS founder's tragic childhood.",
        );
      case INSPIRATION_SEQUEL:
        newMovie.originDescription.setText(
          "a previous hit by the same studio, to which this is a sequel.",
        );
      case INSPIRATION_COPYCAT:
        newMovie.originDescription.setText(
          "a previous hit by a different studio, of which this is a blatant attempt to copy its success.",
        );
      case INSPIRATION_REGULARLOVE:
        newMovie.originDescription.setText(
          formatText("%s' active sex life.", [inspirerName]),
        );
      case INSPIRATION_CONCEPTION:
        newMovie.originDescription.setText(
          formatText("%s impregnating %s.", [pool[s].name, pool[b].name]),
        );
      case INSPIRATION_SUPERVILLAINDEFEAT:
        newMovie.originDescription.setText("a supervillain being vanquished.");
      default:
        newMovie.originDescription.setText(
          " This movie's inspiration type is buggy!",
        );
    }
    if (childhood) screen.paragraph(screen.nextRow, inset: inset);
    addText("The principal inspiration is ");
    addText(newMovie.originDescription, gameLog);
    if (childhood) nextParagraph();
    if (newMovie.budget < 8000) {
      addText(
        " The studio backing this movie is a B-movie studio and will probably make a lousy movie.",
        gameLog,
      );
    } else if (newMovie.budget < 16000) {
      addText(
        " The studio backing the producer is a major studio, but the funding they're giving it looks like they don't intend for the film to be more than a seasonal blockbuster.",
        gameLog,
      );
    } else if (newMovie.budget < 32000) {
      addText(
        " This is one of the more anticipated movies of the year. A lot of money is going into it.",
        gameLog,
      );
    } else if (newMovie.budget < 64000) {
      addText(
        " This is a highly anticipated film. The studio is sparing no expense.",
        gameLog,
      );
    } else {
      addText(
        " The financial excesses of the movie industry are nowhere more apparent than in the making of this film!",
        gameLog,
      );
    }
    if (canseethings != 0) {
      if (childhood) {
        setColor(COLOR_BLACK, COLOR_BLACK, true);
        textAt(21, inset, "Press any key to continue.");
        setColor(COLOR_WHITE, COLOR_BLACK, true);
      }
      if (MonthWait.current == null) await readKey();
    }
    // So that movies don't interfere with each-other on screen.
    erase();
    newMovie.identifier = moviesCreated;
    films.add(newMovie);
    moviesCreated++;
    return newMovie.identifier;
  }

  Future<void> describeMovieCharacterRole(
    MovieCharacter? localCharacter,
    int maxgood,
    int maxevil,
    int ishenchmannotprotagonist,
  ) async {
    if (localCharacter!.preferredrole == CHARACTERROLE_PROTAGONIST_HENCHMAN) {
      if (ishenchmannotprotagonist != 0) {
        if (localCharacter.alignment >= CHARACTERALIGN_ANTIVILLAIN) {
          addText("The villain's henchman is ", gameLog);
        } else {
          addText("The antagonist's henchman is ", gameLog);
        }
        addText(localCharacter.name, gameLog);
        addText(". ", gameLog);
      } else {
        if (localCharacter.alignment <= CHARACTERALIGN_ANTIHERO) {
          addText("The ", gameLog);
          if (localCharacter.alignment == CHARACTERALIGN_ANTIHERO) {
            addText("anti", gameLog);
          }
          addText("hero", gameLog);
          if (localCharacter.gender == GENDER_FEMALE) {
            addText("ine", gameLog);
          }
          addText(" is ", gameLog);
          addText(localCharacter.name, gameLog);
          addText(". ", gameLog);
        } else {
          if (localCharacter.alignment == CHARACTERALIGN_ANTIVILLAIN) {
            addText("The antivillainous protagonist is ", gameLog);
          } else {
            addText("The villainous protagonist is ", gameLog);
          }
          addText(localCharacter.name, gameLog);
          addText(". ", gameLog);
        }
      }
    } else if (localCharacter.preferredrole == CHARACTERROLE_MAJORANTAGONIST) {
      if (localCharacter.alignment == CHARACTERALIGN_ANTIVILLAIN) {
        addText("The antivillain is ", gameLog);
      } else if (localCharacter.alignment == CHARACTERALIGN_VILLAIN) {
        addText("The villain is ", gameLog);
      } else if (localCharacter.alignment == CHARACTERALIGN_ANTIHERO) {
        addText("The sympathetic antagonist is ", gameLog);
      } else {
        addText("The heroic antagonist is ", gameLog);
      }
      addText(localCharacter.name, gameLog);
      addText(". ", gameLog);
    } else if (localCharacter.preferredrole == CHARACTERROLE_SIDEKICK) {
      addText("The protagonist's sidekick is ", gameLog);
      addText(localCharacter.name, gameLog);
      addText(". ", gameLog);
    } else if (localCharacter.preferredrole == CHARACTERROLE_LOVEINTEREST) {
      addText(
        "BUG! a love interest is being described as a primary character (i.e. hero, villain, sidekick, henchman)! ",
      );
      addText("Note: the character's name is ");
      addText(localCharacter.name);
      await readKey();
    }
  }

  int findMovieCharacter(
    int genre,
    int view,
    int role,
    int maxhero,
    int maxvillain,
  ) {
    int c = 0;
    int herofemalechance = 50;
    int villainfemalechance = 50;
    const malebiased = -1;
    const femalebiased = -2;
    int myfemalechance = 50;
    MovieCharacter? localCharacter;
    // Step one: is there a character available already?
    for (c = 0; c < movieActors.length; c++) {
      if (movieActors[c].alignment <= maxvillain &&
          movieActors[c].alignment >= maxhero) {
        if (movieActors[c].issue == view) {
          if (movieActors[c].alive != 0) {
            if (movieActors[c].preferredrole == role) {
              if (movieActors[c].genre == genre) {
                if (rng.draw(2) != 0) {
                  return c;
                }
              }
            }
          }
        }
      }
    }
    localCharacter = MovieCharacter();
    switch (view) {
      case VIEW_GENETICS:
        herofemalechance = 50;
        villainfemalechance = 50;
      case VIEW_GAY:
      case VIEW_FREESPEECH:
      case VIEW_JUSTICES:
      case VIEW_SWEATSHOPS:
      case VIEW_POLLUTION:
      case VIEW_CEOSALARY:
      case VIEW_CIVILRIGHTS:
      case VIEW_IMMIGRATION:
      case VIEW_ELECTIONS:
      case VIEW_AMERINDIANS:
      case VIEW_AMRADIO:
      case VIEW_LIBERALCRIMESQUAD:
      case VIEW_LIBERALCRIMESQUADPOS:
        herofemalechance = 50;
        villainfemalechance = malebiased;
      case VIEW_TAXES:
        herofemalechance = 50;
        villainfemalechance = femalebiased;
      case VIEW_DEATHPENALTY:
      case VIEW_NUCLEARPOWER:
      case VIEW_POLICEBEHAVIOR:
      case VIEW_TORTURE:
      case VIEW_INTELLIGENCE:
      case VIEW_PATRIOTISM:
      case VIEW_GUNCONTROL:
      case VIEW_DRUGS:
      case VIEW_MILITARY:
      case VIEW_UNITEDNATIONS:
      case VIEW_PRISONS:
      case VIEW_SUPERHUMANS:
      case VIEW_CONSERVATIVECRIMESQUAD:
        herofemalechance = malebiased;
        villainfemalechance = malebiased;
      case VIEW_ANIMALRESEARCH:
      case VIEW_FOOD:
      case VIEW_CORPORATECULTURE:
      case VIEW_SEXUALFREEDOM:
      case VIEW_BIODIVERSITY:
      case VIEW_RELIGION:
      case VIEW_TERRAVITAE:
        herofemalechance = femalebiased;
        villainfemalechance = malebiased;
      case VIEW_CABLENEWS:
        herofemalechance = femalebiased;
        villainfemalechance = femalebiased;
      case VIEW_WOMEN:
        herofemalechance = 100;
        villainfemalechance = malebiased;
      case VIEW_ATHLETICS:
        herofemalechance = 100;
        villainfemalechance = 0;
      default:
        break;
    }
    // Alignment first
    localCharacter.alignment = maxhero + rng.draw(1 + (maxvillain - maxhero));
    // Gender second
    if (localCharacter.alignment <= CHARACTERALIGN_ANTIHERO) {
      myfemalechance = herofemalechance;
    } else {
      myfemalechance = villainfemalechance;
    }
    if (myfemalechance == malebiased) {
      myfemalechance = attitude[VIEW_WOMEN] + 50 + 25 * laws[LAW_WOMEN];
      myfemalechance ~/= 4;
    } else if (myfemalechance == femalebiased) {
      myfemalechance = 150 - (attitude[VIEW_WOMEN] + 25 * laws[LAW_WOMEN]);
      myfemalechance = 50 + myfemalechance ~/ 4;
    }
    if (rng.draw(100) < myfemalechance) {
      localCharacter.gender = GENDER_FEMALE;
    } else {
      localCharacter.gender = GENDER_MALE;
    }
    // Name
    generateName(localCharacter.name, localCharacter.gender);
    // Other stuff that doesn't need to be calculated
    localCharacter.issue = view;
    localCharacter.alive = 1;
    localCharacter.preferredrole = role;
    localCharacter.genre = genre;
    localCharacter.lover = -1;
    // Input into the vector and we're done!
    movieActors.add(localCharacter);
    return movieActors.length - 1;
  }

  Future<int> getMovieViewForCreature(Creature subject) async {
    int useablelocation = -1;
    // First step: does the creature's type have an obvious associated view?
    switch (subject.type) {
      case CREATURE_AMERINDIAN_CITIZEN:
      case CREATURE_AMERINDIAN_POLICE:
      case CREATURE_AMERINDIAN_SHAMAN:
        return VIEW_AMERINDIANS;
      case CREATURE_RADIOPERSONALITY:
        return VIEW_AMRADIO;
      case CREATURE_GUARDDOG:
        return VIEW_ANIMALRESEARCH;
      case CREATURE_FOOTBALLCOACH:
      case CREATURE_YOGAINSTRUCTOR:
      case CREATURE_MARTIALARTIST:
      case CREATURE_ATHLETE:
      case CREATURE_CHEERLEADER:
        return VIEW_ATHLETICS;
      case CREATURE_GRADUATESTUDENT:
        return VIEW_BIODIVERSITY;
      case CREATURE_NEWSANCHOR:
        return VIEW_CABLENEWS;
      case CREATURE_CORPORATE_CEO:
      case CREATURE_WORKER_SERVANT:
      case CREATURE_SOCIALITE:
      case CREATURE_WORKER_JANITOR:
      case CREATURE_MAFIA_YOYIMBO:
        return VIEW_CEOSALARY;
      case CREATURE_CORPORATE_MANAGER:
      case CREATURE_TELEMARKETER:
      case CREATURE_CARSALESMAN:
      case CREATURE_OFFICEWORKER:
        return VIEW_CORPORATECULTURE;
      case CREATURE_CCS_VIGILANTE:
      case CREATURE_CCS_ARCHCONSERVATIVE:
      case CREATURE_CCS_MOLOTOV:
      case CREATURE_CCS_SNIPER:
        return VIEW_CONSERVATIVECRIMESQUAD;
      case CREATURE_DEATHSQUAD:
        return VIEW_DEATHPENALTY;
      case CREATURE_GANGMEMBER:
      case CREATURE_CRACKHEAD:
        return VIEW_DRUGS;
      case CREATURE_POLITICIAN:
      case CREATURE_MAFIA_DON:
      case CREATURE_AGENCYASSASSIN:
        return VIEW_ELECTIONS;
      case CREATURE_FIREFIGHTER:
      case CREATURE_COLLEGESTUDENT:
      case CREATURE_MUSICIAN:
      case CREATURE_CRITIC_ART:
      case CREATURE_CRITIC_MUSIC:
      case CREATURE_TEACHER:
      case CREATURE_PAINTER:
      case CREATURE_SCULPTOR:
      case CREATURE_AUTHOR:
      case CREATURE_JOURNALIST:
      case CREATURE_PHOTOGRAPHER:
      case CREATURE_CAMERAMAN:
      case CREATURE_ACTOR:
      case CREATURE_DIRECTOR:
        return VIEW_FREESPEECH;
      case CREATURE_FASTFOODWORKER:
      case CREATURE_BAKER:
      case CREATURE_BARISTA:
      case CREATURE_BARTENDER:
      case CREATURE_CHEF:
      case CREATURE_HICK:
        return VIEW_FOOD;
      case CREATURE_GENETIC:
      case CREATURE_DOCTOR:
      case CREATURE_NURSE:
        return VIEW_GENETICS;
      case CREATURE_BOUNCER:
      case CREATURE_SECURITYGUARD:
      case CREATURE_MERC:
      case CREATURE_MAFIA_GOON:
      case CREATURE_MAFIA_HITMAN:
      case CREATURE_MURDERER:
        return VIEW_GUNCONTROL;
      case CREATURE_AGENT:
      case CREATURE_PROGRAMMER:
      case CREATURE_SECRET_SERVICE:
        return VIEW_INTELLIGENCE;
      case CREATURE_JUDGE_LIBERAL:
      case CREATURE_JUDGE_CONSERVATIVE:
      case CREATURE_JUROR:
      case CREATURE_LAWYER:
        return VIEW_JUSTICES;
      case CREATURE_POLITICALACTIVIST:
        return VIEW_LIBERALCRIMESQUAD;
      case CREATURE_HIPPIE:
        return VIEW_LIBERALCRIMESQUADPOS;
      case CREATURE_TANK:
      case CREATURE_SOLDIER:
      case CREATURE_MILITARYPOLICE:
      case CREATURE_SEAL:
      case CREATURE_POWERSOLDIER:
        return VIEW_MILITARY;
      case CREATURE_VETERAN:
      case CREATURE_HARDENED_VETERAN:
      case CREATURE_MILITARYOFFICER:
        return VIEW_UNITEDNATIONS;
      case CREATURE_COP:
      case CREATURE_SWAT:
      case CREATURE_GANGUNIT:
        return VIEW_POLICEBEHAVIOR;
      case CREATURE_BIKER:
      case CREATURE_TRUCKER:
      case CREATURE_TAXIDRIVER:
        return VIEW_POLLUTION;
      case CREATURE_EDUCATOR:
      case CREATURE_PRISONER:
      case CREATURE_PRISONGUARD:
      case CREATURE_PSYCHOLOGIST:
        return VIEW_PRISONS;
      case CREATURE_PRIEST:
      case CREATURE_AMATEURMAGICIAN:
      case CREATURE_NUN:
        return VIEW_RELIGION;
      case CREATURE_PROSTITUTE:
      case CREATURE_DANCER:
      case CREATURE_HAIRSTYLIST:
      case CREATURE_FASHIONDESIGNER:
      case CREATURE_BESTMAN:
      case CREATURE_BRIDE:
      case CREATURE_GROOM:
      case CREATURE_MAFIA_LADY:
      case CREATURE_MAIDOFHONOR:
        return VIEW_SEXUALFREEDOM;
      case CREATURE_SUPERHERO:
      case CREATURE_SUPERCRIMINAL:
      case CREATURE_SUPERMINION:
      case CREATURE_SUPERVILLAIN:
        return VIEW_SUPERHUMANS;
      case CREATURE_WORKER_SWEATSHOP:
      case CREATURE_WORKER_FACTORY_NONUNION:
      case CREATURE_WORKER_FACTORY_CHILD:
      case CREATURE_WORKER_FACTORY_UNION:
      case CREATURE_CONSTRUCTIONWORKER:
        return VIEW_SWEATSHOPS;
      case CREATURE_LANDLORD:
      case CREATURE_RETIREE:
      case CREATURE_BANK_TELLER:
      case CREATURE_BANK_MANAGER:
        return VIEW_TAXES;
      case CREATURE_TERRAVITAE_AGENT:
      case CREATURE_TERRAVITAE_LEADER:
      case CREATURE_TERRAVITAE_SPOUSE:
      case CREATURE_TERRAVITAE_STUDENT:
        return VIEW_TERRAVITAE;
      case CREATURE_SCIENTIST_LABTECH:
      case CREATURE_SCIENTIST_EMINENT:
        if (subject.location == SITE_BUSINESS_TERRAVITAE) {
          return VIEW_BIODIVERSITY;
        }
        if (subject.location == SITE_LABORATORY_COSMETICS) {
          return VIEW_ANIMALRESEARCH;
        } else if (subject.location == SITE_LABORATORY_GENETIC) {
          return VIEW_GENETICS;
        } else if (subject.location == SITE_INDUSTRY_NUCLEAR) {
          return VIEW_NUCLEARPOWER;
        } else if (subject.location == SITE_OUTDOOR_WILDERNESS) {
          return VIEW_BIODIVERSITY;
        } else {
          break;
        }
      case CREATURE_MUTANT:
        if (laws[LAW_POLLUTION] < laws[LAW_NUCLEARPOWER]) {
          return VIEW_POLLUTION;
        } else {
          return VIEW_NUCLEARPOWER;
        }
      case CREATURE_WORKER_SECRETARY:
      case CREATURE_TEENAGER:
      case CREATURE_SEWERWORKER:
      case CREATURE_MATHEMATICIAN:
      case CREATURE_HSDROPOUT:
      case CREATURE_BUM:
      case CREATURE_ENGINEER:
      case CREATURE_MAILMAN:
      case CREATURE_GARBAGEMAN:
      case CREATURE_PLUMBER:
      case CREATURE_CLERK:
      case CREATURE_THIEF:
      case CREATURE_LOCKSMITH:
        break;
      default:
        addText("get_movie_view_for_creature: creature ");
        addText(subject.type);
        addText(" not found");
        await readKey();
    }
    if (subject.location < 0) {
      if (subject.base < 0) {
        return -1;
      } else {
        useablelocation = subject.base;
      }
    } else {
      useablelocation = subject.location;
    }
    // Your type does not determine your view, so we move instead to your location
    switch (locations[useablelocation].type) {
      case SITE_CITY_MOBILE:
      case SITE_CITY_ANCHORAGE:
      case SITE_CITY_LITTLE_ROCK:
      case SITE_CITY_PHOENIX:
      case SITE_CITY_LOS_ANGELES:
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
      case SITE_CITY_SEATTLE:
      case SITE_CITY_MORGANTOWN:
      case SITE_CITY_MILWAUKEE:
      case SITE_CITY_CASPER:
      case SITE_CITY_PAGO_PAGO:
      case SITE_CITY_DEDEDO:
      case SITE_CITY_SAIPAN:
      case SITE_CITY_SAN_JUAN:
      case SITE_CITY_CHARLOTTE_AMALIE:
      case SITE_CITY_WASHINGTON_DC:
      case SITE_CITY_NOCITY:
        return -1;
      case SITE_DOWNTOWN:
        return VIEW_CORPORATECULTURE;
      case SITE_COMMERCIAL:
        return VIEW_CORPORATECULTURE;
      case SITE_UDISTRICT:
        return VIEW_FREESPEECH;
      case SITE_OUTOFTOWN:
        return VIEW_AMRADIO;
      case SITE_INDUSTRIAL:
        return VIEW_POLLUTION;
      case SITE_TRAVEL:
        return -1;
      case SITE_HOSPITAL_CLINIC:
        return VIEW_TAXES;
      case SITE_HOSPITAL_UNIVERSITY:
        return VIEW_TAXES;
      case SITE_BUSINESS_PAWNSHOP:
        return VIEW_GUNCONTROL;
      case SITE_BUSINESS_DEPTSTORE:
        return VIEW_CORPORATECULTURE;
      case SITE_BUSINESS_HALLOWEEN:
        return VIEW_RELIGION;
      case SITE_BUSINESS_ARMSDEALER:
        return VIEW_GUNCONTROL;
      case SITE_BUSINESS_CARDEALERSHIP:
        return VIEW_CORPORATECULTURE;
      case SITE_RESIDENTIAL_SHELTER:
        return VIEW_TAXES;
      case SITE_RESIDENTIAL_TENEMENT:
        return VIEW_TAXES;
      case SITE_RESIDENTIAL_APARTMENT:
        return VIEW_PATRIOTISM;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        return VIEW_TAXES;
      case SITE_RESIDENTIAL_BOMBSHELTER:
        return VIEW_NUCLEARPOWER;
      case SITE_LABORATORY_COSMETICS:
        return VIEW_ANIMALRESEARCH;
      case SITE_LABORATORY_GENETIC:
        return VIEW_GENETICS;
      case SITE_GOVERNMENT_POLICESTATION:
        return VIEW_POLICEBEHAVIOR;
      case SITE_GOVERNMENT_COURTHOUSE:
        return VIEW_JUSTICES;
      case SITE_GOVERNMENT_PRISON:
        return VIEW_PRISONS;
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
        return VIEW_INTELLIGENCE;
      case SITE_GOVERNMENT_FIRESTATION:
        return VIEW_FREESPEECH;
      case SITE_INDUSTRY_SWEATSHOP:
        return VIEW_SWEATSHOPS;
      case SITE_INDUSTRY_POLLUTER:
        return VIEW_POLLUTION;
      case SITE_INDUSTRY_NUCLEAR:
        return VIEW_NUCLEARPOWER;
      case SITE_INDUSTRY_WAREHOUSE:
        return VIEW_LIBERALCRIMESQUAD;
      case SITE_CORPORATE_HEADQUARTERS:
        return VIEW_CORPORATECULTURE;
      case SITE_CORPORATE_HOUSE:
        return VIEW_CEOSALARY;
      case SITE_MEDIA_AMRADIO:
        return VIEW_AMRADIO;
      case SITE_MEDIA_CABLENEWS:
        return VIEW_CABLENEWS;
      case SITE_BUSINESS_CRACKHOUSE:
        return VIEW_DRUGS;
      case SITE_BUSINESS_JUICEBAR:
        return VIEW_FOOD;
      case SITE_BUSINESS_CIGARBAR:
        return VIEW_WOMEN;
      case SITE_BUSINESS_LATTESTAND:
        return VIEW_FOOD;
      case SITE_BUSINESS_VEGANCOOP:
        return VIEW_FOOD;
      case SITE_BUSINESS_INTERNETCAFE:
        return VIEW_CORPORATECULTURE;
      case SITE_BUSINESS_BARANDGRILL:
        return VIEW_PATRIOTISM;
      case SITE_OUTDOOR_PUBLICPARK:
        return VIEW_ATHLETICS;
      case SITE_OUTDOOR_BUNKER:
        return VIEW_MILITARY;
      case SITE_GOVERNMENT_ARMYBASE:
        return VIEW_MILITARY;
      case SITE_BUSINESS_BANK:
        return VIEW_TAXES;
      case SITE_GOVERNMENT_LIBERAL_PARTY_HQ:
        return VIEW_LIBERALCRIMESQUADPOS;
      case SITE_GOVERNMENT_WHITE_HOUSE:
        return VIEW_ELECTIONS;
      case SITE_LABORATORY_SUPERHERO:
        return VIEW_SUPERHUMANS;
      case SITE_RESIDENTIAL_RESERVATION:
        return VIEW_AMERINDIANS;
      case SITE_RESIDENTIAL_MAFIA:
        return VIEW_ELECTIONS;
      case SITE_RESIDENTIAL_TERRAVITAE:
        return VIEW_TERRAVITAE;
      case SITE_BUSINESS_CHURCH:
        return VIEW_RELIGION;
      case SITE_BUSINESS_TERRAVITAE:
        return VIEW_TERRAVITAE;
      case SITE_OUTDOOR_PLAZA:
        return VIEW_SUPERHUMANS;
      case SITE_OUTDOOR_WILDERNESS:
        return VIEW_BIODIVERSITY;
      case SITE_EVIL_SUPERVILLAIN:
        return VIEW_SUPERHUMANS;
      default:
        addText("get_movie_view_for_creature: location ");
        addText(subject.location);
        addText(" not found");
        await readKey();
    }
    return -1;
  }

  Future<void> killMovieCharacter(
    int characterindex,
    int lovertakeupmysword,
    int moviealignment,
  ) async {
    int shot = 0;
    int stabbed = 0;
    int chopped = 0;
    int poisoned = 0;
    int exploded = 0;
    int burned = 0;
    int frozen = 0;
    int forehead = 0;
    int face = 0;
    int eye = 0;
    int sidehead = 0;
    int backhead = 0;
    int throat = 0;
    int sideneck = 0;
    int heart = 0;
    int aorta = 0;
    int lung = 0;
    int liver = 0;
    int stomach = 0;
    int side = 0;
    int back = 0;
    int headgroup = 0;
    int chestgroup = 0;
    int abdomengroup = 0;
    int precision = 0;
    int surprise = 0;
    int femhead = 0;
    int femchest = 0;
    int femabdomen = 0;
    int femprecision = 0;
    int femsurprise = 0;
    int randomint = 0;
    // Set death status
    movieActors[characterindex].alive = 0;
    // Determine kill details
    switch (movieActors[characterindex].preferredrole) {
      case CHARACTERROLE_PROTAGONIST_HENCHMAN:
        headgroup = 1;
        chestgroup = 2;
        precision = 1;
        femhead = 1;
      case CHARACTERROLE_MAJORANTAGONIST:
        headgroup = 2;
        chestgroup = 1;
        precision = 1;
        femchest = 1;
      case CHARACTERROLE_SIDEKICK:
        chestgroup = 1;
        abdomengroup = 2;
        surprise = 1;
      case CHARACTERROLE_LOVEINTEREST:
        headgroup = 1;
        abdomengroup = 2;
        surprise = 2;
        femabdomen = 1;
      default:
        addText("Kill_Movie_Character: bad role ");
        addText(movieActors[characterindex].preferredrole);
        await readKey();
        endGame(1);
    }
    switch (movieActors[characterindex].genre) {
      case GENRE_ACTION:
        shot = 100;
        stabbed = 20;
        chopped = 20;
        poisoned = 10;
        exploded = 25;
        burned = 25;
        frozen = 5;
        headgroup++;
        chestgroup += 2;
        precision++;
        femprecision++;
      case GENRE_ADVENTURE:
        shot = 100;
        stabbed = 50;
        chopped = 25;
        poisoned = 25;
        exploded = 25;
        burned = 25;
        frozen = 25;
        chestgroup += 2;
        abdomengroup++;
      case GENRE_COMEDY:
        shot = 100;
        stabbed = 75;
        chopped = 50;
        poisoned = 50;
        exploded = 100;
        burned = 10;
        frozen = 10;
        headgroup++;
        precision++;
        femhead++;
      case GENRE_DISASTER:
        shot = 100;
        stabbed = 50;
        chopped = 25;
        poisoned = 50;
        exploded = 50;
        burned = 50;
        frozen = 25;
        chestgroup++;
        abdomengroup++;
        surprise++;
      case GENRE_DRAMA:
        shot = 100;
        stabbed = 50;
        chopped = 20;
        poisoned = 40;
        exploded = 0;
        burned = 25;
        frozen = 0;
        headgroup++;
        chestgroup++;
        abdomengroup++;
        surprise += 2;
      case GENRE_FANTASY:
        shot = 25;
        stabbed = 100;
        chopped = 100;
        poisoned = 50;
        exploded = 0;
        burned = 50;
        frozen = 50;
        chestgroup += 2;
        precision++;
      case GENRE_HORROR:
        shot = 25;
        stabbed = 100;
        chopped = 100;
        poisoned = 50;
        exploded = 0;
        burned = 50;
        frozen = 25;
        headgroup++;
        abdomengroup += 2;
        surprise += 2;
        femhead++;
      case GENRE_MARTIALARTS:
        shot = 50;
        stabbed = 100;
        chopped = 50;
        poisoned = 25;
        exploded = 10;
        burned = 10;
        frozen = 10;
        headgroup++;
        chestgroup += 2;
        abdomengroup++;
      case GENRE_MONSTER:
        shot = 50;
        stabbed = 50;
        chopped = 75;
        poisoned = 75;
        exploded = 25;
        burned = 10;
        frozen = 10;
        headgroup++;
        abdomengroup++;
        surprise += 2;
      case GENRE_MYSTERY:
        shot = 100;
        stabbed = 75;
        chopped = 50;
        poisoned = 100;
        exploded = 0;
        burned = 0;
        frozen = 0;
        headgroup++;
        chestgroup++;
        surprise += 2;
      case GENRE_NOIR:
        shot = 100;
        stabbed = 25;
        chopped = 10;
        poisoned = 10;
        exploded = 25;
        burned = 10;
        frozen = 0;
        headgroup++;
        abdomengroup++;
        surprise += 2;
        femhead++;
      case GENRE_PORNOGRAPHY:
        shot = 100;
        stabbed = 50;
        chopped = 25;
        poisoned = 10;
        exploded = 25;
        burned = 10;
        frozen = 10;
        headgroup++;
        chestgroup += 2;
        abdomengroup++;
        precision++;
        surprise++;
        femprecision++;
      case GENRE_ROMANCE:
        shot = 100;
        stabbed = 100;
        chopped = 10;
        poisoned = 10;
        exploded = 0;
        burned = 10;
        frozen = 10;
        chestgroup += 2;
        abdomengroup += 2;
        precision++;
      case GENRE_SCIFI:
        shot = 100;
        stabbed = 10;
        chopped = 10;
        poisoned = 20;
        exploded = 40;
        burned = 20;
        frozen = 10;
        headgroup++;
        precision++;
      case GENRE_SPACEOPERA:
        shot = 100;
        stabbed = 10;
        chopped = 10;
        poisoned = 30;
        exploded = 40;
        burned = 20;
        frozen = 10;
        chestgroup++;
        precision++;
      case GENRE_SPY:
        shot = 100;
        stabbed = 25;
        chopped = 5;
        poisoned = 10;
        exploded = 25;
        burned = 0;
        frozen = 0;
        headgroup += 2;
        precision++;
        femhead++;
      case GENRE_SUPERHERO:
        shot = 100;
        stabbed = 50;
        chopped = 25;
        poisoned = 25;
        exploded = 50;
        burned = 50;
        frozen = 50;
        headgroup += 2;
        chestgroup++;
        precision += 2;
      case GENRE_WAR:
        shot = 100;
        stabbed = 10;
        chopped = 5;
        poisoned = 0;
        exploded = 50;
        burned = 25;
        frozen = 0;
        chestgroup += 2;
        abdomengroup++;
        surprise++;
      case GENRE_WESTERN:
        shot = 100;
        stabbed = 25;
        chopped = 10;
        poisoned = 10;
        exploded = 25;
        burned = 0;
        frozen = 10;
        headgroup++;
        abdomengroup++;
        surprise++;
      default:
        addText("Kill_Movie_Character: bad movie genre ");
        addText(movieActors[characterindex].genre);
        await readKey();
        endGame(1);
    }
    switch (movieActors[characterindex].issue) {
      case VIEW_GAY:
        chestgroup++;
        precision++;
        surprise++;
      case VIEW_DEATHPENALTY:
        headgroup += 2;
        precision++;
        surprise += 2;
      case VIEW_TAXES:
        chestgroup++;
      case VIEW_NUCLEARPOWER:
        poisoned *= 2;
        exploded *= 2;
        burned *= 2;
        frozen *= 2;
      case VIEW_ANIMALRESEARCH:
        shot *= 2;
        stabbed *= 2;
        chestgroup++;
      case VIEW_FOOD:
        abdomengroup++;
      case VIEW_POLICEBEHAVIOR:
        shot *= 2;
        stabbed *= 2;
        surprise++;
      case VIEW_TORTURE:
        abdomengroup++;
        femhead++;
      case VIEW_INTELLIGENCE:
        headgroup++;
        precision++;
        surprise += 2;
      case VIEW_FREESPEECH:
        headgroup++;
        chestgroup++;
      case VIEW_PATRIOTISM:
        chestgroup++;
        precision++;
      case VIEW_GENETICS:
        headgroup++;
        chestgroup++;
      case VIEW_JUSTICES:
        precision++;
      case VIEW_GUNCONTROL:
        shot *= 2;
        surprise++;
      case VIEW_SWEATSHOPS:
        stabbed *= 2;
        frozen *= 2;
      case VIEW_POLLUTION:
        poisoned *= 2;
      case VIEW_CORPORATECULTURE:
        headgroup++;
        precision++;
        surprise++;
      case VIEW_CEOSALARY:
        poisoned *= 2;
        headgroup++;
        precision++;
        surprise++;
      case VIEW_WOMEN:
        stabbed *= 2;
        chestgroup++;
        femabdomen++;
      case VIEW_SEXUALFREEDOM:
        headgroup++;
        chestgroup++;
        femprecision++;
      case VIEW_ATHLETICS:
        chestgroup += 2;
        abdomengroup++;
        precision++;
      case VIEW_CIVILRIGHTS:
        headgroup++;
      case VIEW_DRUGS:
        headgroup++;
      case VIEW_IMMIGRATION:
        break;
      case VIEW_MILITARY:
        chestgroup++;
        abdomengroup++;
        surprise++;
      case VIEW_UNITEDNATIONS:
        chestgroup++;
        abdomengroup++;
      case VIEW_PRISONS:
        headgroup++;
        precision++;
      case VIEW_ELECTIONS:
        headgroup++;
        precision++;
      case VIEW_BIODIVERSITY:
        chestgroup++;
        abdomengroup++;
        surprise++;
      case VIEW_RELIGION:
        chestgroup++;
        precision++;
      case VIEW_AMERINDIANS:
        chestgroup++;
        precision++;
        surprise++;
      case VIEW_SUPERHUMANS:
        headgroup++;
        chestgroup++;
        precision++;
      case VIEW_AMRADIO:
        chestgroup++;
      case VIEW_CABLENEWS:
        headgroup++;
      case VIEW_LIBERALCRIMESQUAD:
        chestgroup++;
      case VIEW_LIBERALCRIMESQUADPOS:
        headgroup++;
        chestgroup++;
      case VIEW_TERRAVITAE:
        headgroup++;
        chestgroup++;
        precision++;
      case VIEW_CONSERVATIVECRIMESQUAD:
        headgroup++;
      default:
        addText("Kill_Movie_Character: bad movie view ");
        addText(movieActors[characterindex].issue);
        await readKey();
        endGame(1);
    }
    // If you have a lover who will succeed you, then your chances of dying in a way that allows you your final farewells increases.
    if (lovertakeupmysword != 0) {
      aorta += 4;
      lung += 6;
      liver += 8;
      stomach += 10;
    }
    switch (moviealignment) {
      case ALIGN_ELITELIBERAL:
        break;
      case ALIGN_LIBERAL:
        femhead++;
        femprecision++;
      case ALIGN_MODERATE:
        femprecision++;
      case ALIGN_CONSERVATIVE:
        femabdomen++;
      case ALIGN_ARCHCONSERVATIVE:
      case ALIGN_STALINIST:
        femsurprise++;
      default:
        addText("Kill_Movie_Character: bad movie alignment ");
        addText(moviealignment);
        await readKey();
        endGame(1);
    }
    if (movieActors[characterindex].gender == GENDER_FEMALE) {
      headgroup += femhead;
      chestgroup += femchest;
      abdomengroup += femabdomen;
      surprise += femsurprise;
      precision += femprecision;
    }
    switch (movieActors[characterindex].preferredrole) {
      case CHARACTERROLE_PROTAGONIST_HENCHMAN:
        shot *= 2;
        stabbed *= 2;
        poisoned ~/= 2;
        frozen ~/= 2;
      case CHARACTERROLE_MAJORANTAGONIST:
        exploded *= 2;
        burned *= 2;
      case CHARACTERROLE_SIDEKICK:
        shot *= 2;
        stabbed *= 2;
        chopped *= 2;
        burned *= 2;
        frozen *= 2;
      case CHARACTERROLE_LOVEINTEREST:
        stabbed *= 2;
        poisoned *= 2;
        frozen *= 2;
    }
    shot *= 4 + headgroup + precision;
    stabbed *= 4 + chestgroup + abdomengroup + surprise;
    chopped *= 4 + headgroup;
    poisoned *= math.max(0, 8 - precision);
    exploded *= math.max(0, 8 - precision);
    burned *= math.max(0, 8 - precision);
    frozen *= math.max(0, 8 - precision);
    forehead += (headgroup + precision) * 2;
    face += headgroup + abdomengroup;
    eye += (headgroup + abdomengroup + precision) ~/ 2;
    sidehead += (headgroup + surprise) ~/ 2 + headgroup * surprise;
    backhead += (headgroup + surprise) ~/ 4 + headgroup * surprise * 2;
    throat += (headgroup + chestgroup + abdomengroup) ~/ 2;
    sideneck += (headgroup + chestgroup + abdomengroup + surprise) ~/ 4;
    heart += chestgroup + precision + chestgroup * precision;
    aorta += chestgroup + precision;
    lung += chestgroup * 2;
    stomach += abdomengroup * 2;
    side +=
        (chestgroup + abdomengroup) ~/ 2 +
        (chestgroup + abdomengroup) * surprise ~/ 4;
    back += (chestgroup + abdomengroup) * surprise ~/ 2;
    shot = shot < 0 ? 0 : shot;
    stabbed = stabbed < 0 ? 0 : stabbed;
    chopped = chopped < 0 ? 0 : chopped;
    poisoned = poisoned < 0 ? 0 : poisoned;
    exploded = exploded < 0 ? 0 : exploded;
    burned = burned < 0 ? 0 : burned;
    frozen = frozen < 0 ? 0 : frozen;
    forehead *= forehead;
    face *= face;
    eye *= eye;
    sidehead *= sidehead;
    backhead *= backhead;
    throat *= throat;
    sideneck *= sideneck;
    heart *= heart;
    aorta *= aorta;
    lung *= lung;
    liver *= liver;
    stomach *= stomach;
    side *= side;
    back *= back;
    randomint = rng.draw(
      shot + stabbed + chopped + poisoned + exploded + burned + frozen,
    );
    switch (movieActors[characterindex].preferredrole) {
      case CHARACTERROLE_PROTAGONIST_HENCHMAN:
        switch (movieActors[characterindex].alignment) {
          case CHARACTERALIGN_HERO:
            if (movieActors[characterindex].gender == GENDER_MALE) {
              addText("Hero ");
            } else {
              addText("Heroine ");
            }
          case CHARACTERALIGN_ANTIHERO:
            if (movieActors[characterindex].gender == GENDER_MALE) {
              addText("Antihero ");
            } else {
              addText("Antiheroine ");
            }
          case CHARACTERALIGN_ANTIVILLAIN:
          case CHARACTERALIGN_VILLAIN:
            if (movieActors[characterindex].gender == GENDER_MALE) {
              addText("Henchman ");
            } else {
              addText("Henchwoman ");
            }
        }
      case CHARACTERROLE_MAJORANTAGONIST:
        switch (movieActors[characterindex].alignment) {
          case CHARACTERALIGN_HERO:
            addText("Heroic antagonist ");
          case CHARACTERALIGN_ANTIHERO:
            addText("Antiheroic antagonist ");
          case CHARACTERALIGN_ANTIVILLAIN:
            addText("Antivillain ");
          case CHARACTERALIGN_VILLAIN:
            addText("Villain ");
        }
      case CHARACTERROLE_SIDEKICK:
        break;
      case CHARACTERROLE_LOVEINTEREST:
        switch (movieActors[movieActors[characterindex].lover].preferredrole) {
          case CHARACTERROLE_PROTAGONIST_HENCHMAN:
            switch (movieActors[movieActors[characterindex].lover].alignment) {
              case CHARACTERALIGN_HERO:
                if (movieActors[movieActors[characterindex].lover].gender ==
                    GENDER_MALE) {
                  addText("Hero's ");
                } else {
                  addText("Heroine's ");
                }
              case CHARACTERALIGN_ANTIHERO:
                if (movieActors[movieActors[characterindex].lover].gender ==
                    GENDER_MALE) {
                  addText("Antihero's ");
                } else {
                  addText("Antiheroine's ");
                }
              case CHARACTERALIGN_ANTIVILLAIN:
              case CHARACTERALIGN_VILLAIN:
                if (movieActors[movieActors[characterindex].lover].gender ==
                    GENDER_MALE) {
                  addText("Henchman's ");
                } else {
                  addText("Henchwoman's ");
                }
            }
          case CHARACTERROLE_MAJORANTAGONIST:
            switch (movieActors[movieActors[characterindex].lover].alignment) {
              case CHARACTERALIGN_HERO:
                addText("Heroic antagonist's ");
              case CHARACTERALIGN_ANTIHERO:
                addText("Antiheroic antagonist's ");
              case CHARACTERALIGN_ANTIVILLAIN:
                addText("Antivillain's ");
              case CHARACTERALIGN_VILLAIN:
                addText("Villain's ");
            }
          case CHARACTERROLE_SIDEKICK:
            break;
          case CHARACTERROLE_LOVEINTEREST:
            {
              addText("Lover's ");
            }
        }
        addText(loverTypeName(characterindex));
        addText(" ");
    }
    // Now the character's actual name
    addText(movieActors[characterindex].name);
    if (randomint < shot + stabbed + chopped) {
      if (randomint < stabbed) {
        forehead ~/= 4;
        face ~/= 2;
        sidehead ~/= 2;
        backhead ~/= 2;
        heart *= 2;
        stomach *= 2;
        back *= 2;
        randomint = rng.draw(
          forehead +
              face +
              eye +
              sidehead +
              backhead +
              throat +
              sideneck +
              heart +
              aorta +
              lung +
              liver +
              stomach +
              side +
              back,
        );
        addText(" was ", gameLog);
        if (randomint < forehead) {
          addText("stabbed in the forehead. ", gameLog);
        } else if (randomint < forehead + face) {
          addText("stabbed in the face. ", gameLog);
        } else if (randomint < forehead + face + eye) {
          addText("stabbed in the eye. ", gameLog);
        } else if (randomint < forehead + face + eye + sidehead) {
          addText("stabbed in the side of the head. ", gameLog);
        } else if (randomint < forehead + face + eye + sidehead + backhead) {
          addText("stabbed in the back of the head. ", gameLog);
        } else if (randomint <
            forehead + face + eye + sidehead + backhead + throat) {
          addText("stabbed in the throat. ", gameLog);
        } else if (randomint <
            forehead + face + eye + sidehead + backhead + throat + sideneck) {
          addText("stabbed in the side of the neck. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart) {
          if (movieActors[characterindex].gender == GENDER_MALE) {
            addText("stabbed in the heart. ", gameLog);
          } else if (movieActors[characterindex].gender == GENDER_FEMALE) {
            addText("stabbed in her cleavage. ", gameLog);
          }
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta) {
          addText("stabbed in the aorta. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung) {
          addText("stabbed in the lung and bled out. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung +
                liver) {
          addText("stabbed in the liver and bled out. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung +
                liver +
                stomach) {
          addText("stabbed in the stomach and bled out. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                side) {
          randomint = rng.draw(aorta + heart + liver + stomach);
          if (randomint < aorta + heart) {
            addText("stabbed in the heart from the side. ", gameLog);
          } else {
            addText("stabbed in the gut from the side and bled out. ", gameLog);
          }
        } else {
          addText("stabbed in the back. ", gameLog);
        }
      } else if (randomint < stabbed + chopped) {
        eye = 0;
        aorta ~/= 2;
        side ~/= 2;
        back ~/= 2;
        randomint = rng.draw(
          forehead +
              face +
              eye +
              sidehead +
              backhead +
              throat +
              sideneck +
              heart +
              aorta +
              lung +
              liver +
              stomach +
              side +
              back,
        );
        addText(" was ", gameLog);
        if (randomint < forehead) {
          addText("chopped in the forehead. ", gameLog);
        } else if (randomint < forehead + face) {
          addText("chopped in the face. ", gameLog);
        } else if (randomint < forehead + face + eye) {
          addText("chopped in the eye. ", gameLog);
        } else if (randomint < forehead + face + eye + sidehead) {
          addText("chopped in the side of the head. ", gameLog);
        } else if (randomint < forehead + face + eye + sidehead + backhead) {
          addText("chopped in the back of the head. ", gameLog);
        } else if (randomint <
            forehead + face + eye + sidehead + backhead + throat) {
          addText("throat-slit. ", gameLog);
        } else if (randomint <
            forehead + face + eye + sidehead + backhead + throat + sideneck) {
          addText("beheaded. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart) {
          addText("chopped in the chest. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta) {
          addText("chopped in the chest. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung) {
          addText("chopped in the chest. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung +
                liver) {
          addText("chopped in the abdomen. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung +
                liver +
                stomach) {
          addText("chopped in the abdomen. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                side) {
          addText("chopped in the side. ", gameLog);
        } else {
          addText("chopped in the back. ", gameLog);
        }
      } else {
        addText(" was ", gameLog);
        if (randomint < forehead) {
          addText("shot in the forehead. ", gameLog);
        } else if (randomint < forehead + face) {
          addText("shot in the face. ", gameLog);
        } else if (randomint < forehead + face + eye) {
          addText("shot in the eye. ", gameLog);
        } else if (randomint < forehead + face + eye + sidehead) {
          addText("shot in the temple. ", gameLog);
        } else if (randomint < forehead + face + eye + sidehead + backhead) {
          addText("shot in the back of the head. ", gameLog);
        } else if (randomint <
            forehead + face + eye + sidehead + backhead + throat) {
          addText("shot in the throat. ", gameLog);
        } else if (randomint <
            forehead + face + eye + sidehead + backhead + throat + sideneck) {
          addText("shot in the side of the neck. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart) {
          if (movieActors[characterindex].gender == GENDER_MALE) {
            addText("shot in the heart. ", gameLog);
          } else if (movieActors[characterindex].gender == GENDER_FEMALE) {
            addText("shot in her cleavage. ", gameLog);
          }
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta) {
          addText("shot in the aorta. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung) {
          addText("shot in the lung and bled out. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung +
                liver) {
          addText("shot in the liver and bled out. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                lung +
                liver +
                stomach) {
          addText("shot in the stomach and bled out. ", gameLog);
        } else if (randomint <
            forehead +
                face +
                eye +
                sidehead +
                backhead +
                throat +
                sideneck +
                heart +
                aorta +
                side) {
          randomint = rng.draw(aorta + heart + liver + stomach);
          if (randomint < aorta + heart) {
            addText("shot in the heart from the side. ", gameLog);
          } else {
            addText("shot in the gut from the side and bled out. ", gameLog);
          }
        } else {
          addText("shot in the back. ", gameLog);
        }
      }
    } else {
      if (randomint < shot + stabbed + chopped + poisoned) {
        addText(" was poisoned.");
      } else if (randomint < shot + stabbed + chopped + poisoned + exploded) {
        addText(" got blown up in an explosion.");
      } else if (randomint <
          shot + stabbed + chopped + poisoned + exploded + burned) {
        addText(" was burned to death.");
      } else {
        addText(" froze to death.");
      }
    }
    // If lover is still alive then lover gains status that dying character had
    if (lovertakeupmysword != 0 && movieActors[characterindex].lover >= 0) {
      movieActors[movieActors[characterindex].lover].preferredrole =
          movieActors[characterindex].preferredrole;
    }
  }

  String loverTypeName(int loverindex) {
    int maritalscore = 0;
    int extramarital = 0;
    switch (movieActors[loverindex].alignment) {
      case CHARACTERALIGN_HERO:
        maritalscore += 10;
      case CHARACTERALIGN_ANTIHERO:
        maritalscore -= 10;
      case CHARACTERALIGN_ANTIVILLAIN:
        maritalscore += 5;
      case CHARACTERALIGN_VILLAIN:
        maritalscore -= 5;
      default:
        break;
    }
    switch (movieActors[loverindex].preferredrole) {
      case CHARACTERROLE_PROTAGONIST_HENCHMAN:
        maritalscore -= 5;
      case CHARACTERROLE_MAJORANTAGONIST:
        maritalscore += 15;
      case CHARACTERROLE_SIDEKICK:
        maritalscore -= 10;
      case CHARACTERROLE_LOVEINTEREST:
        {
          switch (movieActors[movieActors[loverindex].lover].preferredrole) {
            case CHARACTERROLE_PROTAGONIST_HENCHMAN:
              maritalscore -= 5;
            case CHARACTERROLE_MAJORANTAGONIST:
              maritalscore += 15;
            case CHARACTERROLE_SIDEKICK:
              maritalscore -= 10;
            default:
              break;
          }
        }
      default:
        break;
    }
    switch (movieActors[loverindex].issue) {
      case VIEW_GAY:
        if (movieActors[loverindex].alignment <= CHARACTERALIGN_ANTIHERO) {
          maritalscore += 5 * laws[LAW_GAY];
        } else {
          maritalscore += 10;
        }
      case VIEW_NUCLEARPOWER:
        maritalscore += 5;
      case VIEW_PATRIOTISM:
        maritalscore += 5;
      case VIEW_GENETICS:
        maritalscore -= 5;
      case VIEW_GUNCONTROL:
        maritalscore -= 10;
      case VIEW_CORPORATECULTURE:
        maritalscore += 5;
      case VIEW_CEOSALARY:
        maritalscore += 10;
      case VIEW_TAXES:
        maritalscore += 10;
      case VIEW_INTELLIGENCE:
        maritalscore -= 10;
      case VIEW_FREESPEECH:
        maritalscore += 5;
      case VIEW_WOMEN:
      case VIEW_ATHLETICS:
      case VIEW_LIBERALCRIMESQUAD:
      case VIEW_LIBERALCRIMESQUADPOS:
        if (movieActors[loverindex].alignment <= CHARACTERALIGN_ANTIHERO) {
          maritalscore -= 10;
        } else {
          maritalscore += 10;
        }
      case VIEW_SEXUALFREEDOM:
        maritalscore += 10;
      case VIEW_CIVILRIGHTS:
        maritalscore += 10;
      case VIEW_DRUGS:
        maritalscore -= 10;
      case VIEW_ELECTIONS:
        maritalscore += 10;
      case VIEW_IMMIGRATION:
        maritalscore += 10;
      case VIEW_MILITARY:
        maritalscore += 10;
      case VIEW_UNITEDNATIONS:
        maritalscore += 10;
      case VIEW_PRISONS:
        maritalscore -= 5;
      case VIEW_BIODIVERSITY:
        maritalscore -= 5;
      case VIEW_SUPERHUMANS:
        maritalscore += 10;
      case VIEW_AMERINDIANS:
        maritalscore += 20;
      case VIEW_RELIGION:
        maritalscore += 20;
      case VIEW_TERRAVITAE:
        maritalscore += 25;
      case VIEW_CONSERVATIVECRIMESQUAD:
        maritalscore -= 5;
      default:
        break;
    }
    switch (movieActors[loverindex].genre) {
      case GENRE_ACTION:
        maritalscore -= 15;
      case GENRE_ADVENTURE:
        maritalscore -= 10;
      case GENRE_COMEDY:
        maritalscore -= 5;
      case GENRE_DISASTER:
        maritalscore += 10;
      case GENRE_DRAMA:
        maritalscore += 20;
      case GENRE_FANTASY:
        maritalscore += 15;
      case GENRE_HORROR:
        maritalscore -= 15;
      case GENRE_MARTIALARTS:
        maritalscore -= 15;
      case GENRE_MONSTER:
        maritalscore -= 5;
      case GENRE_MYSTERY:
        maritalscore += 15;
      case GENRE_NOIR:
        maritalscore -= 10;
      case GENRE_PORNOGRAPHY:
        maritalscore -= 25;
      case GENRE_ROMANCE:
        maritalscore += 15;
      case GENRE_SCIFI:
        maritalscore -= 10;
      case GENRE_SPACEOPERA:
        maritalscore += 5;
      case GENRE_SPY:
        maritalscore -= 15;
      case GENRE_SUPERHERO:
        maritalscore += 10;
      case GENRE_WAR:
        maritalscore += 15;
      case GENRE_WESTERN:
        maritalscore += 10;
      default:
        break;
    }
    if (movieActors[movieActors[loverindex].lover].lover == loverindex) {
      extramarital = 0;
    } else {
      extramarital = 1;
    }
    // Now, the moment of truth
    if (maritalscore > 0) {
      if (extramarital != 0) {
        if (movieActors[loverindex].gender == GENDER_MALE) {
          return "mister";
        } else {
          return "mistress";
        }
      } else {
        if (movieActors[loverindex].gender == GENDER_MALE) {
          return "husband";
        } else {
          return "wife";
        }
      }
    } else {
      if (movieActors[loverindex].gender == GENDER_MALE) {
        return "boyfriend";
      } else {
        return "girlfriend";
      }
    }
  }

  Future<int> movieGenreByLocationType(int locationtype) async {
    switch (locationtype) {
      case SITE_DOWNTOWN:
        return GENRE_NOIR;
      case SITE_COMMERCIAL:
        return GENRE_ACTION;
      case SITE_UDISTRICT:
        return GENRE_SCIFI;
      case SITE_OUTOFTOWN:
        return GENRE_WESTERN;
      case SITE_INDUSTRIAL:
        return GENRE_ACTION;
      case SITE_TRAVEL:
        return GENRE_ACTION;
      case SITE_HOSPITAL_CLINIC:
        return GENRE_HORROR;
      case SITE_HOSPITAL_UNIVERSITY:
        return GENRE_ACTION;
      case SITE_BUSINESS_PAWNSHOP:
        return GENRE_ACTION;
      case SITE_BUSINESS_DEPTSTORE:
        return GENRE_ACTION;
      case SITE_BUSINESS_HALLOWEEN:
        return GENRE_HORROR;
      case SITE_BUSINESS_ARMSDEALER:
        return GENRE_ACTION;
      case SITE_BUSINESS_CARDEALERSHIP:
        return GENRE_ACTION;
      case SITE_RESIDENTIAL_SHELTER:
        return GENRE_NOIR;
      case SITE_RESIDENTIAL_TENEMENT:
        return GENRE_NOIR;
      case SITE_RESIDENTIAL_APARTMENT:
        return GENRE_ACTION;
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
        return GENRE_ACTION;
      case SITE_RESIDENTIAL_BOMBSHELTER:
        return GENRE_WAR;
      case SITE_LABORATORY_COSMETICS:
        return GENRE_HORROR;
      case SITE_LABORATORY_GENETIC:
        return GENRE_MONSTER;
      case SITE_GOVERNMENT_POLICESTATION:
        return GENRE_ACTION;
      case SITE_GOVERNMENT_COURTHOUSE:
        return GENRE_ACTION;
      case SITE_GOVERNMENT_PRISON:
        return GENRE_WESTERN;
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
        return GENRE_SPY;
      case SITE_GOVERNMENT_FIRESTATION:
        return GENRE_SCIFI;
      case SITE_INDUSTRY_SWEATSHOP:
        return GENRE_ACTION;
      case SITE_INDUSTRY_POLLUTER:
        return GENRE_HORROR;
      case SITE_INDUSTRY_NUCLEAR:
        return GENRE_DISASTER;
      case SITE_INDUSTRY_WAREHOUSE:
        return GENRE_ACTION;
      case SITE_CORPORATE_HEADQUARTERS:
        return GENRE_ACTION;
      case SITE_CORPORATE_HOUSE:
        return GENRE_ACTION;
      case SITE_MEDIA_AMRADIO:
        return GENRE_ACTION;
      case SITE_MEDIA_CABLENEWS:
        return GENRE_ACTION;
      case SITE_BUSINESS_CRACKHOUSE:
        return GENRE_NOIR;
      case SITE_BUSINESS_JUICEBAR:
        return GENRE_ACTION;
      case SITE_BUSINESS_CIGARBAR:
        return GENRE_PORNOGRAPHY;
      case SITE_BUSINESS_LATTESTAND:
        return GENRE_ACTION;
      case SITE_BUSINESS_VEGANCOOP:
        return GENRE_ACTION;
      case SITE_BUSINESS_INTERNETCAFE:
        return GENRE_ACTION;
      case SITE_BUSINESS_BARANDGRILL:
        return GENRE_WESTERN;
      case SITE_OUTDOOR_PUBLICPARK:
        return GENRE_ACTION;
      case SITE_OUTDOOR_BUNKER:
        return GENRE_WAR;
      case SITE_GOVERNMENT_ARMYBASE:
        return GENRE_WAR;
      case SITE_BUSINESS_BANK:
        return GENRE_ACTION;
      case SITE_GOVERNMENT_LIBERAL_PARTY_HQ:
        return GENRE_SPY;
      case SITE_GOVERNMENT_WHITE_HOUSE:
        return GENRE_SPY;
      case SITE_LABORATORY_SUPERHERO:
        return GENRE_SUPERHERO;
      case SITE_RESIDENTIAL_RESERVATION:
        return GENRE_WESTERN;
      case SITE_RESIDENTIAL_MAFIA:
        return GENRE_NOIR;
      case SITE_RESIDENTIAL_TERRAVITAE:
        return GENRE_PORNOGRAPHY;
      case SITE_BUSINESS_CHURCH:
        return GENRE_FANTASY;
      case SITE_BUSINESS_TERRAVITAE:
        return GENRE_SUPERHERO;
      case SITE_OUTDOOR_PLAZA:
        return GENRE_ACTION;
      case SITE_OUTDOOR_WILDERNESS:
        return GENRE_ADVENTURE;
      case SITE_EVIL_SUPERVILLAIN:
        return GENRE_SUPERHERO;
      case SITE_MEDIA_MOVIES:
        return GENRE_COMEDY;
      default:
        if (locationtype > SITE_CITY_NOCITY) {
          addText("movie_genre_by_location_type: location ");
          addText(locationtype);
          addText(" not found");
          await readKey();
        }
        return GENRE_ACTION;
    }
  }

  int movieViewBySiegeType(int siegetype, int escalation) {
    switch (siegetype) {
      case SIEGE_POLICE:
        if (escalation == 0) {
          if (laws[LAW_DEATHPENALTY] == -2) {
            return VIEW_DEATHPENALTY;
          } else {
            return VIEW_POLICEBEHAVIOR;
          }
        } else {
          return VIEW_MILITARY;
        }
      case SIEGE_CIA:
        return VIEW_INTELLIGENCE;
      case SIEGE_HICKS:
        if (rng.draw(5) < 3) {
          return VIEW_AMRADIO;
        } else if (rng.draw(3) < 2) {
          return VIEW_CABLENEWS;
        } else {
          return VIEW_RELIGION;
        }
      case SIEGE_CORPORATE:
        return VIEW_CORPORATECULTURE;
      case SIEGE_CCS:
        return VIEW_CONSERVATIVECRIMESQUAD;
      case SIEGE_FIREMEN:
        return VIEW_FREESPEECH;
      case SIEGE_ICA:
        return VIEW_CEOSALARY;
      case SIEGE_CHURCH:
        return VIEW_RELIGION;
      case SIEGE_MAFIA:
        return VIEW_ELECTIONS;
      case SIEGE_GANGS:
        return VIEW_DRUGS;
      case SIEGE_SUPERHEROES:
        return VIEW_SUPERHUMANS;
      case SIEGE_SUPERCRIMINALS:
        return VIEW_SUPERHUMANS;
      case SIEGE_SUPERVILLAIN:
        return VIEW_BIODIVERSITY;
      case SIEGE_TERRAVITAE:
        return VIEW_TERRAVITAE;
      case SIEGE_MURDERERS:
        return VIEW_GUNCONTROL;
      case SIEGE_REVOLUTIONARYARMY:
        return VIEW_CONSERVATIVECRIMESQUAD;
      default:
        return -1;
    }
  }

  Future<void> narrateMovieEvents(
    int genre,
    int protagonistview,
    int antagonistview,
    int alignment,
    int impact,
    int canseethings,
  ) async {
    // Main movie details
    int protagonist = -1;
    int sidekick = -1;
    int antagonist = -1;
    int henchman = -1;
    int plovechance = 0;
    int slovechance = 0;
    int alovechance = 0;
    int hlovechance = 0;
    int pgood = -1;
    int pevil = -1;
    int sgood = -1;
    int sevil = -1;
    int agood = -1;
    int aevil = -1;
    int hgood = -1;
    int hevil = -1;
    int randomint = 0;
    int i = 0;
    int y = 7;
    int deathchance = 0;
    // Narration
    int pnewlover = 0;
    int snewlover = 0;
    int anewlover = 0;
    int hnewlover = 0;
    final loverType = FixedText(40);
    late List<int> survival;
    move(10, 0);
    switch (alignment) {
      case ALIGN_ELITELIBERAL:
        protagonist = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        sidekick = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_SIDEKICK,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        antagonist = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        henchman = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        plovechance = 50;
        slovechance = 50;
        alovechance = 0;
        hlovechance = 20;
        pgood = CHARACTERALIGN_HERO;
        pevil = CHARACTERALIGN_HERO;
        sgood = CHARACTERALIGN_HERO;
        sevil = CHARACTERALIGN_ANTIHERO;
        agood = CHARACTERALIGN_VILLAIN;
        aevil = CHARACTERALIGN_VILLAIN;
        hgood = CHARACTERALIGN_ANTIVILLAIN;
        hevil = CHARACTERALIGN_VILLAIN;
      case ALIGN_LIBERAL:
        protagonist = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        sidekick = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_SIDEKICK,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        antagonist = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        henchman = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        plovechance = 50;
        slovechance = 25;
        alovechance = 25;
        hlovechance = 25;
        pgood = CHARACTERALIGN_HERO;
        pevil = CHARACTERALIGN_ANTIHERO;
        sgood = CHARACTERALIGN_HERO;
        sevil = CHARACTERALIGN_ANTIHERO;
        agood = CHARACTERALIGN_ANTIVILLAIN;
        aevil = CHARACTERALIGN_VILLAIN;
        hgood = CHARACTERALIGN_ANTIVILLAIN;
        hevil = CHARACTERALIGN_VILLAIN;
      case ALIGN_MODERATE:
        protagonist = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        sidekick = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_SIDEKICK,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIVILLAIN,
        );
        antagonist = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        henchman = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        plovechance = 50;
        slovechance = 25;
        alovechance = 25;
        hlovechance = 50;
        pgood = CHARACTERALIGN_HERO;
        pevil = CHARACTERALIGN_ANTIHERO;
        sgood = CHARACTERALIGN_HERO;
        sevil = CHARACTERALIGN_ANTIVILLAIN;
        agood = CHARACTERALIGN_ANTIVILLAIN;
        aevil = CHARACTERALIGN_VILLAIN;
        hgood = CHARACTERALIGN_ANTIVILLAIN;
        hevil = CHARACTERALIGN_VILLAIN;
      case ALIGN_CONSERVATIVE:
        protagonist = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIHERO,
          CHARACTERALIGN_ANTIHERO,
        );
        sidekick = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_SIDEKICK,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_VILLAIN,
        );
        antagonist = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          CHARACTERALIGN_ANTIHERO,
          CHARACTERALIGN_VILLAIN,
        );
        henchman = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        plovechance = 25;
        slovechance = 25;
        alovechance = 25;
        hlovechance = 25;
        pgood = CHARACTERALIGN_ANTIHERO;
        pevil = CHARACTERALIGN_ANTIHERO;
        sgood = CHARACTERALIGN_HERO;
        sevil = CHARACTERALIGN_VILLAIN;
        agood = CHARACTERALIGN_ANTIVILLAIN;
        aevil = CHARACTERALIGN_VILLAIN;
        hgood = CHARACTERALIGN_ANTIHERO;
        hevil = CHARACTERALIGN_VILLAIN;
      case ALIGN_ARCHCONSERVATIVE:
        protagonist = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        sidekick = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_SIDEKICK,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        antagonist = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        henchman = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        plovechance = 50;
        slovechance = 50;
        alovechance = 0;
        hlovechance = 0;
        pgood = CHARACTERALIGN_VILLAIN;
        pevil = CHARACTERALIGN_VILLAIN;
        sgood = CHARACTERALIGN_ANTIVILLAIN;
        sevil = CHARACTERALIGN_VILLAIN;
        agood = CHARACTERALIGN_HERO;
        aevil = CHARACTERALIGN_ANTIHERO;
        hgood = CHARACTERALIGN_HERO;
        hevil = CHARACTERALIGN_HERO;
      case ALIGN_STALINIST:
        protagonist = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_ANTIHERO,
        );
        sidekick = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_SIDEKICK,
          CHARACTERALIGN_HERO,
          CHARACTERALIGN_VILLAIN,
        );
        antagonist = findMovieCharacter(
          genre,
          antagonistview,
          CHARACTERROLE_MAJORANTAGONIST,
          CHARACTERALIGN_ANTIVILLAIN,
          CHARACTERALIGN_VILLAIN,
        );
        henchman = findMovieCharacter(
          genre,
          protagonistview,
          CHARACTERROLE_PROTAGONIST_HENCHMAN,
          CHARACTERALIGN_ANTIHERO,
          CHARACTERALIGN_VILLAIN,
        );
        plovechance = 75;
        slovechance = 25;
        alovechance = 50;
        hlovechance = 25;
        pgood = CHARACTERALIGN_HERO;
        pevil = CHARACTERALIGN_HERO;
        sgood = CHARACTERALIGN_ANTIHERO;
        sevil = CHARACTERALIGN_ANTIVILLAIN;
        agood = CHARACTERALIGN_ANTIVILLAIN;
        aevil = CHARACTERALIGN_VILLAIN;
        hgood = CHARACTERALIGN_ANTIHERO;
        hevil = CHARACTERALIGN_VILLAIN;
      default:
        addText("Narrate_Movie_Events: movie alignment ");
        addText(alignment);
        addText(" bad!");
        await readKey();
    }
    // Some genres have more lovers for various characters
    switch (genre) {
      case GENRE_ACTION:
        plovechance += 50;
        hlovechance += 25;
      case GENRE_ADVENTURE:
      case GENRE_MYSTERY:
        plovechance += 25;
      case GENRE_COMEDY:
      case GENRE_FANTASY:
        plovechance += 50;
        slovechance += 25;
      case GENRE_DISASTER:
      case GENRE_WESTERN:
        break;
      case GENRE_DRAMA:
        plovechance -= 25;
        alovechance -= 25;
      case GENRE_HORROR:
      case GENRE_MONSTER:
        plovechance += 25;
        alovechance -= 50;
      case GENRE_MARTIALARTS:
        plovechance += 25;
        hlovechance += 25;
        slovechance += 25;
      case GENRE_NOIR:
        plovechance += 25;
      case GENRE_PORNOGRAPHY:
        plovechance += 75;
        hlovechance += 50;
        slovechance += 75;
        alovechance += 25;
      case GENRE_ROMANCE:
        plovechance += 100;
        hlovechance += 50;
        slovechance += 50;
        alovechance += 25;
      case GENRE_SCIFI:
      case GENRE_SPACEOPERA:
        plovechance += 25;
        slovechance += 25;
      case GENRE_SPY:
        plovechance += 50;
      case GENRE_SUPERHERO:
        plovechance += 25;
        slovechance += 50;
      case GENRE_WAR:
        slovechance += 25;
      default:
        addText("Narrate_Movie_Events(): genere ");
        addText(genre);
        addText(" not recognized");
        await readKey();
    }
    // And some views...
    switch (protagonistview) {
      case VIEW_GAY:
      case VIEW_TERRAVITAE:
        if (movieActors[protagonist].alignment == CHARACTERALIGN_HERO ||
            movieActors[protagonist].alignment == CHARACTERALIGN_ANTIHERO) {
          plovechance = 100;
        }
      default:
        break;
    }
    switch (antagonistview) {
      case VIEW_SEXUALFREEDOM:
      case VIEW_GAY:
        if (movieActors[sidekick].alignment == CHARACTERALIGN_HERO ||
            movieActors[sidekick].alignment == CHARACTERALIGN_ANTIHERO) {
          slovechance = 100;
        }
        if (movieActors[antagonist].alignment == CHARACTERALIGN_HERO ||
            movieActors[antagonist].alignment == CHARACTERALIGN_ANTIHERO ||
            movieActors[antagonist].alignment == CHARACTERALIGN_ANTIVILLAIN) {
          alovechance = 100;
        }
        continue fallThrough3To1;
      fallThrough3To1:
      default:
        break;
    }
    // Add lovers if necessary, and mark if we need to name them.
    if (movieActors[protagonist].lover < 0 && rng.draw(100) < plovechance) {
      movieActors[protagonist].lover = assignLoverToMovieCharacter(protagonist);
      pnewlover = 1;
    }
    if (movieActors[sidekick].lover < 0 && rng.draw(100) < slovechance) {
      movieActors[sidekick].lover = assignLoverToMovieCharacter(sidekick);
      snewlover = 1;
    }
    if (movieActors[antagonist].lover < 0 && rng.draw(100) < alovechance) {
      movieActors[antagonist].lover = assignLoverToMovieCharacter(antagonist);
      anewlover = 1;
    }
    if (movieActors[henchman].lover < 0 && rng.draw(100) < hlovechance) {
      movieActors[henchman].lover = assignLoverToMovieCharacter(henchman);
      hnewlover = 1;
    }
    // Narration - getch() is at the end if (canseethings), so can simply add text without worrying
    // Phase I - alignments and alignment changes
    await describeMovieCharacterRole(movieActors[protagonist], pgood, pevil, 0);
    await describeMovieCharacterRole(movieActors[sidekick], sgood, sevil, 0);
    await describeMovieCharacterRole(movieActors[antagonist], agood, aevil, 1);
    await describeMovieCharacterRole(movieActors[henchman], hgood, hevil, 1);
    // Phase II - lover acquisition and announcement
    if (pnewlover != 0 || movieActors[protagonist].lover >= 0) {
      addText(movieActors[protagonist].name, gameLog);
      if (pnewlover != 0) {
        addText(" gains a ", gameLog);
      } else {
        addText(" has a ", gameLog);
      }
      loverType.setText(loverTypeName(movieActors[protagonist].lover));
      addText(loverType, gameLog);
      addText(" named ", gameLog);
      addText(movieActors[movieActors[protagonist].lover].name, gameLog);
      addText(". ", gameLog);
    }
    if (snewlover != 0 || movieActors[sidekick].lover >= 0) {
      addText(movieActors[sidekick].name, gameLog);
      if (snewlover != 0) {
        addText(" gains a ", gameLog);
      } else {
        addText(" has a ", gameLog);
      }
      loverType.setText(loverTypeName(movieActors[sidekick].lover));
      addText(loverType, gameLog);
      addText(" named ", gameLog);
      addText(movieActors[movieActors[sidekick].lover].name, gameLog);
      addText(". ", gameLog);
    }
    if (anewlover != 0 || movieActors[antagonist].lover >= 0) {
      addText(movieActors[antagonist].name, gameLog);
      if (anewlover != 0) {
        addText(" gains a ", gameLog);
      } else {
        addText(" has a ", gameLog);
      }
      loverType.setText(loverTypeName(movieActors[antagonist].lover));
      addText(loverType, gameLog);
      addText(" named ", gameLog);
      addText(movieActors[movieActors[antagonist].lover].name, gameLog);
      addText(". ", gameLog);
    }
    if (hnewlover != 0 || movieActors[henchman].lover >= 0) {
      addText(movieActors[henchman].name, gameLog);
      if (hnewlover != 0) {
        addText(" gains a ", gameLog);
      } else {
        addText(" has a ", gameLog);
      }
      loverType.setText(loverTypeName(movieActors[henchman].lover));
      addText(loverType, gameLog);
      addText(" named ", gameLog);
      addText(movieActors[movieActors[henchman].lover].name, gameLog);
      addText(". ", gameLog);
    }
    // Display what we have here
    if (canseethings != 0 && MonthWait.current == null) await readKey();
    // Phase III - who lives and who dies
    randomint = movieActors.length;
    survival = List<int>.filled(randomint, 0);
    for (i = 0; i.toUnsigned(32) < movieActors.length; i++) {
      survival[i] = 2;
      if (movieActors[i].alive == 0) {
        survival[i] = -1;
      } else if (movieActors[i].genre == genre) {
        if (movieActors[i].preferredrole == CHARACTERROLE_LOVEINTEREST) {
          randomint = movieActors[i].lover;
        } else {
          randomint = i;
        }
        if (randomint < 0) {
          addText("Narrate_Movie_Events: lover ");
          addText(randomint);
          addText(" of movie character ");
          addText(movieActors[i].name);
          addText(" (");
          addText(i);
          addText(") nonexistent.");
          await readKey();
          endGame(1);
        }
        if (await findMovieCharacterSourceRole(randomint) ==
                CHARACTERROLE_PROTAGONIST_HENCHMAN &&
            movieActors[randomint].issue == protagonistview) {
          survival[i] = 1;
        } else if (await findMovieCharacterSourceRole(randomint) ==
                CHARACTERROLE_MAJORANTAGONIST &&
            movieActors[randomint].issue == antagonistview) {
          survival[i] = 1;
        } else if (await findMovieCharacterSourceRole(randomint) ==
                CHARACTERROLE_SIDEKICK &&
            movieActors[randomint].issue == antagonistview) {
          survival[i] = 1;
        }
      }
      if (survival[i] == 1) {
        deathchance = 0;
        // The more liberal the movie, the more likely heroes are to live and villains to die, and vice-versa.
        switch (alignment) {
          case ALIGN_ELITELIBERAL:
          case ALIGN_LIBERAL:
          case ALIGN_MODERATE:
          case ALIGN_CONSERVATIVE:
          case ALIGN_ARCHCONSERVATIVE:
            deathchance =
                4 +
                alignment *
                    (movieActors[i].alignment - CHARACTERALIGN_ANTIHERO);
          case ALIGN_STALINIST:
            deathchance = 8;
        }
        switch (movieActors[i].preferredrole) {
          case CHARACTERROLE_PROTAGONIST_HENCHMAN:
            break;
          case CHARACTERROLE_MAJORANTAGONIST:
            if (alignment == ALIGN_STALINIST) {
              deathchance += 2;
            } else {
              deathchance +=
                  alignment *
                  (movieActors[i].alignment - CHARACTERALIGN_ANTIHERO);
            }
          case CHARACTERROLE_SIDEKICK:
            if (alignment == ALIGN_STALINIST) {
              deathchance += 2;
            } else {
              deathchance = (deathchance + 4) ~/ 2;
            }
          case CHARACTERROLE_LOVEINTEREST:
            if (alignment == ALIGN_STALINIST) {
              deathchance += 3;
            } else {
              deathchance -= alignment;
            }
        }
        // More important movies have higher chances
        deathchance *= 4 + impact;
        // Major characters more likely to bite it
        if (i == protagonist ||
            i == henchman ||
            i == sidekick ||
            i == antagonist ||
            i == movieActors[protagonist].lover ||
            i == movieActors[henchman].lover ||
            i == movieActors[sidekick].lover ||
            i == movieActors[antagonist].lover) {
          deathchance *= 4;
        }
        if (alignment == ALIGN_STALINIST && i == protagonist) {
          deathchance ~/= 16;
        }
        if (rng.draw(deathchance + 112) < deathchance) {
          survival[i] = 0;
        }
      }
    }
    // Clear the screen to print the deaths.
    erase();
    // Phase IV - tally up the dead
    i = 0;
    y = 2;
    for (; i.toUnsigned(32) < movieActors.length; i++) {
      if (survival[i] == 0) {
        move(y, 0);
        if (movieActors[i].lover < 0) {
          await killMovieCharacter(i, 0, alignment);
        } else if (survival[movieActors[i].lover] == 0) {
          await killMovieCharacter(i, 0, alignment);
        } else {
          await killMovieCharacter(i, 1, alignment);
        }
        y = math.max(y + 2, screen.nextRow);
      }
      if (y >= 22) {
        y = 2;
        if (canseethings != 0 && MonthWait.current == null) await readKey();
        erase();
      }
    }
    if (y > 2 && canseethings != 0) {
      if (MonthWait.current == null) await readKey();
    }
    if (alignment == ALIGN_STALINIST && survival[protagonist] != 0) {
      if (y > 20) erase();
      move(20, 0);
      addText(" By the end of the film, ", gameLog);
      addText(movieActors[protagonist].name, gameLog);
      addText(" has become just as evil as ", gameLog);
      addText(movieActors[antagonist].name, gameLog);
      addText(".", gameLog);
      movieActors[protagonist].alignment = CHARACTERALIGN_VILLAIN;
      if (canseethings != 0) {
        if (MonthWait.current == null) await readKey();
      }
    }
    // Some characters can have multiple lovers. Handle them here.
    for (i = 0; i.toUnsigned(32) < movieActors.length; i++) {
      if (movieActors[i].preferredrole == CHARACTERROLE_LOVEINTEREST) {
        if (movieActors[i].alive != 0) {
          if (movieActors[i].lover >= 0) {
            if (movieActors[movieActors[i].lover].alive == 0) {
              // If my deceased lover had a preferred role that wasn't being themself love interest of yet someone else, I take up my deceased lover's role.
              if (movieActors[movieActors[i].lover].preferredrole !=
                  CHARACTERROLE_LOVEINTEREST) {
                movieActors[i].preferredrole =
                    movieActors[movieActors[i].lover].preferredrole;
              } else {
                movieActors[i].preferredrole = CHARACTERROLE_SIDEKICK;
              }
            }
          }
        }
      }
    }
    gameLog.newline();
    // Housekeeping
  }

  Future<int> randomMovieViewByGenre(int genre) async {
    switch (genre) {
      case GENRE_ACTION:
        switch (rng.draw(7)) {
          case 0:
            return VIEW_CEOSALARY;
          case 1:
            return VIEW_CORPORATECULTURE;
          case 2:
            return VIEW_DRUGS;
          case 3:
            return VIEW_ELECTIONS;
          case 4:
            return VIEW_GUNCONTROL;
          case 5:
            return VIEW_JUSTICES;
          case 6:
            return VIEW_POLICEBEHAVIOR;
        }
        continue fallThrough0To1;
      fallThrough0To1:
      case GENRE_ADVENTURE:
        switch (rng.draw(7)) {
          case 0:
            return VIEW_AMERINDIANS;
          case 1:
            return VIEW_BIODIVERSITY;
          case 2:
            return VIEW_FREESPEECH;
          case 3:
            return VIEW_MILITARY;
          case 4:
            return VIEW_RELIGION;
          case 5:
            return VIEW_TERRAVITAE;
          case 6:
            return VIEW_IMMIGRATION;
        }
        continue fallThrough0To2;
      fallThrough0To2:
      case GENRE_COMEDY:
        switch (rng.draw(7)) {
          case 0:
            return VIEW_CEOSALARY;
          case 1:
            return VIEW_ELECTIONS;
          case 2:
            return VIEW_JUSTICES;
          case 3:
            return VIEW_TAXES;
          case 4:
            return VIEW_WOMEN;
          case 5:
            return VIEW_LIBERALCRIMESQUAD;
          case 6:
            return VIEW_CONSERVATIVECRIMESQUAD;
        }
        continue fallThrough0To3;
      fallThrough0To3:
      case GENRE_DISASTER:
        switch (rng.draw(9)) {
          case 0:
            return VIEW_CORPORATECULTURE;
          case 1:
            return VIEW_CEOSALARY;
          case 2:
            return VIEW_TAXES;
          case 3:
            return VIEW_POLLUTION;
          case 4:
            return VIEW_AMRADIO;
          case 5:
            return VIEW_CABLENEWS;
          case 6:
            return VIEW_POLICEBEHAVIOR;
          case 7:
            return VIEW_SUPERHUMANS;
          case 8:
            return VIEW_NUCLEARPOWER;
        }
        continue fallThrough0To4;
      fallThrough0To4:
      case GENRE_DRAMA:
        switch (rng.draw(8)) {
          case 0:
            return VIEW_AMERINDIANS;
          case 1:
            return VIEW_CIVILRIGHTS;
          case 2:
            return VIEW_DEATHPENALTY;
          case 3:
            return VIEW_FREESPEECH;
          case 4:
            return VIEW_GAY;
          case 5:
            return VIEW_SWEATSHOPS;
          case 6:
            return VIEW_WOMEN;
          case 7:
            return VIEW_PRISONS;
        }
        continue fallThrough0To5;
      fallThrough0To5:
      case GENRE_FANTASY:
        switch (rng.draw(6)) {
          case 0:
            return VIEW_AMERINDIANS;
          case 1:
            return VIEW_BIODIVERSITY;
          case 2:
            return VIEW_POLLUTION;
          case 3:
            return VIEW_RELIGION;
          case 4:
            return VIEW_SUPERHUMANS;
          case 5:
            return VIEW_PATRIOTISM;
        }
        continue fallThrough0To6;
      fallThrough0To6:
      case GENRE_HORROR:
        switch (rng.draw(8)) {
          case 0:
            return VIEW_ANIMALRESEARCH;
          case 1:
            return VIEW_FOOD;
          case 2:
            return VIEW_GENETICS;
          case 3:
            return VIEW_NUCLEARPOWER;
          case 4:
            return VIEW_POLLUTION;
          case 5:
            return VIEW_RELIGION;
          case 6:
            return VIEW_SUPERHUMANS;
          case 7:
            return VIEW_TORTURE;
        }
        continue fallThrough0To7;
      fallThrough0To7:
      case GENRE_MARTIALARTS:
        switch (rng.draw(9)) {
          case 0:
            return VIEW_ATHLETICS;
          case 1:
            return VIEW_DRUGS;
          case 2:
            return VIEW_IMMIGRATION;
          case 3:
            return VIEW_CIVILRIGHTS;
          case 4:
            return VIEW_SUPERHUMANS;
          case 5:
            return VIEW_WOMEN;
          case 6:
            return VIEW_SEXUALFREEDOM;
          case 7:
            return VIEW_RELIGION;
        }
        continue fallThrough0To8;
      fallThrough0To8:
      case GENRE_MONSTER:
        switch (rng.draw(8)) {
          case 0:
            return VIEW_GENETICS;
          case 1:
            return VIEW_SUPERHUMANS;
          case 2:
            return VIEW_FOOD;
          case 3:
            return VIEW_POLLUTION;
          case 4:
            return VIEW_BIODIVERSITY;
          case 5:
            return VIEW_RELIGION;
          case 6:
            return VIEW_GUNCONTROL;
          case 7:
            return VIEW_ANIMALRESEARCH;
        }
        continue fallThrough0To9;
      fallThrough0To9:
      case GENRE_MYSTERY:
        switch (rng.draw(5)) {
          case 0:
            return VIEW_ATHLETICS;
          case 1:
            return VIEW_FOOD;
          case 2:
            return VIEW_GAY;
          case 3:
            return VIEW_GUNCONTROL;
          case 4:
            return VIEW_TAXES;
        }
        continue fallThrough0To10;
      fallThrough0To10:
      case GENRE_NOIR:
        switch (rng.draw(10)) {
          case 0:
            return VIEW_GAY;
          case 1:
            return VIEW_POLICEBEHAVIOR;
          case 2:
            return VIEW_POLLUTION;
          case 3:
            return VIEW_WOMEN;
          case 4:
            return VIEW_DEATHPENALTY;
          case 5:
            return VIEW_JUSTICES;
          case 6:
            return VIEW_SWEATSHOPS;
          case 7:
            return VIEW_PRISONS;
          case 8:
            return VIEW_DRUGS;
          case 9:
            return VIEW_ELECTIONS;
        }
        continue fallThrough0To11;
      fallThrough0To11:
      case GENRE_PORNOGRAPHY:
        switch (rng.draw(6)) {
          case 0:
            return VIEW_ATHLETICS;
          case 1:
            return VIEW_CIVILRIGHTS;
          case 2:
            return VIEW_FREESPEECH;
          case 3:
            return VIEW_GAY;
          case 4:
            return VIEW_SEXUALFREEDOM;
          case 5:
            return VIEW_WOMEN;
        }
        continue fallThrough0To12;
      fallThrough0To12:
      case GENRE_ROMANCE:
        switch (rng.draw(5)) {
          case 0:
            return VIEW_CIVILRIGHTS;
          case 1:
            return VIEW_GAY;
          case 2:
            return VIEW_SEXUALFREEDOM;
          case 3:
            return VIEW_TAXES;
          case 4:
            return VIEW_WOMEN;
        }
        continue fallThrough0To13;
      fallThrough0To13:
      case GENRE_SCIFI:
        switch (rng.draw(9)) {
          case 0:
            return VIEW_FREESPEECH;
          case 1:
            return VIEW_GENETICS;
          case 2:
            return VIEW_NUCLEARPOWER;
          case 3:
            return VIEW_INTELLIGENCE;
          case 4:
            return VIEW_SUPERHUMANS;
          case 5:
            return VIEW_ANIMALRESEARCH;
          case 6:
            return VIEW_CABLENEWS;
          case 7:
            return VIEW_LIBERALCRIMESQUADPOS;
          case 8:
            return VIEW_POLLUTION;
        }
        continue fallThrough0To14;
      fallThrough0To14:
      case GENRE_SPACEOPERA:
        switch (rng.draw(7)) {
          case 0:
            return VIEW_CIVILRIGHTS;
          case 1:
            return VIEW_ELECTIONS;
          case 2:
            return VIEW_MILITARY;
          case 3:
            return VIEW_RELIGION;
          case 4:
            return VIEW_UNITEDNATIONS;
          case 5:
            return VIEW_LIBERALCRIMESQUADPOS;
          case 6:
            return VIEW_CONSERVATIVECRIMESQUAD;
        }
        continue fallThrough0To15;
      fallThrough0To15:
      case GENRE_SPY:
        switch (rng.draw(10)) {
          case 0:
            return VIEW_CORPORATECULTURE;
          case 1:
            return VIEW_MILITARY;
          case 2:
            return VIEW_NUCLEARPOWER;
          case 3:
            return VIEW_PATRIOTISM;
          case 4:
            return VIEW_INTELLIGENCE;
          case 5:
            return VIEW_CEOSALARY;
          case 6:
            return VIEW_UNITEDNATIONS;
          case 7:
            return VIEW_TORTURE;
          case 8:
            return VIEW_LIBERALCRIMESQUAD;
          case 9:
            return VIEW_TERRAVITAE;
        }
        continue fallThrough0To16;
      fallThrough0To16:
      case GENRE_SUPERHERO:
        switch (rng.draw(9)) {
          case 0:
            return VIEW_AMRADIO;
          case 1:
            return VIEW_DRUGS;
          case 2:
            return VIEW_MILITARY;
          case 3:
            return VIEW_NUCLEARPOWER;
          case 4:
            return VIEW_PATRIOTISM;
          case 5:
            return VIEW_POLLUTION;
          case 6:
            return VIEW_SUPERHUMANS;
          case 7:
            return VIEW_GENETICS;
          case 8:
            return VIEW_GUNCONTROL;
        }
        continue fallThrough0To17;
      fallThrough0To17:
      case GENRE_WAR:
        switch (rng.draw(7)) {
          case 0:
            return VIEW_GAY;
          case 1:
            return VIEW_MILITARY;
          case 2:
            return VIEW_PATRIOTISM;
          case 3:
            return VIEW_WOMEN;
          case 4:
            return VIEW_UNITEDNATIONS;
          case 5:
            return VIEW_LIBERALCRIMESQUAD;
          case 6:
            return VIEW_CONSERVATIVECRIMESQUAD;
        }
        continue fallThrough0To18;
      fallThrough0To18:
      case GENRE_WESTERN:
        switch (rng.draw(9)) {
          case 0:
            return VIEW_AMERINDIANS;
          case 1:
            return VIEW_ANIMALRESEARCH;
          case 2:
            return VIEW_CEOSALARY;
          case 3:
            return VIEW_POLICEBEHAVIOR;
          case 4:
            return VIEW_SEXUALFREEDOM;
          case 5:
            return VIEW_PRISONS;
          case 6:
            return VIEW_DEATHPENALTY;
          case 7:
            return VIEW_GUNCONTROL;
          case 8:
            return VIEW_JUSTICES;
        }
        continue fallThrough0To19;
      fallThrough0To19:
      default:
        addText("random_movie_view_by_genre: genre ");
        addText(genre);
        addText(" not found");
        await readKey();
        endGame(1);
    }
  }

  Future<int> findMovieCharacterSourceRole(int focalcharacter) async {
    if (movieActors[focalcharacter].preferredrole !=
        CHARACTERROLE_LOVEINTEREST) {
      return movieActors[focalcharacter].preferredrole;
    } else if (movieActors[focalcharacter].lover < 0) {
      addText("find_movie_character_source_role: movie character ");
      addText(movieActors[focalcharacter].name);
      addText(" is marked as a lover but has no love interest!");
      await readKey();
      endGame(1);
    } else {
      return await findMovieCharacterSourceRole(
        movieActors[focalcharacter].lover,
      );
    }
  }

  Future<void> movieImpactArmies(Movie? film) async {
    int protlaw = -1;
    int setlaw = -1;
    int protmultiplier = 0;
    int setmultiplier = 0;
    protlaw = await getLawFromView(film!.protagonistview);
    setlaw = await getLawFromView(film.antagonistview);
    for (int a = 0; a.toUnsigned(32) < revolutionaryArmies.length; a++) {
      int factionimpact = 0;
      if (revolutionaryArmies[a].movieViews[film.protagonistview] != 0) {
        protmultiplier = 4;
      } else {
        protmultiplier = 1;
      }
      if (revolutionaryArmies[a].movieViews[film.antagonistview] != 0) {
        setmultiplier = 4;
      } else {
        setmultiplier = 1;
      }
      if (film.impactalignment == ALIGN_STALINIST) {
        if (stalinView(protlaw, true)) {
          factionimpact +=
              (2 -
                  (revolutionaryArmies[a].laws[protlaw] - ALIGN_ELITELIBERAL)
                      .abs()) *
              protmultiplier;
        } else {
          factionimpact +=
              (2 -
                  (revolutionaryArmies[a].laws[protlaw] -
                          ALIGN_ARCHCONSERVATIVE)
                      .abs()) *
              protmultiplier;
        }
        if (stalinView(setlaw, true)) {
          factionimpact +=
              (2 -
                  (revolutionaryArmies[a].laws[setlaw] - ALIGN_ELITELIBERAL)
                      .abs()) *
              setmultiplier;
        } else {
          factionimpact +=
              (2 -
                  (revolutionaryArmies[a].laws[setlaw] - ALIGN_ARCHCONSERVATIVE)
                      .abs()) *
              setmultiplier;
        }
      } else {
        factionimpact +=
            (2 -
                (revolutionaryArmies[a].laws[protlaw] - film.impactalignment)
                    .abs()) *
            protmultiplier;
        factionimpact +=
            (2 -
                (revolutionaryArmies[a].laws[setlaw] - film.impactalignment)
                    .abs()) *
            setmultiplier;
      }
      revolutionaryArmies[a].strength +=
          factionimpact * film.impactquality ~/ 4;
    }
  }
}
