import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void main() {
  test('insurance reporting can cover overbilling for elderly care', () {
    reseedRNG(seed: 42);
    addTearDown(() => reseedRNG());
    final stories = <String>{};
    for (int i = 0; i < 100; i++) {
      final issues = <View>[];
      final story = insuranceFraudFinding(issues);
      stories.add(story);
      expect(issues.contains(View.retirement), story.contains('elderly'));
    }
    expect(stories, hasLength(6));
  });
}
