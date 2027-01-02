import 'dart:math';

import 'package:collection/collection.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/common_actions/common_actions.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/arrest.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Future<void> doActivityGraffiti(List<Creature> graffiti) async {
  int s;

  if (graffiti.isEmpty) return;

  late final sprayType = weaponTypes.values.firstWhereOrNull(
    (w) => w.canGraffiti,
  );
  late final sprayPrice = gameState.rules.scale(
    Rule.shopPricePercent,
    sprayType?.price ?? 0,
  );
  for (s = 0; s < graffiti.length; s++) {
    if (!graffiti[s].weapon.type.canGraffiti) {
      // See if you can scrounge up a spray can
      final base = graffiti[s].base;
      Weapon? sprayPaint = base?.loot.whereType<Weapon>().firstWhereOrNull(
        (w) => w.stackSize > 0 && w.type.canGraffiti,
      );
      if (base != null && sprayPaint != null) {
        await activityNotice(
          "${graffiti[s].name} grabbed a ${sprayPaint.getName()} from ${base.name}.",
        );
        graffiti[s].giveWeapon(sprayPaint, base.loot);
      } else if (base != null &&
          sprayType != null &&
          ledger.funds >= sprayPrice) {
        ledger.subtractFunds(sprayPrice, Expense.shopping);
        await activityNotice(
          "${graffiti[s].name} bought spraypaint for graffiti.",
        );
        graffiti[s].giveWeapon(Weapon(sprayType.idName), base.loot);
      } else {
        await activityNotice(
          "${graffiti[s].name} needs a spraycan equipped to do graffiti.",
        );
        graffiti[s].activity = Activity.none();
        continue;
      }
    }

    final rules = gameState.rules;
    View issue = View.lcsKnown;
    int power = 1;

    if (rules.chance(Rule.graffitiChecks) &&
        !graffiti[s].skillCheck(
          Skill.streetSmarts,
          gameState.rules[Rule.streetAvoidance],
        )) {
      // Spotted by cops!
      String activity;
      if (graffiti[s].activity.view != null) {
        activity = "working on the mural";
        graffiti[s].activity.view = null;
      } else {
        activity = "spraying an LCS tag";
      }

      await showMessage(
        "${graffiti[s].name} was spotted by the police while $activity!",
      );
      criminalize(graffiti[s], Crime.vandalism);
      graffiti[s].train(Skill.streetSmarts, rules[Rule.graffitiPoliceXp]);

      sitestory = NewsStory.prepare(NewsStories.arrestGoneWrong);

      await attemptArrest(graffiti[s], null);
    } else if (graffiti[s].activity.view != null) {
      // Working on mural
      power = 0;
      if (rules.chance(Rule.muralDays)) {
        issue = graffiti[s].activity.view ?? View.lcsKnown;
        power =
            graffiti[s].skillRoll(Skill.art) ~/ rules[Rule.muralPowerDivisor];

        String quality = power > 3 ? " beautiful" : "";
        await activityNotice(
          "${graffiti[s].name} has completed a$quality mural about ${issue.label}.",
        );

        graffiti[s].activity.view = null;
        addjuice(graffiti[s], power, power * rules[Rule.muralJuiceLimit]);
        graffiti[s].train(Skill.art, rules[Rule.muralArtXp]);
        graffiti[s].train(Skill.streetSmarts, rules[Rule.graffitiStreetXp]);
      } else {
        await activityNotice(
          "${graffiti[s].name} works through the night on a large mural.",
        );
        graffiti[s].train(Skill.art, rules[Rule.muralArtXp]);
        graffiti[s].train(Skill.streetSmarts, rules[Rule.graffitiStreetXp]);
      }
    } else if (rules[Rule.muralStart] > 0 &&
        oneIn(
          max(
            rules[Rule.muralStart] -
                graffiti[s].skill(Skill.art) * rules[Rule.muralStartReduction],
            rules[Rule.muralStartFloor],
          ),
        )) {
      issue = View.issues.random;
      await activityNotice(
        "${graffiti[s].name} has begun work on a large mural about ${issue.label}.",
      );

      graffiti[s].activity.view = issue;
      power = 0;
      graffiti[s].train(Skill.art, rules[Rule.muralArtXp]);
      graffiti[s].train(Skill.streetSmarts, rules[Rule.graffitiStreetXp]);
    } else {
      addjuice(graffiti[s], 1, 50);
      graffiti[s].train(Skill.art, rules[Rule.tagArtXp]);
      graffiti[s].train(Skill.streetSmarts, rules[Rule.graffitiStreetXp]);
    }

    graffiti[s].train(Skill.art, rules[Rule.graffitiArtXp]);
    if (issue == View.lcsKnown) {
      changePublicOpinion(View.lcsKnown, lcsRandom(2));
      changePublicOpinion(
        View.lcsLiked,
        rules.chance(Rule.tagApproval) ? 1 : 0,
      );
    } else {
      changePublicOpinion(View.lcsKnown, 1);
      changePublicOpinion(View.lcsLiked, 1);
      politics.addBackgroundInfluence(issue, power);
    }
  }
}
