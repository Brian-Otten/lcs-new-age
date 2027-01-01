import 'package:lcs_new_age/common_display/common_display.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/title_screen/origins.dart';
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Future<void> characterCreationQuestions(
  Creature founder,
  bool choose, {
  Map<String, String> answers = const {},
}) async {
  final story = OriginStory(founder);
  for (final question in originQuestions.values) {
    final preset = answers[question.id];
    final selected = question.answers.where((a) => a.id == preset).firstOrNull;
    if (selected != null) {
      selected.apply(story);
      continue;
    }
    final highlight = choose ? null : lcsRandom(question.answers.length);
    erase();
    mvaddstrc(0, 0, white, 'Insight into a Revolution: My Traumatic Childhood');
    makeDelimiter();
    mvaddstrc(9, 0, white, story.render(question.prompt));
    int y = 11;
    for (int i = 0; i < question.answers.length; i++) {
      if (!choose && i != highlight) continue;
      final answer = question.answers[i];
      final key = letterAPlus(i);
      if (choose) addOptionText(y, 0, key, '$key - ');
      mvaddstrc(y++, 4, choose ? white : lightGray, story.render(answer.text));
      mvaddstrc(y++, 4, darkGray, story.render(answer.summary));
      if (choose) registerMouseRegion(y - 2, 0, 80, 2, key);
    }
    printCreatureInfo(founder);
    while (true) {
      final key = await getKey();
      final index = highlight ?? key - Key.a;
      if (index < 0 || index >= question.answers.length) continue;
      question.answers[index].apply(story);
      break;
    }
  }
  story.finish();
}
