// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension StartTitleScreenRules on TerraSimulation {
  Future<void> titleScreen() async {
    // title screen
    erase();
    final str = FixedText(100);
    setColor(COLOR_GREEN, COLOR_BLACK, true, false);
    str.setText("Liberal Crime Squad - Terra Vitae mod");
    move(2, 39 - (str.length - 1 >> 1));
    addText(str);
    setColor(COLOR_WHITE, COLOR_BLACK, true, false);
    str.setText("Inspired by the 1983 version of Oubliette");
    move(4, 39 - (str.length - 1 >> 1));
    addText(str);
    if (loaded != 0) {
      move(6, 39 - (slogan.length - 1 >> 1));
      addText(slogan);
      move(7, 10);
      addText("Liberals Indoctrinated: ");
      addText(statRecruits);
      move(8, 10);
      addText("Liberals Martyred: ");
      addText(statDead);
      move(9, 10);
      addText("Conservatives Killed: ");
      addText(statKills);
      move(7, 47);
      addText("Funds Taxed: ");
      addText(ledger.totalIncome);
      move(8, 47);
      addText("Funds Spent: ");
      addText(ledger.totalExpense);
      move(9, 47);
      addText("Conservatives Kidnapped: ");
      addText(statKidnappings);
    } else {
      switch (rng.draw(32)) {
        case 0:
          str.setText(
            "\"Unjust laws exist; shall we be content to obey them, or shall we",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "endeavor to amend them, and obey them until we have succeeded, or",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "shall we transgress them at once? ... I say, break the law.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Henry David Thoreau");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 1:
          str.setText("\"One has not only a legal, but a moral");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("responsibility to obey just laws.  Conversely, one");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("has a moral responsibility to disobey unjust laws.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Martin Luther King, Jr.");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 2:
          str.setText(
            "\"Civil disobedience is not our problem. Our problem is",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("civil obedience... Protest beyond the law is not a");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "departure from democracy; it is absolutely essential to it.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Howard Zinn");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 3:
          str.setText(
            "\"We have to grasp, as Marx and Adam Smith did, that corporations are",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "not concerned with the common good... If we don't rebel, if we're",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "not physically in an active rebellion, then it's spiritual death.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Chris Hedges");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 4:
          str.setText("\"Civil disobedience becomes a sacred duty when the");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("state has become lawless or corrupt... Non-cooperation");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "with evil is as much a duty as cooperation with good.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Mahatma Gandhi");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 5:
          str.setText("\"Civil disobedience's main goal typically is to try");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("to arouse and inspire others to join and do something.");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "Well, sometimes that is a good tactic, sometimes not.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Noam Chomsky");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 6:
          str.setText("\"Our enemies are innovative and resourceful, and so");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("are we.  They never stop thinking about new ways to");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("harm our country and our people, and neither do we.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 George W. Bush");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 7:
          str.setText("\"When you kill one, it is a");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("tragedy.  When you kill ten");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("million, it is a statistic.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Josef Stalin");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 8:
          str.setText(
            "\"There's an old saying in Tennessee \u00c4\u00c4 I know it's in Texas,",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "probably in Tennessee \u00c4\u00c4 that says, fool me once, shame on",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "\u00c4\u00c4 shame on you. Fool me \u00c4\u00c4 you can't get fooled again.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 George W. Bush");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 9:
          str.setText(
            "\"The great story here for anybody willing to find it and write about",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "it and explain it is this vast right-wing conspiracy that has been",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "conspiring against my husband since the day he announced for President.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Hillary Clinton");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 10:
          str.setText("\"But I don't want to put the");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("cart before the horse.  We");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("don't have a strategy yet.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Barack Obama");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 11:
          str.setText("\"You know how dumb the average person");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("is?  Well, by definition, half of");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("'em are even dumber than THAT.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 J.R. \"Bob\" Dobbs");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 12:
          str.setText("\"I believe we are on an irreversible");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("trend toward more freedom and");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("democracy \u00c4\u00c4 but that could change.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Dan Quayle");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 13:
          str.setText(
            "\"We should invade their countries, kill their leaders and convert them to",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "Christianity.  We weren't punctilious about locating and punishing only Hitler",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "and his top officers.  We carpet-bombed German cities; we killed civilians.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Ann Coulter");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 14:
          str.setText("\"Root out the counterrevolutionaries without mercy,");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "lock up suspicious characters in concentration camps...",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("Shirkers will be shot, regardless of past service.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Leon Trotsky");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 15:
          str.setText("\"I want to see Fegelein at once!  If");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("he's gone AWOL, it's desertion!  Treason!");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("Bring me Fegelein!  Fegelein!  Fegelein!\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Adolf Hitler");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 16:
          str.setText("\"My fellow Americans, I'm pleased to tell you");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("today that I've signed legislation that will outlaw");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("Russia forever.  We begin bombing in five minutes.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Ronald Reagan");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 17:
          str.setText(
            "\"You go into some of these small towns... the jobs have been gone",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "now for 25 years and nothing's replaced them... It's not surprising,",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "then, they get bitter, they cling to guns or religion...\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Barack Obama");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 18:
          str.setText("\"You don't have a peaceful revolution.");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("You don't have a turn-the-other-cheek revolution.");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("There's no such thing as a nonviolent revolution.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Malcolm X");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 19:
          str.setText("\"Politics is war without");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("bloodshed, while war is");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("politics with bloodshed.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Chairman Mao");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 20:
          str.setText(
            "\"Don't think that I have come to bring peace to the Earth.  I did not come to",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "bring peace, but a sword.  For I have come to turn a man against his father, a",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "daughter against her mother, a daughter-in-law against her mother-in-law...\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Jesus Christ");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 21:
          str.setText(
            "\"What signify a few lives lost in a century or two?  The",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "tree of liberty must be refreshed from time to time with",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "the blood of patriots and tyrants.  It is its natural manure.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Thomas Jefferson");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 22:
          str.setText(
            "\"Is it better to be loved or feared?  One might want to be",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "both, but because it is hard to unite them in one person, it",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "is far safer to be feared than loved, if you cannot be both.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Niccolo Machiavelli");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 23:
          str.setText("\"People that are really very weird");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("can get into sensitive positions and");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("have a tremendous impact on history.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Dan Quayle");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 24:
          str.setText(
            "\"The supreme art of war is to subdue the enemy without",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("fighting... If you know the enemy and know yourself");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("you need not fear the results of a hundred battles.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Sun Tzu");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 25:
          str.setText("\"Only two things are infinite, the");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("universe and human stupidity, and");
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("I'm not sure about the former.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Albert Einstein");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 26:
          str.setText(
            "\"As Putin rears his head and comes into the airspace of",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "the United States of America, where \u00c4\u00c4 where do they",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("go?  It's Alaska.  It's just right over the border.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Sarah Palin");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 27:
          str.setText(
            "\"The production of too many useful things results in too many useless people.",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "The only antidote to mental suffering is physical pain.",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "If anything is certain, it is that I myself am not a Marxist.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Karl Marx");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 28:
          str.setText(
            "\"If ignorant of the almighty Time Cube Creation Truth, you",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "deserve to be killed.  Killing you is not immoral \u00c4\u00c4 but",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "justified to save life on Earth for future generations.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Gene Ray");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 29:
          str.setText(
            "\"These hangman rope sneak deadly gangsters, judges & police, trick, trap, rob,",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "wreck, butcher, and murder the people to keep them terrorized in gangster",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "Frankenstein earphone radio slavery for the Communist gangster government.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Francis E. Dec");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 30:
          str.setText(
            "\"If a political party tried to abolish Social Security, unemployment insurance,",
          );
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "labor laws, or farm programs, you'd not hear of them again.  A tiny splinter",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "group thinks they can do it.  Their number is negligible and they are stupid.\"",
          );
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Dwight D. Eisenhower");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
        case 31:
          str.setText("\"If we see that Germany is winning we ought to help");
          move(6, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText(
            "Russia and if Russia is winning we ought to help Germany,",
          );
          move(7, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("and that way let them kill as many as possible.\"");
          move(8, 39 - (str.length - 1 >> 1));
          addText(str);
          str.setText("\u00c4\u00c4 Harry S. Truman");
          move(9, 39 - (str.length - 1 >> 1));
          addText(str);
      }
    }
    str.setText("v3.9 Copyright (C) 2002-4, Tarn Adams");
    move(11, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("A Bay 12 Games Production");
    move(12, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("http://bay12games.com/lcs/");
    move(13, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText(
      "Terra Vitae by SlatersQuest | New Age by Ashley S. Fox | AI-made fork",
    );
    move(14, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("v3.0 Maintained by the Open Source Community");
    move(15, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("http://sourceforge.net/projects/lcsgame/");
    move(16, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("http://www.bay12games.com/forum/index.php?board=3.0");
    move(17, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("http://lcs.wikidot.com/");
    move(18, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText(
      "Press ESC now to quit.  Quitting later causes your progress to be saved.",
    );
    move(20, 39 - (str.length - 1 >> 1));
    addText(str);
    str.setText("Press any other key to pursue your Liberal Agenda!");
    final startWidth = str.length;
    move(22, 39 - (str.length - 1 >> 1));
    addText(str);
    move(24, 79);
    addText("+");
    terraVitaeRecord = openFile("TVRecord.txt", "ab");
    int c = 0;
    do {
      if (c == Key.m) {
        music.enableIf(!music.isEnabled());
      }
      if (music.isEnabled()) {
        str.setText("Press M to turn off the Music.");
      } else {
        str.setText("Press M to turn on some Music.");
      }
      move(21, 39 - (str.length - 1 >> 1));
      addText(str);
      markChoice(21, screen.x - str.length, str.length, Key.m);
      markChoice(22, 39 - ((startWidth - 1) >> 1), startWidth, Key.space);
      if (c == ESC) {
        endGame(0);
      }
      c = await getKey();
    } while (c == Key.m || c == ESC);
    await viewHighScores(MUSIC_OFF);
    if (loaded == 0) {
      await setupNewGame();
      await makeCharacter();
      await recordMonth();
    }
    mode = GAMEMODE_BASE;
    await baseMode();
    await saveGame("saveTV3.0.dat");
  }
}
