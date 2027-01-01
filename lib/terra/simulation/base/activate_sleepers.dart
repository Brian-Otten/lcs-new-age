// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension BaseActivateSleepersRules on TerraSimulation {
  Future<void> activateSleepers() async {
    final temppool = <Creature>[];
    // Comb the pool of Liberals for sleeper agents
    for (int p = 0; p < pool.length; p++) {
      // Select only sleepers that can work
      if (pool[p].alive &&
          pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
          pool[p].align == ALIGN_LIBERAL &&
          pool[p].hiding == 0 &&
          pool[p].clinic == 0 &&
          pool[p].dating == 0) {
        temppool.add(pool[p]);
      }
    }
    if (temppool.isEmpty) {
      return;
    }
    sortLiberals(
      temppool,
      activeSortingChoice[SORTINGCHOICE_ACTIVATESLEEPERS],
      false,
    );
    int page = 0;
    while (true) {
      music.play(MUSIC_SLEEPERS);
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      addText("Activate Sleeper Agents");
      makeDelimiter(1, 0);
      move(1, 4);
      addText("CODE NAME");
      move(1, 25);
      addText("JOB");
      move(1, 42);
      addText("SITE");
      move(1, 57);
      addText("ACTIVITY");
      int y = 2;
      for (
        int p = page * 9;
        p < temppool.length && p < page * 9 + 9;
        p++, y += 2
      ) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        charAt(y, 0, ((y - 2) ~/ 2 + upperA).toSigned(8));
        addText(" - ");
        addText(temppool[p].name);
        markChoice(y, 0, math.min(25, screen.x), Key.a + p % 9);
        move(y, 25);
        addText(temppool[p].getTypeName());
        move(y + 1, 6);
        addText("Effectiveness: ");
        if (temppool[p].infiltration > 0.800000011) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else if (temppool[p].infiltration > 0.600000024) {
          setColor(COLOR_MAGENTA, COLOR_BLACK, true, false);
        } else if (temppool[p].infiltration > 0.400000006) {
          setColor(COLOR_YELLOW, COLOR_BLACK, true, false);
        } else if (temppool[p].infiltration > 0.200000003) {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        } else if (temppool[p].infiltration > 0.100000001) {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_GREEN, COLOR_BLACK, false, false);
        }
        addText((float32(temppool[p].infiltration * 100.0) + 0.5).truncate());
        addText("%");
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        textAt(y, 42, locations[temppool[p].workLocation].getName(1, true));
        move(y, 57);
        // Let's add some color here...
        setActivityColor(temppool[p].activity.type);
        addText(getActivity(temppool[p].activity));
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(22, 0);
      addText("Press a Letter to Assign an Activity.");
      move(23, 0);
      addPageStr(previous: page > 0, next: (page + 1) * 9 < temppool.length);
      addText(" T to sort people.");
      markChoice(23, screen.x - 17, 17, Key.t);
      doneChoice(22, 66);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      final c = await getKey();
      // PAGE UP
      if ((c == pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 9 < temppool.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.i) {
        final p = page * 9 + (c - Key.a);
        if (p < temppool.length) {
          await activateSleeper(temppool[p]);
        }
      }
      if (c == Key.t) {
        await sortingPrompt(SORTINGCHOICE_ACTIVATESLEEPERS);
        sortLiberals(
          temppool,
          activeSortingChoice[SORTINGCHOICE_ACTIVATESLEEPERS],
          true,
        );
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> activateSleeper(Creature? cr) async {
    int state = 0;
    while (true) {
      erase();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      printFunds(0, 1, "Money: ");
      move(0, 0);
      addText("Taking Undercover Action:   What will ");
      addText(cr!.name);
      addText(" focus on?");
      printCreatureInfo(cr, 255);
      makeDelimiter(8, 0);
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.a, false);
      move(10, 1);
      addText("A - Communication and Advocacy");
      markChoice(10, 1, 30, Key.a);
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.b, false);
      move(11, 1);
      addText("B - Espionage");
      markChoice(11, 1, 13, Key.b);
      setColor(COLOR_WHITE, COLOR_BLACK, state == Key.c, false);
      move(12, 1);
      addText("C - Join the Active LCS");
      markChoice(12, 1, 23, Key.c);
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(20, 40);
      addText("Enter - Confirm Selection");
      markChoice(20, 40, 25, ENTER);
      switch (state) {
        case Key.a:
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_NONE,
            false,
          );
          move(10, 40);
          addText("1 - Lay Low");
          markChoice(10, 40, 11, Key.num1);
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SLEEPER_LIBERAL,
            false,
          );
          move(11, 40);
          addText("2 - Advocate Liberalism");
          markChoice(11, 40, 23, Key.num2);
          move(12, 40);
          if (subordinatesLeft(cr) != 0) {
            setColor(
              COLOR_WHITE,
              COLOR_BLACK,
              cr.activity.type == ACTIVITY_SLEEPER_RECRUIT,
              false,
            );
            addText("3 - Expand Sleeper Network");
            markChoice(12, 40, 26, Key.num3);
          } else {
            setColor(COLOR_BLACK, COLOR_BLACK, true, false);
            if (cr.flag & CREATUREFLAG_BRAINWASHED != 0) {
              addText("3 - [Enlightened Can't Recruit]");
            } else {
              addText("3 - [Need More Juice to Recruit]");
            }
          }
        case Key.b:
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SLEEPER_SPY,
            false,
          );
          move(10, 40);
          addText("1 - Uncover Secrets");
          markChoice(10, 40, 19, Key.num1);
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SLEEPER_EMBEZZLE,
            false,
          );
          move(11, 40);
          addText("2 - Embezzle Funds");
          markChoice(11, 40, 18, Key.num2);
          setColor(
            COLOR_WHITE,
            COLOR_BLACK,
            cr.activity.type == ACTIVITY_SLEEPER_STEAL,
            false,
          );
          move(12, 40);
          addText("3 - Steal Equipment");
          markChoice(12, 40, 19, Key.num3);
      }
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      switch (cr.activity.type) {
        case ACTIVITY_NONE:
          move(22, 3);
          addText(cr.name);
          addText(" will stay out of trouble.");
        case ACTIVITY_SLEEPER_LIBERAL:
          move(22, 3);
          addText(cr.name);
          addText(" will build support for Liberal causes.");
        case ACTIVITY_SLEEPER_RECRUIT:
          if (subordinatesLeft(cr) != 0) {
            move(22, 3);
            addText(cr.name);
            addText(" will try to recruit additional sleeper agents.");
          }
        case ACTIVITY_SLEEPER_MARRY:
          if (subordinatesLeft(cr) != 0) {
            move(22, 3);
            addText(cr.name);
            addText(" will induct new LCS members through love.");
          }
        case ACTIVITY_SLEEPER_SPY:
          move(22, 3);
          addText(cr.name);
          addText(" will snoop around for secrets and enemy plans.");
        case ACTIVITY_SLEEPER_EMBEZZLE:
          move(22, 3);
          addText(cr.name);
          addText(" will embezzle money for the LCS.");
        case ACTIVITY_SLEEPER_STEAL:
          move(22, 3);
          addText(cr.name);
          addText(" will steal equipment and send it to the Shelter.");
      }
      final c = await getKey();
      if (c >= Key.a && c <= Key.c) {
        state = c;
        if (state == Key.c) cr.activity.type = ACTIVITY_SLEEPER_JOINLCS;
      } else if (c >= Key.num1 && c <= Key.num3) {
        switch (state) {
          case Key.a:
            switch (c) {
              case Key.num1:
                cr.activity.type = ACTIVITY_NONE;
              case Key.num2:
                cr.activity.type = ACTIVITY_SLEEPER_LIBERAL;
              case Key.num3:
                if (subordinatesLeft(cr) != 0) {
                  cr.activity.type = ACTIVITY_SLEEPER_RECRUIT;
                }
            }
          case Key.b:
            switch (c) {
              case Key.num1:
                cr.activity.type = ACTIVITY_SLEEPER_SPY;
              case Key.num2:
                cr.activity.type = ACTIVITY_SLEEPER_EMBEZZLE;
              case Key.num3:
                cr.activity.type = ACTIVITY_SLEEPER_STEAL;
            }
        }
      }
      if (c == Key.x) {
        cr.activity.type = ACTIVITY_NONE;
        break;
      }
      if (c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }
}
