import 'dart:math';

import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:xml/xml.dart';

typedef NewsWeight = ({int points, int? limit});

Map<Drama, NewsWeight> newsWeights = const {};

int newsPriorityFromActions(Map<Drama, int> counts) {
  int total = 0;
  for (final entry in counts.entries) {
    final action = entry.key;
    final weight =
        newsWeights[action] ??
        (points: action.standardPoints, limit: action.standardLimit);
    final count = min(entry.value, weight.limit ?? entry.value);
    total += count * weight.points;
  }
  return total;
}

Map<Drama, NewsWeight> parseNewsWeights(
  String xml, {
  required void Function(String) warn,
}) {
  final root = XmlDocument.parse(xml).childElements.firstOrNull;
  if (root == null || root.localName != 'newsWeights') {
    throw const FormatException('Expected <newsWeights> in news_weights.xml');
  }
  final actions = Drama.values.asNameMap();
  final result = <Drama, NewsWeight>{};
  for (final row in root.childElements) {
    final id = row.getAttribute('idname');
    final action = actions[id];
    if (row.localName != 'action' ||
        action == null ||
        result.containsKey(action)) {
      warn('news_weights.xml: skipping unknown or duplicate action "$id"');
      continue;
    }
    final points = int.tryParse(row.getAttribute('points') ?? '', radix: 10);
    final rawLimit = row.getAttribute('limit');
    final limit = int.tryParse(rawLimit ?? '', radix: 10);
    if (points == null || points < 0 || points > 20000) {
      warn('news_weights.xml: expected points from 0 to 20000 at $id');
      continue;
    }
    if (rawLimit != null && (limit == null || limit < 1 || limit > 20000)) {
      warn('news_weights.xml: expected limit from 1 to 20000 at $id');
      continue;
    }
    result[action] = (points: points, limit: limit);
  }
  return result;
}
