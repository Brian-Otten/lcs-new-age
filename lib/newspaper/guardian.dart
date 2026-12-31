import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';

List<Creature> guardianPublishers() => [
  for (final member in pool)
    if ((member.activity.type == ActivityType.writeGuardian ||
            member.activity.type == ActivityType.streamGuardian) &&
        member.isActiveLiberal)
      member,
];

Skill guardianSkill(Creature publisher) =>
    publisher.activity.type == ActivityType.writeGuardian
    ? Skill.writing
    : Skill.persuasion;
