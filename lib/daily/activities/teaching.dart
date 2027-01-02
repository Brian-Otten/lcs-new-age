import 'dart:math';

import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/courses.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/politics/alignment.dart';

int get _lessonLimit => gameState.rules[Rule.lessonLimit];

/// One supply charge per skill per student, up to the daily limit.
/// With no workload, quote the maximum shown on the assignment screen.
int teachingCost(ActivityType type, {int? workload}) {
  final rate = switch (type) {
    ActivityType.teachLiberalArts => Rule.artsTeachingCost,
    ActivityType.teachCovert => Rule.covertTeachingCost,
    ActivityType.teachFighting => Rule.combatTeachingCost,
    _ => throw ArgumentError.value(type, "type"),
  };
  return gameState.rules[rate] * min(workload ?? _lessonLimit, _lessonLimit);
}

Future<void> doActivityTeach(List<Creature> teachers) async {
  for (Creature teacher in teachers) {
    final skills = courses[teacher.activity.type]?.keys;
    if (skills == null || teacher.activity.type == ActivityType.takeClass) {
      continue;
    }
    int workload = 0;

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
      await activityNotice(
        "${teacher.name} couldn't afford the supplies to run their class.",
      );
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
        int teach =
            teacher.skill(skill) +
            teacher.skill(Skill.teaching) *
                gameState.rules[Rule.teachingBonus] -
            p.skill(skill);
        // Beyond the supply cap, extra lessons reduce teaching effectiveness.
        if (workload > _lessonLimit) {
          // 62.5% speed at double the workload.
          teach = ((teach * 3 * _lessonLimit ~/ workload) + teach) ~/ 4;
        }
        p.train(skill, teach.clamp(1, gameState.rules[Rule.lessonXpLimit]));
        teacher.train(Skill.teaching, gameState.rules[Rule.teacherXp]);
      }
    }
    if (workload == 0) {
      await activityNotice(
        "${teacher.name} has no students and will stop ${teacher.activity.description}.",
      );
      teacher.activity = Activity(ActivityType.none);
    }
  }
}
