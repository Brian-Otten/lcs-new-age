// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension NewsAdsRules on TerraSimulation {
  void displaySingleAd(
    bool liberalguardian,
    List<FixedText> addplace,
    List<int> storyxS,
    List<int> storyxE,
    Value<int> it2,
  ) {
    int x = 0;
    int y = 0;
    do {
      x = rng.draw(2);
      y = rng.draw(3);
    } while (addplace[x][y] != 0);
    int choice = (rng.draw(6) + 1).toSigned(8);
    for (int x2 = 0; x2 < 2; x2++) {
      for (int y2 = 0; y2 < 3; y2++) {
        if (addplace[x2][y2] == choice) {
          choice = (rng.draw(6) + 1).toSigned(8);
          x2 = 0;
          y2 = -1;
        }
      }
    }
    addplace[x][y] = choice;
    int sx = 0;
    int ex = 0;
    int sy = 0;
    int ey = 0;
    if (x == 0) {
      sx = 0;
      ex = 23 + rng.draw(4);
    }
    if (x == 1) {
      sx = 57 - rng.draw(4);
      ex = 79;
    }
    if (y == 0) {
      sy = 2;
      ey = 9;
    }
    if (y == 1) {
      sy = 10;
      ey = 17;
    }
    if (y == 2) {
      sy = 18;
      ey = 24;
    }
    int ch = Key.questionMark;
    switch (rng.draw(6)) {
      case 0:
        ch = 176;
      case 1:
        ch = 177;
      case 2:
        ch = 178;
      case 3:
        ch = 219;
      case 4:
        ch = 197;
      case 5:
        ch = 42;
    }
    for (y = sy; y <= ey; y++) {
      if (storyxS[y] < ex && ex < 43) {
        storyxS[y] = (ex + 2).toSigned(16);
      }
      if (storyxE[y] > sx && sx > 43) {
        storyxE[y] = (sx - 2).toSigned(16);
      }
      if (ey == 9 && y == 9) {
        continue;
      }
      if (ey == 17 && y == 17) {
        continue;
      }
      for (x = sx; x <= ex; x++) {
        if (y == sy || y == 8 || y == 16 || y == 24 || x == sx || x == ex) {
          charAt(y, x, ch);
        }
      }
    }
    // AD CONTENT
    {
      final storyxS = List<int>.filled(25, 0);
      final storyxE = List<int>.filled(25, 0);
      for (it2.value = 0; it2.value < 25; it2.value++) {
        storyxS[it2.value] = 40;
        storyxE[it2.value] = 40;
      }
      for (it2.value = sy + 1; it2.value <= ey - 1; it2.value++) {
        storyxS[it2.value] = (sx + 1).toSigned(16);
        storyxE[it2.value] = (ex - 1).toSigned(16);
      }
      final ad = FixedText(500);
      if (!liberalguardian) {
        switch (choice) {
          case 1:
            ad.setText("&cNo Fee&r");
            ad.append("&cConsignment Program&r&r");
            ad.append("&cCall for Details&r");
          case 2:
            ad.setText("&cFine Leather Chairs&r&r");
            ad.append("&cSpecial Purchase&r");
            ad.append("&cNow \$");
            ad.append(rng.draw(201) + 400);
            ad.append("&r");
          case 3:
            ad.setText("&cParis Flea Market&r&r");
            ad.append("&cSale&r");
            ad.append("&c50% Off&r");
          case 4:
            ad.setText("&cQuality Pre-Owned&r");
            ad.append("&cVehicles&r");
            ad.append("&c");
            ad.append(year - rng.draw(15));
            ad.append(" ");
            ad.append("Lexus GS 300&r");
            ad.append("&cSedan 4D&r");
            ad.append("&cOnly \$");
            ad.append(rng.draw(16) + 15);
            ad.append("&r");
          case 5:
            ad.setText("&cSpa&r");
            ad.append("&cHealth, Beauty&r");
            ad.append("&cand Fitness&r&r");
            ad.append("&c7 Days a Week&r");
          case 6:
            {
              ad.setText("&c");
              switch (rng.draw(5)) {
                case 0:
                  ad.append("Searching For Love");
                case 1:
                  ad.append("Seeking Love");
                case 2:
                  ad.append("Are You Lonely?");
                case 3:
                  ad.append("Looking For Love");
                case 4:
                  ad.append("Soulmate Wanted");
              }
              final str = FixedText(10);
              ad.append("&r&r");
              ad.append("&c");
              sexdesc(str);
              ad.append(str.toString());
              ad.append(" ");
              sexwho(str);
              ad.append(str.toString());
              ad.append(" ");
              sexseek(str);
              ad.append(str.toString());
              ad.append("&r");
              ad.append("&c");
              sextype(str);
              ad.append(str.toString());
              ad.append(" w/ ");
              sexwho(str);
              ad.append(str.toString());
              ad.append("&r");
              break;
            }
          default:
            ad.setText("&cDebuggers Needed&r&r");
            ad.append("&cIt Seems&r");
            ad.append("&cYou've Found&r");
            ad.append("&cA Bug!&r");
        }
      } else {
        switch (choice) {
          case 1:
            ad.setText("&cWant Organic?&r&r");
            ad.append("&cVisit The Vegan&r");
            ad.append("&cCo-Op&r");
          case 2:
            ad.setText("&cLiberal Defense Lawyer&r");
            ad.append("&c");
            ad.append(rng.draw(11) + 20);
            ad.append(" Years Experience&r&r");
            ad.append("&cCall Today&r");
          case 3:
            ad.setText("&cAbortion Clinic&r&r");
            ad.append("&cWalk-in, No&r");
            ad.append("&cQuestions Asked&r");
            ad.append("&cOpen 24/7&r");
          case 4:
            ad.setText("&cMarijuana Dispensary&r&r");
            ad.append("&cNo ID Or Prescription Needed!&r");
            ad.append("&cPlease Pay In Cash.&r");
          case 5:
            ad.setText("&cGot Slack?&r&r");
            ad.append("&cVisit Your Local&r");
            ad.append("&cSubGenius Clench&r");
            ad.append("&cFor More Info&r");
          case 6:
            {
              ad.setText("&c");
              switch (rng.draw(5)) {
                case 0:
                  ad.append("Searching For Sex");
                case 1:
                  ad.append("Seeking Sex");
                case 2:
                  ad.append("Wanna Have Sex?");
                case 3:
                  ad.append("Looking For Sex");
                case 4:
                  ad.append("Sex Partner Wanted");
              }
              final str = FixedText(10);
              ad.append("&r&r");
              ad.append("&c");
              sexdesc(str);
              ad.append(str.toString());
              ad.append(" ");
              sexwho(str);
              ad.append(str.toString());
              ad.append(" ");
              sexseek(str);
              ad.append(str.toString());
              ad.append("&r");
              ad.append("&c");
              sextype(str);
              ad.append(str.toString());
              ad.append(" w/ ");
              sexwho(str);
              ad.append(str.toString());
              ad.append("&r");
              break;
            }
          default:
            ad.setText("&cDebuggers Needed&r&r");
            ad.append("&cIt Seems&r");
            ad.append("&cYou've Found&r");
            ad.append("&cA Bug!&r");
        }
      }
      displayNewsStory(ad, storyxS, storyxE, sy + 1);
    }
  }

  void displayAds(
    NewsStory ns,
    bool liberalguardian,
    List<int> storyxS,
    List<int> storyxE,
    Value<int> it2,
  ) {
    int adnumber = 0;
    if (!liberalguardian) {
      if (ns.page >= 10) {
        adnumber++;
      }
      if (ns.page >= 20) {
        adnumber += rng.draw(2) + 1;
      }
      if (ns.page >= 30) {
        adnumber += rng.draw(2) + 1;
      }
      if (ns.page >= 40) {
        adnumber += rng.draw(2) + 1;
      }
      if (ns.page >= 50) {
        adnumber += rng.draw(2) + 1;
      }
    } else {
      if (ns.guardianpage >= 2) {
        adnumber++;
      }
      if (ns.guardianpage >= 3) {
        adnumber += rng.draw(2) + 1;
      }
      if (ns.guardianpage >= 4) {
        adnumber += rng.draw(2) + 1;
      }
      if (ns.guardianpage >= 5) {
        adnumber += rng.draw(2) + 1;
      }
      if (ns.guardianpage >= 6) {
        adnumber += rng.draw(2) + 1;
      }
    }
    final addplace = <FixedText>[
      FixedText.fromBytes([0, 0, 0], 3),
      FixedText.fromBytes([0, 0, 0], 3),
    ];
    for (adnumber = adnumber > 6 ? 6 : adnumber; adnumber > 0; adnumber--) {
      displaySingleAd(liberalguardian, addplace, storyxS, storyxE, it2);
    }
  }
}
