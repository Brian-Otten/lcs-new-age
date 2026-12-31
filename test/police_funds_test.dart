import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _TestConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState();
    console = _TestConsole();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.policeStation,
      SiteType.warehouse,
    ]);
    sites.last.siege.activeSiegeType = SiegeType.police;
    pool.add(
      Creature()
        ..align = Alignment.liberal
        ..location = sites.last,
    );
  });

  Future<void> checkSurrender(int funds, int retained, {int seed = 1}) async {
    ledger.forceSetFunds(funds);
    reseedRNG(seed: seed);
    await surrenderToAuthorities(sites.last);
    expect(ledger.funds, retained);
    expect(ledger.expense[Expense.confiscated], funds - retained);
    expect(ledger.dailyExpense[Expense.confiscated], funds - retained);
    expect(ledger.totalExpense, funds - retained);
  }

  test('the surrender exemption includes exactly 20,000', () async {
    await checkSurrender(20000, 20000);
  });

  test(
    'ordinary confiscation still applies just above the exemption',
    () async {
      await checkSurrender(20001, 18974);
    },
  );

  test('an initial draw leaving exactly 50,000 needs no adjustment', () async {
    await checkSurrender(51000, 50000, seed: 284);
  });

  test(
    'adjusting a large balance cannot undo the initial confiscation',
    () async {
      // The first draw leaves 50,033. Only another 589 must be confiscated.
      await checkSurrender(100000, 49444, seed: 6095);
    },
  );

  test('a large treasury retains only the rolled reserve', () async {
    await checkSurrender(1000000, 33295);
  });
}
