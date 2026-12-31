import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _VacationConsole extends Console {
  final keys = [' ', 'c'];

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'a vacation keeps only the chosen partner when three dates are scheduled',
    () async {
      final old = console;
      addTearDown(() => console = old);
      console = _VacationConsole();
      gameState = GameState();
      final city = City('Test', 'T', '');
      cities.add(city);
      city.addDistrict('A', 'A').addSites([SiteType.homelessEncampment]);
      final member = Creature()..location = sites.single;
      ledger.forceSetFunds(1000);
      final session = DatingSession(member.id, city);
      // Only one ordinary date, so the random double-booking event cannot fire.
      for (int i = 0; i < 2; i++) {
        session.dates.add(
          Creature()
            ..type = creatureTypes[CreatureTypeIds.sexWorker]!
            ..location = sites.single,
        );
      }
      // Dates are offered in reverse order.
      final chosen = Creature()
        ..type = creatureTypes[CreatureTypeIds.lawyer]!
        ..location = sites.single;
      session.dates.add(chosen);

      expect(await completeDate(session, member), isFalse);
      expect(session.dates, [chosen]);
      expect(session.timeLeft, 7);
      expect(ledger.expense[Expense.dating], 1000);
    },
  );
}
