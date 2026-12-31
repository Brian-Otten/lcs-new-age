// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonHelpRules on TerraSimulation {
  // NOTE: This will probably need updating if there are any fundamental code
  // changes that will change gameplay.
  void help(String string) {
    erase();
  }

  // Generates help page on activities.
  // Just supply Activity type.
  Future<void> helpActivities(int activityType) async {
    if (activityType == ACTIVITY_NONE) {
      return;
    }
    erase();
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(0, 0);
    addText("Liberal help on:");
    switch (activityType) {
      case ACTIVITY_COMMUNITYSERVICE:
        move(2, 0);
        addText("===Community Service===");
        move(4, 0);
        addText(" Has a minor effect on public opinion and increases Juice.");
      case ACTIVITY_TROUBLE:
        move(2, 0);
        addText("===Liberal Disobedience===");
        move(4, 0);
        addText(
          " Liberal Disobedience is an illegal activity and a form of Liberal Activism",
        );
        move(5, 0);
        addText(
          " which has a positive effect on Public Opinion. It has very short prison",
        );
        move(6, 0);
        addText(" sentences if you get convicted. It also increases juice.");
        move(8, 0);
        addText(
          " Persuasion, Charisma, Agility, Heart, Strength, Intelligence will increase ",
        );
        move(9, 0);
        addText(" the effect you have on Public Opinion.");
        move(11, 0);
        addText(
          " There is a chance that someone will phone the police. Agility, intelligence,",
        );
        move(12, 0);
        addText(
          " disguise and street sense will shake them off the scent. There is also a",
        );
        move(13, 0);
        addText(" chance that an angry mob will beat the crap out of you.");
      case ACTIVITY_GRAFFITI:
        move(2, 0);
        addText("===Graffiti==");
        move(4, 0);
        addText(
          " Spraying political graffiti is a misdemeanor, carrying with it relatively ",
        );
        move(5, 0);
        addText(
          " short jail sentences. This has a positive effect on public opinion. If you ",
        );
        move(6, 0);
        addText(
          " do not have a can of spray paint, your character will spend a day purchasing  ",
        );
        move(7, 0);
        addText(" one.");
        move(9, 0);
        addText(
          " A high art skill and heart will enhance the effect this has on public opinion.",
        );
      case ACTIVITY_POLLS:
        move(2, 0);
        addText("===Search Opinion Polls===");
        move(4, 0);
        addText(
          " Search Opinion Polls is a legal activity that lets you see what people think",
        );
        move(5, 0);
        addText(
          " about various Issues. Unlike other activities listed as Liberal Activism,  ",
        );
        move(6, 0);
        addText(
          " Search Opinion Polls does not have any effect on Public Opinion; it just ",
        );
        move(7, 0);
        addText(" shows you what Public Opinion is without changing it.");
        move(9, 0);
        addText(
          " Skill in computers and intelligence will give better results.",
        );
      case ACTIVITY_DOS_ATTACKS:
        move(2, 0);
        addText("===Harassing Websites===");
        move(4, 0);
        addText(
          " Harassing Websites is an illegal activity and a form of Liberal Activism. It ",
        );
        move(5, 0);
        addText(
          " is a weaker version of Hacking. Resulting in much shorter prison sentences, ",
        );
        move(6, 0);
        addText(
          " and is much less likely to provoke a raid by the Police or other law  ",
        );
        move(7, 0);
        addText(
          " enforcement. Harassing websites only requires a Computers skill of 1.",
        );
        move(9, 0);
        addText(" Utilizes only the Computers skill.");
      case ACTIVITY_HACKING:
        move(2, 0);
        addText("===Hacking===");
        move(4, 0);
        addText(
          " Hacking is a highly illegal form of Liberal Activism, which has a good effect",
        );
        move(5, 0);
        addText(
          " on public opinion. With it, comes very long prison sentences.",
        );
        move(7, 0);
        addText(
          " Generally you need a lot of the Computer skill and Intelligence before you",
        );
        move(8, 0);
        addText(
          " can make a successful hacking attempt. You will need a minimum computer skill ",
        );
        move(9, 0);
        addText(
          " of 6 to have an effect. The effect of having more hackers will compound the ",
        );
        move(10, 0);
        addText(" chance of successfully penetrating a network.");
        move(12, 0);
        addText(
          " If you are successful there is a chance depending on Computer skill and ",
        );
        move(13, 0);
        addText(
          " Intelligence of evading being criminalized. If you are criminalized, heat on ",
        );
        move(14, 0);
        addText(
          " the activist increases. Additionally if you have made a successful hack it ",
        );
        move(15, 0);
        addText(" will increase juice.");
        move(17, 0);
        addText(
          " Occasionally instead of effecting public opinion your hacker may find files",
        );
        move(18, 0);
        addText(
          " that can be published in a special edition of the Liberal Guardian.",
        );
      case ACTIVITY_WRITE_LETTERS:
        move(2, 0);
        addText("===Write to Newspapers===");
        move(4, 0);
        addText(
          " Write to Newspapers is a legal activity and form of Liberal Activism that",
        );
        move(5, 0);
        addText(
          " boosts the Writing skill and is more effective at influencing Public Opinion",
        );
        move(6, 0);
        addText(
          " the higher the Writing skill is. A main reason for writing to newspapers is",
        );
        move(7, 0);
        addText(
          " developing enough writing skill to effectively Write for the Liberal Guardian,",
        );
        move(8, 0);
        addText(
          " which has a much bigger influence than Write to Newspapers and is still",
        );
        move(9, 0);
        addText(" completely legal.");
        move(11, 0);
        addText(
          " Unlike writing for the Liberal Guardian, writing to other newspapers does not",
        );
        move(12, 0);
        addText(
          " require you to own your own newspaper that you set up by deciding to Invest in",
        );
        move(13, 0);
        addText(
          " a location and spending lots of money on the one-time fee for starting up your",
        );
        move(14, 0);
        addText(
          " own newspaper, plus you can do it from anywhere, and it boosts your Writing",
        );
        move(15, 0);
        addText(" skill much faster than writing for the Liberal Guardian.");
        move(17, 0);
        addText(
          " To have the option to write for the Liberal Guardian, you need to own your own ",
        );
        move(18, 0);
        addText(
          " newspaper that you set up by deciding to Invest in a location, by pressing 'Z' ",
        );
        move(19, 0);
        addText(
          " on the main screen untill you have an option to invest and spending \$3,000 on ",
        );
        move(20, 0);
        addText(
          " a Printing Press. Additionally a character must be physically located at that ",
        );
        move(21, 0);
        addText(" safehouse.");
      case ACTIVITY_WRITE_GUARDIAN:
        move(2, 0);
        addText("===Write for the Liberal Guardian ===");
        move(4, 0);
        addText(
          " Writing for the Liberal Guardian is a legal (or illegal depending on the ",
        );
        move(5, 0);
        addText(
          " free speech laws) activity and a form of Liberal Activism that boosts the",
        );
        move(6, 0);
        addText(
          " Writing skill very slowly and is more effective at influencing Public ",
        );
        move(7, 0);
        addText(
          " Opinion the higher the Writing skill is. Writing for the Liberal Guardian ",
        );
        move(8, 0);
        addText(
          " has three times the impact on Public Opinion that Write to Newspapers has.",
        );
        move(10, 0);
        addText("Items that prompt a special edition");
        move(11, 0);
        addText(">     Police Records - Found in the Police Station.");
        move(12, 0);
        addText(
          ">     Secret Corporate Files - Found in the Corporate Headquarters, or",
        );
        move(13, 0);
        addText("      obtained through Hacking.");
        move(14, 0);
        addText(">     CEO Photos - Found in the CEO Residence.");
        move(15, 0);
        addText(">     Intel. HQ Data Disk - Found in the Intelligence HQ.");
        move(16, 0);
        addText(">     Cable News Memos - obtained through Hacking.");
        move(17, 0);
        addText(">     Research Papers - obtained through Hacking.");
        move(18, 0);
        addText(">     Judge Corruption Evidence - obtained through Hacking.");
        move(19, 0);
        addText(">     AM Radio Memos - obtained through Hacking.");
        move(20, 0);
        addText(
          " All of the above items can be delivered to the LCS from sleepers in the ",
        );
        move(21, 0);
        addText(" appropriate location or from hackers.");
      case ACTIVITY_DONATIONS:
        move(2, 0);
        addText("===Soliciting Donations===");
        move(4, 0);
        addText(" Income depends on persuasion. ");
        move(5, 0);
        addText(
          " This activity generates very little income when the country is very ",
        );
        move(6, 0);
        addText(
          " Liberal, as people will have little reason to turn to the LCS. ",
        );
        move(8, 0);
        addText(" This activity trains persuasion.");
      case ACTIVITY_SELL_TSHIRTS:
        move(2, 0);
        addText("===Sell Shirts===");
        move(4, 0);
        addText(" Income depends on tailoring and business skills.");
        move(5, 0);
        addText("  The income is lower if the public mood is Liberal.");
        move(7, 0);
        addText(" This activity trains tailoring and business and may.");
        move(8, 0);
        addText(" have a positive political effect if done well enough.");
      case ACTIVITY_SELL_ART:
        move(2, 0);
        addText("===Sell Art===");
        move(4, 0);
        addText(" Income depends on art skill and is lower if the country");
        move(5, 0);
        addText(" is very Liberal.");
        move(7, 0);
        addText(" This activity trains art, and may have a positive political");
        move(8, 0);
        addText(" effect if done well enough.");
      case ACTIVITY_SELL_MUSIC:
        move(2, 0);
        addText("===Play Street Music===");
        move(4, 0);
        addText(" Income depends on music skill. ");
        move(6, 0);
        addText(
          " An equipped guitar will increase income substantially and speed skill gains.",
        );
        move(7, 0);
        addText(" Income is lower if the public mood is Liberal.");
        move(9, 0);
        addText(
          " This activity trains music, and may have a positive political",
        );
        move(10, 0);
        addText(" effect if done well enough.");
      case ACTIVITY_SELL_DRUGS:
        move(2, 0);
        addText("===Selling Brownies===");
        move(4, 0);
        addText(
          " Selling brownies on the street is an illegal way to make money. Money earned is ",
        );
        move(5, 0);
        addText(
          " based upon the activists persuasion, street sense and business skill.",
        );
        move(7, 0);
        addText(
          " It raises persuasion, street sense, and business. Street sense is used ",
        );
        move(8, 0);
        addText(
          " to avoid being caught. If caught and tried, the severity of the crime can vary ",
        );
        move(9, 0);
        addText(" greatly based upon circumstances. ");
        move(11, 0);
        addText(
          " The more Conservative that the drug laws are, the more money you will make. However, ",
        );
        move(12, 0);
        addText(" the consequences of being convicted will increase as well. ");
      case ACTIVITY_PROSTITUTION:
        move(2, 0);
        addText("===Prostitution===");
        move(4, 0);
        addText(
          " Prostitution is an activity which raises money illegally. The amount of money",
        );
        move(5, 0);
        addText(
          " made is based on seduction. The Seduction skill is trained and it also",
        );
        move(6, 0);
        addText(
          " decreases your Juice every time you do it. Prostitution is quite lucrative ",
        );
        move(7, 0);
        addText(" with seduction that is over 10.");
        move(9, 0);
        addText(
          " Street sense will help you evade being criminalized and caught.",
        );
      case ACTIVITY_CCFRAUD:
        move(2, 0);
        addText("===Credit Card Fraud===");
        move(4, 0);
        addText(
          " To steal credit card numbers you need to have someone who has a computer ",
        );
        move(5, 0);
        addText(
          " skill of at least 2. The more computer skill your hacker has the more money ",
        );
        move(6, 0);
        addText(" you will make. This activity trains computer skill.");
      case ACTIVITY_REPAIR_ARMOR:
        move(2, 0);
        addText("===Repair Clothing===");
        move(4, 0);
        addText(
          " Repairing clothing will repair damaged armor and remove blood stains if there ",
        );
        move(5, 0);
        addText(" are any. ");
        move(7, 0);
        addText(
          " The chance of repairing the clothing is dependant on the quality of ",
        );
        move(8, 0);
        addText(" the clothing and the tailoring skill of the activist.");
      case ACTIVITY_STEALCARS:
        move(2, 0);
        addText("===Stealing a Car===");
        move(4, 0);
        addText(
          " Stealing a car will have the Liberal attempt to steal a car from the street. ",
        );
        move(5, 0);
        addText(" if successful, the car will be added to your garage. ");
        move(7, 0);
        addText(
          " Street sense determines the chances of finding a specific type of car, ",
        );
        move(8, 0);
        addText(
          " security determines the successfulness of any attempt to break into or hotwire ",
        );
        move(9, 0);
        addText(" the car. ");
        move(11, 0);
        addText(
          " Strength determines the chances of effectively breaking a car window, intelligence ",
        );
        move(12, 0);
        addText(" determines the ease of which the car keys are found. ");
      default:
        move(2, 0);
        addText("===THE GREAT UNKNOWN===");
        move(4, 0);
        addText(
          "There is no help on this topic yet, as the help system is quite new.",
        );
        move(5, 0);
        addText(
          "However, if you want to help us, you could write one, and send it to us!",
        );
    }
    setColor(COLOR_WHITE, COLOR_BLACK, false, false);
    move(23, 0);
    addText("   Press any key - Return to previous screen");
    await getKey();
  }
}
