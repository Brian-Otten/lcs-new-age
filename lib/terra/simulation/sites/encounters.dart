// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension SitesEncountersRules on TerraSimulation {
  Future<void> prepareencounter(int type, int sec) async {
    int encslot = 0;
    for (int e = 0; e < ENCMAX; e++) {
      encounters[e].exists = false;
    }
    final creaturearray = List<int>.filled(134, 0);
    clearValues(creaturearray);
    if (postAlarmTimer > 80) {
      switch (siteType) {
        case SITE_GOVERNMENT_ARMYBASE:
          creaturearray[CREATURE_SOLDIER] = 1000;
          creaturearray[CREATURE_MILITARYPOLICE] = 300;
          creaturearray[CREATURE_MILITARYOFFICER] = 150;
          creaturearray[CREATURE_SEAL] = 150;
          creaturearray[CREATURE_GUARDDOG] = 100;
          creaturearray[CREATURE_TANK] = 100;
          creaturearray[CREATURE_POWERSOLDIER] =
              100 *
              ((laws[LAW_NUCLEARPOWER] == -2 ? 1 : 0) +
                  (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0));
          creaturearray[CREATURE_SUPERHERO] =
              50 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
        case SITE_GOVERNMENT_WHITE_HOUSE:
          creaturearray[CREATURE_SECRET_SERVICE] = 1000;
          creaturearray[CREATURE_MILITARYOFFICER] = 100;
          creaturearray[CREATURE_SUPERHERO] =
              50 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
          if (attitude[VIEW_SUPERHUMANS] <= 20 * laws[LAW_SUPERHUMANS]) {
            creaturearray[CREATURE_SUPERCRIMINAL] =
                25 *
                (0 < executive[EXEC_PRESIDENT] ? executive[EXEC_PRESIDENT] : 0);
          }
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          creaturearray[CREATURE_AGENT] = 1000;
          creaturearray[CREATURE_MILITARYOFFICER] = 100;
          creaturearray[CREATURE_GUARDDOG] = 50;
          creaturearray[CREATURE_SUPERHERO] =
              50 * (laws[LAW_SUPERHUMANS] == -2 ? 1 : 0);
        case SITE_CORPORATE_HEADQUARTERS:
        case SITE_CORPORATE_HOUSE:
          creaturearray[CREATURE_MERC] = 1000;
        case SITE_MEDIA_AMRADIO:
        case SITE_MEDIA_CABLENEWS:
          creaturearray[CREATURE_HICK] = 1000;
        case SITE_GOVERNMENT_POLICESTATION:
          if (laws[LAW_DEATHPENALTY] == -2 && laws[LAW_POLICEBEHAVIOR] == -2) {
            creaturearray[CREATURE_DEATHSQUAD] = 1000;
          } else {
            creaturearray[CREATURE_SWAT] = 1000;
          }
          creaturearray[CREATURE_SUPERHERO] =
              50 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
        case SITE_RESIDENTIAL_MAFIA:
          creaturearray[CREATURE_MAFIA_GOON] = 400;
          creaturearray[CREATURE_MAFIA_HITMAN] = 150;
          creaturearray[CREATURE_MAFIA_YOYIMBO] = 50;
        case SITE_BUSINESS_TERRAVITAE:
        case SITE_RESIDENTIAL_TERRAVITAE:
          creaturearray[CREATURE_TERRAVITAE_AGENT] += terraVitaeJuice ~/ 10;
          creaturearray[CREATURE_AGENT] += 10;
          creaturearray[CREATURE_SOLDIER] += 5;
          creaturearray[CREATURE_SUPERHERO] +=
              (5 + terraVitaeJuice ~/ 100) *
              (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
        case SITE_RESIDENTIAL_RESERVATION:
          if (laws[LAW_AMERINDIANS] >= 0) {
            creaturearray[CREATURE_AMERINDIAN_POLICE] += 100;
          } else if (laws[LAW_DEATHPENALTY] == -2 &&
              laws[LAW_POLICEBEHAVIOR] == -2) {
            creaturearray[CREATURE_DEATHSQUAD] = 100;
          } else if (laws[LAW_POLICEBEHAVIOR] <= -1) {
            creaturearray[CREATURE_GANGUNIT] = 100;
          } else {
            creaturearray[CREATURE_COP] = 100;
          }
        case SITE_BUSINESS_CHURCH:
          creaturearray[CREATURE_HICK] += 50;
          if (laws[LAW_DEATHPENALTY] == -2 && laws[LAW_POLICEBEHAVIOR] == -2) {
            creaturearray[CREATURE_DEATHSQUAD] = 50;
          } else if (laws[LAW_POLICEBEHAVIOR] <= -1) {
            creaturearray[CREATURE_GANGUNIT] = 50;
          } else {
            creaturearray[CREATURE_COP] = 50;
          }
          creaturearray[CREATURE_SUPERHERO] =
              10 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
        case SITE_EVIL_SUPERVILLAIN:
          break;
        default:
          if (laws[LAW_DEATHPENALTY] == -2 && laws[LAW_POLICEBEHAVIOR] == -2) {
            creaturearray[CREATURE_DEATHSQUAD] = 1000;
          } else if (laws[LAW_POLICEBEHAVIOR] <= -1) {
            creaturearray[CREATURE_GANGUNIT] = 1000;
          } else {
            creaturearray[CREATURE_COP] = 1000;
          }
          creaturearray[CREATURE_SUPERHERO] =
              10 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
      }
      if (siteOnFire != 0 && laws[LAW_FREESPEECH] != -2) {
        creaturearray[CREATURE_FIREFIGHTER] = 1000;
      }
    }
    if (locations[curSite].renting == RENTING_CCS) {
      creaturearray[CREATURE_CCS_VIGILANTE] += 50;
      creaturearray[CREATURE_CCS_SNIPER] += 10;
      creaturearray[CREATURE_CCS_MOLOTOV] += 10;
      creaturearray[CREATURE_PROSTITUTE] += 5;
      creaturearray[CREATURE_CRACKHEAD] += 5;
      creaturearray[CREATURE_PRIEST] += 5;
      creaturearray[CREATURE_RADIOPERSONALITY] += 5;
      if (locations[curSite].type != SITE_BUSINESS_BARANDGRILL &&
          locations[curSite].type != SITE_RESIDENTIAL_BOMBSHELTER &&
          locations[curSite].type != SITE_OUTDOOR_BUNKER) {
        creaturearray[CREATURE_CCS_ARCHCONSERVATIVE] += 5;
      }
      for (int n = 0; n < rng.draw(6) + 1; n++) {
        await makeCreature(
          encounters[encslot],
          getrandomcreaturetype(creaturearray),
        );
        conservatise(encounters[encslot]);
        encslot++;
      }
    } else {
      switch (type) {
        case SITE_BUSINESS_CRACKHOUSE:
          {
            creaturearray[CREATURE_TEENAGER] += 100;
            creaturearray[CREATURE_MUSICIAN] += 1;
            creaturearray[CREATURE_MATHEMATICIAN] += 1;
            creaturearray[CREATURE_HSDROPOUT] += 30;
            creaturearray[CREATURE_BUM] += 200;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 50;
            }
            creaturearray[CREATURE_GANGMEMBER] += 200;
            creaturearray[CREATURE_CRACKHEAD] += 200;
            creaturearray[CREATURE_PROSTITUTE] += 200;
            creaturearray[CREATURE_BIKER] += 5;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_THIEF] += 3;
            creaturearray[CREATURE_ACTOR] += 1;
            creaturearray[CREATURE_JOURNALIST] += 2;
            if (endGameState < ENDGAME_CCS_DEFEATED &&
                endGameState > ENDGAME_NONE) {
              creaturearray[CREATURE_CCS_VIGILANTE] += 5;
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_BUSINESS_JUICEBAR:
          {
            creaturearray[CREATURE_TEENAGER] += 10;
            creaturearray[CREATURE_JUDGE_LIBERAL] += 1;
            creaturearray[CREATURE_COLLEGESTUDENT] += 10;
            creaturearray[CREATURE_GRADUATESTUDENT] += 3;
            creaturearray[CREATURE_MUSICIAN] += 2;
            creaturearray[CREATURE_MATHEMATICIAN] += 1;
            creaturearray[CREATURE_TEACHER] += 1;
            creaturearray[CREATURE_HSDROPOUT] += 1;
            creaturearray[CREATURE_ENGINEER] += 1;
            creaturearray[CREATURE_FASTFOODWORKER] += 1;
            creaturearray[CREATURE_BAKER] += 1;
            creaturearray[CREATURE_BARISTA] += 1;
            creaturearray[CREATURE_BARTENDER] += 1;
            creaturearray[CREATURE_TELEMARKETER] += 1;
            creaturearray[CREATURE_CARSALESMAN] += 1;
            creaturearray[CREATURE_OFFICEWORKER] += 1;
            creaturearray[CREATURE_MAILMAN] += 1;
            creaturearray[CREATURE_CHEF] += 1;
            creaturearray[CREATURE_NURSE] += 1;
            creaturearray[CREATURE_AMATEURMAGICIAN] += 1;
            creaturearray[CREATURE_HIPPIE] += 6;
            creaturearray[CREATURE_CRITIC_ART] += 1;
            creaturearray[CREATURE_CRITIC_MUSIC] += 1;
            creaturearray[CREATURE_AUTHOR] += 1;
            creaturearray[CREATURE_JOURNALIST] += 1;
            creaturearray[CREATURE_SOCIALITE] += 2;
            creaturearray[CREATURE_PROGRAMMER] += 1;
            creaturearray[CREATURE_RETIREE] += 1;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_CAMERAMAN] += 1;
            creaturearray[CREATURE_HAIRSTYLIST] += 1;
            creaturearray[CREATURE_FASHIONDESIGNER] += 1;
            creaturearray[CREATURE_CLERK] += 1;
            creaturearray[CREATURE_THIEF] += 1;
            creaturearray[CREATURE_ACTOR] += 1;
            creaturearray[CREATURE_YOGAINSTRUCTOR] += 1;
            creaturearray[CREATURE_MARTIALARTIST] += 1;
            creaturearray[CREATURE_ATHLETE] += 2;
            creaturearray[CREATURE_CHEERLEADER] += 2;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            creaturearray[CREATURE_TERRAVITAE_STUDENT] += terraVitaeHealth ~/ 4;
            creaturearray[CREATURE_TERRAVITAE_AGENT] +=
                (rng.draw(500) < terraVitaeJuice ? 1 : 0) +
                (rng.draw(20) < terraVitaeHealth ? 1 : 0);
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] +=
                creaturearray[CREATURE_TERRAVITAE_STUDENT] ~/ 2 +
                creaturearray[CREATURE_TERRAVITAE_AGENT];
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_BUSINESS_CIGARBAR:
          {
            if (sec != 0 || siteAlarm == 1) {
              creaturearray[CREATURE_BOUNCER] += 100;
            } else {
              creaturearray[CREATURE_BOUNCER] += 10;
            }
            if (sec != 0) {
              creaturearray[CREATURE_GUARDDOG] += 25;
            }
            creaturearray[CREATURE_SCIENTIST_EMINENT] += 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] += 30;
            creaturearray[CREATURE_COP] = 5;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_DEATHSQUAD] += 2;
            }
            if (laws[LAW_POLICEBEHAVIOR] <= -1) {
              creaturearray[CREATURE_GANGUNIT] += 2;
            }
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] += 1;
            creaturearray[CREATURE_RADIOPERSONALITY] += 1;
            creaturearray[CREATURE_NEWSANCHOR] += 1;
            creaturearray[CREATURE_MILITARYOFFICER] += 1;
            creaturearray[CREATURE_LAWYER] += 15;
            creaturearray[CREATURE_DOCTOR] += 10;
            creaturearray[CREATURE_PSYCHOLOGIST] += 1;
            creaturearray[CREATURE_MUSICIAN] += 1;
            creaturearray[CREATURE_ENGINEER] += 10;
            creaturearray[CREATURE_BARTENDER] += 10;
            creaturearray[CREATURE_FOOTBALLCOACH] += 1;
            creaturearray[CREATURE_CRITIC_ART] += 1;
            creaturearray[CREATURE_CRITIC_MUSIC] += 1;
            creaturearray[CREATURE_AUTHOR] += 1;
            creaturearray[CREATURE_JOURNALIST] += 1;
            creaturearray[CREATURE_SOCIALITE] += 2;
            creaturearray[CREATURE_RETIREE] += 1;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_FASHIONDESIGNER] += 1;
            creaturearray[CREATURE_THIEF] += 1;
            creaturearray[CREATURE_ACTOR] += 1;
            creaturearray[CREATURE_ATHLETE] += 1;
            creaturearray[CREATURE_FIREFIGHTER] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            if (endGameState < ENDGAME_CCS_DEFEATED &&
                endGameState > ENDGAME_NONE) {
              creaturearray[CREATURE_CCS_VIGILANTE] += 5;
            }
            creaturearray[CREATURE_MAFIA_DON] += 2;
            creaturearray[CREATURE_MAFIA_GOON] += 10;
            creaturearray[CREATURE_MAFIA_HITMAN] += 5;
            creaturearray[CREATURE_MAFIA_YOYIMBO] += 3;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_WHITE_HOUSE:
          {
            creaturearray[CREATURE_SCIENTIST_EMINENT] += 1;
            creaturearray[CREATURE_WORKER_JANITOR] += 2;
            creaturearray[CREATURE_WORKER_SECRETARY] += 2;
            creaturearray[CREATURE_TEENAGER] += 1;
            creaturearray[CREATURE_JUDGE_LIBERAL] += 1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] += 1;
            creaturearray[CREATURE_AGENT] += 2;
            if (sec != 0) {
              creaturearray[CREATURE_SECRET_SERVICE] += 100;
            } else {
              creaturearray[CREATURE_SECRET_SERVICE] += 5;
            }
            if (endGameState < ENDGAME_CCS_DEFEATED &&
                endGameState > ENDGAME_NONE &&
                executive[EXEC_PRESIDENT] < ALIGN_CONSERVATIVE) {
              creaturearray[CREATURE_CCS_ARCHCONSERVATIVE] += 1;
            }
            creaturearray[CREATURE_MILITARYOFFICER] += 3;
            creaturearray[CREATURE_LAWYER] += 3;
            creaturearray[CREATURE_DOCTOR] += 1;
            creaturearray[CREATURE_COLLEGESTUDENT] += 1;
            creaturearray[CREATURE_TEACHER] += 1;
            creaturearray[CREATURE_OFFICEWORKER] += 5;
            creaturearray[CREATURE_FOOTBALLCOACH] += 1;
            creaturearray[CREATURE_CHEF] += 1;
            creaturearray[CREATURE_VETERAN] += 1;
            creaturearray[CREATURE_JOURNALIST] += 2;
            creaturearray[CREATURE_SOCIALITE] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 2;
            creaturearray[CREATURE_CAMERAMAN] += 1;
            creaturearray[CREATURE_HAIRSTYLIST] += 1;
            creaturearray[CREATURE_CLERK] += 5;
            creaturearray[CREATURE_ACTOR] += 1;
            creaturearray[CREATURE_ATHLETE] += 1;
            creaturearray[CREATURE_CHEERLEADER] += 1;
            creaturearray[CREATURE_AGENCYASSASSIN] += 1;
            if (executive[EXEC_PRESIDENT] < ALIGN_MODERATE) {
              creaturearray[CREATURE_SUPERHERO] +=
                  2 * (laws[LAW_SUPERHUMANS] == -2 ? 1 : 0);
            } else if (executive[EXEC_PRESIDENT] > ALIGN_MODERATE) {
              creaturearray[CREATURE_SUPERHERO] +=
                  2 * (laws[LAW_SUPERHUMANS] == 2 ? 1 : 0) +
                  necState *
                      wildernessHealth ~/
                      (WILDERNESS_HEALTH_MAXIMUM ~/ 2);
            }
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 1;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_OUTDOOR_PUBLICPARK:
        case SITE_BUSINESS_LATTESTAND:
        case SITE_OUTDOOR_PLAZA:
          {
            creaturearray[CREATURE_SECURITYGUARD] += 5;
            creaturearray[CREATURE_SCIENTIST_LABTECH] += 10;
            creaturearray[CREATURE_SCIENTIST_EMINENT] += 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] += 10;
            creaturearray[CREATURE_WORKER_JANITOR] += 5;
            if (laws[LAW_LABOR] < 2) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] += 5;
            }
            creaturearray[CREATURE_WORKER_SECRETARY] += 15;
            if (laws[LAW_LABOR] >= 0) {
              creaturearray[CREATURE_WORKER_FACTORY_UNION] += 5;
            }
            creaturearray[CREATURE_TEENAGER] += 5;
            creaturearray[CREATURE_COP] += 5;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_DEATHSQUAD] += 2;
            }
            if (laws[LAW_POLICEBEHAVIOR] <= -1) {
              creaturearray[CREATURE_GANGUNIT] += 2;
            }
            creaturearray[CREATURE_JUDGE_LIBERAL] += 1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] += 1;
            creaturearray[CREATURE_AGENT] += 1;
            if (endGameState < ENDGAME_CCS_DEFEATED &&
                endGameState > ENDGAME_NONE) {
              creaturearray[CREATURE_CCS_VIGILANTE] += endGameState * 4;
            }
            creaturearray[CREATURE_RADIOPERSONALITY] += 1;
            creaturearray[CREATURE_NEWSANCHOR] += 1;
            creaturearray[CREATURE_MILITARYOFFICER] += 1;
            creaturearray[CREATURE_LAWYER] += 5;
            creaturearray[CREATURE_DOCTOR] += 5;
            creaturearray[CREATURE_PSYCHOLOGIST] += 1;
            creaturearray[CREATURE_NURSE] += 5;
            creaturearray[CREATURE_SEWERWORKER] += 1;
            creaturearray[CREATURE_COLLEGESTUDENT] += 30;
            creaturearray[CREATURE_GRADUATESTUDENT] += 3;
            creaturearray[CREATURE_MUSICIAN] += 5;
            creaturearray[CREATURE_MATHEMATICIAN] += 5;
            creaturearray[CREATURE_TEACHER] += 5;
            creaturearray[CREATURE_HSDROPOUT] += 1;
            creaturearray[CREATURE_BUM] += 1;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 1;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 1;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            creaturearray[CREATURE_GANGMEMBER] +=
                5 - laws[LAW_DRUGS] - laws[LAW_PRISONS];
            creaturearray[CREATURE_CRACKHEAD] += 1;
            creaturearray[CREATURE_PRIEST] += 1;
            creaturearray[CREATURE_ENGINEER] += 5;
            creaturearray[CREATURE_FASTFOODWORKER] += 5;
            creaturearray[CREATURE_BAKER] += 1;
            creaturearray[CREATURE_BARISTA] += 10;
            creaturearray[CREATURE_BARTENDER] += 1;
            creaturearray[CREATURE_TELEMARKETER] += 5;
            creaturearray[CREATURE_CARSALESMAN] += 3;
            creaturearray[CREATURE_OFFICEWORKER] += 10;
            creaturearray[CREATURE_FOOTBALLCOACH] += 1;
            creaturearray[CREATURE_PROSTITUTE] += 1;
            creaturearray[CREATURE_MAILMAN] += 1;
            creaturearray[CREATURE_GARBAGEMAN] += 1;
            creaturearray[CREATURE_PLUMBER] += 1;
            creaturearray[CREATURE_CHEF] += 1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] += 3;
            creaturearray[CREATURE_AMATEURMAGICIAN] += 1;
            creaturearray[CREATURE_MERC] += 1;
            creaturearray[CREATURE_SOLDIER] += 1;
            creaturearray[CREATURE_VETERAN] += 3;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_EDUCATOR] += 1;
            } else {
              creaturearray[CREATURE_PRISONGUARD] += 1;
            }
            creaturearray[CREATURE_HIPPIE] += 1;
            creaturearray[CREATURE_CRITIC_ART] += 1;
            creaturearray[CREATURE_CRITIC_MUSIC] += 1;
            creaturearray[CREATURE_AUTHOR] += 1;
            creaturearray[CREATURE_JOURNALIST] += 1;
            creaturearray[CREATURE_SOCIALITE] += 1;
            creaturearray[CREATURE_BIKER] += 1;
            creaturearray[CREATURE_TRUCKER] += 1;
            creaturearray[CREATURE_TAXIDRIVER] += 1;
            creaturearray[CREATURE_PROGRAMMER] += 5;
            creaturearray[CREATURE_RETIREE] += 3;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_CAMERAMAN] += 1;
            creaturearray[CREATURE_HAIRSTYLIST] += 1;
            creaturearray[CREATURE_FASHIONDESIGNER] += 1;
            creaturearray[CREATURE_CLERK] += 1;
            creaturearray[CREATURE_THIEF] += 1;
            creaturearray[CREATURE_ACTOR] += 1;
            creaturearray[CREATURE_YOGAINSTRUCTOR] += 1;
            creaturearray[CREATURE_MARTIALARTIST] += 1;
            creaturearray[CREATURE_ATHLETE] += 1;
            creaturearray[CREATURE_CHEERLEADER] += 2;
            creaturearray[CREATURE_FIREFIGHTER] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            creaturearray[CREATURE_MAFIA_GOON] += 2 - laws[LAW_DRUGS] ~/ 2;
            creaturearray[CREATURE_MAFIA_HITMAN] +=
                1 + (type == SITE_OUTDOOR_PUBLICPARK ? 1 : 0);
            creaturearray[CREATURE_MAFIA_YOYIMBO] += 1;
            if (type == SITE_OUTDOOR_PUBLICPARK) {
              creaturearray[CREATURE_AMERINDIAN_SHAMAN] +=
                  laws[LAW_AMERINDIANS] > 0 && laws[LAW_RELIGION] > 0 ? 1 : 0;
              creaturearray[CREATURE_TERRAVITAE_AGENT] +=
                  (rng.draw(500) < terraVitaeJuice ? 1 : 0) +
                  (rng.draw(20) < terraVitaeHealth ? 1 : 0);
              creaturearray[CREATURE_TERRAVITAE_STUDENT] +=
                  terraVitaeHealth ~/ 4;
              creaturearray[CREATURE_TERRAVITAE_SPOUSE] +=
                  terraVitaeHealth ~/ 8;
            }
            creaturearray[CREATURE_SUPERHERO] +=
                necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 1;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState;
            creaturearray[CREATURE_SUPERMINION] +=
                await getSupervillainMinionProbabilityByCity(
                  locations[curSite].city,
                );
            if (type == SITE_OUTDOOR_PLAZA) {
              creaturearray[CREATURE_SUPERHERO] *= 5;
              creaturearray[CREATURE_SUPERCRIMINAL] *= 2;
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_BUSINESS_VEGANCOOP:
          {
            creaturearray[CREATURE_TEENAGER] += 5;
            creaturearray[CREATURE_JUDGE_LIBERAL] += 1;
            creaturearray[CREATURE_COLLEGESTUDENT] += 50;
            creaturearray[CREATURE_GRADUATESTUDENT] += 10;
            creaturearray[CREATURE_MUSICIAN] += 20;
            creaturearray[CREATURE_MATHEMATICIAN] += 1;
            creaturearray[CREATURE_TEACHER] += 1;
            creaturearray[CREATURE_HSDROPOUT] += 10;
            creaturearray[CREATURE_BUM] += 1;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 1;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 1;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            creaturearray[CREATURE_HIPPIE] += 50;
            creaturearray[CREATURE_CRITIC_ART] += 1;
            creaturearray[CREATURE_CRITIC_MUSIC] += 1;
            creaturearray[CREATURE_AUTHOR] += 1;
            creaturearray[CREATURE_JOURNALIST] += 1;
            creaturearray[CREATURE_RETIREE] += 1;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_YOGAINSTRUCTOR] += 2;
            creaturearray[CREATURE_TERRAVITAE_STUDENT] += terraVitaeHealth ~/ 2;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] += terraVitaeHealth ~/ 4;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_BUSINESS_INTERNETCAFE:
          {
            creaturearray[CREATURE_SCIENTIST_LABTECH] += 5;
            creaturearray[CREATURE_CORPORATE_MANAGER] += 3;
            creaturearray[CREATURE_TEENAGER] += 15;
            creaturearray[CREATURE_LAWYER] += 3;
            creaturearray[CREATURE_COLLEGESTUDENT] += 25;
            creaturearray[CREATURE_GRADUATESTUDENT] += 5;
            creaturearray[CREATURE_MUSICIAN] += 2;
            creaturearray[CREATURE_MATHEMATICIAN] += 1;
            creaturearray[CREATURE_TEACHER] += 5;
            creaturearray[CREATURE_ENGINEER] += 15;
            creaturearray[CREATURE_DOCTOR] += 1;
            creaturearray[CREATURE_BARISTA] += 10;
            creaturearray[CREATURE_CARSALESMAN] += 3;
            creaturearray[CREATURE_OFFICEWORKER] += 15;
            creaturearray[CREATURE_WORKER_SECRETARY] += 5;
            creaturearray[CREATURE_HIPPIE] += 1;
            creaturearray[CREATURE_PROGRAMMER] += 15;
            creaturearray[CREATURE_RETIREE] += 5;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_CAMERAMAN] += 1;
            creaturearray[CREATURE_CLERK] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            creaturearray[CREATURE_TERRAVITAE_STUDENT] += terraVitaeHealth ~/ 4;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_RESIDENTIAL_TENEMENT:
          {
            creaturearray[CREATURE_SECURITYGUARD] += 1;
            creaturearray[CREATURE_SCIENTIST_LABTECH] += 1;
            creaturearray[CREATURE_WORKER_JANITOR] += 3;
            if (laws[LAW_LABOR] < 2) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] += 1;
            }
            creaturearray[CREATURE_WORKER_SECRETARY] += 2;
            if (laws[LAW_LABOR] >= 0) {
              creaturearray[CREATURE_WORKER_FACTORY_UNION] += 1;
            }
            creaturearray[CREATURE_TEENAGER] += 5;
            creaturearray[CREATURE_SEWERWORKER] += 1;
            creaturearray[CREATURE_COLLEGESTUDENT] += 1;
            creaturearray[CREATURE_GRADUATESTUDENT] += 1;
            creaturearray[CREATURE_MUSICIAN] += 1;
            creaturearray[CREATURE_MATHEMATICIAN] += 1;
            creaturearray[CREATURE_TEACHER] += 1;
            creaturearray[CREATURE_HSDROPOUT] += 3;
            creaturearray[CREATURE_BUM] += 3;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 5;
            }
            creaturearray[CREATURE_GANGMEMBER] += 3;
            creaturearray[CREATURE_CRACKHEAD] += 3;
            creaturearray[CREATURE_FASTFOODWORKER] += 1;
            creaturearray[CREATURE_BARISTA] += 1;
            creaturearray[CREATURE_BARTENDER] += 1;
            creaturearray[CREATURE_TELEMARKETER] += 1;
            creaturearray[CREATURE_CARSALESMAN] += 1;
            creaturearray[CREATURE_OFFICEWORKER] += 1;
            creaturearray[CREATURE_PROSTITUTE] += 3;
            creaturearray[CREATURE_MAILMAN] += 1;
            creaturearray[CREATURE_GARBAGEMAN] += 1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] += 1;
            creaturearray[CREATURE_AMATEURMAGICIAN] += 1;
            creaturearray[CREATURE_HICK] += 1;
            creaturearray[CREATURE_SOLDIER] += 1;
            creaturearray[CREATURE_VETERAN] += 2;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_EDUCATOR] += 1;
            } else {
              creaturearray[CREATURE_PRISONGUARD] += 1;
            }
            creaturearray[CREATURE_HIPPIE] += 1;
            creaturearray[CREATURE_BIKER] += 1;
            creaturearray[CREATURE_TAXIDRIVER] += 1;
            creaturearray[CREATURE_RETIREE] += 1;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_HAIRSTYLIST] += 1;
            creaturearray[CREATURE_CLERK] += 1;
            creaturearray[CREATURE_THIEF] += 1;
            creaturearray[CREATURE_ACTOR] += 1;
            creaturearray[CREATURE_FIREFIGHTER] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            creaturearray[CREATURE_MAFIA_GOON] += 2;
            if (laws[LAW_AMERINDIANS] == -1 || laws[LAW_AMERINDIANS] == 0) {
              creaturearray[CREATURE_AMERINDIAN_CITIZEN] += 4;
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_RESIDENTIAL_APARTMENT:
          {
            creaturearray[CREATURE_SECURITYGUARD] += 1;
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 1;
            creaturearray[CREATURE_WORKER_JANITOR] = 1;
            if (laws[LAW_LABOR] < 2) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] = 1;
            }
            creaturearray[CREATURE_WORKER_SECRETARY] = 1;
            if (laws[LAW_LABOR] >= 0) {
              creaturearray[CREATURE_WORKER_FACTORY_UNION] = 1;
            }
            creaturearray[CREATURE_TEENAGER] = 3;
            creaturearray[CREATURE_COP] += 1;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_DEATHSQUAD] += 1;
            }
            if (laws[LAW_POLICEBEHAVIOR] <= -1) {
              creaturearray[CREATURE_GANGUNIT] += 1;
            }
            creaturearray[CREATURE_LAWYER] = 1;
            creaturearray[CREATURE_SEWERWORKER] = 1;
            creaturearray[CREATURE_COLLEGESTUDENT] = 1;
            creaturearray[CREATURE_GRADUATESTUDENT] = 1;
            creaturearray[CREATURE_MUSICIAN] = 1;
            creaturearray[CREATURE_MATHEMATICIAN] = 1;
            creaturearray[CREATURE_TEACHER] = 1;
            creaturearray[CREATURE_PRIEST] = 1;
            creaturearray[CREATURE_ENGINEER] = 1;
            creaturearray[CREATURE_FASTFOODWORKER] = 1;
            creaturearray[CREATURE_BAKER] = 1;
            creaturearray[CREATURE_BARISTA] = 1;
            creaturearray[CREATURE_BARTENDER] = 1;
            creaturearray[CREATURE_TELEMARKETER] = 1;
            creaturearray[CREATURE_CARSALESMAN] = 1;
            creaturearray[CREATURE_OFFICEWORKER] = 1;
            creaturearray[CREATURE_FOOTBALLCOACH] = 1;
            creaturearray[CREATURE_MAILMAN] = 1;
            creaturearray[CREATURE_DOCTOR] = 1;
            creaturearray[CREATURE_PSYCHOLOGIST] += 1;
            creaturearray[CREATURE_NURSE] = 1;
            creaturearray[CREATURE_GARBAGEMAN] = 1;
            creaturearray[CREATURE_PLUMBER] = 1;
            creaturearray[CREATURE_CHEF] = 1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] = 1;
            creaturearray[CREATURE_AMATEURMAGICIAN] = 1;
            creaturearray[CREATURE_SOLDIER] = 1;
            creaturearray[CREATURE_VETERAN] = 2;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_EDUCATOR] += 1;
            } else {
              creaturearray[CREATURE_PRISONGUARD] += 1;
            }
            creaturearray[CREATURE_HIPPIE] = 1;
            creaturearray[CREATURE_CRITIC_ART] = 1;
            creaturearray[CREATURE_CRITIC_MUSIC] = 1;
            creaturearray[CREATURE_AUTHOR] = 1;
            creaturearray[CREATURE_JOURNALIST] = 1;
            creaturearray[CREATURE_TAXIDRIVER] = 1;
            creaturearray[CREATURE_PROGRAMMER] = 1;
            creaturearray[CREATURE_RETIREE] = 1;
            creaturearray[CREATURE_PAINTER] = 1;
            creaturearray[CREATURE_SCULPTOR] = 1;
            creaturearray[CREATURE_DANCER] = 1;
            creaturearray[CREATURE_PHOTOGRAPHER] = 1;
            creaturearray[CREATURE_CAMERAMAN] = 1;
            creaturearray[CREATURE_HAIRSTYLIST] = 1;
            creaturearray[CREATURE_CLERK] = 1;
            creaturearray[CREATURE_THIEF] = 1;
            creaturearray[CREATURE_ACTOR] = 1;
            creaturearray[CREATURE_YOGAINSTRUCTOR] = 1;
            creaturearray[CREATURE_MARTIALARTIST] += 1;
            creaturearray[CREATURE_ATHLETE] = 1;
            creaturearray[CREATURE_CHEERLEADER] += 1;
            creaturearray[CREATURE_FIREFIGHTER] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 1;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState;
            if (laws[LAW_AMERINDIANS] == 1) {
              creaturearray[CREATURE_AMERINDIAN_CITIZEN] += 2;
            }
            creaturearray[CREATURE_TERRAVITAE_STUDENT] = terraVitaeHealth ~/ 4;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] = terraVitaeHealth ~/ 4;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_BUSINESS_BANK:
          {
            if (mode == GAMEMODE_SITE &&
                levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED == 0) {
              if (sec != 0) {
                creaturearray[CREATURE_MERC] = 100;
              } else {
                creaturearray[CREATURE_SECURITYGUARD] = 50;
              }
              creaturearray[CREATURE_BANK_MANAGER] = 20;
              creaturearray[CREATURE_SCIENTIST_LABTECH] = 1;
              creaturearray[CREATURE_WORKER_JANITOR] = 1;
              if (laws[LAW_LABOR] < 2) {
                creaturearray[CREATURE_WORKER_FACTORY_NONUNION] = 1;
              }
              creaturearray[CREATURE_WORKER_SECRETARY] = 1;
              if (laws[LAW_LABOR] >= 0) {
                creaturearray[CREATURE_WORKER_FACTORY_UNION] = 1;
              }
              creaturearray[CREATURE_TEENAGER] = 3;
              creaturearray[CREATURE_COP] += 1;
              if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                creaturearray[CREATURE_DEATHSQUAD] += 1;
              }
              if (laws[LAW_POLICEBEHAVIOR] <= -1) {
                creaturearray[CREATURE_GANGUNIT] += 1;
              }
              creaturearray[CREATURE_LAWYER] = 1;
              creaturearray[CREATURE_SEWERWORKER] = 1;
              creaturearray[CREATURE_COLLEGESTUDENT] = 1;
              creaturearray[CREATURE_MUSICIAN] = 1;
              creaturearray[CREATURE_MATHEMATICIAN] = 1;
              creaturearray[CREATURE_TEACHER] = 1;
              creaturearray[CREATURE_PRIEST] = 1;
              creaturearray[CREATURE_ENGINEER] = 1;
              creaturearray[CREATURE_FASTFOODWORKER] = 1;
              creaturearray[CREATURE_BAKER] = 1;
              creaturearray[CREATURE_BARISTA] = 1;
              creaturearray[CREATURE_BARTENDER] = 1;
              creaturearray[CREATURE_TELEMARKETER] = 1;
              creaturearray[CREATURE_CARSALESMAN] = 1;
              creaturearray[CREATURE_OFFICEWORKER] = 1;
              creaturearray[CREATURE_FOOTBALLCOACH] = 1;
              creaturearray[CREATURE_MAILMAN] = 1;
              creaturearray[CREATURE_DOCTOR] = 1;
              creaturearray[CREATURE_PSYCHOLOGIST] += 1;
              creaturearray[CREATURE_NURSE] = 1;
              creaturearray[CREATURE_GARBAGEMAN] = 1;
              creaturearray[CREATURE_PLUMBER] = 1;
              creaturearray[CREATURE_CHEF] = 1;
              creaturearray[CREATURE_CONSTRUCTIONWORKER] = 1;
              creaturearray[CREATURE_AMATEURMAGICIAN] = 1;
              creaturearray[CREATURE_SOLDIER] = 1;
              creaturearray[CREATURE_VETERAN] = 2;
              if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                creaturearray[CREATURE_EDUCATOR] += 1;
              } else {
                creaturearray[CREATURE_PRISONGUARD] += 1;
              }
              creaturearray[CREATURE_HIPPIE] = 1;
              creaturearray[CREATURE_CRITIC_ART] = 1;
              creaturearray[CREATURE_CRITIC_MUSIC] = 1;
              creaturearray[CREATURE_AUTHOR] = 1;
              creaturearray[CREATURE_JOURNALIST] = 1;
              creaturearray[CREATURE_TAXIDRIVER] = 1;
              creaturearray[CREATURE_PROGRAMMER] = 1;
              creaturearray[CREATURE_RETIREE] = 1;
              creaturearray[CREATURE_PAINTER] = 1;
              creaturearray[CREATURE_SCULPTOR] = 1;
              creaturearray[CREATURE_DANCER] = 1;
              creaturearray[CREATURE_PHOTOGRAPHER] = 1;
              creaturearray[CREATURE_CAMERAMAN] = 1;
              creaturearray[CREATURE_HAIRSTYLIST] = 1;
              creaturearray[CREATURE_CLERK] = 1;
              creaturearray[CREATURE_THIEF] = 1;
              creaturearray[CREATURE_ACTOR] = 1;
              creaturearray[CREATURE_YOGAINSTRUCTOR] = 1;
              creaturearray[CREATURE_MARTIALARTIST] += 1;
              creaturearray[CREATURE_ATHLETE] = 1;
              creaturearray[CREATURE_FIREFIGHTER] += 1;
              creaturearray[CREATURE_LOCKSMITH] += 1;
              creaturearray[CREATURE_SUPERHERO] +=
                  necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
              if ((attitude[VIEW_SUPERHUMANS] -
                          (50 + 20 * laws[LAW_SUPERHUMANS]))
                      .abs() >
                  50) {
                creaturearray[CREATURE_SUPERCRIMINAL] += 5;
              }
              creaturearray[CREATURE_SUPERCRIMINAL] += necState * 5;
              creaturearray[CREATURE_SUPERMINION] +=
                  2 *
                  await getSupervillainMinionProbabilityByCity(
                    locations[curSite].city,
                  );
            } else {
              if (sec != 0) {
                creaturearray[CREATURE_MERC] = 2000;
              } else {
                creaturearray[CREATURE_SECURITYGUARD] = 1000;
              }
              creaturearray[CREATURE_BANK_MANAGER] = 200;
              creaturearray[CREATURE_THIEF] = 5;
              creaturearray[CREATURE_SUPERHERO] +=
                  (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) *
                  50;
              if ((attitude[VIEW_SUPERHUMANS] -
                          (50 + 20 * laws[LAW_SUPERHUMANS]))
                      .abs() >
                  50) {
                creaturearray[CREATURE_SUPERCRIMINAL] += 10;
              }
              creaturearray[CREATURE_SUPERCRIMINAL] += necState * 10;
              creaturearray[CREATURE_SUPERMINION] +=
                  2 *
                  await getSupervillainMinionProbabilityByCity(
                    locations[curSite].city,
                  );
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
          {
            if (mode == GAMEMODE_SITE &&
                levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED == 0) {
              if (sec != 0) {
                creaturearray[CREATURE_SECURITYGUARD] += 100;
              } else {
                creaturearray[CREATURE_SECURITYGUARD] += 10;
              }
              if (sec != 0) {
                creaturearray[CREATURE_GUARDDOG] += 50;
              }
            } else if (mode == GAMEMODE_SITE && sec != 0) {
              // inside someone's room when security is high. Might meet a policeman.
              if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                creaturearray[CREATURE_DEATHSQUAD] += 5;
              }
              if (laws[LAW_POLICEBEHAVIOR] <= -1) {
                creaturearray[CREATURE_GANGUNIT] += 10;
              }
              creaturearray[CREATURE_COP] += 15;
            }
            creaturearray[CREATURE_SCIENTIST_EMINENT] += 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] += 5;
            creaturearray[CREATURE_WORKER_JANITOR] = 5;
            creaturearray[CREATURE_WORKER_SECRETARY] = 1;
            creaturearray[CREATURE_TEENAGER] = 3;
            creaturearray[CREATURE_JUDGE_LIBERAL] = 1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 1;
            creaturearray[CREATURE_RADIOPERSONALITY] = 1;
            creaturearray[CREATURE_NEWSANCHOR] = 1;
            creaturearray[CREATURE_LAWYER] = 5;
            creaturearray[CREATURE_DOCTOR] = 5;
            creaturearray[CREATURE_PSYCHOLOGIST] += 1;
            creaturearray[CREATURE_NURSE] = 1;
            creaturearray[CREATURE_COLLEGESTUDENT] = 1;
            creaturearray[CREATURE_GRADUATESTUDENT] = 1;
            creaturearray[CREATURE_MUSICIAN] = 1;
            creaturearray[CREATURE_PROSTITUTE] = 3;
            creaturearray[CREATURE_MAILMAN] = 1;
            creaturearray[CREATURE_CRITIC_ART] = 1;
            creaturearray[CREATURE_CRITIC_MUSIC] = 1;
            creaturearray[CREATURE_AUTHOR] = 1;
            creaturearray[CREATURE_JOURNALIST] = 1;
            creaturearray[CREATURE_SOCIALITE] = 2;
            creaturearray[CREATURE_PAINTER] = 1;
            creaturearray[CREATURE_SCULPTOR] = 1;
            creaturearray[CREATURE_DANCER] = 1;
            creaturearray[CREATURE_PHOTOGRAPHER] = 1;
            creaturearray[CREATURE_FASHIONDESIGNER] = 1;
            creaturearray[CREATURE_THIEF] = 1;
            creaturearray[CREATURE_ACTOR] = 1;
            creaturearray[CREATURE_ATHLETE] = 1;
            creaturearray[CREATURE_LOCKSMITH] += 1;
            creaturearray[CREATURE_MAFIA_HITMAN] += 1;
            creaturearray[CREATURE_MAFIA_LADY] += 1;
            creaturearray[CREATURE_MAFIA_YOYIMBO] += 1;
            creaturearray[CREATURE_AGENCYASSASSIN] += 1;
            if (laws[LAW_AMERINDIANS] == 2) {
              creaturearray[CREATURE_AMERINDIAN_CITIZEN] += 6;
            }
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 3;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState * 3;
            creaturearray[CREATURE_TERRAVITAE_AGENT] = terraVitaeJuice ~/ 250;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] =
                (terraVitaeJuice + 100 * terraVitaeHealth) ~/ 800;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_LABORATORY_COSMETICS:
          {
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] += 100;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] += 3;
            }
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 10;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 1;
            creaturearray[CREATURE_WORKER_JANITOR] = 10;
            creaturearray[CREATURE_WORKER_SECRETARY] = 10;
            creaturearray[CREATURE_OFFICEWORKER] = 10;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_INDUSTRY_NUCLEAR:
          {
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] += 100;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] += 10;
            }
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 10;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 1;
            creaturearray[CREATURE_WORKER_JANITOR] = 10;
            creaturearray[CREATURE_WORKER_SECRETARY] = 10;
            creaturearray[CREATURE_OFFICEWORKER] = 10;
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 1;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState;
            creaturearray[CREATURE_SUPERMINION] +=
                2 *
                await getSupervillainMinionProbabilityByCity(
                  locations[curSite].city,
                );
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_LABORATORY_GENETIC:
          {
            if (sec != 0) {
              creaturearray[CREATURE_GUARDDOG] += 25;
            }
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] += 100;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] += 3;
            }
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 10;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 1;
            creaturearray[CREATURE_DOCTOR] = 1;
            creaturearray[CREATURE_WORKER_JANITOR] = 10;
            creaturearray[CREATURE_WORKER_SECRETARY] = 10;
            creaturearray[CREATURE_OFFICEWORKER] = 10;
            creaturearray[CREATURE_SUPERHERO] +=
                necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 1;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState;
            creaturearray[CREATURE_SUPERMINION] +=
                await getSupervillainMinionProbabilityByCity(
                  locations[curSite].city,
                );
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_POLICESTATION:
          {
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 1;
            creaturearray[CREATURE_WORKER_JANITOR] = 50;
            if (laws[LAW_LABOR] < 2) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] = 1;
            }
            creaturearray[CREATURE_WORKER_SECRETARY] = 1;
            if (laws[LAW_LABOR] >= 0) {
              creaturearray[CREATURE_WORKER_FACTORY_UNION] = 1;
            }
            creaturearray[CREATURE_TEENAGER] = 5;
            if (sec != 0) {
              creaturearray[CREATURE_COP] += 1000;
            } else {
              creaturearray[CREATURE_COP] += 500;
            }
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_DEATHSQUAD] += 400;
            }
            if (laws[LAW_POLICEBEHAVIOR] <= -1) {
              creaturearray[CREATURE_GANGUNIT] += 400;
            }
            creaturearray[CREATURE_JUDGE_LIBERAL] = 1;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 1;
            creaturearray[CREATURE_AGENT] = 1;
            creaturearray[CREATURE_RADIOPERSONALITY] = 1;
            creaturearray[CREATURE_NEWSANCHOR] = 1;
            creaturearray[CREATURE_MILITARYOFFICER] = 1;
            creaturearray[CREATURE_LAWYER] = 1;
            creaturearray[CREATURE_DOCTOR] = 1;
            creaturearray[CREATURE_PSYCHOLOGIST] += 1;
            creaturearray[CREATURE_NURSE] = 1;
            creaturearray[CREATURE_SEWERWORKER] = 1;
            creaturearray[CREATURE_COLLEGESTUDENT] = 1;
            creaturearray[CREATURE_MUSICIAN] = 1;
            creaturearray[CREATURE_MATHEMATICIAN] = 1;
            creaturearray[CREATURE_TEACHER] = 1;
            creaturearray[CREATURE_HSDROPOUT] = 10;
            creaturearray[CREATURE_BUM] = 10;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 5;
            }
            creaturearray[CREATURE_GANGMEMBER] = 10;
            creaturearray[CREATURE_CRACKHEAD] = 10;
            creaturearray[CREATURE_PRIEST] = 5;
            creaturearray[CREATURE_ENGINEER] = 1;
            creaturearray[CREATURE_FASTFOODWORKER] = 1;
            creaturearray[CREATURE_BAKER] = 1;
            creaturearray[CREATURE_BARISTA] = 1;
            creaturearray[CREATURE_BARTENDER] = 1;
            creaturearray[CREATURE_TELEMARKETER] = 1;
            creaturearray[CREATURE_CARSALESMAN] = 1;
            creaturearray[CREATURE_OFFICEWORKER] = 1;
            creaturearray[CREATURE_FOOTBALLCOACH] = 1;
            creaturearray[CREATURE_PROSTITUTE] = 10;
            creaturearray[CREATURE_MAILMAN] = 1;
            creaturearray[CREATURE_GARBAGEMAN] = 1;
            creaturearray[CREATURE_PLUMBER] = 1;
            creaturearray[CREATURE_CHEF] = 1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] = 1;
            creaturearray[CREATURE_AMATEURMAGICIAN] = 1;
            creaturearray[CREATURE_HICK] = 1;
            creaturearray[CREATURE_SOLDIER] += 1;
            creaturearray[CREATURE_VETERAN] += 2;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_EDUCATOR] = 1;
            } else {
              creaturearray[CREATURE_PRISONGUARD] = 1;
            }
            creaturearray[CREATURE_HIPPIE] = 1;
            creaturearray[CREATURE_CRITIC_ART] = 1;
            creaturearray[CREATURE_CRITIC_MUSIC] = 1;
            creaturearray[CREATURE_AUTHOR] = 1;
            creaturearray[CREATURE_JOURNALIST] = 1;
            creaturearray[CREATURE_SOCIALITE] = 1;
            creaturearray[CREATURE_BIKER] = 5;
            creaturearray[CREATURE_TRUCKER] = 1;
            creaturearray[CREATURE_TAXIDRIVER] = 1;
            creaturearray[CREATURE_PROGRAMMER] = 1;
            creaturearray[CREATURE_NUN] = 1;
            creaturearray[CREATURE_RETIREE] = 1;
            creaturearray[CREATURE_PAINTER] = 1;
            creaturearray[CREATURE_SCULPTOR] = 1;
            creaturearray[CREATURE_DANCER] = 1;
            creaturearray[CREATURE_PHOTOGRAPHER] = 1;
            creaturearray[CREATURE_CAMERAMAN] = 1;
            creaturearray[CREATURE_HAIRSTYLIST] = 1;
            creaturearray[CREATURE_FASHIONDESIGNER] = 1;
            creaturearray[CREATURE_CLERK] = 1;
            creaturearray[CREATURE_THIEF] = 10;
            creaturearray[CREATURE_ACTOR] = 1;
            creaturearray[CREATURE_YOGAINSTRUCTOR] = 1;
            creaturearray[CREATURE_MARTIALARTIST] = 1;
            creaturearray[CREATURE_ATHLETE] = 1;
            creaturearray[CREATURE_CHEERLEADER] += 1;
            creaturearray[CREATURE_FIREFIGHTER] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 5;
            creaturearray[CREATURE_MAFIA_LADY] += 10;
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) *
                10;
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 10;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState * 10;
            creaturearray[CREATURE_SUPERMINION] +=
                await getSupervillainMinionProbabilityByCity(
                  locations[curSite].city,
                );
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_COURTHOUSE:
          {
            if (sec != 0) {
              creaturearray[CREATURE_COP] = 2000;
            } else {
              creaturearray[CREATURE_COP] = 200;
            }
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 1;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = 1;
            creaturearray[CREATURE_CORPORATE_MANAGER] = 1;
            creaturearray[CREATURE_WORKER_JANITOR] = 50;
            if (laws[LAW_LABOR] < 2) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] = 1;
            }
            creaturearray[CREATURE_WORKER_SECRETARY] = 50;
            if (laws[LAW_LABOR] >= 0) {
              creaturearray[CREATURE_WORKER_FACTORY_UNION] = 1;
            }
            creaturearray[CREATURE_TEENAGER] = 1;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_DEATHSQUAD] = 80;
            }
            if (laws[LAW_POLICEBEHAVIOR] <= -1) {
              creaturearray[CREATURE_GANGUNIT] = 80;
            }
            creaturearray[CREATURE_JUDGE_LIBERAL] = 20;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 20;
            creaturearray[CREATURE_AGENT] = 1;
            creaturearray[CREATURE_RADIOPERSONALITY] = 1;
            creaturearray[CREATURE_NEWSANCHOR] = 1;
            creaturearray[CREATURE_MILITARYOFFICER] = 1;
            creaturearray[CREATURE_LAWYER] = 200;
            creaturearray[CREATURE_PSYCHOLOGIST] += 20;
            creaturearray[CREATURE_SEWERWORKER] = 1;
            creaturearray[CREATURE_COLLEGESTUDENT] = 1;
            creaturearray[CREATURE_MUSICIAN] = 1;
            creaturearray[CREATURE_MATHEMATICIAN] = 1;
            creaturearray[CREATURE_TEACHER] = 1;
            creaturearray[CREATURE_HSDROPOUT] = 1;
            creaturearray[CREATURE_BUM] = 1;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 1;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 1;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            creaturearray[CREATURE_GANGMEMBER] = 1;
            creaturearray[CREATURE_CRACKHEAD] = 1;
            creaturearray[CREATURE_PRIEST] = 1;
            creaturearray[CREATURE_ENGINEER] = 1;
            creaturearray[CREATURE_FASTFOODWORKER] = 1;
            creaturearray[CREATURE_BAKER] = 1;
            creaturearray[CREATURE_BARISTA] = 1;
            creaturearray[CREATURE_BARTENDER] = 1;
            creaturearray[CREATURE_TELEMARKETER] = 1;
            creaturearray[CREATURE_CARSALESMAN] = 2;
            creaturearray[CREATURE_OFFICEWORKER] = 50;
            creaturearray[CREATURE_FOOTBALLCOACH] = 1;
            creaturearray[CREATURE_PROSTITUTE] = 1;
            creaturearray[CREATURE_MAILMAN] = 1;
            creaturearray[CREATURE_GARBAGEMAN] = 1;
            creaturearray[CREATURE_PLUMBER] = 1;
            creaturearray[CREATURE_CHEF] = 1;
            creaturearray[CREATURE_CONSTRUCTIONWORKER] = 1;
            creaturearray[CREATURE_AMATEURMAGICIAN] = 1;
            creaturearray[CREATURE_HICK] = 1;
            creaturearray[CREATURE_SOLDIER] = 1;
            creaturearray[CREATURE_VETERAN] = 2;
            if (laws[LAW_DEATHPENALTY] == -2 &&
                laws[LAW_POLICEBEHAVIOR] == -2) {
              creaturearray[CREATURE_EDUCATOR] = 1;
            } else {
              creaturearray[CREATURE_PRISONGUARD] = 1;
            }
            creaturearray[CREATURE_HIPPIE] = 1;
            creaturearray[CREATURE_CRITIC_ART] = 1;
            creaturearray[CREATURE_CRITIC_MUSIC] = 1;
            creaturearray[CREATURE_AUTHOR] = 1;
            creaturearray[CREATURE_JOURNALIST] = 1;
            creaturearray[CREATURE_SOCIALITE] = 1;
            creaturearray[CREATURE_BIKER] = 1;
            creaturearray[CREATURE_TRUCKER] = 1;
            creaturearray[CREATURE_TAXIDRIVER] = 1;
            creaturearray[CREATURE_PROGRAMMER] = 1;
            creaturearray[CREATURE_NUN] = 1;
            creaturearray[CREATURE_RETIREE] = 1;
            creaturearray[CREATURE_PAINTER] = 1;
            creaturearray[CREATURE_SCULPTOR] = 1;
            creaturearray[CREATURE_DANCER] = 1;
            creaturearray[CREATURE_PHOTOGRAPHER] = 1;
            creaturearray[CREATURE_CAMERAMAN] = 1;
            creaturearray[CREATURE_HAIRSTYLIST] = 1;
            creaturearray[CREATURE_FASHIONDESIGNER] = 1;
            creaturearray[CREATURE_CLERK] = 1;
            creaturearray[CREATURE_THIEF] = 3;
            creaturearray[CREATURE_ACTOR] = 1;
            creaturearray[CREATURE_YOGAINSTRUCTOR] = 1;
            creaturearray[CREATURE_MARTIALARTIST] = 1;
            creaturearray[CREATURE_ATHLETE] = 1;
            creaturearray[CREATURE_CHEERLEADER] += 1;
            creaturearray[CREATURE_FIREFIGHTER] += 1;
            creaturearray[CREATURE_LOCKSMITH] += 5;
            creaturearray[CREATURE_MAFIA_LADY] += 2;
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) * 5;
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 5;
            }
            creaturearray[CREATURE_SUPERCRIMINAL] += necState * 5;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] += terraVitaeHealth ~/ 4;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_FIRESTATION:
          {
            creaturearray[CREATURE_WORKER_JANITOR] = 5;
            creaturearray[CREATURE_WORKER_SECRETARY] = 2;
            if (sec != 0) {
              if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                creaturearray[CREATURE_DEATHSQUAD] += 50;
              } else if (laws[LAW_POLICEBEHAVIOR] <= -1) {
                creaturearray[CREATURE_GANGUNIT] += 50;
              } else {
                creaturearray[CREATURE_COP] += 50;
              }
            }
            creaturearray[CREATURE_NURSE] = 2;
            creaturearray[CREATURE_PRIEST] = 5;
            creaturearray[CREATURE_JOURNALIST] = 1;
            creaturearray[CREATURE_PHOTOGRAPHER] = 1;
            creaturearray[CREATURE_FIREFIGHTER] += 100;
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) * 3;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_PRISON:
          {
            if (levelMap[locx][locy][locz].flag & SITEBLOCK_RESTRICTED != 0) {
              creaturearray[CREATURE_PRISONER] = 8;
            }
            if (sec != 0) {
              if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                creaturearray[CREATURE_EDUCATOR] += 3;
              } else {
                creaturearray[CREATURE_PRISONGUARD] += 3;
              }
            } else {
              if (laws[LAW_DEATHPENALTY] == -2 &&
                  laws[LAW_POLICEBEHAVIOR] == -2) {
                creaturearray[CREATURE_EDUCATOR] += 2;
              } else {
                creaturearray[CREATURE_PRISONGUARD] += 2;
              }
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_INTELLIGENCEHQ:
          {
            if (sec != 0) {
              creaturearray[CREATURE_AGENT] += 1000;
            } else {
              creaturearray[CREATURE_AGENT] += 100;
            }
            creaturearray[CREATURE_WORKER_JANITOR] += 50;
            creaturearray[CREATURE_WORKER_SECRETARY] += 50;
            if (sec != 0) {
              creaturearray[CREATURE_GUARDDOG] += 450;
            }
            creaturearray[CREATURE_GUARDDOG] += 50;
            creaturearray[CREATURE_MATHEMATICIAN] += 5;
            creaturearray[CREATURE_PROGRAMMER] += 5;
            creaturearray[CREATURE_MILITARYOFFICER] += 5;
            creaturearray[CREATURE_AGENCYASSASSIN] += 5;
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) * 5;
            creaturearray[CREATURE_SUPERMINION] +=
                await getSupervillainMinionProbabilityByCity(
                  locations[curSite].city,
                );
            creaturearray[CREATURE_MAFIA_GOON] = 10;
            creaturearray[CREATURE_MAFIA_HITMAN] = 5;
            creaturearray[CREATURE_MAFIA_LADY] = 5;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_GOVERNMENT_ARMYBASE:
          {
            creaturearray[CREATURE_SOLDIER] += 750;
            if (sec != 0) {
              creaturearray[CREATURE_GUARDDOG] += 230;
            }
            creaturearray[CREATURE_GUARDDOG] += 20;
            creaturearray[CREATURE_MILITARYPOLICE] += 100;
            if (sec != 0) {
              creaturearray[CREATURE_MILITARYPOLICE] += 100;
            }
            creaturearray[CREATURE_MILITARYOFFICER] += 20;
            creaturearray[CREATURE_SEAL] += 20;
            creaturearray[CREATURE_POWERSOLDIER] +=
                20 *
                ((laws[LAW_NUCLEARPOWER] == -2 ? 1 : 0) +
                    (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0));
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) * 5;
            creaturearray[CREATURE_SUPERMINION] +=
                2 *
                await getSupervillainMinionProbabilityByCity(
                  locations[curSite].city,
                );
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_INDUSTRY_SWEATSHOP:
          {
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] += 1000;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] += 100;
            }
            creaturearray[CREATURE_CORPORATE_MANAGER] += 5;
            creaturearray[CREATURE_WORKER_SWEATSHOP] += 800;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_INDUSTRY_POLLUTER:
          {
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] += 100;
            }
            creaturearray[CREATURE_CORPORATE_MANAGER] += 1;
            creaturearray[CREATURE_WORKER_JANITOR] += 10;
            creaturearray[CREATURE_WORKER_SECRETARY] += 10;
            if (laws[LAW_LABOR] == -2) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] += 20;
              creaturearray[CREATURE_WORKER_FACTORY_CHILD] += 140;
            } else if (laws[LAW_LABOR] == -1) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] += 160;
              creaturearray[CREATURE_WORKER_FACTORY_CHILD] += 1;
            } else if (laws[LAW_LABOR] == 0) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] += 80;
              creaturearray[CREATURE_WORKER_FACTORY_UNION] += 80;
            } else if (laws[LAW_LABOR] == 1) {
              creaturearray[CREATURE_WORKER_FACTORY_NONUNION] = 50;
              creaturearray[CREATURE_WORKER_FACTORY_UNION] = 110;
            } else {
              creaturearray[CREATURE_WORKER_FACTORY_UNION] = 160;
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_CORPORATE_HEADQUARTERS:
          {
            if (sec != 0) {
              creaturearray[CREATURE_GUARDDOG] += 100;
            }
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] = 400;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] = 40;
            }
            creaturearray[CREATURE_CORPORATE_MANAGER] = 20;
            creaturearray[CREATURE_WORKER_JANITOR] = 20;
            creaturearray[CREATURE_WORKER_SECRETARY] = 40;
            creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 1;
            creaturearray[CREATURE_LAWYER] = 20;
            creaturearray[CREATURE_PRIEST] = 1;
            creaturearray[CREATURE_OFFICEWORKER] = 80;
            creaturearray[CREATURE_PROSTITUTE] = 1;
            creaturearray[CREATURE_AGENCYASSASSIN] += 4;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_CORPORATE_HOUSE:
          {
            if (sec != 0) {
              creaturearray[CREATURE_MERC] = 100;
            }
            if (sec != 0) {
              creaturearray[CREATURE_GUARDDOG] = 50;
            } else {
              creaturearray[CREATURE_GUARDDOG] = 5;
            }
            creaturearray[CREATURE_WORKER_SERVANT] = 30;
            creaturearray[CREATURE_WORKER_SECRETARY] = 5;
            creaturearray[CREATURE_TEENAGER] = 5;
            creaturearray[CREATURE_GENETIC] = 1;
            creaturearray[CREATURE_LAWYER] = 5;
            creaturearray[CREATURE_PRIEST] = 1;
            creaturearray[CREATURE_PROSTITUTE] = 1;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_MEDIA_AMRADIO:
          {
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] = 100;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] = 10;
            }
            creaturearray[CREATURE_CORPORATE_MANAGER] = 2;
            creaturearray[CREATURE_WORKER_JANITOR] = 10;
            creaturearray[CREATURE_WORKER_SECRETARY] = 10;
            creaturearray[CREATURE_RADIOPERSONALITY] = 2;
            creaturearray[CREATURE_ENGINEER] = 20;
            creaturearray[CREATURE_OFFICEWORKER] = 40;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_MEDIA_CABLENEWS:
          {
            if (sec != 0) {
              creaturearray[CREATURE_SECURITYGUARD] = 100;
            } else {
              creaturearray[CREATURE_SECURITYGUARD] = 10;
            }
            creaturearray[CREATURE_CORPORATE_MANAGER] = 5;
            creaturearray[CREATURE_WORKER_JANITOR] = 20;
            creaturearray[CREATURE_WORKER_SECRETARY] = 20;
            creaturearray[CREATURE_NEWSANCHOR] = 2;
            creaturearray[CREATURE_ENGINEER] = 40;
            creaturearray[CREATURE_OFFICEWORKER] = 40;
            creaturearray[CREATURE_PHOTOGRAPHER] = 5;
            creaturearray[CREATURE_CAMERAMAN] = 5;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_RESIDENTIAL_RESERVATION:
          creaturearray[CREATURE_AMERINDIAN_CITIZEN] =
              100 *
              (laws[LAW_AMERINDIANS] != -2 || laws[LAW_DEATHPENALTY] != -2
                  ? 1
                  : 0);
          creaturearray[CREATURE_AMERINDIAN_SHAMAN] =
              5 *
              (laws[LAW_AMERINDIANS] >= 0 && laws[LAW_RELIGION] >= 0 ? 1 : 0);
          creaturearray[CREATURE_AMERINDIAN_POLICE] =
              10 * (laws[LAW_AMERINDIANS] != -2 ? 1 : 0);
          creaturearray[CREATURE_TEENAGER] = 20;
          creaturearray[CREATURE_COP] = 5;
          creaturearray[CREATURE_FIREFIGHTER] = 5;
          creaturearray[CREATURE_EDUCATOR] =
              5 * (laws[LAW_PRISONS] == -2 ? 1 : 0);
          creaturearray[CREATURE_GANGUNIT] =
              5 * (laws[LAW_POLICEBEHAVIOR] < 0 ? 1 : 0);
          creaturearray[CREATURE_JUDGE_LIBERAL] = 4 + 2 * laws[LAW_AMERINDIANS];
          creaturearray[CREATURE_JUDGE_CONSERVATIVE] =
              2 - 1 * laws[LAW_AMERINDIANS];
          creaturearray[CREATURE_GENETIC] =
              10 *
              (laws[LAW_AMERINDIANS] == -2 &&
                      laws[LAW_DEATHPENALTY] == -2 &&
                      laws[LAW_BIODIVERSITY] == -2
                  ? 1
                  : 0);
          creaturearray[CREATURE_GUARDDOG] =
              10 * (laws[LAW_AMERINDIANS] == -2 ? 1 : 0);
          creaturearray[CREATURE_COLLEGESTUDENT] =
              0 < 5 * (1 + laws[LAW_AMERINDIANS])
              ? 5 * (1 + laws[LAW_AMERINDIANS])
              : 0;
          creaturearray[CREATURE_GRADUATESTUDENT] =
              0 < 1 * (1 + laws[LAW_AMERINDIANS])
              ? 1 * (1 + laws[LAW_AMERINDIANS])
              : 0;
          creaturearray[CREATURE_TEACHER] =
              5 * (laws[LAW_AMERINDIANS] > -2 ? 1 : 0);
          creaturearray[CREATURE_BUM] =
              10 * (laws[LAW_AMERINDIANS] < 0 ? 1 : 0);
          creaturearray[CREATURE_BUM] =
              10 * (laws[LAW_AMERINDIANS] < 0 ? 1 : 0);
          creaturearray[CREATURE_GANGMEMBER] =
              5 * (laws[LAW_AMERINDIANS] < 1 ? 1 : 0);
          creaturearray[CREATURE_PROSTITUTE] =
              5 * (laws[LAW_AMERINDIANS] < 1 ? 1 : 0);
          creaturearray[CREATURE_HSDROPOUT] =
              5 * (laws[LAW_AMERINDIANS] < 1 ? 1 : 0);
          creaturearray[CREATURE_CRACKHEAD] =
              10 * (laws[LAW_AMERINDIANS] < 0 ? 1 : 0);
          creaturearray[CREATURE_PRIEST] =
              10 * (laws[LAW_RELIGION] < 0 ? 1 : 0);
          creaturearray[CREATURE_SOLDIER] =
              3 * (laws[LAW_AMERINDIANS] == -2 ? 1 : 0);
          creaturearray[CREATURE_JOURNALIST] = attitude[VIEW_AMERINDIANS] ~/ 10;
          creaturearray[CREATURE_DEATHSQUAD] =
              10 *
              (1 + (laws[LAW_AMERINDIANS] == -2 ? 1 : 0)) *
              (laws[LAW_DEATHPENALTY] == -2 && laws[LAW_POLICEBEHAVIOR] == -2
                  ? 1
                  : 0);
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_BUSINESS_CHURCH:
          creaturearray[CREATURE_PRIEST] = 20;
          creaturearray[CREATURE_NUN] = 40;
          creaturearray[CREATURE_HICK] = 40;
          creaturearray[CREATURE_BESTMAN] = 8;
          creaturearray[CREATURE_MAIDOFHONOR] = 8;
          creaturearray[CREATURE_BRIDE] = 8;
          creaturearray[CREATURE_GROOM] = 8;
          creaturearray[CREATURE_MAFIA_GOON] = 5;
          creaturearray[CREATURE_MAFIA_HITMAN] = 2;
          creaturearray[CREATURE_MAFIA_LADY] = 3;
          creaturearray[CREATURE_AGENCYASSASSIN] = 1;
          creaturearray[CREATURE_SECURITYGUARD] = 2;
          creaturearray[CREATURE_CORPORATE_MANAGER] = 2;
          creaturearray[CREATURE_WORKER_SERVANT] = 2;
          creaturearray[CREATURE_WORKER_JANITOR] = 5;
          creaturearray[CREATURE_WORKER_SECRETARY] = 2;
          creaturearray[CREATURE_TEENAGER] = 10;
          creaturearray[CREATURE_COP] = 2;
          creaturearray[CREATURE_FIREFIGHTER] = 2;
          creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 5;
          creaturearray[CREATURE_RADIOPERSONALITY] = 2;
          creaturearray[CREATURE_NEWSANCHOR] = 2;
          creaturearray[CREATURE_LAWYER] = 2;
          creaturearray[CREATURE_COLLEGESTUDENT] = 5;
          creaturearray[CREATURE_MUSICIAN] = 2;
          creaturearray[CREATURE_TEACHER] = 5;
          creaturearray[CREATURE_HSDROPOUT] = 5;
          creaturearray[CREATURE_BUM] = 5;
          creaturearray[CREATURE_BAKER] = 2;
          creaturearray[CREATURE_TELEMARKETER] = 2;
          creaturearray[CREATURE_CARSALESMAN] = 2;
          creaturearray[CREATURE_OFFICEWORKER] = 2;
          creaturearray[CREATURE_FOOTBALLCOACH] = 2;
          creaturearray[CREATURE_MAILMAN] = 2;
          creaturearray[CREATURE_RETIREE] = 5;
          creaturearray[CREATURE_AUTHOR] = 3;
          creaturearray[CREATURE_CAMERAMAN] = 2;
          creaturearray[CREATURE_CLERK] = 2;
          creaturearray[CREATURE_ACTOR] = 2;
          creaturearray[CREATURE_MARTIALARTIST] = 2;
          creaturearray[CREATURE_ATHLETE] = 2;
          creaturearray[CREATURE_TRUCKER] = 2;
          creaturearray[CREATURE_TAXIDRIVER] = 2;
          creaturearray[CREATURE_DOCTOR] = 2;
          creaturearray[CREATURE_NURSE] = 5;
          creaturearray[CREATURE_CCS_VIGILANTE] =
              2 * endGameState * (endGameState != ENDGAME_CCS_DEFEATED ? 1 : 0);
          creaturearray[CREATURE_SUPERHERO] =
              2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_RESIDENTIAL_MAFIA:
          creaturearray[CREATURE_MAFIA_GOON] = 100;
          creaturearray[CREATURE_MAFIA_HITMAN] = 30;
          creaturearray[CREATURE_MAFIA_LADY] = 40;
          creaturearray[CREATURE_MAFIA_YOYIMBO] = 15;
          creaturearray[CREATURE_AGENCYASSASSIN] = 5;
          creaturearray[CREATURE_BOUNCER] = 5;
          creaturearray[CREATURE_WORKER_JANITOR] = 3;
          creaturearray[CREATURE_WORKER_FACTORY_UNION] = 2 + laws[LAW_LABOR];
          creaturearray[CREATURE_TEENAGER] = 10;
          creaturearray[CREATURE_COP] = 4;
          creaturearray[CREATURE_JUDGE_LIBERAL] = 1;
          creaturearray[CREATURE_JUDGE_CONSERVATIVE] = 1;
          creaturearray[CREATURE_RADIOPERSONALITY] = 1;
          creaturearray[CREATURE_LAWYER] = 5;
          creaturearray[CREATURE_MUSICIAN] = 3;
          creaturearray[CREATURE_HSDROPOUT] = 7;
          creaturearray[CREATURE_GANGMEMBER] = 10;
          creaturearray[CREATURE_CRACKHEAD] = 3;
          creaturearray[CREATURE_PRIEST] = 3;
          creaturearray[CREATURE_BAKER] = 2;
          creaturearray[CREATURE_BARISTA] = 2;
          creaturearray[CREATURE_BARTENDER] = 2;
          creaturearray[CREATURE_CARSALESMAN] = 2;
          creaturearray[CREATURE_OFFICEWORKER] = 5;
          creaturearray[CREATURE_FOOTBALLCOACH] = 3;
          creaturearray[CREATURE_PROSTITUTE] = 5;
          creaturearray[CREATURE_MAILMAN] = 2;
          creaturearray[CREATURE_GARBAGEMAN] = 2;
          creaturearray[CREATURE_PLUMBER] = 2;
          creaturearray[CREATURE_CHEF] = 5;
          creaturearray[CREATURE_CONSTRUCTIONWORKER] = 4;
          creaturearray[CREATURE_AMATEURMAGICIAN] = 4;
          creaturearray[CREATURE_MERC] = 3;
          creaturearray[CREATURE_SOCIALITE] = 4;
          creaturearray[CREATURE_PAINTER] = 2;
          creaturearray[CREATURE_SCULPTOR] = 2;
          creaturearray[CREATURE_PHOTOGRAPHER] = 2;
          creaturearray[CREATURE_THIEF] = 7;
          creaturearray[CREATURE_MARTIALARTIST] = 3;
          creaturearray[CREATURE_ATHLETE] = 3;
          creaturearray[CREATURE_BIKER] = 2;
          creaturearray[CREATURE_TRUCKER] = 3;
          creaturearray[CREATURE_TAXIDRIVER] = 3;
          creaturearray[CREATURE_NUN] = 3;
          creaturearray[CREATURE_LOCKSMITH] = 3;
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_BUSINESS_TERRAVITAE:
          if (terraVitaeHealth > 0) {
            creaturearray[CREATURE_TERRAVITAE_STUDENT] = 25;
            creaturearray[CREATURE_TERRAVITAE_AGENT] = terraVitaeJuice ~/ 50;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] = 10 + terraVitaeHealth;
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 10;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = 2;
            creaturearray[CREATURE_WORKER_SECRETARY] = 5;
            creaturearray[CREATURE_GANGUNIT] =
                20 * (laws[LAW_POLICEBEHAVIOR] < 0 ? 1 : 0);
            creaturearray[CREATURE_AGENT] = 10;
            creaturearray[CREATURE_LAWYER] = 20;
            creaturearray[CREATURE_COLLEGESTUDENT] = 50;
            creaturearray[CREATURE_GRADUATESTUDENT] = 10;
            creaturearray[CREATURE_MATHEMATICIAN] = 5;
            creaturearray[CREATURE_TEACHER] = 10;
            creaturearray[CREATURE_HIPPIE] = 20;
            creaturearray[CREATURE_PROGRAMMER] = 5;
            creaturearray[CREATURE_JOURNALIST] = 15;
            creaturearray[CREATURE_YOGAINSTRUCTOR] = 20;
            creaturearray[CREATURE_MARTIALARTIST] = 10;
            creaturearray[CREATURE_ATHLETE] = 20;
            creaturearray[CREATURE_CHEERLEADER] = 10;
            creaturearray[CREATURE_CCS_VIGILANTE] =
                8 *
                endGameState *
                (endGameState != ENDGAME_CCS_DEFEATED ? 1 : 0);
            creaturearray[CREATURE_AMERINDIAN_CITIZEN] = 20;
            creaturearray[CREATURE_AMERINDIAN_POLICE] = 5;
            creaturearray[CREATURE_AMERINDIAN_SHAMAN] = 5;
            creaturearray[CREATURE_BRIDE] = 5;
            creaturearray[CREATURE_GROOM] = 5;
            creaturearray[CREATURE_MAFIA_HITMAN] = 5;
            creaturearray[CREATURE_MAFIA_LADY] = 5;
            creaturearray[CREATURE_MAFIA_YOYIMBO] = 3;
            creaturearray[CREATURE_AGENCYASSASSIN] = 3;
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) * 5;
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 5;
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          } else {
            creaturearray[CREATURE_AGENT] = 50;
            creaturearray[CREATURE_MERC] = 50;
            creaturearray[CREATURE_CCS_VIGILANTE] =
                20 *
                endGameState *
                (endGameState != ENDGAME_CCS_DEFEATED ? 1 : 0);
            creaturearray[CREATURE_GANGUNIT] =
                30 * (laws[LAW_POLICEBEHAVIOR] < 0 ? 1 : 0);
            creaturearray[CREATURE_COP] = 30;
            creaturearray[CREATURE_DEATHSQUAD] =
                30 *
                (laws[LAW_POLICEBEHAVIOR] == -2 && laws[LAW_DEATHPENALTY] == -2
                    ? 1
                    : 0);
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_RESIDENTIAL_TERRAVITAE:
          if (terraVitaeHealth > 0) {
            creaturearray[CREATURE_TERRAVITAE_STUDENT] = 10;
            creaturearray[CREATURE_TERRAVITAE_AGENT] = terraVitaeJuice ~/ 50;
            creaturearray[CREATURE_TERRAVITAE_SPOUSE] =
                10 + 2 * terraVitaeHealth;
            creaturearray[CREATURE_SCIENTIST_LABTECH] = 5;
            creaturearray[CREATURE_SCIENTIST_EMINENT] = 1;
            creaturearray[CREATURE_AGENT] = 10;
            creaturearray[CREATURE_LAWYER] = 10;
            creaturearray[CREATURE_COLLEGESTUDENT] = 20;
            creaturearray[CREATURE_GRADUATESTUDENT] = 10;
            creaturearray[CREATURE_MATHEMATICIAN] = 2;
            creaturearray[CREATURE_TEACHER] = 5;
            creaturearray[CREATURE_HIPPIE] = 20;
            creaturearray[CREATURE_JOURNALIST] = 10;
            creaturearray[CREATURE_YOGAINSTRUCTOR] = 10;
            creaturearray[CREATURE_MARTIALARTIST] = 10;
            creaturearray[CREATURE_ATHLETE] = 10;
            creaturearray[CREATURE_CHEERLEADER] = 10;
            creaturearray[CREATURE_CCS_VIGILANTE] =
                4 *
                endGameState *
                (endGameState != ENDGAME_CCS_DEFEATED ? 1 : 0);
            creaturearray[CREATURE_AMERINDIAN_CITIZEN] = 10;
            creaturearray[CREATURE_AMERINDIAN_SHAMAN] = 5;
            creaturearray[CREATURE_BRIDE] = 10;
            creaturearray[CREATURE_GROOM] = 10;
            creaturearray[CREATURE_MAFIA_HITMAN] = 5;
            creaturearray[CREATURE_MAFIA_LADY] = 5;
            creaturearray[CREATURE_MAFIA_YOYIMBO] = 5;
            creaturearray[CREATURE_AGENCYASSASSIN] = 3;
            creaturearray[CREATURE_SUPERHERO] +=
                (necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0)) * 5;
            if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                    .abs() >
                50) {
              creaturearray[CREATURE_SUPERCRIMINAL] += 5;
            }
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          } else {
            creaturearray[CREATURE_AGENT] = 50;
            creaturearray[CREATURE_MERC] = 50;
            creaturearray[CREATURE_CCS_VIGILANTE] =
                20 *
                endGameState *
                (endGameState != ENDGAME_CCS_DEFEATED ? 1 : 0);
            creaturearray[CREATURE_GANGUNIT] =
                30 * (laws[LAW_POLICEBEHAVIOR] < 0 ? 1 : 0);
            creaturearray[CREATURE_COP] = 30;
            creaturearray[CREATURE_DEATHSQUAD] =
                30 *
                (laws[LAW_POLICEBEHAVIOR] == -2 && laws[LAW_DEATHPENALTY] == -2
                    ? 1
                    : 0);
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
        case SITE_OUTDOOR_WILDERNESS:
          creaturearray[CREATURE_SCIENTIST_LABTECH] = terraVitaeHealth * 2;
          creaturearray[CREATURE_SCIENTIST_EMINENT] = terraVitaeJuice ~/ 100;
          creaturearray[CREATURE_TERRAVITAE_STUDENT] = terraVitaeHealth ~/ 2;
          creaturearray[CREATURE_TERRAVITAE_SPOUSE] = terraVitaeHealth ~/ 2;
          creaturearray[CREATURE_TERRAVITAE_AGENT] = terraVitaeJuice ~/ 100;
          creaturearray[CREATURE_CORPORATE_MANAGER] =
              0 < 2 * (1 - laws[LAW_CORPORATE])
              ? 2 * (1 - laws[LAW_CORPORATE])
              : 0;
          creaturearray[CREATURE_FIREFIGHTER] = 4;
          creaturearray[CREATURE_AGENT] = 2;
          creaturearray[CREATURE_MERC] = 2;
          creaturearray[CREATURE_CONSTRUCTIONWORKER] =
              0 < 4 * (1 - laws[LAW_CORPORATE])
              ? 4 * (1 - laws[LAW_CORPORATE])
              : 0;
          creaturearray[CREATURE_GENETIC] =
              (WILDERNESS_HEALTH_MAXIMUM - wildernessHealth) ~/ 4;
          creaturearray[CREATURE_COLLEGESTUDENT] =
              10 +
              (creaturearray[CREATURE_SCIENTIST_LABTECH] +
                  creaturearray[CREATURE_SCIENTIST_EMINENT]);
          creaturearray[CREATURE_GRADUATESTUDENT] =
              4 +
              (creaturearray[CREATURE_SCIENTIST_LABTECH] +
                  creaturearray[CREATURE_SCIENTIST_EMINENT]);
          creaturearray[CREATURE_TEACHER] =
              creaturearray[CREATURE_COLLEGESTUDENT] ~/ 3;
          creaturearray[CREATURE_SUPERHERO] +=
              necState + 2 * (laws[LAW_SUPERHUMANS].abs() == 2 ? 1 : 0);
          creaturearray[CREATURE_SUPERMINION] +=
              await getSupervillainMinionProbabilityByCity(
                locations[curSite].city,
              );
          if ((attitude[VIEW_SUPERHUMANS] - (50 + 20 * laws[LAW_SUPERHUMANS]))
                  .abs() >
              50) {
            creaturearray[CREATURE_SUPERCRIMINAL] += 1;
          }
          creaturearray[CREATURE_SUPERCRIMINAL] += necState;
          if (endGameState < ENDGAME_CCS_DEFEATED &&
              endGameState > ENDGAME_NONE) {
            creaturearray[CREATURE_CCS_VIGILANTE] += endGameState;
          }
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_LABORATORY_SUPERHERO:
          creaturearray[CREATURE_AGENT] = 5;
          creaturearray[CREATURE_SECRET_SERVICE] = 5;
          creaturearray[CREATURE_SUPERHERO] = 10;
          creaturearray[CREATURE_SUPERCRIMINAL] = 5;
          creaturearray[CREATURE_COP] = 15;
          creaturearray[CREATURE_SOLDIER] = 10;
          creaturearray[CREATURE_MILITARYOFFICER] = 3;
          creaturearray[CREATURE_POWERSOLDIER] = 2;
          creaturearray[CREATURE_JOURNALIST] = 5;
          creaturearray[CREATURE_CRITIC_ART] = 4;
          creaturearray[CREATURE_AUTHOR] = 4;
          creaturearray[CREATURE_ATHLETE] = 5;
          creaturearray[CREATURE_ATHLETE] = 3;
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_EVIL_SUPERVILLAIN:
          creaturearray[CREATURE_SUPERMINION] = 100;
          creaturearray[CREATURE_AGENT] = 25;
          creaturearray[CREATURE_AGENCYASSASSIN] = 20;
          creaturearray[CREATURE_MERC] = 40;
          creaturearray[CREATURE_POWERSOLDIER] = 20;
          creaturearray[CREATURE_SUPERCRIMINAL] = 20;
          if (presParty == CONSERVATIVE_PARTY) {
            creaturearray[CREATURE_SECRET_SERVICE] = 20;
          }
          adjustCreatureArrayBySupervillain(
            creaturearray,
            await uniqueCreatures.getSupervillainType(
              await uniqueCreatures.getSupervillainIndex(curSite, true),
            ),
          );
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_MEDIA_MOVIES:
          if (sec != 0) {
            creaturearray[CREATURE_SECURITYGUARD] = 200;
          } else {
            creaturearray[CREATURE_SECURITYGUARD] = 25;
          }
          if (sec != 0) {
            creaturearray[CREATURE_GUARDDOG] = 3;
          } else {
            creaturearray[CREATURE_GUARDDOG] = 25;
          }
          creaturearray[CREATURE_ACTOR] = 20;
          creaturearray[CREATURE_AUTHOR] = 10;
          creaturearray[CREATURE_HAIRSTYLIST] = 10;
          creaturearray[CREATURE_MUSICIAN] = 10;
          creaturearray[CREATURE_PHOTOGRAPHER] = 10;
          creaturearray[CREATURE_CLERK] = 10;
          creaturearray[CREATURE_AMATEURMAGICIAN] = 5;
          creaturearray[CREATURE_ATHLETE] = 5;
          creaturearray[CREATURE_CHEERLEADER] = 10;
          creaturearray[CREATURE_DANCER] = 5;
          creaturearray[CREATURE_ENGINEER] = 5;
          creaturearray[CREATURE_MARTIALARTIST] = 5;
          creaturearray[CREATURE_PAINTER] = 5;
          creaturearray[CREATURE_WORKER_JANITOR] = 5;
          creaturearray[CREATURE_TERRAVITAE_SPOUSE] += terraVitaeHealth;
          for (int n = 0; n < rng.draw(6) + 1; n++) {
            await makeCreature(
              encounters[encslot],
              getrandomcreaturetype(creaturearray),
            );
            encslot++;
          }
        case SITE_RESIDENTIAL_SHELTER:
        default:
          {
            creaturearray[CREATURE_WORKER_JANITOR] += 5;
            creaturearray[CREATURE_TEENAGER] += 20;
            creaturearray[CREATURE_MUSICIAN] += 3;
            creaturearray[CREATURE_MATHEMATICIAN] += 1;
            creaturearray[CREATURE_BUM] += 200;
            if (laws[LAW_NUCLEARPOWER] == -2 && laws[LAW_POLLUTION] != 2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2) {
              creaturearray[CREATURE_MUTANT] += 2;
            }
            if (laws[LAW_POLLUTION] == -2 && laws[LAW_NUCLEARPOWER] == -2) {
              creaturearray[CREATURE_MUTANT] += 50;
            }
            creaturearray[CREATURE_GANGMEMBER] += 5;
            creaturearray[CREATURE_CRACKHEAD] += 50;
            creaturearray[CREATURE_PROSTITUTE] += 10;
            creaturearray[CREATURE_AMATEURMAGICIAN] += 1;
            creaturearray[CREATURE_HIPPIE] += 1;
            creaturearray[CREATURE_NURSE] += 5;
            creaturearray[CREATURE_BIKER] += 1;
            creaturearray[CREATURE_PAINTER] += 1;
            creaturearray[CREATURE_SCULPTOR] += 1;
            creaturearray[CREATURE_DANCER] += 1;
            creaturearray[CREATURE_PHOTOGRAPHER] += 1;
            creaturearray[CREATURE_THIEF] += 5;
            creaturearray[CREATURE_ACTOR] += 1;
            for (int n = 0; n < rng.draw(6) + 1; n++) {
              await makeCreature(
                encounters[encslot],
                getrandomcreaturetype(creaturearray),
              );
              encslot++;
            }
            break;
          }
      }
    }
  }

  int? revolutionarySiegeUnit(int site) {
    final army = getArmyForLocation(site);
    if (army < 0 || army >= revolutionaryArmies.length) return null;
    // The original loop overwrote each slot with the last eligible unit.
    final units = revolutionaryArmies[army].creatures;
    final unit = units.lastIndexWhere((enabled) => enabled != 0);
    return unit < 0 ? null : unit;
  }

  Future<int> addsiegeencounter(int type) async {
    int num = 0;
    int freeslots = 0;
    for (int e = 0; e < ENCMAX; e++) {
      if (!encounters[e].exists) {
        freeslots++;
      }
    }
    switch (type) {
      case SIEGEFLAG_UNIT:
      case SIEGEFLAG_UNIT_DAMAGED:
        {
          if (freeslots < 6) {
            return 0;
          }
          num = rng.draw(3) + 4;
          for (int e = 0; e < ENCMAX; e++) {
            if (encounters[e].exists) {
              continue;
            }
            if (locations[curSite].siege.siege != 0) {
              switch (locations[curSite].siege.siegetype) {
                case SIEGE_POLICE:
                  if (locations[curSite].siege.escalationstate == 0) {
                    await makeCreature(encounters[e], CREATURE_SWAT);
                  } else {
                    if (locations[curSite].siege.escalationstate < 3) {
                      await makeCreature(encounters[e], CREATURE_SOLDIER);
                    } else {
                      await makeCreature(encounters[e], CREATURE_SEAL);
                    }
                  }
                  ensureIsArmed(encounters[e]);
                case SIEGE_CIA:
                  await makeCreature(encounters[e], CREATURE_AGENT);
                  ensureIsArmed(encounters[e]);
                case SIEGE_HICKS:
                  await makeCreature(encounters[e], CREATURE_HICK);
                  ensureIsArmed(encounters[e]);
                case SIEGE_CORPORATE:
                  await makeCreature(encounters[e], CREATURE_MERC);
                  ensureIsArmed(encounters[e]);
                case SIEGE_CCS:
                  if (rng.draw(12) == 0) {
                    await makeCreature(
                      encounters[e],
                      CREATURE_CCS_ARCHCONSERVATIVE,
                    );
                  } else if (rng.draw(11) == 0) {
                    await makeCreature(encounters[e], CREATURE_CCS_MOLOTOV);
                  } else if (rng.draw(10) == 0) {
                    await makeCreature(encounters[e], CREATURE_CCS_SNIPER);
                  } else {
                    await makeCreature(encounters[e], CREATURE_CCS_VIGILANTE);
                  }
                  ensureIsArmed(encounters[e]);
                case SIEGE_FIREMEN:
                  await makeCreature(encounters[e], CREATURE_FIREFIGHTER);
                  ensureIsArmed(encounters[e]);
                case SIEGE_ICA:
                  await makeCreature(encounters[e], CREATURE_AGENCYASSASSIN);
                  ensureIsArmed(encounters[e]);
                case SIEGE_CHURCH:
                  if (rng.draw(10) == 0) {
                    await makeCreature(encounters[e], CREATURE_BRIDE);
                  } else if (rng.draw(9) == 0) {
                    await makeCreature(encounters[e], CREATURE_GROOM);
                  } else if (rng.draw(8) == 0) {
                    await makeCreature(encounters[e], CREATURE_BESTMAN);
                  } else if (rng.draw(7) == 0) {
                    await makeCreature(encounters[e], CREATURE_MAIDOFHONOR);
                  } else if (rng.draw(6) == 0) {
                    await makeCreature(encounters[e], CREATURE_PRIEST);
                  } else if (rng.draw(5) == 0) {
                    await makeCreature(encounters[e], CREATURE_NUN);
                  } else {
                    await makeCreature(encounters[e], CREATURE_HICK);
                  }
                  ensureIsArmed(encounters[e]);
                case SIEGE_MAFIA:
                  if (rng.draw(4) != 0) {
                    await makeCreature(encounters[e], CREATURE_MAFIA_GOON);
                  } else if (rng.draw(3) == 0) {
                    await makeCreature(encounters[e], CREATURE_MAFIA_HITMAN);
                  } else if (rng.draw(3) == 0) {
                    await makeCreature(encounters[e], CREATURE_MAFIA_LADY);
                  } else if (rng.draw(2) != 0) {
                    await makeCreature(encounters[e], CREATURE_MAFIA_YOYIMBO);
                  } else {
                    await makeCreature(encounters[e], CREATURE_MAFIA_DON);
                  }
                  ensureIsArmed(encounters[e]);
                case SIEGE_GANGS:
                  await makeCreature(encounters[e], CREATURE_GANGMEMBER);
                case SIEGE_SUPERCRIMINALS:
                  await makeCreature(encounters[e], CREATURE_SUPERCRIMINAL);
                case SIEGE_SUPERHEROES:
                  await makeCreature(encounters[e], CREATURE_SUPERHERO);
                  ensureIsArmed(encounters[e]);
                case SIEGE_SUPERVILLAIN:
                  await makeCreature(encounters[e], CREATURE_SUPERMINION);
                  ensureIsArmed(encounters[e]);
                case SIEGE_TERRAVITAE:
                  if (rng.draw(4) == 0) {
                    await makeCreature(
                      encounters[e],
                      CREATURE_TERRAVITAE_SPOUSE,
                    );
                  } else if (rng.draw(1000) < terraVitaeJuice) {
                    await makeCreature(
                      encounters[e],
                      CREATURE_TERRAVITAE_AGENT,
                    );
                  } else {
                    await makeCreature(
                      encounters[e],
                      CREATURE_TERRAVITAE_STUDENT,
                    );
                  }
                  ensureIsArmed(encounters[e]);
                case SIEGE_MURDERERS:
                  await makeCreature(encounters[e], CREATURE_MURDERER);
                case SIEGE_SPORTSTEAMS:
                  if (rng.draw(8) == 0) {
                    await makeCreature(encounters[e], CREATURE_FOOTBALLCOACH);
                  } else if (rng.draw(2) != 0) {
                    await makeCreature(encounters[e], CREATURE_ATHLETE);
                  } else {
                    await makeCreature(encounters[e], CREATURE_CHEERLEADER);
                  }
                case SIEGE_REVOLUTIONARYARMY:
                  final unit = revolutionarySiegeUnit(curSite);
                  if (unit == null) return 0;
                  await makeCreature(encounters[e], unit);
                default:
                  addText("Siege type ");
                  addText(locations[curSite].siege.siegetype);
                  addText(" missing!\n");
                  await readKey();
                  endGame(1);
              }
            } else {
              switch (siteType) {
                case SITE_GOVERNMENT_ARMYBASE:
                  if (e == 0 && rng.draw(2) == 0) {
                    await makeCreature(encounters[e], CREATURE_TANK);
                  } else if (rng.draw(2) == 0 &&
                      (laws[LAW_NUCLEARPOWER] == -2 ||
                          laws[LAW_SUPERHUMANS].abs() == 2)) {
                    await makeCreature(encounters[e], CREATURE_POWERSOLDIER);
                  } else {
                    await makeCreature(encounters[e], CREATURE_SOLDIER);
                  }
                case SITE_GOVERNMENT_INTELLIGENCEHQ:
                  await makeCreature(encounters[e], CREATURE_AGENT);
                case SITE_CORPORATE_HEADQUARTERS:
                case SITE_CORPORATE_HOUSE:
                  await makeCreature(encounters[e], CREATURE_MERC);
                case SITE_MEDIA_AMRADIO:
                case SITE_MEDIA_CABLENEWS:
                  await makeCreature(encounters[e], CREATURE_HICK);
                case SITE_GOVERNMENT_POLICESTATION:
                  if (laws[LAW_DEATHPENALTY] == -2 &&
                      laws[LAW_POLICEBEHAVIOR] == -2) {
                    await makeCreature(encounters[e], CREATURE_DEATHSQUAD);
                  } else {
                    await makeCreature(encounters[e], CREATURE_SWAT);
                  }
                case SITE_BUSINESS_CRACKHOUSE:
                  await makeCreature(encounters[e], CREATURE_GANGMEMBER);
                  encounters[e].align = ALIGN_CONSERVATIVE;
                case SITE_BUSINESS_CHURCH:
                  if (rng.draw(20) == 0) {
                    await makeCreature(encounters[e], CREATURE_BRIDE);
                  } else if (rng.draw(19) == 0) {
                    await makeCreature(encounters[e], CREATURE_GROOM);
                  } else if (rng.draw(18) == 0) {
                    await makeCreature(encounters[e], CREATURE_BESTMAN);
                  } else if (rng.draw(17) == 0) {
                    await makeCreature(encounters[e], CREATURE_MAIDOFHONOR);
                  } else if (rng.draw(8) == 0) {
                    await makeCreature(encounters[e], CREATURE_PRIEST);
                  } else if (rng.draw(7) == 0) {
                    await makeCreature(encounters[e], CREATURE_NUN);
                  } else {
                    await makeCreature(encounters[e], CREATURE_HICK);
                  }
                case SITE_OUTDOOR_PLAZA:
                  if (laws[LAW_SUPERHUMANS].abs() == 2) {
                    await makeCreature(encounters[e], CREATURE_SUPERHERO);
                  } else if (laws[LAW_DEATHPENALTY] == -2 &&
                      laws[LAW_POLICEBEHAVIOR] == -2) {
                    await makeCreature(encounters[e], CREATURE_DEATHSQUAD);
                  } else {
                    await makeCreature(encounters[e], CREATURE_SWAT);
                  }
                case SITE_RESIDENTIAL_MAFIA:
                  await makeCreature(encounters[e], CREATURE_MAFIA_HITMAN);
                case SITE_BUSINESS_TERRAVITAE:
                case SITE_RESIDENTIAL_TERRAVITAE:
                  if (rng.draw(4) == 0) {
                    await makeCreature(
                      encounters[e],
                      CREATURE_TERRAVITAE_SPOUSE,
                    );
                  } else if (rng.draw(1000) < terraVitaeJuice) {
                    await makeCreature(
                      encounters[e],
                      CREATURE_TERRAVITAE_AGENT,
                    );
                  } else {
                    await makeCreature(
                      encounters[e],
                      CREATURE_TERRAVITAE_STUDENT,
                    );
                  }
                case SITE_OUTDOOR_WILDERNESS:
                  await makeCreature(encounters[e], CREATURE_MERC);
                  continue fallThrough2To11;
                fallThrough2To11:
                case SITE_EVIL_SUPERVILLAIN:
                  await makeCreature(encounters[e], CREATURE_SUPERMINION);
                  continue fallThrough2To12;
                fallThrough2To12:
                default:
                  if (locations[curSite].renting == RENTING_CCS) {
                    if (rng.draw(11) == 0) {
                      await makeCreature(encounters[e], CREATURE_CCS_MOLOTOV);
                    } else if (rng.draw(10) == 0) {
                      await makeCreature(encounters[e], CREATURE_CCS_SNIPER);
                    } else {
                      await makeCreature(encounters[e], CREATURE_CCS_VIGILANTE);
                    }
                  } else if (laws[LAW_DEATHPENALTY] == -2 &&
                      laws[LAW_POLICEBEHAVIOR] == -2) {
                    await makeCreature(encounters[e], CREATURE_DEATHSQUAD);
                  } else {
                    await makeCreature(encounters[e], CREATURE_SWAT);
                  }
              }
            }
            if (type == SIEGEFLAG_UNIT_DAMAGED) {
              encounters[e].blood = (rng.draw(75) + 1).toSigned(16);
            }
            encounters[e].exists = true;
            num--;
            if (num == 0) {
              break;
            }
          }
          break;
        }
      case SIEGEFLAG_HEAVYUNIT:
        {
          if (freeslots < 1) {
            return 0;
          }
          num = 1;
          for (int e = 0; e < ENCMAX; e++) {
            if (encounters[e].exists) {
              continue;
            }
            await makeCreature(encounters[e], CREATURE_TANK);
            num--;
            if (num == 0) {
              break;
            }
          }
          break;
        }
    }
    return 1;
  }

  int getrandomcreaturetype(List<int> cr) {
    int sum = 0;
    for (int c = 0; c < CREATURENUM; c++) {
      sum += cr[c];
    }
    if (sum > 0) {
      int roll = rng.draw(sum);
      int sel = 0;
      while (roll >= 0) {
        roll -= cr[sel];
        sel++;
      }
      return sel - 1;
    } else {
      return -1;
    }
  }
}
