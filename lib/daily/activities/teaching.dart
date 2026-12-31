import 'dart:math';

import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/politics/alignment.dart';

const _lessonLimit = 10;

/// One supply charge per skill per student, up to the daily limit.
/// With no workload, quote the maximum shown on the assignment screen.
int teachingCost(ActivityType type, {int workload = _lessonLimit}) {
  final rate = switch (type) {
    ActivityType.teachLiberalArts => Rule.artsTeachingCost,
    ActivityType.teachCovert => Rule.covertTeachingCost,
    ActivityType.teachFighting => Rule.combatTeachingCost,
    _ => throw ArgumentError.value(type, "type"),
  };
  return gameState.rules[rate] * min(workload, _lessonLimit);
}

Future<void> doActivityTeach(List<Creature> teachers) async {
  for (Creature teacher in teachers) {
    List<Skill> skills;
    int workload = 0;
    // Build a list of skills to train.
    switch (teacher.activity.type) {
      case ActivityType.teachLiberalArts:
        skills = [
          Skill.law,
          Skill.persuasion,
          Skill.writing,
          Skill.religion,
          Skill.business,
          Skill.science,
          Skill.psychology,
          Skill.music,
          Skill.art,
        ];
      case ActivityType.teachCovert:
        skills = [
          Skill.security,
          Skill.computers,
          Skill.disguise,
          Skill.tailoring,
          Skill.stealth,
          Skill.seduction,
          Skill.driving,
          Skill.streetSmarts,
        ];
      case ActivityType.teachFighting:
        skills = [
          Skill.heavyWeapons,
          Skill.throwing,
          Skill.martialArts,
          Skill.dodge,
          Skill.firstAid,
          Skill.firearms,
        ];
      default:
        continue;
    }

    // Students can be assigned to a city, a district or an individual site.
    // Index those locations once, before checking the roster.
    List<Creature> students = [];
    City? city = teacher.site?.city;
    final siteIds = <String>{};
    final siteIdsInJusticeSystem = <String>{};
    if (city != null) {
      siteIds.add(city.idString);
      for (final district in city.districts) {
        siteIds.add(district.idString);
        for (final site in district.sites) {
          final id = site.idString;
          siteIds.add(id);
          if (site.isPartOfTheJusticeSystem) siteIdsInJusticeSystem.add(id);
        }
      }
    }
    for (Creature p in pool) {
      if (p != teacher &&
          p.alive &&
          siteIds.contains(p.locationId) &&
          p.align == Alignment.liberal &&
          (p.sleeperAgent || !siteIdsInJusticeSystem.contains(p.locationId)) &&
          !p.hospitalized) {
        students.add(p);
      }
    }
    for (Creature p in students) {
      for (Skill skill in skills) {
        // Count the number of skills being taught times the number of
        // students learning those skills to determine the teacher's
        // workload
        if (p.skill(skill) < teacher.skill(skill) &&
            p.skill(skill) < p.skillCap(skill)) {
          workload++;
        }
      }
    }

    // Check funds
    final totalCost = teachingCost(teacher.activity.type, workload: workload);
    if (ledger.funds < totalCost) {
      await showMessage(
          "${teacher.name} couldn't afford the supplies to run their class.");
      continue;
    } else {
      ledger.subtractFunds(totalCost, Expense.training);
    }

    //Walk through and train people
    for (Creature p in students) {
      for (Skill skill in skills) {
        // Teach skills where the student is below the teacher's skill
        if (p.skill(skill) < teacher.skill(skill) &&
            p.skill(skill) < p.skillCap(skill)) {
          //workload++;
        } else {
          continue;
        }
        // Teach based on teacher's skill in the topic plus skill in teaching, minus
        // student's skill in the topic
        int teach = teacher.skill(skill) +
            teacher.skill(Skill.teaching) * 3 -
            p.skill(skill);
        // Beyond the supply cap, extra lessons reduce teaching effectiveness.
        if (workload > _lessonLimit) {
          // 62.5% speed at double the workload.
          teach = ((teach * 3 * _lessonLimit ~/ workload) + teach) ~/ 4;
        }
        if (teach < 1) teach = 1;
        // Cap at 50 points per day
        if (teach > 50) teach = 50;

        p.train(skill, teach);
        teacher.train(Skill.teaching, 1);
      }
    }
    if (workload == 0) {
      await showMessage(
          "${teacher.name} has no students and will stop ${teacher.activity.description}.");
      teacher.activity = Activity(ActivityType.none);
    }
  }
}
