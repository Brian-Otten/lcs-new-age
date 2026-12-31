import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';

import 'test_support.dart';

class _Roster extends ListBase<Creature> {
  _Roster(this.members);
  final List<Creature> members;
  int reads = 0;

  @override
  int get length => members.length;

  @override
  set length(int value) => members.length = value;

  @override
  Creature operator [](int index) {
    reads++;
    return members[index];
  }

  @override
  void operator []=(int index, Creature value) => members[index] = value;
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late City city;

  setUp(() {
    gameState = GameState();
    city = City('Test', 'T', '');
    cities.add(city);
  });

  DatingSession vacation(Creature member) {
    final session = DatingSession(member.id, city)..timeLeft = 3;
    session.dates.add(Creature());
    datingSessions.add(session);
    return session;
  }

  test('dead and missing members cannot continue vacations', () async {
    final departed = Creature()..alive = false;
    final active = Creature();
    pool.addAll([departed, active]);
    vacation(departed);
    final current = vacation(active);
    vacation(Creature());

    await doDates();

    expect(datingSessions, [current]);
    expect(departed.vacationDaysLeft, 0);
    expect(active.vacationDaysLeft, 2);
  });

  test(
    'daily resolution reads each member once and counting needs no roster scan',
    () async {
      final roster = _Roster(List.generate(40, (_) => Creature()));
      gameState.lcs.pool = roster;
      for (final member in roster.members) {
        vacation(member);
      }
      final last = roster.members.last;
      vacation(last).dates.add(Creature());
      expect(last.scheduldeDates, 3);
      expect(roster.reads, 0);
      await doDates();
      expect(roster.reads, roster.length);
      expect(
        roster.members.every((member) => member.vacationDaysLeft == 2),
        isTrue,
      );
    },
  );
}
