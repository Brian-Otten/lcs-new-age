import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/sitemode/chase_sequence.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);

  test('the timer aligns to a future tick even on an exact boundary', () {
    for (int ms = 0; ms <= 600; ms++) {
      final delay = CarChaseAnimation.timeToNextFrame(ms).inMilliseconds;
      expect(delay, inInclusiveRange(1, 75));
      expect((ms + delay) % 75, 0);
    }
  });

  test(
    'the animation waits for the next road tick even on its first frame',
    () async {
      final previous = console;
      addTearDown(() => console = previous);
      final chase = ChaseSequence(City('Test', 'T', ''));
      final frames = <Duration>[];
      console = Console()..flush = chase.chaseAnimation.stop;
      await runZoned(
        chase.chaseAnimation.animate,
        zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, delay, callback) {
            frames.add(delay);
            return parent.createTimer(zone, Duration.zero, callback);
          },
        ),
      );
      expect(frames, hasLength(1));
      expect(frames.single.inMilliseconds, inInclusiveRange(1, 75));
    },
  );
}
