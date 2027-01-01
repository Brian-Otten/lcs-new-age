// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class RecruitData {
  RecruitData(int storedType, FixedText storedName, int storedDifficulty) {
    type = storedType;
    name = storedName;
    difficulty = storedDifficulty;
  }

  int type = 0;
  FixedText name = FixedText(0);
  int difficulty = 0;
}

extension BaseActivateRules on TerraSimulation {
  List<Creature> activatableLiberals() {
    final temppool = <Creature>[];
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].isActiveLiberal()) {
        if (pool[p].squadId != -1) {
          final sq = getSquad(pool[p].squadId);
          if (sq != -1) {
            if (squads[sq].activity.type != ACTIVITY_NONE) {
              continue;
            }
          }
        }
        temppool.add(pool[p]);
      }
    }
    return temppool;
  }

  Future<void> activate() async {
    final temppool = activatableLiberals();
    if (temppool.isEmpty) {
      return;
    }
    sortLiberals(temppool, activeSortingChoice[SORTINGCHOICE_ACTIVATE], false);
    int page = 0;
    while (true) {
      music.play(MUSIC_ACTIVATE);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      addText("Activate Uninvolved Liberals");
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4SKILL\u00c4\u00c4\u00c4HEALTH\u00c4\u00c4\u00c4LOCATION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 57);
      addText("ACTIVITY");
      int y = 2;
      for (
        int p = page * 19;
        p < temppool.length && p < page * 19 + 19;
        p++, y++
      ) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        markChoice(y, 0, math.min(25, screen.x), Key.a + y - 2);
        int bright = 0;
        int skill = 0;
        for (int sk = 0; sk < SKILLNUM; sk++) {
          skill += temppool[p].getSkill(sk);
          if (temppool[p].getSkillIp(sk) >=
                  100 + 10 * temppool[p].getSkill(sk) &&
              temppool[p].getSkill(sk) < temppool[p].skillCap(sk, true)) {
            bright = 1;
          }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, bright != 0, false);
        move(y, 25);
        addText(skill);
        printHealthStat(temppool[p], y, 33, TRUE);
        if (mode == REVIEWMODE_JUSTICE) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(y, 42);
        addText(locations[temppool[p].location].getName(1, true));
        move(y, 57);
        // Let's add some color here...
        setActivityColor(temppool[p].activity.type);
        addText(getActivity(temppool[p].activity));
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to Assign an Activity.");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < temppool.length);
      addText(" T to sort people.");
      markChoice(23, screen.x - 17, 17, Key.t);
      doneChoice(24, 66);
      move(24, 0);
      addText("Press Z to assign simple tasks in bulk.");
      markChoice(24, 0, screen.x, Key.z);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < temppool.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < temppool.length) {
          await activateOne(temppool[p]);
        }
      }
      if (c == Key.t) {
        await sortingPrompt(SORTINGCHOICE_ACTIVATE);
        sortLiberals(
          temppool,
          activeSortingChoice[SORTINGCHOICE_ACTIVATE],
          true,
        );
      }
      if (c == Key.z) {
        await activateBulk();
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  void listClasses(Creature? cr) {
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(10, 40);
    addText("Classes cost \$60 a day. Study what?");
    if (classlist == 0) {
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr!.activity.type == ACTIVITY_STUDY_DEBATING,
        false,
      );
      move(12, 40);
      addText("1 - Public Policy");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_BUSINESS,
        false,
      );
      move(13, 40);
      addText("2 - Economics");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_PSYCHOLOGY,
        false,
      );
      move(14, 40);
      addText("3 - Psychology");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_LAW,
        false,
      );
      move(15, 40);
      addText("4 - Criminal Law");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_SCIENCE,
        false,
      );
      move(16, 40);
      addText("5 - Physics");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(17, 40);
      addText("6 - Other classes");
    } else if (classlist == 1) {
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr!.activity.type == ACTIVITY_STUDY_DRIVING,
        false,
      );
      move(12, 40);
      addText("1 - Drivers Ed");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_FIRST_AID,
        false,
      );
      move(13, 40);
      addText("2 - Medicine");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_ART,
        false,
      );
      move(14, 40);
      addText("3 - Painting");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_DISGUISE,
        false,
      );
      move(15, 40);
      addText("4 - Theatre");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_MARTIAL_ARTS,
        false,
      );
      move(16, 40);
      addText("5 - Kung Fu");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(17, 40);
      addText("6 - Other classes");
    } else if (classlist == 2) {
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr!.activity.type == ACTIVITY_STUDY_GYMNASTICS,
        false,
      );
      move(12, 40);
      addText("1 - Gymnastics");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_WRITING,
        false,
      );
      move(13, 40);
      addText("2 - Writing");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_TEACHING,
        false,
      );
      move(14, 40);
      addText("3 - Education");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_MUSIC,
        false,
      );
      move(15, 40);
      addText("4 - Music");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_LOCKSMITHING,
        false,
      );
      move(16, 40);
      addText("5 - Locksmithing");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(17, 40);
      addText("6 - Other classes");
    } else if (classlist == 3) {
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr!.activity.type == ACTIVITY_STUDY_COMPSCI,
        false,
      );
      move(12, 40);
      addText("1 - Computer Science");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_FENCING,
        false,
      );
      move(13, 40);
      addText("2 - Fencing");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_WEAVING,
        false,
      );
      move(14, 40);
      addText("3 - Weaving");
      setColor(
        COLOR_WHITE,
        COLOR_BLACK,
        cr.activity.type == ACTIVITY_STUDY_RELIGION,
        false,
      );
      move(15, 40);
      if (laws[LAW_RELIGION] < 0) {
        addText("4 - Biblical Studies");
      } else {
        addText("4 - Comparative Religion");
      }
      if (laws[LAW_RELIGION] == 2) {
        setColor(
          COLOR_WHITE,
          COLOR_BLACK,
          cr.activity.type == ACTIVITY_STUDY_MAGIC,
          false,
        );
        move(16, 40);
        addText("5 - Magic");
      } else {
        setColor(
          COLOR_BLACK,
          COLOR_BLACK,
          cr.activity.type == ACTIVITY_NONE,
          false,
        );
        move(16, 40);
        addText("not offered");
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(17, 40);
      addText("6 - Other classes");
    }
  }

  void updateClassChoice(Creature? cr, int choice) {
    if (choice == Key.num6) {
      classlist = (classlist + 1).remainder(4);
      listClasses(cr);
    } else {
      if (classlist == 0) {
        switch (choice) {
          case Key.num1:
            cr!.activity.type = ACTIVITY_STUDY_DEBATING;
          case Key.num2:
            cr!.activity.type = ACTIVITY_STUDY_BUSINESS;
          case Key.num3:
            cr!.activity.type = ACTIVITY_STUDY_PSYCHOLOGY;
          case Key.num4:
            cr!.activity.type = ACTIVITY_STUDY_LAW;
          case Key.num5:
            cr!.activity.type = ACTIVITY_STUDY_SCIENCE;
        }
      } else if (classlist == 1) {
        switch (choice) {
          case Key.num1:
            cr!.activity.type = ACTIVITY_STUDY_DRIVING;
          case Key.num2:
            cr!.activity.type = ACTIVITY_STUDY_FIRST_AID;
          case Key.num3:
            cr!.activity.type = ACTIVITY_STUDY_ART;
          case Key.num4:
            cr!.activity.type = ACTIVITY_STUDY_DISGUISE;
          case Key.num5:
            cr!.activity.type = ACTIVITY_STUDY_MARTIAL_ARTS;
        }
      } else if (classlist == 2) {
        switch (choice) {
          case Key.num1:
            cr!.activity.type = ACTIVITY_STUDY_GYMNASTICS;
          case Key.num2:
            cr!.activity.type = ACTIVITY_STUDY_WRITING;
          case Key.num3:
            cr!.activity.type = ACTIVITY_STUDY_TEACHING;
          case Key.num4:
            cr!.activity.type = ACTIVITY_STUDY_MUSIC;
          case Key.num5:
            cr!.activity.type = ACTIVITY_STUDY_LOCKSMITHING;
        }
      } else if (classlist == 3) {
        switch (choice) {
          case Key.num1:
            cr!.activity.type = ACTIVITY_STUDY_COMPSCI;
          case Key.num2:
            cr!.activity.type = ACTIVITY_STUDY_FENCING;
          case Key.num3:
            cr!.activity.type = ACTIVITY_STUDY_WEAVING;
          case Key.num4:
            cr!.activity.type = ACTIVITY_STUDY_RELIGION;
          case Key.num5:
            if (laws[LAW_RELIGION] != 2) {
              cr!.activity.type = ACTIVITY_STUDY_MAGIC;
            } else {
              cr!.activity.type = ACTIVITY_NONE;
            }
        }
      }
      listClasses(cr);
    }
  }

  Future<void> activateOne(Creature? cr) async {
    int hostagecount = 0;
    int state = 0;
    int oldstate = 0;
    int choice = 0;
    int havedead = 0;
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].alive &&
          pool[p].align != 1 &&
          pool[p].location == cr!.location) {
        hostagecount++;
      }
      if (!pool[p].alive) {
        havedead = 1;
      }
    }
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      if (cr!.income != 0) {
        addText(cr.name);
        addText(" made \$");
        addText(cr.income);
        addText(" yesterday. What now?");
      } else {
        addText("Taking Action: What will ");
        addText(cr.name);
        addText(" be doing today?");
      }
      printCreatureInfo(cr, 255);
      makeDelimiter(8, 0);
      if (state == 0) {
        switch (cr.activity.type) {
          case ACTIVITY_COMMUNITYSERVICE:
          case ACTIVITY_TROUBLE:
          case ACTIVITY_GRAFFITI:
          case ACTIVITY_POLLS:
          case ACTIVITY_DOS_ATTACKS:
          case ACTIVITY_HACKING:
          case ACTIVITY_WRITE_LETTERS:
          case ACTIVITY_WRITE_GUARDIAN:
          case ACTIVITY_ATHLETICS:
          case ACTIVITY_SECRETMISSION:
            state = Key.a;
          case ACTIVITY_DONATIONS:
          case ACTIVITY_SELL_TSHIRTS:
          case ACTIVITY_SELL_ART:
          case ACTIVITY_SELL_MUSIC:
          case ACTIVITY_SELL_LITERATURE:
            state = Key.b;
          case ACTIVITY_SELL_DRUGS:
          case ACTIVITY_PROSTITUTION:
          case ACTIVITY_CCFRAUD:
          case ACTIVITY_DOS_RACKET:
            state = Key.c;
          case ACTIVITY_RECRUITING:
          case ACTIVITY_MAKE_ARMOR:
          case ACTIVITY_REPAIR_ARMOR:
          case ACTIVITY_STEALCARS:
          case ACTIVITY_WHEELCHAIR:
            state = Key.d;
          case ACTIVITY_TEACH_POLITICS:
          case ACTIVITY_TEACH_COVERT:
          case ACTIVITY_TEACH_FIGHTING:
            state = Key.t;
          case ACTIVITY_HOSTAGETENDING:
            state = Key.i;
          case ACTIVITY_STUDY_DEBATING:
          case ACTIVITY_STUDY_MARTIAL_ARTS:
          case ACTIVITY_STUDY_DRIVING:
          case ACTIVITY_STUDY_PSYCHOLOGY:
          case ACTIVITY_STUDY_FIRST_AID:
          case ACTIVITY_STUDY_LAW:
          case ACTIVITY_STUDY_DISGUISE:
          case ACTIVITY_STUDY_SCIENCE:
          case ACTIVITY_STUDY_BUSINESS:
          case ACTIVITY_STUDY_GYMNASTICS:
          case ACTIVITY_STUDY_WRITING:
          case ACTIVITY_STUDY_ART:
          case ACTIVITY_STUDY_MUSIC:
          case ACTIVITY_STUDY_TEACHING:
          case ACTIVITY_STUDY_LOCKSMITHING:
          case ACTIVITY_STUDY_COMPSCI:
          case ACTIVITY_STUDY_WEAVING:
          case ACTIVITY_STUDY_RELIGION:
          case ACTIVITY_STUDY_FENCING:
          case ACTIVITY_STUDY_MAGIC:
            state = Key.l;
          case ACTIVITY_CLINIC:
            state = Key.m;
          case ACTIVITY_HEAL:
            state = Key.h;
          case ACTIVITY_BURY:
            state = Key.z;
          case ACTIVITY_NONE:
            state = Key.x;
        }
      }
      oldstate = state;
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.a, false);
      textAt(10, 1, "A - Engaging in Liberal Activism");
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.b, false);
      textAt(11, 1, "B - Legal Fundraising");
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.c, false);
      textAt(12, 1, "C - Illegal Fundraising");
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.d, false);
      textAt(13, 1, "D - Recruitment and Acquisition");
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.t, false);
      textAt(14, 1, "T - Teaching Other Liberals");
      if (hostagecount > 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, state == Key.i, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      textAt(15, 1, "I - Tend to a Conservative hostage");
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.l, false);
      textAt(16, 1, "L - Learn in the University District");
      if (clinicTime(cr) != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, state == Key.m, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      textAt(17, 1, "M - Move to the Free Clinic");
      if (cr.getSkill(SKILL_FIRSTAID) != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, state == Key.h, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      textAt(18, 1, "H - Heal Liberals");
      if (havedead != 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, state == Key.z, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      textAt(19, 1, "Z - Dispose of bodies");
      Siege? siege;
      if (selectedSiege != -1) {
        siege = locations[selectedSiege].siege;
      }
      if (activeSquad != null) {
        if (activeSquad!.squad[0]!.location != -1) {
          siege = locations[activeSquad!.squad[0]!.location].siege;
        }
      }
      int sieged = 0;
      if (siege != null) {
        sieged = siege.siege;
      }
      if (sieged == 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      textAt(20, 1, "E - Equip this Liberal");
      if (state == Key.a ||
          state == Key.b ||
          state == Key.c ||
          state == Key.d) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(19, 40, "? - Help");
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      textAt(20, 40, "Enter - Confirm Selection");
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.x, false);
      textAt(21, 1, "X - Nothing for Now");
      switch (state) {
        case Key.a:
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_COMMUNITYSERVICE,
            false,
          );
          textAt(10, 40, "1 - Community Service");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_TROUBLE,
            false,
          );
          textAt(11, 40, "2 - Liberal Disobedience");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_GRAFFITI,
            false,
          );
          textAt(12, 40, "3 - Graffiti");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_POLLS,
            false,
          );
          textAt(13, 40, "4 - Search Opinion Polls");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_HACKING,
            false,
          );
          textAt(14, 40, "5 - Hacking");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_WRITE_LETTERS,
            false,
          );
          textAt(15, 40, "6 - Write to Newspapers");
          if (cr.location != -1 &&
              locations[cr.location].compoundWalls & COMPOUND_PRINTINGPRESS !=
                  0) {
            setColor(
              COLOR_WHITE,
              COLOR_BLACK,
              cr.activity.type == ACTIVITY_WRITE_GUARDIAN,
              false,
            );
            textAt(16, 40, "7 - Write for The Liberal Guardian");
          }
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_ATHLETICS,
            false,
          );
          textAt(17, 40, "8 - Perform athletic activism");
          if (terraVitaeHealth > 0 && cr.blood == 100) {
            setColor(
              COLOR_WHITE,
              COLOR_BLACK,
              cr.activity.type == ACTIVITY_SECRETMISSION,
              false,
            );
            textAt(18, 40, "9 - Conduct secret Terra Vitae mission");
          }
        case Key.b:
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_DONATIONS,
            false,
          );
          textAt(10, 40, "1 - Solicit Donations");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SELL_TSHIRTS,
            false,
          );
          move(11, 40);
          if (cr.getSkill(SKILL_TAILORING) >= 8) {
            addText("2 - Sell Liberal T-Shirts");
          } else if (cr.getSkill(SKILL_TAILORING) >= 4) {
            addText("2 - Sell Embroidered Shirts");
          } else {
            addText("2 - Sell Tie-Dyed T-Shirts");
          }
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SELL_ART,
            false,
          );
          move(12, 40);
          if (cr.getSkill(SKILL_ART) >= 8) {
            addText("3 - Sell Liberal Art");
          } else if (cr.getSkill(SKILL_ART) >= 4) {
            addText("3 - Sell Paintings");
          } else {
            addText("3 - Sell Portrait Sketches");
          }
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SELL_MUSIC,
            false,
          );
          move(13, 40);
          if (cr.getSkill(SKILL_MUSIC) > 8) {
            addText("4 - Play Liberal Music");
          } else {
            addText("4 - Play Street Music");
          }
        case Key.c:
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SELL_DRUGS,
            false,
          );
          textAt(10, 40, "1 - Sell Brownies");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_PROSTITUTION,
            false,
          );
          if (cr.age < 18) {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          }
          textAt(11, 40, "2 - Prostitution");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_CCFRAUD,
            false,
          );
          textAt(12, 40, "3 - Steal Credit Card Numbers");
        case Key.d:
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_RECRUITING,
            false,
          );
          textAt(10, 40, "1 - Recruiting");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_MAKE_ARMOR,
            false,
          );
          textAt(11, 40, "2 - Make Clothing");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_REPAIR_ARMOR,
            false,
          );
          textAt(12, 40, "3 - Repair Clothing");
          if (cr.canWalk()) {
            setColor(
              COLOR_WHITE,
              COLOR_BLACK,
              cr.activity.type == ACTIVITY_STEALCARS,
              false,
            );
            textAt(13, 40, "4 - Steal a Car");
          } else {
            if (cr.flag & CREATUREFLAG_WHEELCHAIR == 0) {
              setColor(
                COLOR_WHITE,
                COLOR_BLACK,
                cr.activity.type == ACTIVITY_WHEELCHAIR,
                false,
              );
            } else {
              setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            }
            textAt(13, 40, "4 - Procure a Wheelchair");
          }
        case Key.t:
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          move(10, 40);
          addText("Teach Liberals About What?");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_TEACH_POLITICS,
            false,
          );
          move(12, 40);
          addText("1 - Political Activism");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_TEACH_COVERT,
            false,
          );
          move(13, 40);
          addText("2 - Infiltration");
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_TEACH_FIGHTING,
            false,
          );
          move(14, 40);
          addText("3 - Urban Warfare");
        case Key.l:
          listClasses(cr);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      switch (cr.activity.type) {
        case ACTIVITY_COMMUNITYSERVICE:
          move(22, 3);
          addText(cr.name);
          addText(" will help the elderly, local library, anything");
          move(23, 1);
          addText("  that is Liberal.");
        case ACTIVITY_TROUBLE:
          move(22, 3);
          addText(cr.name);
          addText(" will create public disturbances. ");
        case ACTIVITY_GRAFFITI:
          move(22, 3);
          addText(cr.name);
          addText(" will spray political graffiti. Art and Heart will");
          move(23, 1);
          addText("  enhance the liberal effect.");
        case ACTIVITY_POLLS:
          move(22, 3);
          addText(cr.name);
          addText(" will search the internet for public opinion polls.");
          move(23, 1);
          addText(
            "  Polls will give an idea on how the liberal agenda is going. Computers",
          );
          move(24, 1);
          addText("  and intelligence will provide better results.");
        case ACTIVITY_DOS_ATTACKS:
          move(22, 3);
          addText(cr.name);
          addText(" will harass Conservative websites. Computer skill");
          move(23, 1);
          addText("  will give greater effect.");
        case ACTIVITY_HACKING:
          move(22, 3);
          addText(cr.name);
          addText(" will harass websites and hack private networks.");
          move(23, 1);
          addText(
            "  Computer skill and intelligence will give more frequent results.",
          );
          move(24, 1);
          addText(
            "  Multiple hackers will increase chances of both success and detection.",
          );
        case ACTIVITY_WRITE_LETTERS:
          move(22, 3);
          addText(cr.name);
          addText(" will write letters to newspapers about current events.");
        case ACTIVITY_WRITE_GUARDIAN:
          move(22, 3);
          addText(cr.name);
          addText(" will write articles for the LCS's newspaper.");
        case ACTIVITY_DONATIONS:
          move(22, 3);
          addText(cr.name);
          addText(" will walk around and ask for donations to the LCS.");
          move(23, 1);
          addText(
            "  Based on persuasion, public's view on the cause, and how well dressed the",
          );
          move(24, 1);
          addText("  activist is.");
        case ACTIVITY_SELL_TSHIRTS:
          move(22, 3);
          addText(cr.name);
          if (cr.getSkill(SKILL_TAILORING) >= 8) {
            addText(" will print and distribute shirts with Liberal slogans.");
          } else if (cr.getSkill(SKILL_TAILORING) >= 4) {
            addText(" will embroider shirts and sell them on the street.");
          } else {
            addText(" will tie-dye T-shirts and sell them on the street.");
          }
        case ACTIVITY_SELL_ART:
          move(22, 3);
          addText(cr.name);
          if (cr.getSkill(SKILL_ART) >= 8) {
            addText(
              " will create and sell paintings embracing the Liberal agenda.",
            );
          } else if (cr.getSkill(SKILL_ART) >= 4) {
            addText(
              " will make pretty paintings and sell them on the streets.",
            );
          } else {
            addText(" will sketch people and sell portraits back to them.");
          }
        case ACTIVITY_SELL_MUSIC:
          move(22, 3);
          addText(cr.name);
          addText(" will go out into the streets and drum on buckets,");
          move(23, 1);
          addText("  or play guitar if one is equipped.");
        case ACTIVITY_SELL_LITERATURE:
          move(22, 3);
          addText(cr.name);
          if (cr.getSkill(SKILL_ART) >= 10) {
            addText(
              " will write and sell novels embracing the Liberal agenda.",
            );
          } else if (cr.getSkill(SKILL_ART) >= 4) {
            addText(" will write short stories idealizing Liberal beliefs.");
          } else {
            addText(
              " will write jokes making fun of the Conservative establishment.",
            );
          }
        case ACTIVITY_RECRUITING:
          move(22, 3);
          addText(cr.name);
          addText(" will try to find someone to join the LCS.");
        case ACTIVITY_STEALCARS:
          move(22, 3);
          addText(cr.name);
          addText(" will try to find and steal a car.");
        case ACTIVITY_SELL_DRUGS:
          move(22, 3);
          addText(cr.name);
          addText(" will bake and sell special adult brownies that open");
          move(23, 1);
          addText("  magical shimmering doorways to the adamantium pits.");
        case ACTIVITY_PROSTITUTION:
          move(22, 3);
          addText(cr.name);
          addText(" will trade sex for money.");
        case ACTIVITY_CCFRAUD:
          move(22, 3);
          addText(cr.name);
          addText(" will commit credit card fraud online.");
        case ACTIVITY_DOS_RACKET:
          move(22, 3);
          addText(cr.name);
          addText(" will demand money in exchange for not bringing down");
          move(23, 1);
          addText("major websites.");
        case ACTIVITY_TEACH_POLITICS:
          move(22, 1);
          addText(
            "  Skills Trained: Writing, Persuasion, Law, Street Sense, Science,",
          );
          move(23, 1);
          addText("    Religion, Business, Music, Art");
          move(24, 1);
          addText(
            "  Classes cost up to \$20/day to conduct. All Liberals able will attend.",
          );
        case ACTIVITY_TEACH_COVERT:
          move(22, 1);
          addText(
            "  Skills Trained: Computers, Security, Stealth, Disguise, Tailoring,",
          );
          move(23, 1);
          addText("    Seduction, Psychology, Driving");
          move(24, 1);
          addText(
            "  Classes cost up to \$60/day to conduct. All Liberals able will attend.",
          );
        case ACTIVITY_TEACH_FIGHTING:
          move(22, 1);
          addText(
            "  Skills Trained: All Weapon Skills, Martial Arts, Dodge, First Aid",
          );
          move(24, 1);
          addText(
            "  Classes cost up to \$100/day to conduct. All Liberals able will attend.",
          );
        case ACTIVITY_STUDY_DEBATING:
        case ACTIVITY_STUDY_MARTIAL_ARTS:
        case ACTIVITY_STUDY_DRIVING:
        case ACTIVITY_STUDY_PSYCHOLOGY:
        case ACTIVITY_STUDY_FIRST_AID:
        case ACTIVITY_STUDY_LAW:
        case ACTIVITY_STUDY_DISGUISE:
        case ACTIVITY_STUDY_SCIENCE:
        case ACTIVITY_STUDY_BUSINESS:
        case ACTIVITY_STUDY_GYMNASTICS:
        case ACTIVITY_STUDY_WRITING:
        case ACTIVITY_STUDY_ART:
        case ACTIVITY_STUDY_MUSIC:
        case ACTIVITY_STUDY_TEACHING:
        case ACTIVITY_STUDY_LOCKSMITHING:
        case ACTIVITY_STUDY_COMPSCI:
        case ACTIVITY_STUDY_WEAVING:
        case ACTIVITY_STUDY_RELIGION:
        case ACTIVITY_STUDY_FENCING:
        case ACTIVITY_STUDY_MAGIC:
          move(22, 3);
          addText(cr.name);
          addText(" will attend classes in the University District");
          move(23, 1);
          addText("  at a cost of \$60 a day.");
        case ACTIVITY_ATHLETICS:
          move(22, 3);
          addText(cr.name);
          addText(" will perform sports to gain popularity for");
          move(23, 1);
          addText("Liberal social issues.");
        case ACTIVITY_SECRETMISSION:
          move(22, 3);
          addText(cr.name);
          addText(" will investigate leads to defeating the international");
          move(23, 1);
          addText("anti-biodiversity conspiracy.");
        default:
          // Keep the description below both columns of menu commands.
          move(22, 3);
          addText(cr.name);
          addText(" will send bug reports to the dev team.");
      }
      final c = await getKey();
      if (c >= Key.a && c <= Key.z) {
        state = c;
      }
      if (c >= Key.a && c <= Key.z || c >= Key.num0 && c <= Key.num9) {
        choice = c;
        switch (state) {
          case Key.a:
            switch (choice) {
              case Key.num1:
                cr.activity.type = ACTIVITY_COMMUNITYSERVICE;
              case Key.num2:
                cr.activity.type = ACTIVITY_TROUBLE;
              case Key.num3:
                cr.activity.type = ACTIVITY_GRAFFITI;
                cr.activity.arg = -1;
              case Key.num4:
                cr.activity.type = ACTIVITY_POLLS;
              case Key.num5:
                cr.activity.type = ACTIVITY_HACKING;
              case Key.num6:
                cr.activity.type = ACTIVITY_WRITE_LETTERS;
              case Key.num7:
                if (cr.location != -1 &&
                    locations[cr.location].compoundWalls &
                            COMPOUND_PRINTINGPRESS !=
                        0) {
                  cr.activity.type = ACTIVITY_WRITE_GUARDIAN;
                }
              case Key.num8:
                cr.activity.type = ACTIVITY_ATHLETICS;
              case Key.num9:
                if (terraVitaeHealth > 0 && cr.blood == 100) {
                  cr.activity.type = ACTIVITY_SECRETMISSION;
                }
              default:
                if (cr.getAttribute(ATTRIBUTE_WISDOM, true) > 7 ||
                    cr.juice < 0) {
                  cr.activity.type = ACTIVITY_COMMUNITYSERVICE;
                } else if (cr.getAttribute(ATTRIBUTE_WISDOM, true) > 4) {
                  cr.activity.type = ACTIVITY_TROUBLE;
                } else {
                  if (cr.getSkill(SKILL_COMPUTERS) > 2) {
                    cr.activity.type = ACTIVITY_HACKING;
                  } else if (cr.getSkill(SKILL_ART) > 1) {
                    cr.activity.type = ACTIVITY_GRAFFITI;
                    cr.activity.arg = -1;
                  } else {
                    cr.activity.type = ACTIVITY_TROUBLE;
                  }
                }
            }
          case Key.b:
            switch (choice) {
              case Key.num1:
                cr.activity.type = ACTIVITY_DONATIONS;
              case Key.num2:
                cr.activity.type = ACTIVITY_SELL_TSHIRTS;
              case Key.num3:
                cr.activity.type = ACTIVITY_SELL_ART;
              case Key.num4:
                cr.activity.type = ACTIVITY_SELL_MUSIC;
              case Key.num5:
                if (cr.location != -1 &&
                    locations[cr.location].compoundWalls &
                            COMPOUND_PRINTINGPRESS !=
                        0) {
                  cr.activity.type = ACTIVITY_SELL_LITERATURE;
                }
              default:
                if (cr.getWeapon().isInstrument()) {
                  cr.activity.type = ACTIVITY_SELL_MUSIC;
                } else if (cr.getSkill(SKILL_ART) > 1) {
                  cr.activity.type = ACTIVITY_SELL_ART;
                } else if (cr.getSkill(SKILL_TAILORING) > 1) {
                  cr.activity.type = ACTIVITY_SELL_TSHIRTS;
                } else if (cr.getSkill(SKILL_MUSIC) > 1) {
                  cr.activity.type = ACTIVITY_SELL_MUSIC;
                } else if (cr.getSkill(SKILL_WRITING) > 1 &&
                    cr.location != -1 &&
                    locations[cr.location].compoundWalls &
                            COMPOUND_PRINTINGPRESS !=
                        0) {
                  cr.activity.type = ACTIVITY_SELL_LITERATURE;
                } else {
                  cr.activity.type = ACTIVITY_DONATIONS;
                }
            }
          case Key.c:
            switch (choice) {
              case Key.num1:
                cr.activity.type = ACTIVITY_SELL_DRUGS;
              case Key.num2:
                if (cr.age >= 18) {
                  cr.activity.type = ACTIVITY_PROSTITUTION;
                }
              case Key.num3:
                cr.activity.type = ACTIVITY_CCFRAUD;
              default:
                if (cr.getSkill(SKILL_COMPUTERS) > 1) {
                  cr.activity.type = ACTIVITY_CCFRAUD;
                } else if (cr.getSkill(SKILL_SEDUCTION) > 1 && cr.age >= 18) {
                  cr.activity.type = ACTIVITY_PROSTITUTION;
                } else {
                  cr.activity.type = ACTIVITY_SELL_DRUGS;
                }
            }
          case Key.d:
            switch (choice) {
              case Key.num1:
                {
                  final oact = Activity.copy(cr.activity);
                  cr.activity.type = ACTIVITY_NONE;
                  await recruitSelect(cr);
                  if (cr.activity.type == ACTIVITY_RECRUITING) {
                    break;
                  } else {
                    cr.activity = Activity.copy(oact);
                  }
                  break;
                }
              case Key.num2:
                {
                  final oact = Activity.copy(cr.activity);
                  cr.activity.type = ACTIVITY_NONE;
                  await selectMakeclothing(cr);
                  if (cr.activity.type == ACTIVITY_MAKE_ARMOR) {
                    break;
                  } else {
                    cr.activity = Activity.copy(oact);
                  }
                  break;
                }
              case Key.num3:
                cr.activity.type = ACTIVITY_REPAIR_ARMOR;
              case Key.num4:
                if (cr.canWalk()) {
                  cr.activity.type = ACTIVITY_STEALCARS;
                } else if (cr.flag & CREATUREFLAG_WHEELCHAIR == 0) {
                  cr.activity.type = ACTIVITY_WHEELCHAIR;
                }
              default:
                break;
            }
          case Key.t:
            switch (choice) {
              case Key.num1:
                cr.activity.type = ACTIVITY_TEACH_POLITICS;
              case Key.num2:
                cr.activity.type = ACTIVITY_TEACH_COVERT;
              case Key.num3:
                cr.activity.type = ACTIVITY_TEACH_FIGHTING;
              default:
                switch (cr.type) {
                  case CREATURE_ATHLETE:
                  case CREATURE_BOUNCER:
                  case CREATURE_COP:
                  case CREATURE_CCS_ARCHCONSERVATIVE:
                  case CREATURE_CCS_MOLOTOV:
                  case CREATURE_CCS_SNIPER:
                  case CREATURE_CCS_VIGILANTE:
                  case CREATURE_DEATHSQUAD:
                  case CREATURE_DOCTOR:
                  case CREATURE_FIREFIGHTER:
                  case CREATURE_GANGMEMBER:
                  case CREATURE_GANGUNIT:
                  case CREATURE_GUARDDOG:
                  case CREATURE_GENETIC:
                  case CREATURE_HARDENED_VETERAN:
                  case CREATURE_HICK:
                  case CREATURE_MARTIALARTIST:
                  case CREATURE_MERC:
                  case CREATURE_MILITARYOFFICER:
                  case CREATURE_MILITARYPOLICE:
                  case CREATURE_MUTANT:
                  case CREATURE_NURSE:
                  case CREATURE_PRISONGUARD:
                  case CREATURE_SEAL:
                  case CREATURE_SECURITYGUARD:
                  case CREATURE_SOLDIER:
                  case CREATURE_SWAT:
                  case CREATURE_TANK:
                  case CREATURE_VETERAN:
                  case CREATURE_MURDERER:
                    cr.activity.type = ACTIVITY_TEACH_FIGHTING;
                  case CREATURE_ACTOR:
                  case CREATURE_AGENT:
                  case CREATURE_AMATEURMAGICIAN:
                  case CREATURE_BIKER:
                  case CREATURE_BUM:
                  case CREATURE_CONSTRUCTIONWORKER:
                  case CREATURE_CRACKHEAD:
                  case CREATURE_DIRECTOR:
                  case CREATURE_EDUCATOR:
                  case CREATURE_FASHIONDESIGNER:
                  case CREATURE_GARBAGEMAN:
                  case CREATURE_HSDROPOUT:
                  case CREATURE_LOCKSMITH:
                  case CREATURE_MAILMAN:
                  case CREATURE_PLUMBER:
                  case CREATURE_PRISONER:
                  case CREATURE_PROGRAMMER:
                  case CREATURE_PROSTITUTE:
                  case CREATURE_PSYCHOLOGIST:
                  case CREATURE_SECRET_SERVICE:
                  case CREATURE_SEWERWORKER:
                  case CREATURE_TAXIDRIVER:
                  case CREATURE_THIEF:
                  case CREATURE_TRUCKER:
                  case CREATURE_WORKER_FACTORY_CHILD:
                  case CREATURE_WORKER_SERVANT:
                  case CREATURE_WORKER_SWEATSHOP:
                    cr.activity.type = ACTIVITY_TEACH_COVERT;
                  case CREATURE_AUTHOR:
                  case CREATURE_BANK_MANAGER:
                  case CREATURE_BANK_TELLER:
                  case CREATURE_CAMERAMAN:
                  case CREATURE_CARSALESMAN:
                  case CREATURE_CHEF:
                  case CREATURE_CLERK:
                  case CREATURE_COLLEGESTUDENT:
                  case CREATURE_GRADUATESTUDENT:
                  case CREATURE_CORPORATE_CEO:
                  case CREATURE_CORPORATE_MANAGER:
                  case CREATURE_CRITIC_ART:
                  case CREATURE_CRITIC_MUSIC:
                  case CREATURE_DANCER:
                  case CREATURE_ENGINEER:
                  case CREATURE_FASTFOODWORKER:
                  case CREATURE_BAKER:
                  case CREATURE_BARISTA:
                  case CREATURE_BARTENDER:
                  case CREATURE_FOOTBALLCOACH:
                  case CREATURE_HAIRSTYLIST:
                  case CREATURE_HIPPIE:
                  case CREATURE_JOURNALIST:
                  case CREATURE_JUDGE_CONSERVATIVE:
                  case CREATURE_JUDGE_LIBERAL:
                  case CREATURE_JUROR:
                  case CREATURE_LANDLORD:
                  case CREATURE_LAWYER:
                  case CREATURE_MATHEMATICIAN:
                  case CREATURE_MUSICIAN:
                  case CREATURE_NEWSANCHOR:
                  case CREATURE_NUN:
                  case CREATURE_OFFICEWORKER:
                  case CREATURE_PAINTER:
                  case CREATURE_PHOTOGRAPHER:
                  case CREATURE_POLITICALACTIVIST:
                  case CREATURE_POLITICIAN:
                  case CREATURE_PRIEST:
                  case CREATURE_RADIOPERSONALITY:
                  case CREATURE_RETIREE:
                  case CREATURE_SCIENTIST_EMINENT:
                  case CREATURE_SCIENTIST_LABTECH:
                  case CREATURE_SCULPTOR:
                  case CREATURE_SOCIALITE:
                  case CREATURE_TEACHER:
                  case CREATURE_TEENAGER:
                  case CREATURE_TELEMARKETER:
                  case CREATURE_WORKER_FACTORY_NONUNION:
                  case CREATURE_WORKER_FACTORY_UNION:
                  case CREATURE_WORKER_JANITOR:
                  case CREATURE_WORKER_SECRETARY:
                  case CREATURE_YOGAINSTRUCTOR:
                  case CREATURE_SCION_TV:
                  case CREATURE_SCION_LCS:
                  default:
                    cr.activity.type = ACTIVITY_TEACH_POLITICS;
                }
            }
          case Key.i:
            if (hostagecount > 0) {
              final oact = Activity.copy(cr.activity);
              cr.activity.type = ACTIVITY_NONE;
              await selectTendhostage(cr);
              if (cr.activity.type == ACTIVITY_HOSTAGETENDING) {
                break;
              } else {
                cr.activity = Activity.copy(oact);
              }
            }
            state = oldstate;
          case Key.l:
            updateClassChoice(cr, choice);
          case Key.m:
            if (clinicTime(cr) != 0) {
              cr.activity.type = ACTIVITY_CLINIC;
            } else {
              state = oldstate;
            }
          case Key.h:
            if (cr.getSkill(SKILL_FIRSTAID) != 0) {
              cr.activity.type = ACTIVITY_HEAL;
            } else {
              state = oldstate;
            }
          case Key.z:
            if (havedead != 0) {
              cr.activity.type = ACTIVITY_BURY;
            } else {
              state = oldstate;
            }
          case Key.e:
            if (sieged == 0) {
              // create a temp squad containing just this liberal
              final oldsquadid = cr.squadId;
              final Squad? oldactivesquad = activeSquad;
              activeSquad = Squad();
              activeSquad!.name.setText("Temporary Squad");
              activeSquad!.id = nextSquadId;
              activeSquad!.squad[0] = cr;
              cr.squadId = activeSquad!.id;
              // go to equipment screen
              await equip(locations[activeSquad!.squad[0]!.location].loot, -1);
              // once you're done, restore original squad status.
              activeSquad = oldactivesquad;
              cr.squadId = oldsquadid;
            }
            state = oldstate;
          case Key.x:
            cr.activity.type = ACTIVITY_NONE;
          default:
            state = oldstate;
        }
      }
      // Enter pressed
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      // ? Pressed
      if (c == Key.questionMark) {
        if (state == Key.a ||
            state == Key.b ||
            state == Key.c ||
            state == Key.d) {
          await helpActivities(cr.activity.type);
        }
      }
    }
  }

  Future<void> activateBulk() async {
    final temppool = activatableLiberals();
    if (temppool.isEmpty) {
      return;
    }
    int page = 0;
    int selectedactivity = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      addText("Activate Uninvolved Liberals");
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4CURRENT ACTIVITY\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 51);
      addText("BULK ACTIVITY");
      if (selectedactivity == 0) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(2, 51);
      addText("1 - Liberal Activism");
      markChoice(2, 51, screen.x - 51, Key.num1);
      if (selectedactivity == 1) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(3, 51);
      addText("2 - Legal Fundraising");
      markChoice(3, 51, screen.x - 51, Key.num2);
      if (selectedactivity == 2) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(4, 51);
      addText("3 - Illegal Fundraising");
      markChoice(4, 51, screen.x - 51, Key.num3);
      if (selectedactivity == 3) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(5, 51);
      addText("4 - Checking Polls");
      markChoice(5, 51, screen.x - 51, Key.num4);
      if (selectedactivity == 4) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(6, 51);
      addText("5 - Stealing Cars");
      markChoice(6, 51, screen.x - 51, Key.num5);
      if (selectedactivity == 5) {
        setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      } else {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      }
      move(7, 51);
      addText("6 - Community Service");
      markChoice(7, 51, screen.x - 51, Key.num6);
      int y = 2;
      for (
        int p = page * 19;
        p < temppool.length && p < page * 19 + 19;
        p++, y++
      ) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        markChoice(y, 0, math.min(25, screen.x), Key.a + y - 2);
        move(y, 25);
        setActivityColor(temppool[p].activity.type);
        addText(getActivity(temppool[p].activity));
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText(
        "Press a Letter to Assign an Activity.  Press a Number to select an Activity.",
      );
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < temppool.length);
      doneChoice(24, 66);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < temppool.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < temppool.length) {
          switch (selectedactivity) {
            case 0:
              if (temppool[p].getAttribute(ATTRIBUTE_WISDOM, true) > 7 ||
                  temppool[p].juice < 0) {
                temppool[p].activity.type = ACTIVITY_COMMUNITYSERVICE;
              } else if (temppool[p].getAttribute(ATTRIBUTE_WISDOM, true) > 4) {
                temppool[p].activity.type = ACTIVITY_TROUBLE;
              } else {
                if (temppool[p].getSkill(SKILL_COMPUTERS) > 2) {
                  temppool[p].activity.type = ACTIVITY_HACKING;
                } else if (temppool[p].getSkill(SKILL_ART) > 1) {
                  temppool[p].activity.type = ACTIVITY_GRAFFITI;
                  temppool[p].activity.arg = -1;
                } else {
                  temppool[p].activity.type = ACTIVITY_TROUBLE;
                }
              }
            case 1:
              if (temppool[p].getWeapon().isInstrument()) {
                temppool[p].activity.type = ACTIVITY_SELL_MUSIC;
              } else if (temppool[p].getSkill(SKILL_ART) > 1) {
                temppool[p].activity.type = ACTIVITY_SELL_ART;
              } else if (temppool[p].getSkill(SKILL_TAILORING) > 1) {
                temppool[p].activity.type = ACTIVITY_SELL_TSHIRTS;
              } else if (temppool[p].getSkill(SKILL_MUSIC) > 1) {
                temppool[p].activity.type = ACTIVITY_SELL_MUSIC;
              } else if (temppool[p].getSkill(SKILL_WRITING) > 1) {
                temppool[p].activity.type = ACTIVITY_SELL_LITERATURE;
              } else {
                temppool[p].activity.type = ACTIVITY_DONATIONS;
              }
            case 2:
              if (temppool[p].getSkill(SKILL_COMPUTERS) > 1) {
                temppool[p].activity.type = ACTIVITY_CCFRAUD;
              } else if (temppool[p].getSkill(SKILL_SEDUCTION) > 1 &&
                  temppool[p].age >= 18) {
                temppool[p].activity.type = ACTIVITY_PROSTITUTION;
              } else {
                temppool[p].activity.type = ACTIVITY_SELL_DRUGS;
              }
            case 3:
              temppool[p].activity.type = ACTIVITY_POLLS;
            case 4:
              temppool[p].activity.type = ACTIVITY_STEALCARS;
            case 5:
              temppool[p].activity.type = ACTIVITY_COMMUNITYSERVICE;
          }
        }
      }
      if (c >= Key.num1 && c <= Key.num6) {
        selectedactivity = c - Key.num1;
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> selectTendhostage(Creature? cr) async {
    final temppool = <Creature>[];
    for (int p = 0; p < pool.length; p++) {
      if (pool[p].align != 1 &&
          pool[p].alive &&
          pool[p].location == cr!.location) {
        temppool.add(pool[p]);
      }
    }
    if (temppool.isEmpty) {
      return;
    }
    if (temppool.length == 1) {
      cr!.activity.type = ACTIVITY_HOSTAGETENDING;
      cr.activity.arg = temppool[0].id;
      return;
    }
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(0, 0);
      addText("Which hostage will ");
      addText(cr!.name);
      addText(" be watching over?");
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4CODE NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4SKILL\u00c4\u00c4\u00c4HEALTH\u00c4\u00c4\u00c4LOCATION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      move(1, 57);
      addText("DAYS IN CAPTIVITY");
      int y = 2;
      for (
        int p = page * 19;
        p < temppool.length && p < page * 19 + 19;
        p++, y++
      ) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        markChoice(y, 0, math.min(25, screen.x), Key.a + y - 2);
        int bright = 0;
        int skill = 0;
        for (int sk = 0; sk < SKILLNUM; sk++) {
          skill += temppool[p].getSkill(sk);
          if (temppool[p].getSkillIp(sk) >=
                  100 + 10 * temppool[p].getSkill(sk) &&
              temppool[p].getSkill(sk) < temppool[p].skillCap(sk, true)) {
            bright = 1;
          }
        }
        setColor(COLOR_WHITE, COLOR_BLACK, bright != 0, false);
        move(y, 25);
        addText(skill);
        printHealthStat(temppool[p], y, 33, TRUE);
        if (mode == REVIEWMODE_JUSTICE) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        textAt(y, 42, locations[temppool[p].location].getName(1, true));
        move(y, 57);
        setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        addText(temppool[p].joinDays);
        addText(" ");
        if (temppool[p].joinDays > 1) {
          addText("Days");
        } else {
          addText("Day");
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to select a Conservative");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < temppool.length);
      doneChoice(24, 66);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < temppool.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + (c - Key.a);
        if (p < temppool.length) {
          cr.activity.type = ACTIVITY_HOSTAGETENDING;
          cr.activity.arg = temppool[p].id;
          return;
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<int> selectHostagefundinglevel(Creature? cr, Creature? hs) async {
    int flevel = -1;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    printFunds(0, 1, "Money: ");
    move(0, 0);
    addText("Select a Funding Level for this Operation:");
    move(2, 0);
    addText("A - Don't spend anything.  ");
    addText(cr!.name);
    addText(" is just on watch duty.");
    move(3, 0);
    addText("B - Don't spend anything.  ");
    addText(cr.name);
    addText(" will turn the prisoner over time.");
    move(4, 0);
    addText("C - \$20 per day.  Enough for some props.");
    move(5, 0);
    addText("D - \$50 per day.  ");
    addText(cr.name);
    addText(" will go for a thrifty indoctrination.");
    move(6, 0);
    addText("E - \$100 per day.  ");
    addText(cr.name);
    addText(" needs enough freedom to be creative.");
    move(7, 0);
    addText(
      "F - \$500 per day.  It is imperative that the Conservative be turned quickly.",
    );
    move(8, 0);
    addText(
      "K - This Conservative has become a liability and needs to be terminated.",
    );
    move(10, 0);
    addText("Enter - On second thought, this isn't a job for ");
    addText(cr.name);
    addText(".");
    do {
      final c = await getKey();
      if (c == Key.a) {
        flevel = 0;
      }
      if (c == Key.b) {
        flevel = 1;
      }
      if (c == Key.c) {
        flevel = 20;
      }
      if (c == Key.d) {
        flevel = 50;
      }
      if (c == Key.e) {
        flevel = 100;
      }
      if (c == Key.f) {
        flevel = 500;
      }
      if (c == Key.k) {
        flevel = 666;
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    } while (flevel == -1);
    return flevel;
  }

  // Return the difficulty of tracking this character type down, for the
  // purpose of the activation menu. 0 is trivial, 10 is impossible.
  int _currentDifficulty(RecruitData data) {
    if (data.type != CREATURE_MUTANT) return data.difficulty;
    final nuclear = laws[LAW_NUCLEARPOWER] == -2;
    final pollution = laws[LAW_POLLUTION] == -2;
    if (nuclear && pollution) return 2;
    return nuclear || pollution ? 6 : 9;
  }

  int recruitFindDifficulty(int creatureType) {
    for (int i = 0; i < recruitableCreatures.length; i++) {
      if (recruitableCreatures[i].type == creatureType) {
        return _currentDifficulty(recruitableCreatures[i]);
      }
    }
    return 10;
  }

  FixedText recruitName(int creatureType) {
    for (int i = 0; i < recruitableCreatures.length; i++) {
      if (recruitableCreatures[i].type == creatureType) {
        return recruitableCreatures[i].name;
      }
    }
    return FixedText.fromString("missingno");
  }

  Future<void> recruitSelect(Creature cr) async {
    // Number of recruitable creatures
    final options = recruitableCreatures.length;
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("What type of person will ");
      addText(cr.name);
      addText(" try to meet and recruit today?");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4TYPE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4DIFFICULTY TO ARRANGE MEETING\u00c4\u00c4",
      );
      int y = 2;
      int difficulty = 0;
      for (int p = page * 19; p < options && p < page * 19 + 19; p++) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(recruitableCreatures[p].name);
        markChoice(y, 0, math.min(49, screen.x), Key.a + y - 2);
        move(y, 49);
        difficulty = _currentDifficulty(recruitableCreatures[p]);
        switch (difficulty) {
          case 0:
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            addText("Simple");
          case 1:
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            addText("Very Easy");
          case 2:
            setColor(COLOR_CYAN, COLOR_BLACK, false, false);
            addText("Easy");
          case 3:
            setColor(COLOR_BLUE, COLOR_BLACK, true, false);
            addText("Below Average");
          case 4:
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("Average");
          case 5:
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            addText("Above Average");
          case 6:
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            addText("Hard");
          case 7:
            setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
            addText("Very Hard");
          case 8:
            setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
            addText("Extremely Difficult");
          case 9:
            setColor(COLOR_RED, COLOR_BLACK, false, false);
            addText("Nearly Impossible");
          default:
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            addText("Impossible");
        }
        y++;
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to select a Profession");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < options);
      doneChoice(22, 66);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < options) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + (c - Key.a);
        if (p < options) {
          cr.activity.type = ACTIVITY_RECRUITING;
          cr.activity.arg = recruitableCreatures[p].type;
          break;
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
    return;
  }

  Future<void> selectMakeclothing(Creature? cr) async {
    final armortypei = <int>[];
    for (int a = 0; a < armorTypes.length; a++) {
      if (armorTypes[a].getMakeDifficulty() == 0) {
        continue;
      }
      if (armorTypes[a].deathsquadLegality() &&
          (laws[LAW_POLICEBEHAVIOR] != -2 || laws[LAW_DEATHPENALTY] != -2)) {
        continue;
      }
      armortypei.add(a);
    }
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText("Which will ");
      addText(cr!.name);
      addText(" try to make?   (Note: Half Cost if you have cloth)");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(1, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4DIFFICULTY\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4COST\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      int y = 2;
      int difficulty = 0;
      for (
        int p = page * 19;
        p < armortypei.length && p < page * 19 + 19;
        p++, y++
      ) {
        difficulty = armorDifficultyByType(armorTypes[armortypei[p]], cr);
        if (difficulty < 0) {
          difficulty = 0;
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, 0);
        addChar((y + upperA - 2).toSigned(8));
        addText(" - ");
        addText(armorTypes[armortypei[p]].getName());
        markChoice(y, 0, math.min(40, screen.x), Key.a + y - 2);
        move(y, 37);
        switch (difficulty) {
          case 0:
            setColor(COLOR_GREEN, COLOR_BLACK, true, false);
            addText("Simple");
          case 1:
            setColor(COLOR_CYAN, COLOR_BLACK, true, false);
            addText("Very Easy");
          case 2:
            setColor(COLOR_CYAN, COLOR_BLACK, false, false);
            addText("Easy");
          case 3:
            setColor(COLOR_BLUE, COLOR_BLACK, true, false);
            addText("Below Average");
          case 4:
            setColor(COLOR_WHITE, COLOR_BLACK, true, false);
            addText("Average");
          case 5:
            setColor(COLOR_WHITE, COLOR_BLACK, false, false);
            addText("Above Average");
          case 6:
            setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
            addText("Hard");
          case 7:
            setColor(COLOR_MAGENTA, COLOR_BLACK, false, false);
            addText("Very Hard");
          case 8:
            setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
            addText("Extremely Difficult");
          case 9:
            setColor(COLOR_RED, COLOR_BLACK, false, false);
            addText("Nearly Impossible");
          default:
            setColor(COLOR_RED, COLOR_BLACK, true, false);
            addText("Impossible");
        }
        setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        final price =
            String.fromCharCode(36) +
            armorTypes[armortypei[p]].getMakePrice().toString();
        move(y, 64 - price.length);
        addText(price);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to select a Type of Clothing");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 19 < armortypei.length);
      doneChoice(22, 66);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < armortypei.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < armortypei.length) {
          cr.activity.type = ACTIVITY_MAKE_ARMOR;
          cr.activity.arg = armortypei[p];
          return;
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  int armorDifficulty(Armor type, Creature? cr) {
    return armorDifficultyByType(
      armorTypes[armorTypeIndex(type.getItemtypename())],
      cr,
    );
  }

  int armorDifficultyByType(ArmorType type, Creature? cr) {
    final basedif =
        type.getMakeDifficulty() - cr!.getSkill(SKILL_TAILORING) + 3;
    return basedif < 0 ? 0 : basedif;
  }

  Future<int> selectTroublefundinglevel(Creature? cr) async {
    int flevel = -1;
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    printFunds(0, 1, "Money: ");
    move(0, 0);
    addText("Select a Funding Level for this Operation:");
    move(2, 0);
    addText("A - Don't spend anything.  ");
    addText(cr!.name);
    addText(" just needs something constructive to do.");
    move(3, 0);
    addText("B - \$20 per day.  Some minor purchases are needed.");
    move(4, 0);
    addText("C - \$50 per day.  Disobedience costs money.");
    move(5, 0);
    addText("D - \$100 per day.  Enough to be really disobedient.");
    move(6, 0);
    addText("E - \$500 per day.  The Machine will buckle under the weight of");
    move(7, 0);
    addText("    ");
    addText(cr.name);
    addText("'s Numerous and Varied Liberal Acts.");
    move(9, 0);
    addText("Enter - On second thought, this isn't a job for ");
    addText(cr.name);
    addText(".");
    do {
      final c = await getKey();
      if (c == Key.a) {
        flevel = 0;
      }
      if (c == Key.b) {
        flevel = 20;
      }
      if (c == Key.c) {
        flevel = 50;
      }
      if (c == Key.d) {
        flevel = 100;
      }
      if (c == Key.e) {
        flevel = 500;
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    } while (flevel == -1);
    return flevel;
  }

  Future<int> selectView(Creature? cr, Value<int> v) async {
    int page = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      move(0, 0);
      addText(
        "Write a news story if the LCS makes the news on the selected topic today, or",
      );
      move(1, 0);
      addText(
        "write editorials if there is no current news but there is public interest.",
      );
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(2, 0);
      addText(
        "\u00c4\u00c4\u00c4\u00c4TOPIC\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4INTEREST\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      int y = 3;
      const x = 0;
      for (int p = page * 18; p < VIEWNUM - 4 && p < page * 18 + 18; p++, y++) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        move(y, x);
        addChar((p - page * 18 + upperA).toSigned(8));
        addText(" - ");
        addText(getView(p, false));
        markChoice(y, 0, math.min(44, screen.x), Key.a + p % 18);
        move(y, 44);
        if (publicInterest[p] > 100) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
          addText("Extremely Controversial");
        } else if (publicInterest[p] > 50) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
          addText("Dinner Table Topic");
        } else if (publicInterest[p] > 10) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          addText("Significant Interest");
        } else if (publicInterest[p] > 0) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
          addText("Minor Discussion");
        } else {
          setColor(COLOR_BLACK, COLOR_BLACK, true, false);
          addText("Exhausted");
        }
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to select a Topic");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 18 < VIEWNUM - 4);
      doneChoice(22, 66);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 18 < VIEWNUM - 4) {
        page++;
      }
      if (c >= Key.a && c < Key.a + 18) {
        final p = page * 18 + c - Key.a;
        if (p < VIEWNUM - 4) {
          v.value = p;
          return 1;
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
    return 0;
  }
}
