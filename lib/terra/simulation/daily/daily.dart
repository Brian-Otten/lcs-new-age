// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension DayRules on TerraSimulation {
  bool inCustody(Creature person) =>
      person.location >= 0 &&
      person.location < locations.length &&
      person.flag & CREATUREFLAG_SLEEPER == 0 &&
      locations[person.location].partOfJusticeSystem();

  void disperseMember(Creature person) {
    person.activity.type = ACTIVITY_NONE;
    if (inCustody(person)) {
      person.hiding = 0;
      return;
    }
    if (person.flag & CREATUREFLAG_SLEEPER == 0) {
      final anchor = person.location >= 0 ? person.location : person.base;
      person.base = findHomelessShelter(anchor);
    }
    person.location = -1;
    person.hiding = -1;
  }

  bool canUseTravelCar(Squad team, int carId) =>
      carId != -1 &&
      idGetcar(carId) >= 0 &&
      team.squad.any(
        (member) =>
            member != null && member.prefCarid == carId && member.canWalk(),
      );

  Future<void> advanceDay(Value<int> clearformess, int canseethings) async {
    int p = 0;
    showCarPrefs = 0;
    int w = 0;
    if (disbanding == 0 && autosave) {
      await saveGame("saveTV3.0.dat");
    }
    ledger.resetDailyAmounts();
    // CLEAR CAR STATES
    final caridused = <int>[];
    for (p = 0; p < pool.length; p++) {
      pool[p].carId = -1;
      pool[p].isDriver = 0;
      if (pool[p].hiding != 0 && inCustody(pool[p])) pool[p].hiding = 0;
    }
    // Move squadless Liberals to their bases if not under siege
    if (disbanding == 0) {
      for (p = 0; p < pool.length; p++) {
        final person = pool[p];
        if (person.location < 0 &&
            person.alive &&
            person.align == ALIGN_LIBERAL &&
            person.flag & CREATUREFLAG_SLEEPER == 0 &&
            person.hiding == 0 &&
            person.dating == 0 &&
            person.clinic == 0 &&
            person.secretMission == 0) {
          person.location = person.base >= 0 && person.base < locations.length
              ? person.base
              : findHomelessShelter(-1);
        }
        if (person.location < 0 ||
            !pool[p].alive ||
            !pool[p].isActiveLiberal() ||
            pool[p].squadId != -1) {
          continue;
        }
        // Prevent moving people to a sieged location,
        // but don't evacuate people already under siege. - wisq
        if (person.base < 0 ||
            person.base >= locations.length ||
            (person.location != person.base &&
                locations[person.base].siege.siege != 0)) {
          pool[p].base = findHomelessShelterFor(pool[p]);
        }
        pool[p].location = pool[p].base;
      }
    }
    // ADVANCE SQUADS
    final Squad? oactivesquad = activeSquad;
    if (disbanding == 0) {
      for (int sq = 0; sq < squads.length; sq++) {
        if (squads[sq].activity.type == ACTIVITY_VISIT) {
          final destination = squads[sq].activity.arg;
          if (squads[sq].squad[0] == null ||
              destination < 0 ||
              destination >= locations.length) {
            squads[sq].activity.type = ACTIVITY_NONE;
            continue;
          }
          // TURN AWAY SQUADS FROM RECENTLY CLOSED OR SIEGED SITES
          if (locations[squads[sq].activity.arg].closed != 0 ||
              locations[squads[sq].activity.arg].siege.siege != 0) {
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(squads[sq].name, gameLog);
            addText(" decided ", gameLog);
            addText(
              locations[squads[sq].activity.arg].getName(0, false),
              gameLog,
            );
            addText(" was too hot to risk.", gameLog);
            gameLog.nextMessage();
            await getKey();
            // ON TO THE NEXT SQUAD
            squads[sq].activity.type = ACTIVITY_NONE;
            continue;
          }
          // CAR UP AS NECESSARY
          final wantcar = <int>[];
          for (p = 0; p < 6; p++) {
            if (squads[sq].squad[p] != null) {
              final wid = squads[sq].squad[p]!.prefCarid;
              if (!canUseTravelCar(squads[sq], wid)) {
                continue;
              }
              for (w = 0; w < wantcar.length; w++) {
                if (wantcar[w] == wid) {
                  break;
                }
              }
              if (w == wantcar.length) {
                wantcar.add(wid);
              }
            }
          }
          // CULL UNAVAILABLE CARS
          if (wantcar.isNotEmpty) {
            for (int c = wantcar.length - 1; c >= 0; c--) {
              for (int c2 = 0; c2 < caridused.length; c2++) {
                if (wantcar[c] == caridused[c2]) {
                  final v = idGetcar(caridused[c2]);
                  if (v != -1) {
                    if (clearformess.value != 0) {
                      erase();
                    } else {
                      makeDelimiter(8, 0);
                    }
                    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                    move(8, 1);
                    addText(squads[sq].name, gameLog);
                    addText(" couldn't use the ", gameLog);
                    addText(vehicles[v].fullname(false), gameLog);
                    addText(".", gameLog);
                    gameLog.nextMessage();
                    await getKey();
                  }
                  wantcar.removeAt(c);
                  break;
                }
              }
            }
          }
          // IF NEED CAR AND DON'T HAVE ONE...
          // NOTE: SQUADS DON'T TAKE FREE CARS
          if (locations[squads[sq].activity.arg].needcar != 0 &&
              wantcar.isEmpty) {
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(squads[sq].name, gameLog);
            addText(" didn't have a car to get to ", gameLog);
            addText(
              locations[squads[sq].activity.arg].getName(0, false),
              gameLog,
            );
            addText(".", gameLog);
            gameLog.nextMessage();
            await getKey();
            // ON TO THE NEXT SQUAD
            squads[sq].activity.type = ACTIVITY_NONE;
            continue;
          }
          // GO PLACES
          // Identify the "travel location" -- top level in multi-city play,
          // a particular district in one-city play
          int travelLocation = -1;
          for (int i = 0; i < locations.length; i++) {
            if (locations[i].type == SITE_TRAVEL) {
              travelLocation = i;
              break;
            }
          }
          // Verify travellers can afford the cost, and charge them
          bool canDepart = true;
          if (locations[squads[sq].activity.arg].parent == travelLocation) {
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            move(8, 1);
            int price = 0;
            for (price = 0; price < 6; price++) {
              if (squads[sq].squad[price] == null) {
                break;
              }
            }
            price *= 100;
            if (ledger.getFunds() < price) {
              addText(
                formatText("%s couldn't afford tickets to go to %s.", [
                  squads[sq].name,
                  locations[squads[sq].activity.arg].getName(0, false),
                ]),
                gameLog,
              );
              canDepart = false;
            } else {
              ledger.subtractFunds(price, EXPENSE_TRAVEL);
              addText(
                formatText("%s spent \$%d on tickets to go to %s.", [
                  squads[sq].name,
                  price,
                  locations[squads[sq].activity.arg].getName(0, false),
                ]),
                gameLog,
              );
            }
            await getKey();
          }
          if (!canDepart) {
            squads[sq].activity.type = ACTIVITY_NONE;
            continue;
          }
          // MAKE SURE MEMBERS DON'T ACT IF SQUAD DOES
          if (squads[sq].activity.type != ACTIVITY_NONE) {
            for (int p = 0; p < 6; p++) {
              if (squads[sq].squad[p] != null) {
                if (squads[sq].squad[p]!.activity.type != ACTIVITY_NONE &&
                    squads[sq].squad[p]!.activity.type != ACTIVITY_VISIT) {
                  if (clearformess.value != 0) {
                    erase();
                  } else {
                    makeDelimiter(8, 0);
                  }
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(8, 1);
                  addText(squads[sq].squad[p]!.name, gameLog);
                  addText(" acted with ", gameLog);
                  addText(squads[sq].name, gameLog);
                  addText(" instead of ", gameLog);
                  addText(getActivity(squads[sq].squad[p]!.activity), gameLog);
                  addText(".", gameLog);
                  gameLog.newline();
                  await getKey();
                }
                squads[sq].squad[p]!.activity.type = ACTIVITY_VISIT;
                squads[sq].squad[p]!.activity.arg = squads[sq].activity.arg;
              }
            }
          }
          // ASSIGN AVAILABLE CARS
          if (wantcar.isNotEmpty) {
            final driver = <int>[];
            final passenger = <int>[];
            for (w = 0; w < wantcar.length; w++) {
              driver.clear();
              passenger.clear();
              caridused.add(wantcar[w]);
              // FILL CAR WITH DESIGNATED DRIVERS AND PASSENGERS
              for (p = 0; p < 6; p++) {
                if (squads[sq].squad[p] != null) {
                  if (squads[sq].squad[p]!.prefCarid == wantcar[w]) {
                    squads[sq].squad[p]!.carId = wantcar[w];
                    squads[sq].squad[p]!.isDriver =
                        squads[sq].squad[p]!.prefIsDriver != 0 &&
                            squads[sq].squad[p]!.canWalk()
                        ? 1
                        : 0;
                    if (squads[sq].squad[p]!.isDriver != 0) {
                      driver.add(p);
                    } else {
                      passenger.add(p);
                    }
                  }
                }
              }
              // NO DRIVER?
              if (driver.isEmpty) {
                // MAKE BEST DRIVING PASSENGER INTO A DRIVER
                if (passenger.isNotEmpty) {
                  int max = 0;
                  for (p = 0; p < passenger.length; p++) {
                    final v = idGetcar(squads[sq].squad[passenger[p]]!.carId);
                    if (v >= 0) {
                      if (driveSkill(
                                squads[sq].squad[passenger[p]]!,
                                vehicles[v],
                              ) >
                              max &&
                          squads[sq].squad[passenger[p]]!.canWalk()) {
                        max = driveSkill(
                          squads[sq].squad[passenger[p]]!,
                          vehicles[v],
                        );
                      }
                    }
                  }
                  final goodp = <int>[];
                  for (p = 0; p < passenger.length; p++) {
                    final v = idGetcar(squads[sq].squad[passenger[p]]!.carId);
                    if (v >= 0) {
                      if (driveSkill(
                                squads[sq].squad[passenger[p]]!,
                                vehicles[v],
                              ) ==
                              max &&
                          squads[sq].squad[passenger[p]]!.canWalk()) {
                        goodp.add(passenger[p]);
                      }
                    }
                  }
                  if (goodp.isNotEmpty) {
                    final p = rng.pick(goodp);
                    squads[sq].squad[p]!.isDriver = 1;
                  }
                }
              } else if (driver.length > 1) {
                // TOSS ALL BUT THE BEST
                int max = 0;
                for (p = 0; p < driver.length; p++) {
                  final v = idGetcar(squads[sq].squad[driver[p]]!.carId);
                  if (v >= 0) {
                    if (driveSkill(squads[sq].squad[driver[p]]!, vehicles[v]) >
                        max) {
                      max = driveSkill(
                        squads[sq].squad[driver[p]]!,
                        vehicles[v],
                      );
                    }
                  }
                }
                final goodp = <int>[];
                for (p = 0; p < driver.length; p++) {
                  final v = idGetcar(squads[sq].squad[driver[p]]!.carId);
                  if (v >= 0) {
                    if (driveSkill(squads[sq].squad[driver[p]]!, vehicles[v]) ==
                        max) {
                      goodp.add(p);
                    }
                  }
                }
                if (goodp.isNotEmpty) {
                  final p = rng.pick(goodp);
                  for (int p2 = 0; p2 < driver.length; p2++) {
                    if (p2 == p) {
                      continue;
                    }
                    squads[sq].squad[driver[p2]]!.isDriver = 0;
                  }
                }
              }
            }
            // PUT PEOPLE WITHOUT CARS INTO RANDOM CARS
            // THESE PEOPLE WILL NOT DRIVE
            for (int p = 0; p < 6; p++) {
              if (squads[sq].squad[p] != null) {
                if (squads[sq].squad[p]!.carId == -1) {
                  squads[sq].squad[p]!.carId = rng.pick(wantcar);
                  squads[sq].squad[p]!.isDriver = 0;
                }
              }
            }
          }
          // Give drivers experience if they actually travel
          if (squads[sq].activity.arg != squads[sq].squad[0]!.base) {
            for (int i = 0; i < 6; i++) {
              if (squads[sq].squad[i] != null &&
                  squads[sq].squad[i]!.carId != -1 &&
                  squads[sq].squad[i]!.isDriver != 0) {
                switch (fieldSkillRate) {
                  case FIELDSKILLRATE_FAST:
                    squads[sq].squad[i]!.train(SKILL_DRIVING, 10, 99);
                  case FIELDSKILLRATE_CLASSIC:
                    squads[sq].squad[i]!.train(SKILL_DRIVING, 5, 99);
                  case FIELDSKILLRATE_HARD:
                    squads[sq].squad[i]!.train(
                      SKILL_DRIVING,
                      0 < 5 - squads[sq].squad[i]!.getSkill(SKILL_DRIVING)
                          ? 5 - squads[sq].squad[i]!.getSkill(SKILL_DRIVING)
                          : 0,
                      99,
                    );
                }
              }
            }
          }
          {
            switch (locations[squads[sq].activity.arg].type) {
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
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                move(8, 1);
                addText(squads[sq].name, gameLog);
                addText(" arrives in ", gameLog);
                addText(
                  locations[squads[sq].activity.arg].getName(0, false),
                  gameLog,
                );
                addText(".", gameLog);
                gameLog.nextMessage();
                await getKey();
                {
                  final l = findHomelessShelter(squads[sq].activity.arg);
                  // Base at new city's homeless shelter
                  baseSquad(squads[sq], l);
                  locateSquad(squads[sq], l);
                }
                clearformess.value = 1;
              case SITE_BUSINESS_DEPTSTORE:
              case SITE_BUSINESS_HALLOWEEN:
              case SITE_BUSINESS_PAWNSHOP:
              case SITE_BUSINESS_CARDEALERSHIP:
              case SITE_BUSINESS_ARMSDEALER:
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText(squads[sq].name, gameLog);
                addText(" has arrived at ", gameLog);
                addText(
                  locations[squads[sq].activity.arg].getName(0, false),
                  gameLog,
                );
                addText(".", gameLog);
                gameLog.nextMessage();
                await getKey();
                activeSquad = squads[sq];
                showCarPrefs = -1;
                switch (locations[squads[sq].activity.arg].type) {
                  case SITE_BUSINESS_DEPTSTORE:
                    await deptStore(squads[sq].activity.arg);
                  case SITE_BUSINESS_HALLOWEEN:
                    await halloweenStore(squads[sq].activity.arg);
                  case SITE_BUSINESS_PAWNSHOP:
                    await pawnShop(squads[sq].activity.arg);
                  case SITE_BUSINESS_CARDEALERSHIP:
                    await dealership(squads[sq].activity.arg);
                  case SITE_BUSINESS_ARMSDEALER:
                    await armsDealer(squads[sq].activity.arg);
                }
                showCarPrefs = 0;
                if (activeSquad!.squad[0] != null) {
                  locateSquad(activeSquad, activeSquad!.squad[0]!.base);
                }
                clearformess.value = 1;
              case SITE_HOSPITAL_UNIVERSITY:
              case SITE_HOSPITAL_CLINIC:
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText(squads[sq].name, gameLog);
                addText(" has arrived at ", gameLog);
                addText(
                  locations[squads[sq].activity.arg].getName(0, false),
                  gameLog,
                );
                addText(".", gameLog);
                gameLog.nextMessage();
                await getKey();
                activeSquad = squads[sq];
                await hospital(squads[sq].activity.arg);
                if (activeSquad!.squad[0] != null) {
                  locateSquad(activeSquad, activeSquad!.squad[0]!.base);
                }
                clearformess.value = 1;
              default:
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                if (squads[sq].squad[0]!.base == squads[sq].activity.arg) {
                  addText(squads[sq].name, gameLog);
                  addText(" looks around ", gameLog);
                  addText(
                    locations[squads[sq].activity.arg].getName(0, false),
                    gameLog,
                  );
                  addText(".", gameLog);
                  gameLog.nextMessage();
                } else {
                  addText(squads[sq].name, gameLog);
                  addText(" has arrived at ", gameLog);
                  addText(
                    locations[squads[sq].activity.arg].getName(0, false),
                    gameLog,
                  );
                  addText(".", gameLog);
                  gameLog.nextMessage();
                }
                await getKey();
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                int c = Key.t;
                if (locations[squads[sq].activity.arg].lcsRenting() &&
                    locations[squads[sq].activity.arg].type ==
                        SITE_INDUSTRY_WAREHOUSE) {
                  c = Key.s;
                } else if (locations[squads[sq].activity.arg].lcsRenting() &&
                    squads[sq].squad[0]!.base != squads[sq].activity.arg) {
                  setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                  move(8, 1);
                  const prompt =
                      "Why is the squad here?   (S)afe House, to cause (T)rouble, or (B)oth?";
                  addText(prompt);
                  do {
                    for (final (label, key) in const [
                      ("(S)afe House", Key.s),
                      ("(T)rouble", Key.t),
                      ("(B)oth", Key.b),
                    ]) {
                      markChoice(
                        8,
                        1 + prompt.indexOf(label),
                        label.length,
                        key,
                      );
                    }
                    c = await getKey();
                  } while (c != Key.s && c != Key.b && c != Key.t);
                }
                if (c == Key.s || c == Key.b) {
                  baseSquad(squads[sq], squads[sq].activity.arg);
                }
                if (c == Key.t || c == Key.b) {
                  activeSquad = squads[sq];
                  final ns = NewsStory();
                  ns.type = NEWSSTORY_SQUAD_SITE;
                  ns.positive = 1;
                  ns.loc = squads[sq].activity.arg;
                  ns.godeeplong = 0;
                  newsStories.add(ns);
                  await enterSite(squads[sq].activity.arg);
                }
                if (squads[sq].squad[0] != null) {
                  locateSquad(squads[sq], squads[sq].squad[0]!.base);
                }
                clearformess.value = 1;
            }
          }
          squads[sq].activity.type = ACTIVITY_NONE;
        }
      }
    }
    activeSquad = oactivesquad;
    // HOSTAGES
    if (disbanding == 0) {
      for (p = pool.length - 1; p >= 0; p--) {
        if (!pool[p].alive) {
          continue;
        }
        if (pool[p].align != 1) {
          await tendHostage(pool[p], clearformess);
        }
      }
    }
    // ACTIVITIES FOR INDIVIDUALS
    if (disbanding == 0) {
      for (p = 0; p < pool.length; p++) {
        pool[p].income = 0;
        if (!pool[p].alive) {
          continue;
        }
        if (pool[p].clinic != 0) {
          continue;
        }
        if (pool[p].dating != 0) {
          continue;
        }
        if (pool[p].hiding != 0) {
          continue;
        }
        if (pool[p].location == -1) {
          // Had a crash bug on the siege check. Location was -1, probably set by 'partyrescue' and not reset during to messy violent chase.
          // This may prevent crashes.
          pool[p].location = pool[p].base;
          if (pool[p].location < 0) continue;
        }
        // CLEAR ACTIONS FOR PEOPLE UNDER SIEGE
        if (locations[pool[p].location].siege.siege != 0) {
          switch (pool[p].activity.type) {
            case ACTIVITY_HOSTAGETENDING:
            case ACTIVITY_TEACH_POLITICS:
            case ACTIVITY_TEACH_FIGHTING:
            case ACTIVITY_TEACH_COVERT:
            case ACTIVITY_HEAL:
            case ACTIVITY_REPAIR_ARMOR:
              break;
            default:
              pool[p].activity.type = ACTIVITY_NONE;
          }
        }
        switch (pool[p].activity.type) {
          case ACTIVITY_REPAIR_ARMOR:
            await repairArmor(pool[p], clearformess);
          case ACTIVITY_MAKE_ARMOR:
            await makeArmor(pool[p], clearformess);
          case ACTIVITY_WHEELCHAIR:
            await getWheelchair(pool[p], clearformess);
            if (pool[p].flag & CREATUREFLAG_WHEELCHAIR != 0) {
              pool[p].activity.type = ACTIVITY_NONE;
            }
          case ACTIVITY_RECRUITING:
            await recruitmentActivity(pool[p], clearformess);
          case ACTIVITY_STEALCARS:
            if (await stealCar(pool[p], clearformess)) {
              pool[p].activity.type = ACTIVITY_NONE;
            } else if (pool[p].location != -1 &&
                locations[pool[p].location].type ==
                    SITE_GOVERNMENT_POLICESTATION) {
              criminalize(pool[p], LAWFLAG_CARTHEFT);
            }
          case ACTIVITY_POLLS:
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(pool[p].name, gameLog);
            addText(" surfs the Net for recent opinion polls.", gameLog);
            gameLog.nextMessage();
            await acknowledge();
            pool[p].train(
              SKILL_COMPUTERS,
              3 - pool[p].getSkill(SKILL_COMPUTERS) < 1
                  ? 1
                  : 3 - pool[p].getSkill(SKILL_COMPUTERS),
              99,
            );
            await survey(pool[p]);
            clearformess.value = 1;
          case ACTIVITY_VISIT:
            pool[p].activity.type = ACTIVITY_NONE;
          case ACTIVITY_NONE:
            if (pool[p].align == 1 &&
                !pool[p].isImprisoned() &&
                (pool[p].getArmor().isBloody() ||
                    pool[p].getArmor().isDamaged())) {
              await repairArmor(pool[p], clearformess);
            }
        }
      }
    }
    await fundsAndTrouble(clearformess);
    // Healing - determine medical support at each location
    final healing = List<int>.filled(locations.length, 0);
    final healing2 = List<int>.filled(locations.length, 0);
    for (p = 0; p < locations.length; p++) {
      // Clinic is equal to a skill 6 liberal
      if (locations[p].type == SITE_HOSPITAL_CLINIC) {
        healing[p] = 6;
      } else if (locations[p].type == SITE_HOSPITAL_UNIVERSITY) {
        healing[p] = 12;
      } else {
        healing[p] = 0;
      }
      healing2[p] = 0;
    }
    if (disbanding == 0) {
      for (p = 0; p < pool.length; p++) {
        if (!pool[p].alive) {
          continue;
        }
        if (pool[p].hiding != 0) {
          continue;
        }
        if (pool[p].flag & CREATUREFLAG_SLEEPER != 0) {
          continue;
        }
        // People will help heal even if they aren't specifically assigned to do so
        // Having a specific healing activity helps bookkeeping for the player, though
        // Only the highest medical skill is considered
        if (pool[p].activity.type == ACTIVITY_HEAL ||
            pool[p].activity.type == ACTIVITY_NONE) {
          if (pool[p].location > -1 &&
              healing[pool[p].location] < pool[p].getSkill(SKILL_FIRSTAID)) {
            healing[pool[p].location] = pool[p].getSkill(SKILL_FIRSTAID);
            pool[p].activity.type = ACTIVITY_HEAL;
          }
        }
      }
    }
    // Don't let starving locations heal
    for (p = 0; p < locations.length; p++) {
      if (locations[p].type != SITE_HOSPITAL_CLINIC &&
          locations[p].type != SITE_HOSPITAL_UNIVERSITY) {
        if (foodDaysLeft(p) == 0) {
          if (locations[p].siege.siege != 0) {
            healing[p] = 0;
          }
        }
      }
    }
    // HEAL NON-CLINIC PEOPLE AND TRAIN
    if (disbanding == 0) {
      for (p = 0; p < pool.length; p++) {
        if (!pool[p].alive) {
          continue;
        }
        if (clinicTime(pool[p]) != 0) {
          // For people in LCS home treatment
          if (pool[p].clinic == 0) {
            int damage = 0;
            int transfer = 0;
            // Give experience to caretakers
            if (pool[p].location > -1) {
              healing2[pool[p].location] += 100 - pool[p].blood;
            }
            // Cap blood at 100-injurylevel*20
            if (pool[p].blood < 100 - (clinicTime(pool[p]) - 1) * 20) {
              // Add health
              if (pool[p].location > -1) {
                pool[p].blood +=
                    rules[CampaignRule.baseHealing] +
                    healing[pool[p].location] ~/ 3;
              }
              if (pool[p].blood > 100 - (clinicTime(pool[p]) - 1) * 20) {
                pool[p].blood = (100 - (clinicTime(pool[p]) - 1) * 20).toSigned(
                  16,
                );
              }
              if (pool[p].blood > 100) {
                pool[p].blood = 100;
              }
            }
            if (pool[p].alive && pool[p].blood < 0) {
              if (clearformess.value != 0) {
                erase();
              } else {
                makeDelimiter(8, 0);
              }
              move(8, 1);
              await pool[p].die();
              addText(pool[p].name, gameLog);
              addText(" has died of injuries.", gameLog);
              gameLog.nextMessage();
              if (pool[p].type == CREATURE_TERRAVITAE_LEADER) {
                newsStories.add(tvLeaderDiesStory(pool[p], TVDEATH_INJURIES)!);
              }
            }
            for (int w = 0; w < BODYPARTNUM; w++) {
              // Limbs blown off
              if (pool[p].wound[w] & WOUND_NASTYOFF != 0) {
                // Chance to stabilize/amputate wound
                // Difficulty 12 (Will die if not treated)
                if (pool[p].location > -1 &&
                    healing[pool[p].location] + rng.draw(10) > 12) {
                  pool[p].wound[w] = WOUND_CLEANOFF;
                } else {
                  damage += 4;
                  if (pool[p].location > -1 &&
                      healing[pool[p].location] + 9 <= 12) {
                    transfer = 1;
                  }
                }
              } else if (pool[p].wound[w] & WOUND_BLEEDING != 0) {
                // Chance to stabilize wound
                // Difficulty 8 (1 in 10 of happening naturally)
                if (pool[p].location > -1 &&
                    healing[pool[p].location] + rng.draw(10) > 8) {
                  // Toggle bleeding off
                  pool[p].wound[w] &= ~WOUND_BLEEDING;
                } else {
                  damage += 1;
                }
              } else {
                if (pool[p].blood >= 95) {
                  pool[p].wound[w] &= WOUND_CLEANOFF;
                }
              }
            }
            // Critical hit wounds
            for (int i = SPECIALWOUND_RIGHTLUNG; i < SPECIALWOUNDNUM; ++i) {
              int healdiff = 14;
              int permdamage = 0;
              int bleed = 0;
              int healed = 0;
              // Specific treatment information on wounds
              switch (i) {
                case SPECIALWOUND_HEART:
                  healdiff = 16;
                  bleed = 8;
                  continue fallThrough5To1;
                fallThrough5To1:
                case SPECIALWOUND_RIGHTLUNG:
                case SPECIALWOUND_LEFTLUNG:
                  permdamage = 1;
                  continue fallThrough5To2;
                fallThrough5To2:
                case SPECIALWOUND_LIVER:
                case SPECIALWOUND_STOMACH:
                case SPECIALWOUND_RIGHTKIDNEY:
                case SPECIALWOUND_LEFTKIDNEY:
                case SPECIALWOUND_SPLEEN:
                  healed = 1;
                  bleed++;
                case SPECIALWOUND_RIBS:
                  healed = RIBNUM;
                case SPECIALWOUND_NECK:
                case SPECIALWOUND_UPPERSPINE:
                case SPECIALWOUND_LOWERSPINE:
                  healed = 2;
              }
              // If wounded
              if (pool[p].special[i] != healed &&
                  (i == SPECIALWOUND_RIBS || pool[p].special[i] != 1)) {
                // Chance to stabilize wound
                if (pool[p].location > -1 &&
                    healing[pool[p].location] + rng.draw(10) > healdiff) {
                  // Remove wound
                  pool[p].special[i] = healed;
                  if (permdamage != 0) {
                    // May take permanent health damage depending on
                    // quality of care
                    if (rng.draw(20) > healing[pool[p].location]) {
                      pool[p].adjustAttribute(ATTRIBUTE_HEALTH, -1);
                      if (pool[p].getAttribute(ATTRIBUTE_HEALTH, false) <= 0) {
                        pool[p].setAttribute(ATTRIBUTE_HEALTH, 1);
                      }
                    }
                  }
                } else {
                  damage += bleed;
                  if (healing[pool[p].location] + 9 <= healdiff) {
                    transfer = 1;
                  }
                }
              }
            }
            // Apply damage
            pool[p].blood -= damage;
            if (transfer != 0 &&
                pool[p].location > -1 &&
                pool[p].alive &&
                pool[p].align == 1 &&
                locations[pool[p].location].renting != RENTING_NOCONTROL &&
                locations[pool[p].location].type != SITE_HOSPITAL_UNIVERSITY) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(pool[p].name, gameLog);
              addText("'s injuries require professional treatment.", gameLog);
              gameLog.nextMessage();
              pool[p].activity.type = ACTIVITY_CLINIC;
              await acknowledge("${pool[p].name} needed hospital treatment.");
            }
          }
        }
      }
    }
    // Give experience to medics
    for (int p = 0; p < pool.length; p++) {
      // If present, qualified to heal, and doing so
      if (pool[p].location >= 0 && pool[p].activity.type == ACTIVITY_HEAL) {
        // Clear activity if their location doesn't have healing work to do
        if (healing2[pool[p].location] == 0) {
          pool[p].activity.type = ACTIVITY_NONE;
        } else {
          pool[p].train(
            SKILL_FIRSTAID,
            0 <
                    healing2[pool[p].location] ~/ 5 -
                        pool[p].getSkill(SKILL_FIRSTAID) * 2
                ? healing2[pool[p].location] ~/ 5 -
                      pool[p].getSkill(SKILL_FIRSTAID) * 2
                : 0,
            99,
          );
        }
      }
    }
    // DISPERSAL CHECK
    await dispersalCheck(clearformess);
    // nuke any dead agents left over from secret missions
    for (int p = pool.length - 1; p >= 0; p--) {
      if (!pool[p].alive && pool[p].secretMission < 0) {
        removeEntry(pool, p);
      }
    }
    // DO RENT
    if (day == 3 && disbanding == 0) {
      for (int l = 0; l < locations.length; l++) {
        if (locations[l].renting > 0 && locations[l].newrental == 0) {
          if (ledger.getFunds() >= locations[l].renting &&
              locations[l].renting < 1000000) {
            ledger.subtractFunds(locations[l].renting, EXPENSE_RENT);
          } else {
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            MonthWait.current?.stop('Eviction.');
            addText("EVICTION NOTICE: ", gameLog);
            addText(locations[l].name, gameLog);
            addText(".  Possessions go to the shelter.", gameLog);
            gameLog.nextMessage();
            await getKey();
            locations[l].renting = RENTING_NOCONTROL;
            final hs = findHomelessShelter(l);
            // MOVE ALL ITEMS AND SQUAD MEMBERS
            for (int p = 0; p < pool.length; p++) {
              if (pool[p].location == l) {
                pool[p].location = hs;
              }
              if (pool[p].base == l) {
                pool[p].base = hs;
              }
            }
            locations[hs].getloot(locations[l].loot);
            locations[l].compoundWalls = 0;
            locations[l].compoundStores = 0;
            locations[l].frontBusiness = -1;
          }
        }
      }
    }
    // MEET WITH POTENTIAL RECRUITS
    for (int i = pool.length - 1; i >= 0; i--) {
      pool[i].meetings = 0;
    }
    if (disbanding == 0) {
      for (int r = recruits.length - 1; r >= 0; r--) {
        final p = getPoolCreature(recruits[r].recruiterId);
        // Stand up recruits if 1) recruiter does not exist, 2) recruiter was not able to return to a safehouse today
        // or 3) recruiter is dead.
        if (p != -1 &&
            (pool[p].location != -1 &&
                    locations[pool[p].location].renting != RENTING_NOCONTROL &&
                    pool[p].alive &&
                    locations[pool[p].location].city ==
                        locations[recruits[r].recruit!.location].city ||
                recruits[r].timeleft > 0)) {
          // TERMINATE NULL RECRUIT MEETINGS
          if (locations[pool[p].location].siege.siege != 0) {
            removeEntry(recruits, r);
            continue;
          } else if (await completeRecruitMeeting(
                recruits[r],
                p,
                clearformess,
              ) !=
              0) {
            removeEntry(recruits, r);
            continue;
          }
        } else {
          removeEntry(recruits, r);
          continue;
        }
      }
    }
    // DO DATES
    if (disbanding == 0 && dates.isNotEmpty) {
      // Date resolution only appends recruits. Keep the existing first-ID
      // lookup invariant for older campaigns.
      final byId = <int, int>{};
      for (int i = 0; i < pool.length; i++) {
        byId[pool[i].id] ??= i;
      }
      for (int d = dates.length - 1; d >= 0; d--) {
        final p = byId[dates[d].macId] ?? -1;
        if (p != -1 &&
            pool[p].alive &&
            !inCustody(pool[p]) &&
            pool[p].hiding == 0 &&
            pool[p].flag & CREATUREFLAG_SLEEPER == 0 &&
            (pool[p].location != -1 &&
                    pool[p].base >= 0 &&
                    pool[p].base < locations.length &&
                    (locations[pool[p].location].renting != RENTING_NOCONTROL ||
                        locations[pool[p].location].type ==
                            SITE_HOSPITAL_CLINIC ||
                        locations[pool[p].location].type ==
                            SITE_HOSPITAL_UNIVERSITY) &&
                    locations[pool[p].base].city == dates[d].city ||
                dates[d].timeleft != 0)) {
          // VACATION
          if (dates[d].timeleft > 0) {
            pool[p].dating = --dates[d].timeleft;
            if (dates[d].timeleft == 0) {
              final home = pool[p].base;
              if (home < 0 ||
                  home >= locations.length ||
                  locations[home].siege.siege != 0) {
                pool[p].base = findSiteIndexInCity(
                  SITE_RESIDENTIAL_SHELTER,
                  dates[d].city,
                );
              }
              pool[p].location = pool[p].base;
              if (await completeVacation(dates[d], p, clearformess) != 0) {
                removeEntry(dates, d);
                continue;
              }
            }
          } else {
            // TERMINATE NULL DATES
            if (locations[pool[p].location].siege.siege != 0) {
              removeEntry(dates, d);
              continue;
            } else if (await completeDate(dates[d], p, clearformess) != 0) {
              removeEntry(dates, d);
              continue;
            } else {
              pool[p].dating = dates[d].timeleft;
              if (pool[p].dating > 0) {
                // NOW KICK THE DATER OUT OF THE SQUAD AND LOCATION
                removeSquadInfo(pool[p]);
                pool[p].location = -1;
              }
            }
          }
        } else {
          removeEntry(dates, d);
          continue;
        }
      }
    }
    // AGE THINGS
    day++;
    // passMonth runs after advanceDay. Use the same rolled-over date for
    // the roster and children, including births on the first of a month.
    final today = DateTime.utc(year, month, day);
    for (p = 0; p < pool.length; p++) {
      pool[p].stunned = 0;
      // Increment number of days since joined/kidnapped
      pool[p].joinDays++;
      // Increment number of days been dead if dead
      if (!pool[p].alive) {
        pool[p].deathDays++;
        continue;
      }
      if (pool[p].animalGloss == 0) {
        if (pool[p].age > 60) {
          int decrement = 0;
          while (pool[p].age - decrement > 60) {
            if (rng.draw(365 * 5) == 0) {
              pool[p].adjustAttribute(ATTRIBUTE_HEALTH, -1);
              if (pool[p].getAttribute(ATTRIBUTE_HEALTH, false) <= 0 &&
                  pool[p].getAttribute(ATTRIBUTE_HEALTH, true) <= 1) {
                await pool[p].die();
                if (clearformess.value != 0) {
                  erase();
                } else {
                  makeDelimiter(8, 0);
                }
                setColor(COLOR_WHITE, COLOR_BLACK, true, false);
                move(8, 1);
                addText(pool[p].name, gameLog);
                addText(" has passed away at the age of ", gameLog);
                addText(pool[p].age, gameLog);
                addText(". The Liberal will be missed.", gameLog);
                gameLog.nextMessage();
                if (pool[p].type == CREATURE_TERRAVITAE_LEADER) {
                  newsStories.add(tvLeaderDiesStory(pool[p], TVDEATH_OLD_AGE)!);
                }
                await getKey();
                break;
              }
            }
            decrement += 10;
          }
          if (!pool[p].alive) {
            continue;
          }
        }
        if (campaignBirthday(
          today,
          pool[p].birthdayMonth,
          pool[p].birthdayDay,
        )) {
          pool[p].age++;
          switch (pool[p].age) {
            case 13:
              pool[p].type = CREATURE_TEENAGER;
              pool[p].typeIdname = "CREATURE_TEENAGER";
            case 18:
              pool[p].type = CREATURE_POLITICALACTIVIST;
              pool[p].typeIdname = "CREATURE_POLITICALACTIVIST";
          }
        }
      }
      // Heal over time
      if (pool[p].blood < 100) {
        pool[p].blood = math.min(
          100,
          pool[p].blood + rules[CampaignRule.baseHealing],
        );
      }
      // Complete secret missions
      if (pool[p].hiding == 1 && pool[p].secretMission > 0) {
        await completeSecretMission(pool[p].secretMission);
      }
      await endCheck(END_SECRET);
      // Updating for in hiding
      if (pool[p].hiding > 0) {
        if (--pool[p].hiding == 0) {
          if (locations[pool[p].base].siege.siege != 0) {
            pool[p].hiding = 1;
          } else {
            pool[p].location = pool[p].base;
            if (clearformess.value != 0) {
              erase();
            } else {
              makeDelimiter(8, 0);
            }
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            move(8, 1);
            addText(pool[p].name, gameLog);
            addText(" regains contact with the LCS.", gameLog);
            gameLog.nextMessage();
            await acknowledge("${pool[p].name} regained contact with the LCS.");
          }
        }
      }
      // Check if news reports kidnapping
      if (pool[p].flag & CREATUREFLAG_MISSING != 0 &&
          pool[p].flag & CREATUREFLAG_KIDNAPPED == 0) {
        if (rng.draw(14) + 5 < pool[p].joinDays) {
          pool[p].flag |= CREATUREFLAG_KIDNAPPED;
          final ns = NewsStory();
          ns.type = NEWSSTORY_KIDNAPREPORT;
          ns.loc = pool[p].location;
          ns.cr = pool[p];
          newsStories.add(ns);
        }
      }
      // Gain skill levels for anything where you have enough experience
      pool[p].skillUp();
    }
    // DO REPORTING BY MAJOR NEWSPAPERS
    await majorNewspaper(clearformess, canseethings);
    // CLEAN UP GONE SQUADS
    cleanGoneSquads();
    // SIEGE?
    await siegeTurn(clearformess.value);
    await siegeCheck(canseethings);
    await tvSiegeCheck(canseethings);
    // CLEAN GONE SQUADS AGAIN
    cleanGoneSquads();
    showCarPrefs = 1;
    // Handle children, conception, etc. Pool first:
    for (int p = 0; p.toUnsigned(32) < pool.length; p++) {
      await checkChildConception(pool[p]);
    }
    // Then dates
    for (int d = 0; d.toUnsigned(32) < dates.length; d++) {
      for (int d2 = 0; d2.toUnsigned(32) < dates[d].date.length; d2++) {
        await checkChildConception(dates[d].date[d2]);
      }
    }
    // Handle child aging
    await ageChildren(today);
    // Lobbies
    dailyLobbyLocations();
    // DID YOU WIN?
    if (winCheck() != 0) {
      await liberalAgenda(1);
      saveHighScore(END_WON);
      await resetGame();
      await viewHighScores(MUSIC_OFF);
      endGame(0);
    }
    globalDifficultyCounter++;
  }

  Future<void> dispersalCheck(Value<int> clearformess) async {
    int p = 0;
    // NUKE DISPERSED SQUAD MEMBERS WHOSE MASTERS ARE NOT AVAILABLE
    if (pool.isNotEmpty) {
      // down the chain. If someone is dead or in an unreachable state,
      // they block progression down the chain to their subordinates,
      // preventing everyone who requires contact with that person
      // from being marked safe. After everyone reachable has been
      // reached and marked safe, all remaining squad members are nuked.
      final dispersalStatus = <int>[];
      resizeList(dispersalStatus, pool.length, 0);
      bool promotion = false;
      do {
        promotion = false;
        for (p = 0; p < pool.length; p++) {
          // Default: members are marked dispersal_status = NOCONTACT
          // (no contact verified)
          dispersalStatus[p] = DISPERSAL_NOCONTACT;
          // If member has no boss (founder level), mark
          // them dispersal_status = BOSSSAFE, using them as a starting point
          // at the top of the chain.
          if (pool[p].hireId == -1) {
            if (disbanding == 0) {
              dispersalStatus[p] = DISPERSAL_BOSSSAFE;
              if (pool[p].hiding == -1) {
                pool[p].hiding = (rng.draw(10) + 5).toSigned(16);
              }
            } else {
              dispersalStatus[p] = DISPERSAL_BOSSINHIDING;
            }
          }
          // If they're dead, mark them dispersal_status = SAFE, so they
          // don't ever have their subordinates checked
          // and aren't lost themselves (they're a corpse,
          // corpses don't lose contact)
          if (!pool[p].alive && disbanding == 0) {
            dispersalStatus[p] = DISPERSAL_SAFE;
            // Attempt to promote their subordinates
            if (await promoteSubordinates(pool[p], clearformess)) {
              promotion = true;
            }
            if (pool[p].location == -1 ||
                locations[pool[p].location].renting == RENTING_NOCONTROL) {
              removeEntry(pool, p--);
            }
          }
        }
      } while (promotion);
      // Promotions and removals are complete. Preserve descending roster order.
      final reports = <int, List<int>>{};
      for (int i = pool.length - 1; i >= 0; i--) {
        (reports[pool[i].hireId] ??= <int>[]).add(i);
      }
      int changed = 0;
      do {
        changed = 0;
        int inprison = 0;
        // Go through the entire pool to locate people at dispersal_status = BOSSSAFE,
        // so we can verify that their subordinates can reach them.
        for (p = pool.length - 1; p >= 0; p--) {
          if (!pool[p].alive) {
            continue;
          }
          if (pool[p].location != -1 &&
              locations[pool[p].location].type == SITE_GOVERNMENT_PRISON &&
              pool[p].flag & CREATUREFLAG_SLEEPER == 0) {
            inprison = 1;
          } else {
            inprison = 0;
          }
          // If your boss is in hiding
          if (dispersalStatus[p] == DISPERSAL_BOSSINHIDING) {
            dispersalStatus[p] = DISPERSAL_HIDING;
            for (final p2 in reports[pool[p].id] ?? const <int>[]) {
              if (pool[p2].alive) {
                dispersalStatus[p2] = DISPERSAL_BOSSINHIDING;
                changed = 1;
              }
            }
          } else if (dispersalStatus[p] == DISPERSAL_BOSSSAFE &&
                  inprison != 0 ||
              dispersalStatus[p] == DISPERSAL_BOSSINPRISON) {
            int dispersalval = DISPERSAL_SAFE;
            if (pool[p].flag & CREATUREFLAG_LOVESLAVE != 0) {
              if (dispersalStatus[p] == DISPERSAL_BOSSINPRISON &&
                      inprison == 0 ||
                  dispersalStatus[p] == DISPERSAL_BOSSSAFE && inprison != 0) {
                pool[p].juice += rules.juiceChange(
                  -rules[CampaignRule.juiceSeparationLoss],
                );
                if (pool[p].juice < -50) {
                  dispersalval = DISPERSAL_ABANDONLCS;
                }
              }
            }
            dispersalStatus[p] = dispersalval;
            // Find all subordinates
            for (final p2 in reports[pool[p].id] ?? const <int>[]) {
              if (pool[p2].alive) {
                if (inprison != 0) {
                  dispersalStatus[p2] = DISPERSAL_BOSSINPRISON;
                } else {
                  dispersalStatus[p2] = DISPERSAL_BOSSSAFE;
                }
                changed = 1;
              }
            }
          } else if (dispersalStatus[p] == DISPERSAL_BOSSSAFE &&
              inprison == 0) {
            // Start looking through the pool again.
            for (final p2 in reports[pool[p].id] ?? const <int>[]) {
              // Protect them from being dispersed -- their boss is
              // safe. Their own subordinates will then be considered
              // in the next loop iteration.
              dispersalStatus[p2] = DISPERSAL_BOSSSAFE;
              // If they're hiding indefinitely and their boss isn't
              // hiding at all, then have them discreetly return in a
              // couple of weeks
              if (pool[p2].hiding == -1 && pool[p].hiding == 0) {
                pool[p2].hiding = (rng.draw(10) + 3).toSigned(16);
              }
              changed = 1;
            }
            // Now that we've dealt with this person's subordinates, mark
            // them so that we don't look at them again in this loop.
            dispersalStatus[p] = DISPERSAL_SAFE;
          }
        }
      } while (changed != 0);
      // After checking through the entire command structure, proceed
      // to nuke all squad members who are unable to make contact with
      // the LCS.
      for (p = pool.length - 1; p >= 0; p--) {
        if (dispersalStatus[p] == DISPERSAL_NOCONTACT ||
            dispersalStatus[p] == DISPERSAL_HIDING ||
            dispersalStatus[p] == DISPERSAL_ABANDONLCS) {
          if (clearformess.value != 0) {
            erase();
          } else {
            makeDelimiter(8, 0);
          }
          if (disbanding == 0) {
            if (pool[p].hiding == 0 && dispersalStatus[p] == DISPERSAL_HIDING) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(pool[p].name, gameLog);
              addText(" has lost touch with the Liberal Crime Squad.", gameLog);
              gameLog.nextMessage();
              await getKey();
              setColor(COLOR_GREEN, COLOR_BLACK, true, false);
              move(9, 1);
              addText("The Liberal has gone into hiding...", gameLog);
              gameLog.nextMessage();
              await getKey();
            } else if (dispersalStatus[p] == DISPERSAL_ABANDONLCS) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(pool[p].name, gameLog);
              addText(" has abandoned the LCS.", gameLog);
              gameLog.nextMessage();
              await getKey();
            } else if (dispersalStatus[p] == DISPERSAL_NOCONTACT) {
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(8, 1);
              addText(pool[p].name, gameLog);
              addText(pool[p].deathType, gameLog);
              gameLog.nextMessage();
              await getKey();
            }
          }
          removeSquadInfo(pool[p]);
          if (dispersalStatus[p] == DISPERSAL_NOCONTACT ||
              dispersalStatus[p] == DISPERSAL_ABANDONLCS) {
            removeEntry(pool, p);
          } else {
            disperseMember(pool[p]);
          }
        }
      }
    }
    // MUST DO AN END OF GAME CHECK HERE BECAUSE OF DISPERSAL
    await endCheck(END_DISPERSED);
    cleanGoneSquads();
  }

  Future<bool> promoteSubordinates(Creature cr, Value<int> clearformess) async {
    int p = 0;
    int newboss = -1;
    int bigboss = -2;
    if (cr.hireId == -1) {
      bigboss = -1;
    }
    int maxjuice = 0;
    int subordinates = 0;
    // Need REVOLUTIONARY (100+) juice to take over founder role
    if (cr.hireId == -1) {
      maxjuice = 99;
    }
    // Identify big boss and top subordinate
    for (p = 0; p < pool.length; p++) {
      if (pool[p].id == cr.id) {
        continue;
      }
      if (pool[p].id == cr.hireId) {
        bigboss = p;
      }
      if (pool[p].hireId == cr.id && pool[p].alive && pool[p].align == 1) {
        subordinates++;
        // Brainwashed people inelligible for promotion to founder
        if (bigboss == -1 && pool[p].flag & CREATUREFLAG_BRAINWASHED != 0) {
          continue;
        }
        // Loveslaves inelligible for promotion to anything unless juice is high
        // in which case they get over it and continue to serve as a normal member
        if (pool[p].flag & CREATUREFLAG_LOVESLAVE != 0) {
          if (pool[p].juice < 100) {
            continue;
          } else {
            pool[p].flag &= ~CREATUREFLAG_LOVESLAVE;
          }
        }
        // Highest juice liberal not a sleeper or subject to a life sentence gets promoted
        if (pool[p].juice > maxjuice &&
            pool[p].flag & CREATUREFLAG_SLEEPER == 0 &&
            (pool[p].location == -1 ||
                locations[pool[p].location].type != SITE_GOVERNMENT_PRISON ||
                pool[p].sentence >= 0)) {
          maxjuice = pool[p].juice;
          newboss = p;
        }
      }
    }
    // No subordinates or none with sufficient juice to carry on
    if (subordinates == 0 || newboss == -1) {
      if (cr.hireId != -1) {
        return false;
      }
      if (subordinates > 0) {
        if (clearformess.value != 0) {
          erase();
        } else {
          makeDelimiter(8, 0);
        }
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        move(8, 1);
        addText(cr.name, gameLog);
        addText(" has died.", gameLog);
        gameLog.newline();
        await getKey();
        move(10, 1);
        addText(
          "There are none left with the courage and conviction to lead....",
          gameLog,
        );
        gameLog.nextMessage();
        await getKey();
      }
      return false;
    }
    // Chain of command totally destroyed if dead person's boss also dead
    if (bigboss == -2 ||
        cr.hireId != -1 && bigboss != -1 && !pool[bigboss].alive) {
      return false;
    }
    // Promote the new boss
    pool[newboss].hireId = cr.hireId;
    // Order secondary subordinates to follow the new boss
    if (subordinates > 1) {
      for (p = 0; p < pool.length; p++) {
        if (pool[p].hireId == cr.id &&
            p != newboss &&
            pool[p].flag & CREATUREFLAG_LOVESLAVE == 0) {
          pool[p].hireId = pool[newboss].id;
        }
      }
    }
    if (clearformess.value != 0) {
      erase();
    } else {
      makeDelimiter(8, 0);
    }
    if (bigboss != -1) {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(pool[bigboss].name, gameLog);
      addText(" has promoted ", gameLog);
      addText(pool[newboss].name, gameLog);
      move(9, 1);
      addText("due to the death of ", gameLog);
      addText(cr.name, gameLog);
      addText(".", gameLog);
      if (subordinates > 1) {
        gameLog.newline();
        move(11, 1);
        addText(pool[newboss].name, gameLog);
        addText(" will take over for ", gameLog);
        addText(cr.name, gameLog);
        addText(" in the command chain.", gameLog);
      }
      gameLog.nextMessage();
      await getKey();
    } else {
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(8, 1);
      addText(cr.name, gameLog);
      addText(" has died.", gameLog);
      gameLog.newline();
      await getKey();
      move(10, 1);
      addText(pool[newboss].name, gameLog);
      addText(" is the new leader of the Liberal Crime Squad!", gameLog);
      gameLog.nextMessage();
      await getKey();
      cr.hireId = -2;
    }
    return true;
  }

  void advanceLocations() {
    // ADVANCE LOCATIONS
    for (int l = 0; l < locations.length; l++) {
      if (locations[l].closed > 0) {
        locations[l].closed--;
        if (locations[l].closed == 0) {
          locations[l].changes.clear();
          // If high security is supported, chance to throw guards everywhere
          if (securityAble(locations[l].type) != 0 && rng.draw(2) != 0) {
            locations[l].highsecurity = 60;
          } else {
            initLocation(locations[l]);
          }
        }
      } else if (locations[l].highsecurity > 0) {
        if (locations[l].type != SITE_BUSINESS_BANK) {
          locations[l].highsecurity--;
        } else if (rng.draw(5) == 0) {
          locations[l].highsecurity--;
        }
      }
    }
  }

  int securityAble(int type) {
    switch (type) {
      case SITE_BUSINESS_CIGARBAR:
      case SITE_RESIDENTIAL_APARTMENT_UPSCALE:
      case SITE_LABORATORY_COSMETICS:
      case SITE_LABORATORY_GENETIC:
      case SITE_GOVERNMENT_FIRESTATION:
      case SITE_INDUSTRY_SWEATSHOP:
      case SITE_INDUSTRY_POLLUTER:
      case SITE_CORPORATE_HEADQUARTERS:
      case SITE_MEDIA_AMRADIO:
      case SITE_MEDIA_CABLENEWS:
        return 1;
      case SITE_BUSINESS_BANK:
      case SITE_INDUSTRY_NUCLEAR:
      case SITE_GOVERNMENT_POLICESTATION:
      case SITE_GOVERNMENT_COURTHOUSE:
      case SITE_GOVERNMENT_PRISON:
      case SITE_GOVERNMENT_INTELLIGENCEHQ:
      case SITE_GOVERNMENT_ARMYBASE:
      case SITE_CORPORATE_HOUSE:
      case SITE_GOVERNMENT_WHITE_HOUSE:
      case SITE_EVIL_SUPERVILLAIN:
      case SITE_MEDIA_MOVIES:
        return 2;
    }
    return 0;
  }

  int monthDay() {
    switch (month) {
      case 2:
        return 28 +
            (year.remainder(4) == 0 &&
                    (year.remainder(100) != 0 || year.remainder(400) == 0)
                ? 1
                : 0);
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      default:
        return 31;
    }
  }

  Future<void> completeSecretMission(int missionskillplusone) async {
    // The finale has its own mission ID but uses Science for every skill roll.
    final missionId = missionskillplusone - 1;
    final isendgame = missionId == SKILLNUM ? 1 : 0;
    final missionskill = isendgame != 0 ? SKILL_SCIENCE : missionId;
    final agentList = List<int>.filled(pool.length, 0);
    final bonusList = List<int>.filled(pool.length, 0);
    final skillRolls = List<int>.filled(pool.length, 0);
    final combatRolls = List<int>.filled(pool.length, 0);
    final dodgeRolls = List<int>.filled(pool.length, 0);
    List<int>? deadAgents;
    int listlength = 0;
    int ymark = 12;
    int i = 0;
    int j = 0;
    int teamleader = 0;
    int maxteamskill = 0;
    int masterdifficulty = 0;
    int bestmissionskillresult = 0;
    int bestattackskillresult = 0;
    int bestdodgeskillresult = 0;
    int mysurvival = 0;
    int casualties = 0;
    int survivors = 0;
    int successful = 0;
    int moviealignment = 0;
    int bondgirlchance = 0;
    int lootcounter = 0;
    // Set up movies
    final genrelist = List<int>.filled(19, 0);
    final settinglist = List<int>.filled(38, 0);
    for (i = 0; i < GENRENUM; i++) {
      genrelist[i] = 0;
    }
    for (i = 0; i < VIEWNUM; i++) {
      settinglist[i] = 0;
    }
    // Set up loot
    final lootlist = List<int>.filled(14, 0);
    for (i = 0; i < LOOTNUM; i++) {
      lootlist[i] = 0;
    }
    // Get the agents
    for (i = 0; i < pool.length; i++) {
      if (pool[i].hiding == 1) {
        if (pool[i].secretMission == missionskillplusone) {
          agentList[listlength] = i;
          listlength++;
          pool[i].hiding = 0;
          pool[i].secretMission = 0;
        }
      }
    }
    if (listlength == 0) return;
    // Find the team leader
    i = 0;
    teamleader = 0;
    maxteamskill = 0;
    for (; i < listlength; i++) {
      // Bonus for agent creature type
      bonusList[i] = pool[agentList[i]].juice ~/ 100;
      switch (pool[agentList[i]].type) {
        case CREATURE_TERRAVITAE_LEADER:
          if (isendgame != 0) {
            bonusList[i]++;
          }
          continue fallThrough0To1;
        fallThrough0To1:
        case CREATURE_AGENT:
        case CREATURE_TERRAVITAE_AGENT:
        case CREATURE_AGENCYASSASSIN:
        case CREATURE_SECRET_SERVICE:
          bonusList[i]++;
          // Secret agents get special bonus for secret agent stuff
          if (missionskill == SKILL_COMPUTERS ||
              missionskill == SKILL_STEALTH) {
            bonusList[i]++;
          }
        case CREATURE_SCIENTIST_LABTECH:
        case CREATURE_SCIENTIST_EMINENT:
        case CREATURE_GRADUATESTUDENT:
        case CREATURE_TERRAVITAE_STUDENT:
          if (missionskill == SKILL_SCIENCE ||
              missionskill == SKILL_PSYCHOLOGY ||
              missionskill == SKILL_FIRSTAID) {
            bonusList[i] += 2;
          }
        case CREATURE_COLLEGESTUDENT:
        case CREATURE_CHEERLEADER:
          if (missionskill == SKILL_TAILORING) {
            bonusList[i] += 2;
          }
        case CREATURE_TEACHER:
          if (missionskill == SKILL_TEACHING) {
            bonusList[i] += 2;
          }
        case CREATURE_TERRAVITAE_SPOUSE:
        case CREATURE_BRIDE:
        case CREATURE_GROOM:
        case CREATURE_BESTMAN:
        case CREATURE_MAIDOFHONOR:
          if (missionskill == SKILL_SEDUCTION) {
            bonusList[i] += 2;
          }
        case CREATURE_SOLDIER:
        case CREATURE_MILITARYOFFICER:
        case CREATURE_MILITARYPOLICE:
        case CREATURE_POWERSOLDIER:
        case CREATURE_VETERAN:
        case CREATURE_SEAL:
          if (missionskill == SKILL_PERSUASION ||
              missionskill == SKILL_DRIVING ||
              missionskill == SKILL_BUSINESS ||
              missionskill == SKILL_SECURITY ||
              missionskill == SKILL_STEALTH) {
            bonusList[i] += 2;
          }
        case CREATURE_AMERINDIAN_CITIZEN:
        case CREATURE_AMERINDIAN_SHAMAN:
        case CREATURE_AMERINDIAN_POLICE:
          if (missionskill == SKILL_RELIGION) {
            bonusList[i] += 2;
          }
        case CREATURE_ATHLETE:
        case CREATURE_MARTIALARTIST:
        case CREATURE_YOGAINSTRUCTOR:
        case CREATURE_FOOTBALLCOACH:
          if (missionskill == SKILL_TAILORING) {
            bonusList[i] += 2;
          }
        default:
          break;
      }
      if (pool[agentList[i]].getSkill(missionskill) + bonusList[i] >
          maxteamskill) {
        maxteamskill = pool[agentList[i]].getSkill(missionskill) + bonusList[i];
        teamleader = i;
      }
    }
    // We now have the identity of the team leader, and all of the core skills needed.
    erase();
    move(5, 1);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    addText(pool[agentList[teamleader]].name, gameLog);
    addText("'s team, consisting of ", gameLog);
    for (i = 0; i < listlength; i++) {
      if (i == teamleader) {
        if (pool[agentList[teamleader]].genderLiberal == GENDER_MALE) {
          addText("himself", gameLog);
        } else if (pool[agentList[teamleader]].genderLiberal == GENDER_FEMALE) {
          addText("herself", gameLog);
        } else {
          addText("xerself", gameLog);
        }
      } else {
        addText(pool[agentList[i]].name, gameLog);
      }
      if (i == listlength - 1) {
        addText(", have finished their secret mission.", gameLog);
      } else if (i == listlength - 2) {
        addText(", and ", gameLog);
      } else {
        addText(", ", gameLog);
      }
    }
    gameLog.nextMessage();
    await acknowledgeRaw();
    // Difficulty increases with the number of different missions that have been completed
    i = 0;
    masterdifficulty = 0;
    for (; i < SKILLNUM; i++) {
      if (necDefeats[i] != 0) {
        masterdifficulty++;
      }
    }
    if (masterdifficulty == 0) {
      masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 5;
    } else if (masterdifficulty == 1) {
      masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 4;
    } else if (masterdifficulty < 4) {
      masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 3;
    } else if (masterdifficulty < 8) {
      masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 2;
    } else if (masterdifficulty < 16) {
      masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame - 1;
    } else {
      masterdifficulty = DIFFICULTY_SUPERHEROIC + isendgame;
    }
    // Missions you've already done are easier.
    if (necDefeats[missionskill] != 0 && isendgame == 0) {
      masterdifficulty -= 2;
    }
    // Each agent makes two rolls: a skill roll, and a combat roll. The skill roll takes into account the aforementioned bonuses due to juice and character class.
    i = 0;
    bestmissionskillresult = 0;
    bestattackskillresult = 0;
    for (; i < listlength; i++) {
      final Attack? attackUsed = pool[agentList[i]].getWeapon().getAttack(
        false,
        false,
        false,
      );
      final weaponskill = attackUsed?.skill ?? SKILL_HANDTOHAND;
      skillRolls[i] = pool[agentList[i]].skillRoll(missionskill) + bonusList[i];
      combatRolls[i] = pool[agentList[i]].skillRoll(weaponskill);
      dodgeRolls[i] = pool[agentList[i]].skillRoll(SKILL_DODGE);
      if (skillRolls[i] > bestmissionskillresult) {
        bestmissionskillresult = skillRolls[i];
      }
      if (combatRolls[i] > bestattackskillresult) {
        bestattackskillresult = combatRolls[i];
      }
      if (dodgeRolls[i] > bestdodgeskillresult) {
        bestdodgeskillresult = dodgeRolls[i];
      }
    }
    // Note that success can still be reversed if no agents survive.
    if (bestmissionskillresult >= masterdifficulty &&
        bestattackskillresult >= masterdifficulty - 4 &&
        bestdodgeskillresult >= masterdifficulty - 8) {
      successful = 1;
    } else {
      successful = 0;
    }
    // Now, we see if any agents died, and train those that survived.
    i = 0;
    casualties = 0;
    survivors = 0;
    for (; i < listlength; i++) {
      // If mission is successful, you can survive either by killing the threat before it kills you, or by dodging it.
      if (successful != 0) {
        if (combatRolls[i] >= masterdifficulty - 4) {
          mysurvival = 1;
        } else if (dodgeRolls[i] >= masterdifficulty - 4) {
          mysurvival = 1;
        } else {
          mysurvival = 0;
        }
      } else {
        if (combatRolls[i] >= masterdifficulty - 4) {
          if (dodgeRolls[i] >= masterdifficulty - 4) {
            mysurvival = 1;
          } else {
            mysurvival = 0;
          }
        } else if (dodgeRolls[i] >= masterdifficulty) {
          mysurvival = 1;
        } else {
          mysurvival = 0;
        }
      }
      // Live or dead?
      if (mysurvival != 0) {
        // Survived! Train up!
        final Attack? attackUsed = pool[agentList[i]].getWeapon().getAttack(
          false,
          false,
          false,
        );
        final weaponskill = attackUsed?.skill ?? SKILL_HANDTOHAND;
        survivors++;
        pool[agentList[i]].train(missionskill, 30 * (1 + successful), 99);
        pool[agentList[i]].train(weaponskill, 10 * (2 + successful), 99);
        pool[agentList[i]].train(SKILL_DODGE, 12 * (2 + successful), 99);
        addJuice(pool[agentList[i]], 50, 1000);
      } else {
        // Time to play Chopin (or Taps)
        int headprob = 2;
        int heartprob = 3;
        int exanguine = 2;
        int burning = 1;
        int randomint = 0;
        deadAgents ??= List<int>.filled(listlength, 0);

        deadAgents[casualties] = pool[agentList[i]].id;
        casualties++;
        // Scenarios
        switch (missionskill) {
          case SKILL_SCIENCE:
          case SKILL_RELIGION:
          case SKILL_TEACHING:
          case SKILL_TAILORING:
            heartprob += 6;
          case SKILL_SEDUCTION:
          case SKILL_PERSUASION:
          case SKILL_BUSINESS:
            heartprob += 2;
            headprob += 2;
            exanguine += 2;
          case SKILL_COMPUTERS:
          case SKILL_PSYCHOLOGY:
          case SKILL_SECURITY:
          case SKILL_FIRSTAID:
          case SKILL_STREETSENSE:
          case SKILL_STEALTH:
            headprob += 6;
          case SKILL_DRIVING:
            heartprob += 2;
            exanguine += 2;
            burning += 4;
          default:
            break;
        }
        if (teamleader == i) {
          exanguine ~/= 2;
        }
        headprob +=
            pool[agentList[i]].getAttribute(ATTRIBUTE_INTELLIGENCE, false) ~/ 2;
        heartprob +=
            pool[agentList[i]].getAttribute(ATTRIBUTE_HEALTH, false) ~/ 2;
        exanguine *= 2;
        burning *= 2;
        randomint = rng.draw(headprob + heartprob + exanguine + burning);
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        move(ymark, 1);
        ymark++;
        if (randomint < headprob) {
          addText(pool[agentList[i]].name, gameLog);
          addText(" was caught by surprise and shot in the forehead.", gameLog);
          pool[agentList[i]].alive = false;
          pool[agentList[i]].blood = 0;
          await pool[agentList[i]].die();
          if (pool[agentList[i]].type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(
              tvLeaderDiesStory(pool[agentList[i]], TVDEATH_SECRET_SHOT_HEAD)!,
            );
          }
        } else if (randomint < headprob + heartprob) {
          addText(pool[agentList[i]].name, gameLog);
          addText(
            " was shot in the heart in the heat of the main confrontation.",
            gameLog,
          );
          pool[agentList[i]].alive = false;
          pool[agentList[i]].blood = 0;
          await pool[agentList[i]].die();
          if (pool[agentList[i]].type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(
              tvLeaderDiesStory(pool[agentList[i]], TVDEATH_SECRET_SHOT_HEART)!,
            );
          }
        } else if (randomint < headprob + heartprob + exanguine) {
          addText(pool[agentList[i]].name, gameLog);
          addText(
            " suffered multiple shooting and other injuries, and eventually died of them.",
            gameLog,
          );
          pool[agentList[i]].alive = false;
          pool[agentList[i]].blood = 0;
          await pool[agentList[i]].die();
          if (pool[agentList[i]].type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(
              tvLeaderDiesStory(pool[agentList[i]], TVDEATH_SECRET_BLEDOUT)!,
            );
          }
        } else {
          addText(pool[agentList[i]].name, gameLog);
          addText(" was cooked alive in an explosion", gameLog);
          pool[agentList[i]].alive = false;
          pool[agentList[i]].blood = 0;
          await pool[agentList[i]].die();
          if (pool[agentList[i]].type == CREATURE_TERRAVITAE_LEADER) {
            newsStories.add(
              tvLeaderDiesStory(pool[agentList[i]], TVDEATH_SECRET_BURNED)!,
            );
          }
        }
        gameLog.nextMessage();
        await readKey();
      }
    }
    // If no survivors, then retroactively mission is a failure
    if (survivors == 0) {
      successful = 0;
    }
    ymark++;
    if (ymark > 18) {
      ymark = 10;
    }
    move(ymark, 1);
    ymark += 2;
    if (successful != 0) {
      if (casualties != 0) {
        setColor(COLOR_CYAN, COLOR_BLACK, true, false);
        addText("Despite the casualties, ", gameLog);
        addText(pool[agentList[teamleader]].name, gameLog);
        addText("'s team was able to complete the mission! ", gameLog);
      } else {
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        addText(pool[agentList[teamleader]].name, gameLog);
        addText("'s team has achieved an amazing success! ", gameLog);
      }
      // Most important step: harm the NEC!
      // Only regular missions advance the per-skill counters.
      if (isendgame == 0) necDefeats[missionskill]++;
      // Loot and NEC defeats begin here
      lootlist[LOOT_TERRAVITAESECRETS] = 2;
      i = 0;
      j = 0;
      for (; i < SKILLNUM; i++) {
        if (necDefeats[i] != 0) {
          j++;
        }
      }
      if (rng.draw(16) < j - 4) {
        lootlist[LOOT_NEC_REPORTS]++;
      }
      switch (missionId) {
        case SKILL_SCIENCE:
          addText(
            "An endangered species has been saved, and the evil poachers will never threaten another again!",
            gameLog,
          );
          changePublicOpinion(VIEW_BIODIVERSITY, 25, 1, 100);
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_FOOD] = 1;
          settinglist[VIEW_CONSERVATIVECRIMESQUAD] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_FANTASY] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
          lootlist[LOOT_RESEARCHFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get Mafia exotic animal smugglers a little riled up.",
          );
          offendedMafia++;
          factionArmyWeakening(SIEGE_MAFIA, 1);
          await acknowledgeRaw();
        case SKILL_TEACHING:
          addText(
            "A generation of American young people now understand that science and religion need not conflict!",
            gameLog,
          );
          changePublicOpinion(VIEW_RELIGION, 25, 1, 100);
          settinglist[VIEW_RELIGION] = 1;
          settinglist[VIEW_FREESPEECH] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          genrelist[GENRE_SCIFI] = 1;
          lootlist[LOOT_CHURCHFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get Conservative Church pastors a little riled up.",
          );
          offendedChurch++;
          factionArmyWeakening(SIEGE_CHURCH, 1);
          await acknowledgeRaw();
        case SKILL_COMPUTERS:
          addText(
            "Many professional and amateur natural scientists owe you their lives!",
            gameLog,
          );
          changePublicOpinion(VIEW_INTELLIGENCE, 25, 1, 100);
          settinglist[VIEW_INTELLIGENCE] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
          genrelist[GENRE_SPY] = 1;
          lootlist[LOOT_SECRETDOCUMENTS] = 1;
          lootlist[LOOT_INTHQDISK] = 1;
          await acknowledgeRaw();
          addText(" This is bound to get the Government a little riled up.");
          offendedCia++;
          factionArmyWeakening(SIEGE_CIA, 1);
          await acknowledgeRaw();
        case SKILL_PSYCHOLOGY:
          addText(
            "An entire city's population can now see through corporate lies and plan for the future!",
            gameLog,
          );
          changePublicOpinion(VIEW_CORPORATECULTURE, 25, 1, 100);
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_CEOSALARY] = 1;
          settinglist[VIEW_POLLUTION] = 1;
          genrelist[GENRE_NOIR] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPY] = 1;
          lootlist[LOOT_CORPFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get Corporate propagandists a little riled up.",
          );
          offendedAmradio++;
          offendedCablenews++;
          factionArmyWeakening(SIEGE_HICKS, 1);
          await acknowledgeRaw();
        case SKILL_SEDUCTION:
          addText(
            "Instinctively nature-loving people can now live in less fear of reprisal when they procreate more of their kind!",
            gameLog,
          );
          changePublicOpinion(VIEW_SEXUALFREEDOM, 25, 1, 100);
          settinglist[VIEW_SEXUALFREEDOM] = 1;
          settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_PORNOGRAPHY] = 1;
          genrelist[GENRE_ROMANCE] = 1;
          lootlist[LOOT_INTHQDISK] = 1;
          lootlist[LOOT_RESEARCHFILES] = 1;
          lootlist[LOOT_SECRETDOCUMENTS] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get the eugenicist Government a little riled up.",
          );
          offendedCia++;
          factionArmyWeakening(SIEGE_CIA, 1);
          await acknowledgeRaw();
        case SKILL_PERSUASION:
          addText(
            "A small country, but a country, now has the freedom to pursue its own eco-friendly policies!",
            gameLog,
          );
          changePublicOpinion(VIEW_DRUGS, 25, 1, 100);
          settinglist[VIEW_DRUGS] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          genrelist[GENRE_PORNOGRAPHY] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_WAR] = 1;
          lootlist[LOOT_CEOLOVELETTERS] = 1;
          lootlist[LOOT_CEOPHOTOS] = 1;
          lootlist[LOOT_MAFIAFILES] = 1;
          lootlist[LOOT_MAFIAPHOTOS] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get the Mafia and other drug lords a little riled up.",
          );
          offendedMafia++;
          factionArmyWeakening(SIEGE_MAFIA, 1);
          await acknowledgeRaw();
        case SKILL_SECURITY:
          addText(
            "Evil genetics companies will now think twice before deliberately trying to destroy the world!",
            gameLog,
          );
          changePublicOpinion(VIEW_GENETICS, 25, 1, 100);
          settinglist[VIEW_GENETICS] = 1;
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          genrelist[GENRE_WAR] = 1;
          lootlist[LOOT_CEOLOVELETTERS] = 1;
          lootlist[LOOT_CEOPHOTOS] = 1;
          lootlist[LOOT_CEOTAXPAPERS] = 1;
          lootlist[LOOT_CORPFILES] = 1;
          lootlist[LOOT_RESEARCHFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get genetics Corporations a little riled up.",
          );
          offendedCorps++;
          factionArmyWeakening(SIEGE_CORPORATE, 1);
          await acknowledgeRaw();
        case SKILL_RELIGION:
          addText(
            "These pieces of our Native American heritage will never again fall into the wrong hands!",
            gameLog,
          );
          changePublicOpinion(VIEW_AMERINDIANS, 25, 1, 100);
          settinglist[VIEW_AMERINDIANS] = 1;
          settinglist[VIEW_RELIGION] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_FANTASY] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          genrelist[GENRE_WESTERN]++;
          lootlist[LOOT_CHURCHFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get fundamentalist Churches a little riled up.",
          );
          offendedChurch++;
          factionArmyWeakening(SIEGE_CHURCH, 1);
          await acknowledgeRaw();
        case SKILL_STREETSENSE:
          addText(
            "Gangland eugenics no longer poses a threat to the people of that city!",
            gameLog,
          );
          changePublicOpinion(VIEW_LIBERALCRIMESQUADPOS, 25, 1, 100);
          settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
          settinglist[VIEW_GENETICS] = 1;
          settinglist[VIEW_SUPERHUMANS] = 1;
          genrelist[GENRE_NOIR] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          lootlist[LOOT_MAFIAFILES] = 1;
          lootlist[LOOT_RESEARCHFILES] = 1;
          await acknowledgeRaw();
          addText(" This is bound to get various Gangs a little riled up.");
          offendedGangs++;
          factionArmyWeakening(SIEGE_GANGS, 1);
          await acknowledgeRaw();
        case SKILL_FIRSTAID:
          addText(
            "Those megafauna are safe, and now, so is their habitat!",
            gameLog,
          );
          changePublicOpinion(VIEW_ANIMALRESEARCH, 25, 1, 100);
          settinglist[VIEW_ANIMALRESEARCH] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPY] = 1;
          lootlist[LOOT_MAFIAFILES] = 1;
          lootlist[LOOT_MAFIAPHOTOS] = 1;
          lootlist[LOOT_RESEARCHFILES] = 1;
          await acknowledgeRaw();
          addText(" This is bound to get the Mafia a little riled up.");
          offendedMafia++;
          factionArmyWeakening(SIEGE_MAFIA, 1);
          await acknowledgeRaw();
        case SKILL_BUSINESS:
          addText(
            "That country's national parks are safe, and its government more democratic!",
            gameLog,
          );
          changePublicOpinion(VIEW_ELECTIONS, 25, 1, 100);
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_ELECTIONS] = 1;
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_CEOSALARY] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_SPY] = 1;
          lootlist[LOOT_CORPFILES] = 1;
          lootlist[LOOT_MAFIAFILES] = 1;
          await acknowledgeRaw();
          addText(" This is bound to get the Corporations a little riled up.");
          offendedCorps++;
          factionArmyWeakening(SIEGE_CORPORATE, 1);
          await acknowledgeRaw();
        case SKILL_DRIVING:
          addText("We have struck a blow against the armies of evil!", gameLog);
          changePublicOpinion(VIEW_MILITARY, 25, 1, 100);
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_MILITARY] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_WAR] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
          lootlist[LOOT_SECRETDOCUMENTS] = 1;
          lootlist[LOOT_CORPFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get Government interventionists a little riled up.",
          );
          offendedCorps++;
          factionArmyWeakening(SIEGE_CORPORATE, 1);
          await acknowledgeRaw();
        case SKILL_STEALTH:
          addText(
            "An international war criminal whose crimes against nature match those against humanity will threaten the Earth no more!",
          );
          changePublicOpinion(VIEW_UNITEDNATIONS, 25, 1, 100);
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_UNITEDNATIONS] = 1;
          settinglist[VIEW_INTELLIGENCE] = 1;
          settinglist[VIEW_TORTURE] = 1;
          genrelist[GENRE_ACTION] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_WAR] = 1;
          lootlist[LOOT_INTHQDISK] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get the war criminal's Government allies a little riled up.",
          );
          offendedCia++;
          factionArmyWeakening(SIEGE_CIA, 1);
          await acknowledgeRaw();
        case SKILL_TAILORING:
          addText(
            "Yes, human athletes are part of nature, despite what the Conservative media may want!",
          );
          changePublicOpinion(VIEW_ATHLETICS, 25, 1, 100);
          settinglist[VIEW_ATHLETICS] = 1;
          settinglist[VIEW_SEXUALFREEDOM] = 1;
          settinglist[VIEW_WOMEN] = 1;
          genrelist[GENRE_ACTION] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_PORNOGRAPHY] = 1;
          lootlist[LOOT_AMRADIOFILES] = 1;
          lootlist[LOOT_CABLENEWSFILES] = 1;
          lootlist[LOOT_RESEARCHFILES] = 1;
          await acknowledgeRaw();
          addText(
            " This is bound to get Conservative Athletes a little riled up.",
          );
          offendedSportsteams++;
          factionArmyWeakening(SIEGE_SPORTSTEAMS, 1);
          await acknowledgeRaw();
        case SKILLNUM:
          addText(
            "The New Earth Conspiracy lies defeated! A new age now begins in which human beings live as part of nature, and life on Earth is free to reach for the stars!",
            gameLog,
          );
          move(ymark, 1);
          ymark++;
          addText(
            "A new general election will be held in honor of your success.",
            gameLog,
          );
          for (i = 0; i < VIEWNUM; i++) {
            switch (i) {
              case VIEW_GUNCONTROL:
              case VIEW_MILITARY:
                attitude[i] = 0;
              case VIEW_AMRADIO:
              case VIEW_CABLENEWS:
                attitude[i] = 25;
              default:
                attitude[i] = 100;
            }
          }
          for (i = 0; i < LAWNUM; i++) {
            switch (i) {
              case LAW_GUNCONTROL:
              case LAW_MILITARY:
              case LAW_NUCLEARPOWER:
                laws[i] = -2;
              default:
                laws[i] = 2;
            }
          }
          autoElection = 15;
          houseStalin = 0;
          houseLiberal = 0;
          senateStalin = 0;
          senateLiberal = 0;
          primaryLiberal = 0;
          primaryConservative = 0;
          presStalin = 0;
          presLiberal = 0;
          await readKey();
          await elections(1, 1);
          music.play(MUSIC_VICTORY);
          await liberalAgenda(2);
          saveHighScore(END_TRUEWON);
          await resetGame();
          await viewHighScores(MUSIC_OFF);
          endGame(0);
        default:
          break;
      }
      move(ymark, 1);
      ymark++;
      await acknowledgeRaw();
      i = 0;
      lootcounter = 0;
      for (; i < LOOTNUM; i++) {
        lootcounter += lootlist[i];
      }
      lootcounter = rng.draw(lootcounter);
      for (i = 0; i < LOOTNUM; i++) {
        if (lootcounter < lootlist[i]) {
          lootlist[i] = -1;
          break;
        } else {
          lootcounter -= lootlist[i];
        }
      }
      Item? newloot;
      for (i = 0; i < LOOTNUM; i++) {
        if (lootlist[i] < 0) {
          switch (i) {
            case LOOT_AMRADIOFILES:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_AMRADIOFILES")],
                1,
              );
              addText(
                "The expedition brought back damning files that will surely embarrass AM radio studios!",
              );
            case LOOT_CABLENEWSFILES:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CABLENEWSFILES")],
                1,
              );
              addText(
                "The expedition brought back damning files that will surely embarrass cable news studios!",
              );
            case LOOT_CEOLOVELETTERS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CEOLOVELETTERS")],
                1,
              );
              addText(
                "The expedition brings back love letters from the evil corporate CEO! ",
                gameLog,
              );
            case LOOT_CEOPHOTOS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CEOPHOTOS")],
                1,
              );
              addText(
                "The expedition brings back compromising photographics of the evil corporate CEO! ",
                gameLog,
              );
            case LOOT_CEOTAXPAPERS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CEOTAXPAPERS")],
                1,
              );
              addText(
                "The expedition brings back incriminating reports of the evil corporate CEO's taxes in his native country! ",
                gameLog,
              );
            case LOOT_CHURCHFILES:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CHURCHFILES")],
                1,
              );
              addText(
                "The expedition brings back comepelling evidence of hypocricy by mainstream churches! ",
                gameLog,
              );
            case LOOT_CORPFILES:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_CORPFILES")],
                1,
              );
              addText(
                "The expedition brings back incriminating files from a corporate office within the United States! ",
                gameLog,
              );
            case LOOT_INTHQDISK:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_INTHQDISK")],
                1,
              );
              addText(
                "The expedition recovers a disk full of files describing detailed wrong doing by agents within the U.S. government! ",
                gameLog,
              );
            case LOOT_MAFIAFILES:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_MAFIAFILES")],
                1,
              );
              addText(
                "The expedition recovers a page of orders left behind by the organized crime syndicate behind the conspiracy that your agents defeated! ",
                gameLog,
              );
            case LOOT_MAFIAPHOTOS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_MAFIAPHOTOS")],
                1,
              );
              addText(
                "The expedition recovers photographs of a defeated crime boss' illicit activities! ",
                gameLog,
              );
            case LOOT_NEC_REPORTS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_NEC_REPORTS")],
                1,
              );
              addText(
                "In addition, our heroes have brought back evidence of a globe-spanning conspiracy that will shatter the world's perceptions of... everything! ",
                gameLog,
              );
            case LOOT_RESEARCHFILES:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_RESEARCHFILES")],
                1,
              );
              addText(
                "In addition, your agents bring back scientific reports providing damning evidence of the villains of your adventure's wrongdoing! ",
                gameLog,
              );
            case LOOT_SECRETDOCUMENTS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_SECRETDOCUMENTS")],
                1,
              );
              addText(
                "The expedition recovers a dossier of secret files from the deep state within the U.S. government! ",
                gameLog,
              );
            case LOOT_TERRAVITAESECRETS:
              newloot = Loot(
                this,
                lootTypes[lootTypeIndex("LOOT_TERRAVITAESECRETS")],
                1,
              );
              addText(pool[agentList[teamleader]].name, gameLog);
              addText(
                " has also brought back a record of Terra Vitae activities, ready for the Liberal Guardian!",
                gameLog,
              );
            default:
              erase();
              addText("complete_secret_mission: loot index ");
              addText(i);
              addText(" not recognized.");
              await readKey();
          }
          locations[pool[agentList[teamleader]].base].loot.add(newloot!);
          await acknowledgeRaw("Secret mission loot: ${newloot.getName()}.");
        }
      }
      // Weaken the NEC's corrupting influence!
      changePublicOpinion(VIEW_TERRAVITAE, 25, 1, 100);
      // Bond girls for everybody!
      for (i = 0; i < listlength; i++) {
        if (!pool[agentList[i]].alive) continue;
        if (pool[agentList[i]].hireId < 0) {
          bondgirlchance = 100;
        } else if (pool[agentList[i]].type == CREATURE_TERRAVITAE_LEADER) {
          bondgirlchance = 100;
        } else {
          bondgirlchance = 50;
        }
        if (skillRolls[i] > bestmissionskillresult) {
          bondgirlchance += 100;
        }
        if (combatRolls[i] > bestattackskillresult) {
          bondgirlchance += 50;
        }
        if (dodgeRolls[i] > bestdodgeskillresult) {
          bondgirlchance += 25;
        }
        bondgirlchance =
            (bondgirlchance / (1.0 + math.sqrt(necDefeats[missionskill])))
                .truncate();
        if (rng.draw(100) < bondgirlchance) {
          await createBondGirl(pool[agentList[i]], missionskill);
        }
      }
    } else {
      setColor(COLOR_RED, COLOR_BLACK, true, false);
      addText(pool[agentList[teamleader]].name, gameLog);
      addText("'s team's mission was a failure.", gameLog);
      switch (missionId) {
        case SKILL_SCIENCE:
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_FOOD] = 1;
          settinglist[VIEW_CONSERVATIVECRIMESQUAD] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_FANTASY] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
        case SKILL_TEACHING:
          settinglist[VIEW_RELIGION] = 1;
          settinglist[VIEW_FREESPEECH] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          genrelist[GENRE_SCIFI] = 1;
        case SKILL_COMPUTERS:
          settinglist[VIEW_INTELLIGENCE] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
          genrelist[GENRE_SPY] = 1;
        case SKILL_PSYCHOLOGY:
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_CEOSALARY] = 1;
          settinglist[VIEW_POLLUTION] = 1;
          genrelist[GENRE_NOIR] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPY] = 1;
        case SKILL_SEDUCTION:
          settinglist[VIEW_SEXUALFREEDOM] = 1;
          settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_PORNOGRAPHY] = 1;
          genrelist[GENRE_ROMANCE] = 1;
        case SKILL_PERSUASION:
          settinglist[VIEW_DRUGS] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_INTELLIGENCE] = 1;
          genrelist[GENRE_PORNOGRAPHY] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_WAR] = 1;
        case SKILL_SECURITY:
          settinglist[VIEW_GENETICS] = 1;
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          genrelist[GENRE_WAR] = 1;
        case SKILL_RELIGION:
          settinglist[VIEW_AMERINDIANS] = 1;
          settinglist[VIEW_RELIGION] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
          genrelist[GENRE_FANTASY] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
          genrelist[GENRE_WESTERN]++;
        case SKILL_STREETSENSE:
          settinglist[VIEW_LIBERALCRIMESQUADPOS] = 1;
          settinglist[VIEW_GENETICS] = 1;
          settinglist[VIEW_SUPERHUMANS] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SUPERHERO] = 1;
        case SKILL_FIRSTAID:
          settinglist[VIEW_ANIMALRESEARCH] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_SCIFI] = 1;
          genrelist[GENRE_SPY] = 1;
        case SKILL_BUSINESS:
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_ELECTIONS] = 1;
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_CEOSALARY] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_SPY] = 1;
        case SKILL_DRIVING:
          settinglist[VIEW_CORPORATECULTURE] = 1;
          settinglist[VIEW_MILITARY] = 1;
          genrelist[GENRE_SPY] = 1;
          genrelist[GENRE_WAR] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
        case SKILL_STEALTH:
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_UNITEDNATIONS] = 1;
          settinglist[VIEW_INTELLIGENCE] = 1;
          settinglist[VIEW_TORTURE] = 1;
          genrelist[GENRE_ACTION] = 1;
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_SPY] = 1;
        case SKILL_TAILORING:
          settinglist[VIEW_ATHLETICS] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_SEXUALFREEDOM] = 1;
          settinglist[VIEW_WOMEN] = 1;
          genrelist[GENRE_ACTION] = 1;
          genrelist[GENRE_PORNOGRAPHY] = 1;
          genrelist[GENRE_SPACEOPERA] = 1;
        case SKILLNUM:
          genrelist[GENRE_ADVENTURE] = 1;
          genrelist[GENRE_DISASTER] = 1;
          genrelist[GENRE_SPY] = 2;
          genrelist[GENRE_SCIFI] = 2;
          genrelist[GENRE_SUPERHERO] = 2;
          genrelist[GENRE_PORNOGRAPHY] = 2;
          genrelist[GENRE_SPACEOPERA] = 2;
          genrelist[GENRE_WAR] = 1;
          genrelist[GENRE_WESTERN] = 1;
          settinglist[VIEW_BIODIVERSITY] = 1;
          settinglist[VIEW_AMERINDIANS] = 1;
          settinglist[VIEW_SEXUALFREEDOM] = 1;
          settinglist[VIEW_SUPERHUMANS] = 1;
          settinglist[VIEW_RELIGION] = 1;
      }
    }
    gameLog.nextMessage();
    await acknowledgeRaw(
      "${pool[agentList[teamleader]].name}'s secret mission ${successful != 0 ? 'succeeded' : 'failed'}. Casualties: $casualties.",
    );
    // Mark the dead agents to nuke
    for (i = 0; i < casualties; i++) {
      for (j = 0; j.toUnsigned(32) < pool.length; j++) {
        if (deadAgents![i] == pool[j].id) {
          pool[j].secretMission = -1;
        }
      }
    }
    // Move returning agents to homeless shelter if current safehouse is besieged.
    for (i = 0; i < listlength; i++) {
      if (locations[pool[agentList[i]].base].siege.siege != 0) {
        pool[agentList[i]].base = findHomelessShelterFor(pool[agentList[i]]);
      }
      pool[agentList[i]].location = pool[agentList[i]].base;
      pool[agentList[i]].activity.type = ACTIVITY_NONE;
    }
    // Inspire movies
    if (successful != 0) {
      if (casualties != 0) {
        moviealignment = ALIGN_LIBERAL;
      } else {
        moviealignment = ALIGN_ELITELIBERAL;
      }
    } else {
      moviealignment = ALIGN_ARCHCONSERVATIVE;
    }
    for (i = 0; i < VIEWNUM; i++) {
      for (j = 0; j < GENRENUM; j++) {
        if (settinglist[i] != 0 && genrelist[j] != 0) {
          await checkMovieInspiration(
            10,
            j,
            VIEW_TERRAVITAE,
            i,
            moviealignment,
            INSPIRATION_SECRETMISSION,
            -1,
            1,
          );
        }
      }
    }
  }

  Future<void> createBondGirl(Creature? myAgent, int missionskill) async {
    final bondGirl = Creature(this);
    final typelist = List<int>.filled(20, 0);
    int listlength = 0;
    int i = 0;
    int likesmen = 0;
    int likeswomen = 0;
    int likesme = 0;
    int issmart = 0;
    int ishealthy = 0;
    int ispersonable = 0;
    for (i = 0; i < 20; i++) {
      typelist[i] = -1;
    }
    // Scoring: each Bond Girl counts toward defeating the NEC!
    necDefeats[missionskill]++;
    switch (missionskill) {
      case SKILL_SCIENCE:
        typelist[0] = CREATURE_SCIENTIST_EMINENT;
        typelist[1] = CREATURE_SCIENTIST_LABTECH;
        typelist[2] = CREATURE_AMERINDIAN_SHAMAN;
        typelist[3] = CREATURE_COLLEGESTUDENT;
        typelist[4] = CREATURE_GRADUATESTUDENT;
        typelist[5] = CREATURE_TERRAVITAE_STUDENT;
        typelist[6] = CREATURE_AGENT;
        typelist[7] = CREATURE_MERC;
        typelist[8] = CREATURE_MAFIA_HITMAN;
        typelist[9] = CREATURE_SUPERHERO;
        typelist[10] = CREATURE_MAFIA_YOYIMBO;
        listlength = 11;
        issmart = 1;
        ishealthy = 1;
      case SKILL_TEACHING:
        typelist[0] = CREATURE_TEACHER;
        typelist[1] = CREATURE_COLLEGESTUDENT;
        typelist[2] = CREATURE_GRADUATESTUDENT;
        typelist[3] = CREATURE_SCIENTIST_LABTECH;
        typelist[4] = CREATURE_SCIENTIST_EMINENT;
        typelist[5] = CREATURE_PRIEST;
        typelist[6] = CREATURE_NUN;
        listlength = 7;
        issmart = 1;
        ispersonable = 1;
      case SKILL_COMPUTERS:
        typelist[0] = CREATURE_COLLEGESTUDENT;
        typelist[1] = CREATURE_GRADUATESTUDENT;
        typelist[2] = CREATURE_SCIENTIST_LABTECH;
        typelist[3] = CREATURE_SCIENTIST_EMINENT;
        typelist[4] = CREATURE_TEACHER;
        typelist[5] = CREATURE_AGENT;
        typelist[6] = CREATURE_SECRET_SERVICE;
        typelist[7] = CREATURE_PROGRAMMER;
        issmart = 1;
        ishealthy = 1;
        if (endGameState > 0 && endGameState < ENDGAME_CCS_DEFEATED) {
          typelist[8] = CREATURE_CCS_VIGILANTE;
          typelist[9] = CREATURE_CCS_SNIPER;
          listlength = 10;
        } else {
          listlength = 8;
        }
      case SKILL_PSYCHOLOGY:
        typelist[0] = CREATURE_CRITIC_ART;
        typelist[1] = CREATURE_CRITIC_MUSIC;
        typelist[2] = CREATURE_WORKER_SECRETARY;
        typelist[3] = CREATURE_CLERK;
        typelist[4] = CREATURE_CORPORATE_MANAGER;
        typelist[5] = CREATURE_TELEMARKETER;
        typelist[6] = CREATURE_CARSALESMAN;
        typelist[7] = CREATURE_RADIOPERSONALITY;
        typelist[8] = CREATURE_NEWSANCHOR;
        typelist[9] = CREATURE_PSYCHOLOGIST;
        listlength = 10;
        ispersonable = 1;
      case SKILL_SEDUCTION:
        typelist[0] = CREATURE_TERRAVITAE_AGENT;
        typelist[1] = CREATURE_TERRAVITAE_STUDENT;
        typelist[2] = CREATURE_TERRAVITAE_SPOUSE;
        typelist[3] = CREATURE_GROOM;
        typelist[4] = CREATURE_BRIDE;
        typelist[5] = CREATURE_ATHLETE;
        typelist[6] = CREATURE_YOGAINSTRUCTOR;
        typelist[7] = CREATURE_HIPPIE;
        typelist[8] = CREATURE_SUPERHERO;
        typelist[9] = CREATURE_SUPERCRIMINAL;
        listlength = 10;
        issmart = 1;
        ishealthy = 1;
      case SKILL_PERSUASION:
        typelist[0] = CREATURE_SOLDIER;
        typelist[1] = CREATURE_MILITARYOFFICER;
        typelist[2] = CREATURE_COP;
        typelist[3] = CREATURE_GANGUNIT;
        typelist[4] = CREATURE_MAFIA_LADY;
        typelist[5] = CREATURE_MAFIA_HITMAN;
        typelist[6] = CREATURE_MERC;
        typelist[7] = CREATURE_SWAT;
        typelist[8] = CREATURE_MILITARYPOLICE;
        listlength = 9;
        ishealthy = 1;
      case SKILL_SECURITY:
        typelist[0] = CREATURE_SCIENTIST_LABTECH;
        typelist[1] = CREATURE_SCIENTIST_EMINENT;
        typelist[2] = CREATURE_MAFIA_LADY;
        typelist[3] = CREATURE_MAFIA_HITMAN;
        typelist[4] = CREATURE_MERC;
        typelist[5] = CREATURE_GANGMEMBER;
        typelist[6] = CREATURE_SUPERHERO;
        typelist[7] = CREATURE_TERRAVITAE_AGENT;
        typelist[8] = CREATURE_SECURITYGUARD;
        listlength = 9;
        issmart = 1;
      case SKILL_RELIGION:
        typelist[0] = CREATURE_AMERINDIAN_CITIZEN;
        typelist[1] = CREATURE_AMERINDIAN_SHAMAN;
        typelist[2] = CREATURE_SCIENTIST_EMINENT;
        typelist[3] = CREATURE_SCIENTIST_LABTECH;
        typelist[4] = CREATURE_AGENT;
        typelist[5] = CREATURE_THIEF;
        typelist[6] = CREATURE_MILITARYOFFICER;
        typelist[7] = CREATURE_SOLDIER;
        typelist[8] = CREATURE_MILITARYPOLICE;
        listlength = 9;
        issmart = 1;
      case SKILL_STREETSENSE:
        typelist[0] = CREATURE_MAFIA_HITMAN;
        typelist[1] = CREATURE_MAFIA_LADY;
        typelist[2] = CREATURE_GANGMEMBER;
        typelist[3] = CREATURE_COP;
        typelist[4] = CREATURE_GANGUNIT;
        typelist[5] = CREATURE_SCIENTIST_LABTECH;
        typelist[6] = CREATURE_THIEF;
        typelist[7] = CREATURE_SWAT;
        typelist[8] = CREATURE_DOCTOR;
        typelist[9] = CREATURE_NURSE;
        typelist[10] = CREATURE_MAFIA_YOYIMBO;
        listlength = 11;
        ishealthy = 1;
      case SKILL_FIRSTAID:
        typelist[0] = CREATURE_SCIENTIST_LABTECH;
        typelist[1] = CREATURE_SCIENTIST_EMINENT;
        typelist[2] = CREATURE_DOCTOR;
        typelist[3] = CREATURE_NURSE;
        // The following are a reference to the plot of On Her Majesty's Secret Service (1969), where this is the villain's plot - hopefully, your wife will stay with you and not get shot in the peach!
        typelist[4] = CREATURE_AGENT;
        typelist[5] = CREATURE_MAFIA_LADY;
        listlength = 6;
        ispersonable = 1;
      case SKILL_BUSINESS:
        typelist[0] = CREATURE_CORPORATE_MANAGER;
        typelist[1] = CREATURE_WORKER_SECRETARY;
        typelist[2] = CREATURE_COP;
        typelist[3] = CREATURE_MERC;
        typelist[4] = CREATURE_SOLDIER;
        typelist[5] = CREATURE_MILITARYOFFICER;
        typelist[6] = CREATURE_AGENT;
        typelist[7] = CREATURE_SWAT;
        typelist[8] = CREATURE_MAFIA_HITMAN;
        typelist[9] = CREATURE_MAFIA_LADY;
        typelist[10] = CREATURE_MAFIA_YOYIMBO;
        listlength = 11;
        ispersonable = 1;
      case SKILL_DRIVING:
        typelist[0] = CREATURE_AGENT;
        typelist[1] = CREATURE_SOLDIER;
        typelist[2] = CREATURE_MILITARYOFFICER;
        typelist[3] = CREATURE_POWERSOLDIER;
        typelist[4] = CREATURE_SUPERHERO;
        typelist[5] = CREATURE_SEAL;
        typelist[6] = CREATURE_MERC;
        typelist[7] = CREATURE_MAFIA_YOYIMBO;
        listlength = 8;
        ishealthy = 1;
      case SKILL_STEALTH:
        typelist[0] = CREATURE_AGENT;
        typelist[1] = CREATURE_AGENCYASSASSIN;
        typelist[2] = CREATURE_THIEF;
        typelist[3] = CREATURE_TERRAVITAE_AGENT;
        typelist[4] = CREATURE_SUPERHERO;
        typelist[5] = CREATURE_SUPERCRIMINAL;
        typelist[6] = CREATURE_MILITARYOFFICER;
        typelist[7] = CREATURE_SEAL;
        typelist[8] = CREATURE_MAFIA_YOYIMBO;
        listlength = 9;
        issmart = 1;
      case SKILL_TAILORING:
        typelist[0] = CREATURE_ATHLETE;
        typelist[1] = CREATURE_YOGAINSTRUCTOR;
        typelist[2] = CREATURE_COLLEGESTUDENT;
        typelist[3] = CREATURE_GRADUATESTUDENT;
        typelist[4] = CREATURE_TERRAVITAE_STUDENT;
        typelist[5] = CREATURE_TERRAVITAE_SPOUSE;
        typelist[6] = CREATURE_FOOTBALLCOACH;
        typelist[7] = CREATURE_CAMERAMAN;
        typelist[8] = CREATURE_NEWSANCHOR;
        typelist[9] = CREATURE_JOURNALIST;
        typelist[10] = CREATURE_CHEERLEADER;
        listlength = 11;
        ishealthy = 1;
    }
    await makeCreature(bondGirl, typelist[rng.draw(listlength)]);
    // Do I like men, women, or both?
    // Step one: check my existing lovers
    for (i = 0; i.toUnsigned(32) < pool.length; i++) {
      if (myAgent!.flag & CREATUREFLAG_LOVESLAVE != 0 &&
          pool[i].id == myAgent.hireId) {
        likesme = 1;
      } else if (pool[i].flag & CREATUREFLAG_LOVESLAVE != 0 &&
          pool[i].hireId == myAgent.id) {
        likesme = 1;
      } else {
        likesme = 0;
      }
      if (likesme != 0) {
        if (pool[i].genderLiberal == GENDER_MALE) {
          likesmen = 1;
        } else if (pool[i].genderLiberal == GENDER_FEMALE) {
          likeswomen = 1;
        }
      }
    }
    // I am single - 80% heterosexual, 10% homosexual, 10% bisexual
    if (likesmen == 0 && likeswomen == 0) {
      if (rng.draw(5) == 0) {
        if (rng.draw(2) == 0) {
          likeswomen = 1;
          likesmen = 1;
        } else {
          if (myAgent!.genderLiberal == GENDER_MALE) {
            likesmen = 1;
          } else if (myAgent.genderLiberal == GENDER_FEMALE) {
            likeswomen = 1;
          } else {
            likeswomen = 1;
            likesmen = 1;
          }
        }
      } else {
        if (myAgent!.genderLiberal == GENDER_FEMALE) {
          likesmen = 1;
        } else if (myAgent.genderLiberal == GENDER_MALE) {
          likeswomen = 1;
        } else {
          likeswomen = 1;
          likesmen = 1;
        }
      }
    }
    // Some creature types are incompatible with some genders - fix this now
    if (likesmen == 0 && bondGirl.type == CREATURE_GROOM) {
      await makeCreature(bondGirl, CREATURE_BRIDE);
    } else if (likeswomen == 0 && bondGirl.type == CREATURE_BRIDE) {
      await makeCreature(bondGirl, CREATURE_GROOM);
    } else if (likeswomen == 0 && bondGirl.type == CREATURE_MAFIA_LADY) {
      await makeCreature(bondGirl, CREATURE_MAFIA_HITMAN);
    } else if (likeswomen == 0 && bondGirl.type == CREATURE_NUN) {
      await makeCreature(bondGirl, CREATURE_PRIEST);
    }
    // Set the companion's gender
    if (likesmen == 0 && bondGirl.genderConservative == GENDER_MALE) {
      bondGirl.genderConservative = bondGirl.genderLiberal = GENDER_FEMALE;
    } else if (likeswomen == 0 &&
        bondGirl.genderConservative == GENDER_FEMALE) {
      bondGirl.genderConservative = bondGirl.genderLiberal = GENDER_MALE;
    }
    // Age
    if (myAgent!.age < 30) {
      if (bondGirl.age > 30) {
        bondGirl.age = 20 + rng.draw(10);
      }
    } else {
      bondGirl.age = rng.draw(15) + myAgent.age - 10;
    }
    // Stats
    if (issmart != 0 &&
        bondGirl.getAttribute(ATTRIBUTE_INTELLIGENCE, false) < 8) {
      bondGirl.setAttribute(
        ATTRIBUTE_INTELLIGENCE,
        6 + rng.draw(4) < bondGirl.getAttribute(ATTRIBUTE_INTELLIGENCE, false)
            ? bondGirl.getAttribute(ATTRIBUTE_INTELLIGENCE, false)
            : 6 + rng.draw(4),
      );
    }
    if (ishealthy != 0 && bondGirl.getAttribute(ATTRIBUTE_HEALTH, false) < 8) {
      bondGirl.setAttribute(
        ATTRIBUTE_HEALTH,
        6 + rng.draw(4) < bondGirl.getAttribute(ATTRIBUTE_HEALTH, false)
            ? bondGirl.getAttribute(ATTRIBUTE_HEALTH, false)
            : 6 + rng.draw(4),
      );
    }
    if (ispersonable != 0 &&
        bondGirl.getAttribute(ATTRIBUTE_CHARISMA, false) < 8) {
      bondGirl.setAttribute(
        ATTRIBUTE_CHARISMA,
        6 + rng.draw(4) < bondGirl.getAttribute(ATTRIBUTE_CHARISMA, false)
            ? bondGirl.getAttribute(ATTRIBUTE_CHARISMA, false)
            : 6 + rng.draw(4),
      );
    }
    // Always attractive
    await mtSetupRequisiteSkill(bondGirl, SKILL_SEDUCTION, 2 + rng.draw(5));
    await liberalize(bondGirl, false);
    bondGirl.juice = 50;
    bondGirl.nameCreature();
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText(myAgent.name, gameLog);
    addText(" has returned with a lover, ", gameLog);
    addText(bondGirl.name, gameLog);
    addText("!", gameLog);
    gameLog.newline();
    move(2, 0);
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    addText("What name will you use for this ");
    addText(bondGirl.getTypeName());
    addText(" in its presence?");
    move(3, 0);
    addText("If you do not enter anything, their real name will be used.");
    await enterName(
      4,
      0,
      bondGirl.name,
      CREATURE_NAMELEN,
      bondGirl.properName.toString(),
    );
    pool.add(bondGirl);
    await sleeperizePrompt(bondGirl, myAgent, 8);
    await checkForSexualCrimes(myAgent, bondGirl, upperL);
    bondGirl.hireId = myAgent.id;
    bondGirl.flag |= CREATUREFLAG_LOVESLAVE;
    await checkMovieInspiration(
      checkDateForMovieProbability(myAgent, bondGirl, 1),
      await getDatingMovieGenre(4, 1, false, true, myAgent, bondGirl),
      await getMovieViewForCreature(myAgent),
      await getMovieViewForCreature(bondGirl),
      checkDateMovieAlignment(myAgent, bondGirl),
      INSPIRATION_DATING,
      -1,
      1,
    );
  }

  // Returns the id of the child (-1 if no child is conceived).
  Future<int> checkChildConception(Creature? bearer) async {
    int p = 0;
    int p2 = 0;
    int d = 0;
    int d2 = 0;
    if (await checkFertility(bearer) == 0) {
      return -1;
    }
    // Find out if I'm in the active pool or not
    for (p = 0; p.toUnsigned(32) < pool.length; p++) {
      if (pool[p].id == bearer!.id) {
        // Priority 1: people I am dating
        for (d = 0; d.toUnsigned(32) < dates.length; d++) {
          if (p == getPoolCreature(dates[d].macId)) {
            for (d2 = 0; d2.toUnsigned(32) < dates[d].date.length; d2++) {
              if (await checkFertility(dates[d].date[d2]) != 0) {
                return conceiveChild(bearer, dates[d].date[d2]);
              }
            }
            break;
          }
        }
        // Priority 2: my contact if I am a loveslave
        if (bearer.flag & CREATUREFLAG_LOVESLAVE != 0) {
          for (p2 = 0; p2.toUnsigned(32) < pool.length; p2++) {
            if (pool[p2].id == bearer.hireId) {
              if (await checkFertility(pool[p2]) != 0) {
                return conceiveChild(bearer, pool[p2]);
              }
            }
          }
        }
        // Priority 3: my own loveslaves
        for (p2 = 0; p2.toUnsigned(32) < pool.length; p2++) {
          if (pool[p2].hireId == bearer.id) {
            if (pool[p2].flag & CREATUREFLAG_LOVESLAVE != 0) {
              if (await checkFertility(pool[p2]) != 0) {
                return conceiveChild(bearer, pool[p2]);
              }
            }
          }
        }
        // If we get here, we haven't conceived
        return -1;
      }
    }
    // If we have gotten here, then I am not in the pool, and am dating
    for (d = 0; d.toUnsigned(32) < dates.length; d++) {
      for (d2 = 0; d2.toUnsigned(32) < dates[d].date.length; d2++) {
        if (dates[d].date[d2].id == bearer!.id) {
          p = getPoolCreature(dates[d].macId);
          if (p >= 0 && await checkFertility(pool[p]) != 0) {
            return conceiveChild(bearer, pool[p]);
          }
        }
      }
    }
    // If we get here, we haven't conceived
    return -1;
  }

  // Returns 0 if fertility check fails, 1 if succeeds
  Future<int> checkFertility(Creature? me) async {
    int fertilitythreshold = 0;
    // Question 1: am I alive?
    if (!me!.alive) {
      return 0;
    }
    // Preparation for question 2: determine the fertility threshold based on LAW_SEXUALFREEDOM. The more conservative, the less contraception, and the higher rates of pregnancy
    switch (laws[LAW_SEXUALFREEDOM]) {
      case ALIGN_ARCHCONSERVATIVE:
        fertilitythreshold = 200;
      case ALIGN_CONSERVATIVE:
        fertilitythreshold = 250;
      case ALIGN_MODERATE:
        fertilitythreshold = 300;
      case ALIGN_LIBERAL:
        fertilitythreshold = 400;
      case ALIGN_ELITELIBERAL:
        fertilitythreshold = 600;
      default:
        addText("check_fertility: sexual freedom law ");
        addText(laws[LAW_SEXUALFREEDOM]);
        addText(" bad!");
        await readKey();
        return 0;
    }
    // Question 2: am I physically fertile tonight?
    if (rng.draw(fertilitythreshold) >=
        me.getAttribute(ATTRIBUTE_HEALTH, true)) {
      return 0;
    }
    // Question 3: am I in jail or something similar (sleepers and daters exempted)?
    if (me.location < 0) {
      return 0;
    }
    if (me.flag & CREATUREFLAG_SLEEPER == 0 && me.align == ALIGN_LIBERAL) {
      if (locations[me.location].type == SITE_GOVERNMENT_POLICESTATION) {
        return 0;
      }
      if (locations[me.location].type == SITE_GOVERNMENT_COURTHOUSE) {
        return 0;
      }
      if (locations[me.location].type == SITE_GOVERNMENT_PRISON) {
        return 0;
      }
      if (locations[me.location].type == SITE_HOSPITAL_CLINIC) {
        return 0;
      }
      if (locations[me.location].type == SITE_HOSPITAL_UNIVERSITY) {
        return 0;
      }
    }
    // Still not disqualified? Then I'm fertile!
    return 1;
  }

  // Returns the id number of the child
  int conceiveChild(Creature? bearer, Creature? sire) {
    int c = 0;
    int i = 0;
    int currentattribute = 0;
    // Step 1 - one final fertility check. Fail if the bearer is already pregnant!
    for (c = 0; c.toUnsigned(32) < children.length; c++) {
      if (children[c].bearer == bearer!.id) {
        if (children[c].gestation > 0) {
          return -1;
        }
      }
    }
    // Conception time!
    final fetus = Child();
    fetus.sire = sire!.id;
    fetus.bearer = bearer!.id;
    fetus.gestation = 250 + rng.draw(50);
    fetus.birthdayDay = -1;
    fetus.birthdayMonth = -1;
    fetus.age = -1;
    for (i = 0; i < ATTNUM; i++) {
      currentattribute = bearer.getAttribute(i, false);
      currentattribute += sire.getAttribute(i, false);
      currentattribute -= 2;
      // Produce a semi-Gaussian distribution of probability,
      currentattribute += rng.draw(2);
      currentattribute += rng.draw(2);
      currentattribute += rng.draw(2);
      currentattribute += rng.draw(2);
      currentattribute += rng.draw(2);
      // Force into a range of 1-10
      if (currentattribute > 20) {
        currentattribute = 20;
      }
      if (currentattribute < 2) {
        currentattribute = 2;
      }
      fetus.naturalattributes[i] = currentattribute ~/ 2;
    }
    children.add(fetus);
    return children.length - 1;
  }

  bool campaignBirthday(DateTime today, int birthMonth, int birthDay) {
    if (birthMonth == today.month && birthDay == today.day) return true;
    if (today.day != 1 || birthDay < 29) return false;
    // Leap-day anniversaries fall on March 1 in ordinary years. Interpret
    // legacy overflow dates (e.g. January 32) without rewriting old saves.
    final birthday = DateTime.utc(today.year, birthMonth, birthDay);
    return birthday.month == today.month && birthday.day == today.day;
  }

  Future<void> ageChildren(DateTime today) async {
    int c = 0;
    int p = 0;
    int childlost = 0;
    int i = 0;
    final fatherName = FixedText(40);
    final motherName = FixedText(40);
    for (c = children.length - 1; c >= 0; c--) {
      // Housekeeping: clear the names of the parents for each next child
      for (i = 0; i < CREATURE_NAMELEN; i++) {
        fatherName[i] = 0;
        motherName[i] = 0;
      }
      if (children[c].gestation > 0) {
        children[c].gestation--;
        if (children[c].gestation == 210) {
          for (p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (children[c].bearer == pool[p].id) {
              erase();
              setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              move(10, 1);
              addText(pool[p].name, gameLog);
              addText(" is pregnant!", gameLog);
              gameLog.newline();
              await acknowledgeRaw(screen.text(8, 11));
              for (int s = 0; s.toUnsigned(32) < pool.length; s++) {
                if (children[c].sire == pool[s].id) {
                  int localgenre = -1;
                  addText(pool[s].name, gameLog);
                  addText(" is the sire.", gameLog);
                  gameLog.newline();
                  await acknowledgeRaw(
                    "${pool[s].name} is the other parent of ${pool[p].name}'s child.",
                  );
                  localgenre = await getDatingMovieGenre(
                    1,
                    4,
                    true,
                    false,
                    pool[p],
                    pool[s],
                  );
                  await checkMovieInspiration(
                    checkDateForMovieProbability(pool[p], pool[s], 1),
                    localgenre,
                    await getMovieViewForCreature(pool[p]),
                    await getMovieViewForCreature(pool[s]),
                    ALIGN_ELITELIBERAL,
                    INSPIRATION_CONCEPTION,
                    c,
                    1,
                  );
                  break;
                }
              }
              break;
            }
          }
        } else if (children[c].gestation == 0) {
          // Step 1: are parents in LCS? Look for bearer (mother) first...
          childlost = 1;
          for (p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (children[c].bearer == pool[p].id) {
              childlost = 0;
              // Is the mother alive?
              if (!pool[p].alive) {
                childlost = 1;
                break;
              }
              // Is the mother available to raise the child?
              if (pool[p].flag & CREATUREFLAG_SLEEPER != 0 ||
                  pool[p].dating != 0 ||
                  pool[p].hiding != 0) {
                break;
              }
              if (pool[p].location < 0) {
                childlost = -1;
              } else if (locations[pool[p].location].type ==
                  SITE_GOVERNMENT_PRISON) {
                childlost = 2;
              }
              break;
            }
          }
          // If the child is born but the mother cannot raise it because s/he's in jail, then check for the father
          if (childlost == 2) {
            for (p = 0; p.toUnsigned(32) < pool.length; p++) {
              if (children[c].sire == pool[p].id) {
                childlost = 0;
                // Is the father alive?
                if (!pool[p].alive) {
                  childlost = 1;
                  break;
                }
                // Is the father available to raise the child?
                if (pool[p].flag & CREATUREFLAG_SLEEPER == 0 &&
                    pool[p].dating == 0 &&
                    pool[p].hiding == 0 &&
                    pool[p].location >= 0 &&
                    locations[pool[p].location].type ==
                        SITE_GOVERNMENT_PRISON) {
                  childlost = 1;
                }
              }
            }
          }
          // Children not yet to be born get a pass for now
          if (childlost < 0) {
            children[c].gestation += 1 + rng.draw(10);
            continue;
          }
          // Remove the dead or lost kid, and reset
          if (childlost != 0) {
            removeEntry(children, c);
            childlost = 0;
            continue;
          }
          // No? Then child is born!
          motherName.setText("");
          fatherName.setText("");
          for (p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (pool[p].id == children[c].sire) {
              fatherName.setText(pool[p].name.toString());
            } else if (pool[p].id == children[c].bearer) {
              motherName.setText(pool[p].name.toString());
            }
          }
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(10, 1);
          addText(motherName, gameLog);
          addText(" bore a child", gameLog);
          if (fatherName.toString().compareTo("") != 0) {
            addText(" to ", gameLog);
            addText(fatherName, gameLog);
          }
          addText(" today!", gameLog);
          gameLog.newline();
          await acknowledgeRaw(screen.text(10, 11));
          // More housekeeping: set child's birth date, etc.
          children[c].birthdayDay = today.day;
          children[c].birthdayMonth = today.month;
          children[c].age = 0;
        }
      } else {
        // Check to see if the child is lost
        childlost = 1;
        for (p = 0; p.toUnsigned(32) < pool.length; p++) {
          if (pool[p].id == children[c].sire ||
              pool[p].id == children[c].bearer) {
            // At least one parent must be available to raise the child
            if (!pool[p].alive) {
              continue;
            } else if (pool[p].flag & CREATUREFLAG_SLEEPER != 0) {
              childlost = 0;
              break;
            } else if (pool[p].location < 0) {
              childlost = 0;
              break;
            } else if (locations[pool[p].location].type ==
                SITE_GOVERNMENT_PRISON) {
              continue;
            }
            childlost = 0;
            break;
          }
        }
        // Remove the dead or lost kid, and reset
        if (childlost != 0) {
          removeEntry(children, c);
          childlost = 0;
          continue;
        }
        // If we get here, child is still alive and has parents
        if (campaignBirthday(
          today,
          children[c].birthdayMonth,
          children[c].birthdayDay,
        )) {
          // Happy birthday!
          children[c].age++;
          erase();
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          move(10, 1);
          // Get names
          motherName.setText("");
          fatherName.setText("");
          for (p = 0; p.toUnsigned(32) < pool.length; p++) {
            if (pool[p].id == children[c].sire) {
              fatherName.setText(pool[p].name.toString());
            } else if (pool[p].id == children[c].bearer) {
              motherName.setText(pool[p].name.toString());
            }
          }
          addText("A child of ", gameLog);
          if (motherName[0] == 0) {
            addText(fatherName, gameLog);
          } else if (fatherName[0] == 0) {
            addText(motherName, gameLog);
          } else {
            addText(motherName, gameLog);
            addText(" and ", gameLog);
            addText(fatherName, gameLog);
          }
          addText(" turned ", gameLog);
          addText(children[c].age, gameLog);
          addText(" today!", gameLog);
          gameLog.newline();
          await acknowledgeRaw(screen.text(10, 11));
          if (children[c].age >= 13) {
            // The really big moment!
            for (p = 0; p.toUnsigned(32) < pool.length; p++) {
              if (pool[p].id == children[c].bearer ||
                  pool[p].id == children[c].sire) {
                final adolescent = Creature(this);
                await makeCreature(adolescent, CREATURE_TEENAGER);
                if (pool[p].flag & CREATUREFLAG_SLEEPER != 0) {
                  adolescent.flag |= CREATUREFLAG_SLEEPER;
                }
                adolescent.flag |= CREATUREFLAG_BRAINWASHED;
                adolescent.hireId = pool[p].id;
                adolescent.birthdayDay = children[c].birthdayDay;
                adolescent.birthdayMonth = children[c].birthdayMonth;
                adolescent.age = 13;
                for (i = 0; i < ATTNUM; i++) {
                  adolescent.setAttribute(i, children[c].naturalattributes[i]);
                }
                adolescent.nameCreature();
                adolescent.align = ALIGN_LIBERAL;
                pool.add(adolescent);
                // No longer a child anymore!
                removeEntry(children, c);
                move(13, 1);
                addText(adolescent.name, gameLog);
                addText(" has joined the Liberal Crime Squad!", gameLog);
                gameLog.newline();
                await acknowledgeRaw("${adolescent.name} joined the LCS.");
                break;
              }
            }
          }
        }
      }
    }
  }
}
