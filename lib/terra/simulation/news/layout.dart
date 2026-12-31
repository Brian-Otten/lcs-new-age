// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension NewsLayoutRules on TerraSimulation {
  void preparePage(NewsStory ns, bool liberalguardian) {
    setColor(COLOR_WHITE, COLOR_WHITE, false, false);
    for (int x = 0; x < 80; x++) {
      for (int y = 0; y < 25; y++) {
        charAt(y, x, Key.space);
      }
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    if (ns.page == 1 || liberalguardian && ns.guardianpage == 1) {
      // TOP
      final pap = rng.draw(5);
      for (int x = 0; x < 80; x++) {
        for (int y = 0; y < 5; y++) {
          move(y, x);
          if (liberalguardian) {
            drawCell(newsTops, 5, x, y);
          } else {
            drawCell(newsTops, pap, x, y);
          }
        }
      }
      if (!liberalguardian) {
        // DATE
        setColor(COLOR_BLACK, COLOR_WHITE, false, false);
        int pday = day;
        int pmonth = month;
        int pyear = year;
        if (pday > monthDay()) {
          pday = 1;
          pmonth++;
          if (pmonth > 12) {
            pmonth = 1;
            pyear++;
          }
        }
        move(3, 66 + (pday < 10 ? 1 : 0));
        addText(getMonth(pmonth, true));
        addText(" ");
        addText(pday);
        addText(", ");
        addText(pyear);
      }
    } else {
      // PAGE
      setColor(COLOR_BLACK, COLOR_WHITE, false, false);
      move(0, 76);
      if (!liberalguardian) {
        addText(ns.page);
      } else {
        addText(ns.guardianpage);
      }
    }
  }
}
