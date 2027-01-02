import 'package:json_annotation/json_annotation.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/conversion.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/politics/politics.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/utils/month_wait.dart';

part 'recruitment.g.dart';

@JsonSerializable(constructor: '_restore')
class RecruitmentSession {
  RecruitmentSession(this.recruit, [Creature? recruiter]) {
    if (recruiter != null) {
      this.recruiter = recruiter;
    }
    if (lcsRandom(100) < publicOpinion[View.lcsKnown]!) {
      double bonus = politics.publicMood();
      double rollSize = 100 - bonus;
      if (recruit.align != Alignment.liberal) {
        rollSize = bonus;
        bonus = 0;
      }
      if (100 - (lcsRandom(rollSize.round()) + bonus) <
          publicOpinion[View.lcsLiked]!) {
        rawEagerness = 3;
      } else {
        rawEagerness = 0;
      }
    } else {
      rawEagerness = 2;
    }
  }
  // An existing meeting already has an eagerness score. Do not recalculate
  // it from the running campaign's opinion polls during a save preview.
  RecruitmentSession._restore(this.recruit);
  factory RecruitmentSession.fromJson(Map<String, dynamic> json) =>
      _$RecruitmentSessionFromJson(json);
  Map<String, dynamic> toJson() => _$RecruitmentSessionToJson(this);

  Creature recruit;
  int? _recruiterId;
  @JsonKey(name: "recruiter")
  int get recruiterId => _recruiterId ?? recruiter.id;
  set recruiterId(int id) => _recruiterId = id;
  @JsonKey(includeToJson: false, includeFromJson: false)
  late Creature recruiter;

  int rawEagerness = 0;
  @JsonKey(includeToJson: false, includeFromJson: false)
  int get eagerness {
    if (recruit.align == Alignment.liberal) return rawEagerness;
    if (recruit.align == Alignment.moderate) {
      return rawEagerness - gameState.rules[Rule.moderateReserve];
    }
    if (recruit.align == Alignment.conservative) {
      return rawEagerness - gameState.rules[Rule.conservativeReserve];
    }
    return rawEagerness;
  }

  void addEagerness(int amount) => rawEagerness += amount;
}

List<String> _issueEventStrings = [
  "a documentary on the struggle for trans rights",
  "a research paper on abuses of the death penalty",
  "an economic paper on the flaws of trickle-down",
  "a video tour of the Chernobyl dead zone",
  "a documentary about factory farming",
  "a hand-recorded video of police brutality",
  "a government inquiry into military interrogations",
  "a documentary on privacy rights",
  "a collection of banned books",
  "a video about genetic engineering accidents",
  "a Liberal policy paper inquiring into judicial decisions",
  "a book profiling school shootings",
  "a hand-recorded video of unregulated sweatshops",
  "a Liberal think-tank survey of top CEO salaries",
  "a documentary about modern feminism",
  "a documentary on the civil rights struggle",
  "a collection of studies on the health effects of marijuana",
  "a reality TV episode on the lives of immigrants",
  "a book on the history of military atrocities",
  "a documentary on the prisoners' suffering",
  "a leaked government paper on environmental conditions",
  "a documentary on life under corporate culture",
];

// A recruiter can leave the roster between arranging and attending a meeting.
// The saved ID is authoritative even when the old object is still reachable.
void resolveRecruiters() {
  if (recruitmentSessions.isEmpty) return;
  final members = {for (final member in pool) member.id: member};
  recruitmentSessions.removeWhere((session) {
    final recruiter = members[session.recruiterId];
    if (recruiter == null) return true;
    session.recruiter = recruiter;
    return false;
  });
}

Future<void> meetWithPotentialRecruits() async {
  for (int i = pool.length - 1; i >= 0; i--) {
    pool[i].meetings = 0;
  }
  if (!disbanding) {
    resolveRecruiters();
    for (int r = recruitmentSessions.length - 1; r >= 0; r--) {
      RecruitmentSession session = recruitmentSessions[r];
      Creature p = session.recruiter;
      final site = p.site;
      if (!p.alive ||
          site == null ||
          site.controller != SiteController.lcs ||
          site.siege.underSiege ||
          await completeRecruitMeeting(session, p)) {
        recruitmentSessions.removeAt(r);
      }
    }
  }
}

/* daily - recruit - recruit meeting */
Future<bool> completeRecruitMeeting(RecruitmentSession r, Creature p) async {
  erase();
  setColor(white);
  move(0, 0);
  final extra = gameState.rules[Rule.extraMeetings];
  if (p.meetings++ > extra && lcsRandom(p.meetings - extra) > 0) {
    addstr(p.name);
    addstr(" accidentally missed the meeting with ");
    addstr(r.recruit.name);
    move(1, 0);
    addstr("due to multiple booking of recruitment sessions.");

    move(3, 0);
    addstr("Get it together, ");
    addstr(p.name);
    addstr("!");

    await acknowledge("${p.name} missed a meeting with ${r.recruit.name}.");

    return true;
  }
  bool inPerson = false;
  if (p.location?.city == r.recruit.location?.city) {
    inPerson = true;
  } else {
    inPerson = false;
  }
  addstr("Meeting with ");
  addstr(r.recruit.name);
  addstr(", ");
  addstr(r.recruit.type.name);
  addstr(", ");
  if (inPerson) {
    addstr(r.recruit.location!.name);
  } else {
    addstr("via video chat.");
  }

  setColor(lightGray);
  printFunds();

  printCreatureInfo(r.recruit, showCarPrefs: ShowCarPrefs.onFoot);
  makeDelimiter();

  move(10, 0);
  addstr(r.recruit.name);
  final interest = r.eagerness - gameState.rules[Rule.meetingThreshold];
  switch (interest) {
    case -3:
      addstr(" will take a lot of persuading.");
    case -2:
      addstr(" is interested in learning more.");
    case -1:
      addstr(" feels something needs to be done.");
    default:
      if (interest >= 0) {
        addstr(" is ready to fight for the Liberal Cause.");
      } else {
        addstr(" kind of regrets agreeing to this.");
      }
  }
  mvaddstr(11, 0, "How should ");
  addstrc(white, p.name);
  addstrc(lightGray, " approach the situation?");

  final supplies = gameState.rules[Rule.recruitmentSupplies];
  addOptionText(
    13,
    0,
    "A",
    "A - Spend \$$supplies on props and a${inPerson ? " " : "n e-"}book for them to keep.",
    enabledWhen: ledger.funds >= supplies,
  );
  addOptionText(
    14,
    0,
    "B",
    "B - Just casually chat with them and discuss politics.",
  );

  bool canRecruit = false;
  String recruitmentText = "C - ";
  if (p.subordinatesLeft > 0 && interest >= 0) {
    canRecruit = true;
    recruitmentText += "Offer to let ${r.recruit.name} join the LCS.";
  } else if (p.subordinatesLeft <= 0) {
    recruitmentText += "${p.name} needs more Juice to recruit.";
  } else {
    recruitmentText += "${r.recruit.name} isn't ready to join the LCS.";
  }
  addOptionText(15, 0, "C", recruitmentText, enabledWhen: canRecruit);

  addOptionText(16, 0, "D", "D - Break off the meetings.");

  int y = 18;

  while (true) {
    final run = MonthWait.current;
    if (run != null) {
      mvaddstrc(24, 0, yellow, 'Fast-forward paused');
      addOptionText(24, 23, 'Esc', !run.stopAfterTurn
          ? 'Esc - Stop after this turn  '
          : 'Esc - Continue to next month');
    }
    int c = await getKey();
    if (run != null && c == Key.escape) {
      run.stopAfterTurn = !run.stopAfterTurn;
      continue;
    }

    if (c == Key.c && canRecruit) {
      mvaddstr(y, 0, "${p.name} offers to let ${r.recruit.name} join the LCS.");
      await acknowledge();

      mvaddstrc(
        y += 2,
        0,
        lightGreen,
        "${r.recruit.name} accepts, and is eager to get started.",
      );
      r.recruit.hireId = p.id;
      liberalize(r.recruit);
      await acknowledge(
        "${r.recruit.name} accepted ${p.name}'s recruitment offer.",
      );

      pool.add(r.recruit);
      erase();
      await sleeperizePrompt(r.recruit, p, 6);

      p.train(Skill.persuasion, gameState.rules[Rule.meetingXp]);
      stats.recruits++;
      return true;
    }
    if (c == Key.b || (c == Key.a && ledger.funds >= supplies)) {
      if (c == Key.a) ledger.subtractFunds(supplies, Expense.recruitment);

      p.train(Skill.persuasion, gameState.rules[Rule.meetingXp]);
      if (r.recruit.skill(Skill.science) > p.skill(Skill.science)) {
        p.train(Skill.science, r.recruit.skill(Skill.science));
      }
      if (r.recruit.skill(Skill.religion) > p.skill(Skill.religion)) {
        p.train(Skill.religion, r.recruit.skill(Skill.religion));
      }
      if (r.recruit.skill(Skill.law) > p.skill(Skill.law)) {
        p.train(Skill.law, r.recruit.skill(Skill.law));
      }
      if (r.recruit.skill(Skill.business) > p.skill(Skill.business)) {
        p.train(Skill.business, r.recruit.skill(Skill.business));
      }

      int libPersuasiveness =
          p.skill(Skill.business) +
          p.skill(Skill.science) +
          p.skill(Skill.religion) +
          p.skill(Skill.law) +
          p.attribute(Attribute.intelligence);

      int recruitReluctance =
          gameState.rules[Rule.recruitReluctance] +
          r.recruit.skill(Skill.business) +
          r.recruit.skill(Skill.science) +
          r.recruit.skill(Skill.religion) +
          r.recruit.skill(Skill.law) +
          r.recruit.attribute(Attribute.wisdom) +
          r.recruit.attribute(Attribute.intelligence);

      if (libPersuasiveness > recruitReluctance) {
        recruitReluctance = 0;
      } else {
        recruitReluctance -= libPersuasiveness;
      }

      int difficulty = recruitReluctance;

      if (c == Key.a) {
        difficulty -= gameState.rules[Rule.recruitMaterialsBonus];

        mvaddstr(y++, 0, "${p.name} shares ${_issueEventStrings.random}.");

        await acknowledge();
      } else {
        move(y++, 0);
        addstr(p.name);
        addstr(" explains ");
        addstr(p.gender.hisHer);
        addstr(" views on ");
        addstr(Law.values.random.label);
        addstr(".");

        await acknowledge();
      }

      difficulty += gameState.rules.scale(
          Rule.juiceSocialPercent, r.recruit.level - 1);

      if (p.skillCheck(Skill.persuasion, difficulty)) {
        setColor(lightBlue);
        if (r.rawEagerness < 127) r.rawEagerness++;
        move(y++, 0);
        addstr(r.recruit.name);
        addstr(" found ");
        addstr(p.name);
        addstr("'s views to be insightful.");

        move(y++, 0);
        addstr("They'll definitely meet again tomorrow.");
      } else if (p.skillCheck(
        Skill.persuasion,
        difficulty,
      )) // Second chance to not fail horribly
      {
        if (r.rawEagerness > -128) r.rawEagerness--;
        move(y++, 0);
        addstr(r.recruit.name);
        addstr(" is skeptical about some of ");
        addstr(p.name);
        addstr("'s arguments.");

        move(y++, 0);
        addstr("They'll meet again tomorrow.");
      } else {
        setColor(purple);
        move(y++, 0);
        if (r.recruit.type.talkReceptive &&
            r.recruit.align == Alignment.liberal) {
          addstr(r.recruit.name);
          addstr(" isn't convinced ");
          addstr(p.name);
          addstr(" really understands the problem.");

          move(y++, 0);
          addstr("Maybe ");
          addstr(p.name);
          addstr(" needs more experience.");
        } else {
          addstr(
            "${r.recruit.name} thinks ${p.name} is a dangerous extremist.",
          );

          move(y++, 0);
          addstr(
            "This whole thing was a mistake. There won't be another meeting.",
          );
        }

        await acknowledge("${r.recruit.name} ended recruitment talks.");

        return true;
      }

      await acknowledge("${r.recruit.name} agreed to meet again.");

      return false;
    }
    if (c == Key.d) return true;
  }
}

// Prompt to turn new recruit into a sleeper
Future<void> sleeperizePrompt(
  Creature converted,
  Creature recruiter,
  int y,
) async {
  while (true) {
    move(y, 0);
    setColor(lightGray);
    addstr(
      "In what capacity will ${converted.name} best serve the Liberal cause?",
    );
    addOptionText(
      y + 2,
      0,
      "A",
      "A - Come to ${recruiter.location!.getName(short: false, includeCity: true)} as a &Gregular member&x.",
    );
    addOptionText(
      y + 3,
      0,
      "B",
      "B - Stay at ${converted.workLocation.getName(short: false, includeCity: true)} as a &Bsleeper agent&x.",
    );

    int c = await getKey();
    if (c == Key.b) {
      converted.sleeperAgent = true;
      converted.location = converted.workLocation;
      converted.site?.mapped = true;
      converted.site?.hidden = false;
      converted.base = converted.site;
      liberalize(converted);
      if (converted == uniqueCreatures.president) {
        politics.exec[Exec.president] = DeepAlignment.eliteLiberal;
      }
      break;
    } else if (c == Key.a) {
      converted.location = recruiter.base;
      converted.base = recruiter.base;
      liberalize(converted);
      uniqueCreatures.replace(converted);
      break;
    }
  }
}
