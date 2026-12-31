import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:xml/xml.dart';

/// Paid courses have a short description. The teaching activities use the
/// same ordered skill list for the menu, the supply charge and the lesson.
typedef Curriculum = Map<ActivityType, Map<Skill, String>>;

late Curriculum courses;

Curriculum readCourses(Map<String, XmlElement> rows) {
  const activities = {
    ActivityType.takeClass,
    ActivityType.teachLiberalArts,
    ActivityType.teachCovert,
    ActivityType.teachFighting,
  };
  final result = <ActivityType, Map<Skill, String>>{};
  for (final entry in rows.entries) {
    final type = activities.asNameMap()[entry.key];
    if (type == null) throw FormatException('Unknown course ${entry.key}.');
    final paid = type == ActivityType.takeClass;
    final subjects = <Skill, String>{};
    final course = entry.value;
    checkAttributes(course, const {'idname'});
    checkContainer(course);
    for (final skill in course.childElements) {
      if (skill.localName != 'skill' || skill.childElements.isNotEmpty) {
        throw FormatException('Expected a skill in ${type.name}.');
      }
      checkContainer(skill);
      checkAttributes(skill, {'idname', if (paid) 'text'});
      final id = xmlLabel(skill, 'idname', 32);
      final subject = Skill.values.asNameMap()[id];
      if (subject == null || subjects.containsKey(subject)) {
        throw FormatException(
          'Unknown or duplicate subject $id in ${type.name}.',
        );
      }
      subjects[subject] = paid && skill.getAttribute('text') != null
          ? xmlLabel(skill, 'text', 45)
          : subject.description;
    }
    if (subjects.isEmpty) {
      throw FormatException('${type.name} has no subjects.');
    }
    result[type] = Map.unmodifiable(subjects);
  }
  if (result.length != activities.length) {
    throw const FormatException('Missing course definition.');
  }
  return Map.unmodifiable(result);
}
