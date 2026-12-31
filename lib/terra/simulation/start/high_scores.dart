// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension StartHighScoresRules on TerraSimulation {
  Future<void> viewHighScores(int musicoverride) async {
    if (musicoverride != MUSIC_OFF) {
      music.play(musicoverride);
    }
    int s = 0;
    loadHighScores();
    int validsum = 0;
    for (s = 0; s < SCORENUM; s++) {
      if (scores[s].valid != 0) {
        validsum++;
      }
    }
    if (validsum == 0) {
      return;
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    move(0, 0);
    addText("The Liberal ELITE");
    int y = 2;
    for (s = 0; s < SCORENUM; s++) {
      if (scores[s].valid != 0) {
        if (yourScore == s &&
            (scores[s].endtype == END_WON ||
                scores[s].endtype == END_TRUEWON)) {
          setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else if (yourScore == s) {
          setColor(COLOR_RED, COLOR_BLACK, true, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        }
        move(y, 0);
        addText(scores[s].slogan);
        if (yourScore == s && scores[s].endtype == END_WON) {
          setColor(COLOR_GREEN, COLOR_BLACK, false, false);
        } else if (yourScore == s) {
          setColor(COLOR_RED, COLOR_BLACK, false, false);
        } else {
          setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        move(y + 1, 0);
        switch (scores[s].endtype) {
          case END_WON:
            addText("The Liberal Crime Squad liberalized the country in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_VICTORY);
            }
          case END_TRUEWON:
            addText("The Liberal Crime Squad saved the entire world in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_VICTORY);
            }
          case END_POLICE:
            addText("The Liberal Crime Squad was brought to justice in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_CIA:
            addText("The Liberal Crime Squad was blotted out in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_HICKS:
            addText("The Liberal Crime Squad was mobbed in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_CORP:
            addText("The Liberal Crime Squad was downsized in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_DEAD:
            addText("The Liberal Crime Squad was KIA in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_REAGAN:
            addText("The country was Reaganified in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_REAGANIFIED);
            }
          case END_PRISON:
            addText("The Liberal Crime Squad died in prison in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_EXECUTED:
            addText("The Liberal Crime Squad was executed in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_DATING:
            addText("The Liberal Crime Squad was on vacation in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_HIDING:
            addText("The Liberal Crime Squad was in permanent hiding in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_DISBANDLOSS:
            addText("The Liberal Crime Squad was hunted down in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_DISPERSED:
            addText("The Liberal Crime Squad was scattered in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_CCS:
            addText("The Liberal Crime Squad was out-Crime Squadded in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_FIREMEN:
            addText("The Liberal Crime Squad was burned in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_STALIN:
            addText("The country was Stalinized in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_STALINIZED);
            }
          case END_ICA:
            addText("The Liberal Crime Squad was marked in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_CHURCH:
            addText("The Liberal Crime Squad was damned to Hell in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_MAFIA:
            addText("The Liberal Crime Squad slept with the fishes in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_GANGS:
            addText("The Liberal Crime Squad's ass was capped in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_SUPERHEROES:
            addText("The Liberal Crime Squad was super-beat-down in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_SUPERCRIMINALS:
            addText("The Liberal Crime Squad was discontinued in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_SUPERVILLAIN:
            addText("The Liberal Crime Squad saw the end of the world in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_TERRAVITAE:
            addText("The Liberal Crime Squad was selected against in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_MURDERERS:
            addText("The Liberal Crime Squad was murdered in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_REVOLUTION:
            addText(
              "The Liberal Crime Squad did not like the outcome of the revolution in ",
            );
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_REAGANIFIED);
            }
          case END_SECRET:
            addText("The Liberal Crime Squad didn't complete the mission in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
          case END_EXTINCTION:
            addText("Life on Earth came to an end in ");
            if (yourScore == s && musicoverride == MUSIC_OFF) {
              music.play(MUSIC_DEFEAT);
            }
        }
        addText(getMonth(scores[s].month, false));
        addText(" ");
        addText(scores[s].year);
        addText(". ");
        move(y + 2, 0);
        addText("Recruits: ");
        addText(scores[s].statRecruits);
        move(y + 3, 0);
        addText("Martyrs: ");
        addText(scores[s].statDead);
        move(y + 2, 20);
        addText("Kills: ");
        addText(scores[s].statKills);
        move(y + 3, 20);
        addText("Kidnappings: ");
        addText(scores[s].statKidnappings);
        move(y + 2, 40);
        addText("\$ Taxed: ");
        addText(scores[s].statFunds);
        move(y + 3, 40);
        addText("\$ Spent: ");
        addText(scores[s].statSpent);
        move(y + 2, 60);
        addText("Flags Bought: ");
        addText(scores[s].statBuys);
        move(y + 3, 60);
        addText("Flags Burned: ");
        addText(scores[s].statBurns);
        y += 4;
      }
    }
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    // UNIVERSAL STATS
    move(22, 0);
    addText("Universal Liberal Statistics:");
    move(23, 0);
    addText("Recruits: ");
    addText(ustatRecruits);
    move(24, 0);
    addText("Martyrs: ");
    addText(ustatDead);
    move(23, 20);
    addText("Kills: ");
    addText(ustatKills);
    move(24, 20);
    addText("Kidnappings: ");
    addText(ustatKidnappings);
    move(23, 40);
    addText("\$ Taxed: ");
    addText(ustatFunds);
    move(24, 40);
    addText("\$ Spent: ");
    addText(ustatSpent);
    move(23, 60);
    addText("Flags Bought: ");
    addText(ustatBuys);
    move(24, 60);
    addText("Flags Burned: ");
    addText(ustatBurns);
    await getKey();
  }

  void saveHighScore(int endtype) {
    loadHighScores();
    // MERGE THE STATS
    ustatRecruits += statRecruits;
    ustatDead += statDead;
    ustatKills += statKills;
    ustatKidnappings += statKidnappings;
    ustatFunds += ledger.totalIncome;
    ustatSpent += ledger.totalExpense;
    ustatBuys += statBuys;
    ustatBurns += statBurns;
    // PLACE THIS HIGH SCORE BY DATE IF NECESSARY
    yourScore = -1;
    for (int s = 0; s < SCORENUM; s++) {
      if (endtype == END_WON &&
              scores[s].endtype == END_WON &&
              year == scores[s].year &&
              month == scores[s].month &&
              ledger.totalExpense + ledger.totalExpense >
                  scores[s].statSpent + scores[s].statFunds ||
          endtype == END_WON &&
              scores[s].endtype == END_WON &&
              (year < scores[s].year ||
                  year == scores[s].year && month < scores[s].month) ||
          endtype == END_WON && scores[s].endtype != END_WON ||
          endtype != END_WON &&
              scores[s].endtype != END_WON &&
              ledger.totalExpense + ledger.totalIncome >
                  scores[s].statSpent + scores[s].statFunds ||
          scores[s].valid == 0) {
        for (int s2 = SCORENUM - 1; s2 >= s + 1; s2--) {
          scores[s2] = HighScore.copy(scores[s2 - 1]);
        }
        scores[s].slogan.setText(slogan.toString());
        scores[s].month = month;
        scores[s].year = year;
        scores[s].statRecruits = statRecruits;
        scores[s].statDead = statDead;
        scores[s].statKills = statKills;
        scores[s].statKidnappings = statKidnappings;
        scores[s].statFunds = ledger.totalIncome;
        scores[s].statSpent = ledger.totalExpense;
        scores[s].statBuys = statBuys;
        scores[s].statBurns = statBurns;
        scores[s].valid = 1;
        scores[s].endtype = endtype;
        yourScore = s;
        break;
      }
    }
    writeHighScores();
  }
}
