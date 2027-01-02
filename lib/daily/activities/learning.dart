import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/courses.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/utils/month_wait.dart';

Future<void> doActivityTakeClasses(List<Creature> students) async {
  final fee = gameState.rules[Rule.classFee];
  for (Creature student in students) {
    Skill skill = student.activity.skill ?? Skill.values.first;
    String hisHer = student.gender.hisHer;

    if (student.skill(skill) >= gameState.rules[Rule.classLevelLimit] ||
        !courses[ActivityType.takeClass]!.containsKey(skill)) {
      await activityNotice(
        "${student.name} can't find any classes at $hisHer level in ${skill.displayName}.",
      );
      student.activity = Activity.none();
      continue;
    }

    if (!_maxed(student, skill)) {
      if (ledger.funds < fee) {
        MonthWait.current?.note('Classes paused for lack of funds.');
        break;
      }
      ledger.subtractFunds(fee, Expense.training);
      final xp =
          gameState.rules[Rule.classXp] -
          student.skill(skill) * gameState.rules[Rule.classXpLoss];
      student.train(skill, xp < 1 ? 1 : xp);

      if (student.skillXP(skill) >= skillXpNeeded(student.skill(skill))) {
        String level = switch (student.skill(skill)) {
          0 => "an introductory",
          < 5 => "a",
          < 8 => "an advanced",
          _ => "a high-level",
        };
        await activityNotice(
          "${student.name} has passed $level class in ${skill.displayName}.",
        );
        student.skillUp();
      }
    }

    if (_maxed(student, skill)) {
      student.activity = Activity.none();
      await activityNotice(
        "${student.name} has reached $hisHer potential in ${skill.displayName}.",
      );
    }
  }
}

Future<void> doActivityStudy(List<Creature> students) async {
  for (Creature student in students) {
    Skill skill = student.activity.skill ?? Skill.values.first;
    String hisHer = student.gender.hisHer;
    if (!_maxed(student, skill)) {
      student.train(skill, gameState.rules[Rule.studyXp]);

      if (student.skillXP(skill) >= skillXpNeeded(student.skill(skill))) {
        student.skillUp();
        if (student.skill(skill) < student.skillCap(skill)) {
          // Only if not maxed
          await activityNotice(
            "${student.name} has reached level ${student.skill(skill)} in ${skill.displayName}.",
          );
        }
      }
    }

    if (_maxed(student, skill)) {
      student.activity = Activity.none();
      await activityNotice(
        "${student.name} has reached $hisHer potential in ${skill.displayName}.",
      );
    }
  }
}

bool _maxed(Creature cr, Skill sk) => cr.skill(sk) >= cr.skillCap(sk);
