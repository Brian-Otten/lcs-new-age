import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/save_load.dart';

import 'test_support.dart';

class _RecruitConsole extends Console {
  final keys = ['c', ' ', ' ', 'a'];

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([
      SiteType.ceoHouse,
      SiteType.whiteHouse,
      SiteType.homelessEncampment,
    ]);
  });

  RecruitmentSession savedMeeting(Creature recruiter) {
    final meeting = RecruitmentSession(Creature(), recruiter);
    return RecruitmentSession.fromJson(jsonDecode(jsonEncode(meeting)));
  }

  test(
    'a successful meeting adds the recruit and retires the session once',
    () async {
      final old = console;
      addTearDown(() => console = old);
      console = _RecruitConsole();
      final recruiter = Creature()
        ..align = Alignment.liberal
        ..location = sites.last
        ..base = sites.last;
      final recruit = Creature()
        ..align = Alignment.liberal
        ..location = sites.first;
      pool.add(recruiter);
      recruitmentSessions.add(
        RecruitmentSession(recruit, recruiter)..rawEagerness = 4,
      );

      await meetWithPotentialRecruits();

      expect(pool, [recruiter, recruit]);
      expect(recruit.hireId, recruiter.id);
      expect(stats.recruits, 1);
      expect(recruitmentSessions, isEmpty);
    },
  );

  test(
    'loading binds saved IDs and never assigns missing recruiters to the founder',
    () {
      final founder = Creature();
      final recruiter = Creature();
      pool.addAll([founder, recruiter]);
      final first = savedMeeting(recruiter);
      final second = savedMeeting(recruiter);
      recruitmentSessions.addAll([first, savedMeeting(Creature()), second]);

      applyBugFixes('1.5.6');

      expect(recruitmentSessions, [first, second]);
      expect(first.recruiter, same(recruiter));
      expect(second.recruiter, same(recruiter));
      expect(founder.scheduledMeetings, 0);
      expect(recruiter.scheduledMeetings, 2);
    },
  );

  test('loading a meeting with an empty roster needs no fallback member', () {
    recruitmentSessions.add(savedMeeting(Creature()));
    applyBugFixes('1.5.6');
    expect(recruitmentSessions, isEmpty);
  });

  test(
    'a removed recruiter cannot attend from a stale safehouse location',
    () async {
      final departed = Creature()..location = sites.last;
      recruitmentSessions.add(RecruitmentSession(Creature(), departed));
      await meetWithPotentialRecruits();
      expect(recruitmentSessions, isEmpty);
      expect(departed.meetings, 0);
    },
  );
}
