import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/invest_in_location.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Center', '').addSites([SiteType.warehouse]);
  });

  for (final (upgrade, key) in [
    (CompoundUpgrade.fortify, 'w'),
    (CompoundUpgrade.cameras, 'c'),
    (CompoundUpgrade.boobyTraps, 't'),
    (CompoundUpgrade.bollards, 'b'),
    (CompoundUpgrade.generator, 'g'),
    (CompoundUpgrade.solarPanels, 'p'),
    (CompoundUpgrade.aaGun, 'a'),
    (CompoundUpgrade.videoRoom, 'v'),
    (CompoundUpgrade.hackerDen, 'h'),
    (CompoundUpgrade.businessFront, 'f'),
  ]) {
    test(
      '${upgrade.name} requires funds and can only be purchased once',
      () async {
        final site = sites.first;
        final price = upgrade.price;
        ledger.forceSetFunds(price - 1);
        console = _Input([key, 'Enter']);
        await investInLocation(site);
        expect(upgrade.isActiveOn(site), isFalse);
        expect(ledger.funds, price - 1);
        ledger.forceSetFunds(2 * price);
        console = _Input([key, key, 'Enter']);
        await investInLocation(site);
        expect(upgrade.isActiveOn(site), isTrue);
        expect(ledger.funds, price);
        expect(ledger.expense[Expense.compoundUpgrades], price);
      },
    );
  }

  test('roof upgrades are mutually exclusive at current law prices', () async {
    laws[Law.pollution] = DeepAlignment.liberal;
    final site = sites.first;
    ledger.forceSetFunds(500000);
    console = _Input(['p', 'a', 'Enter']);
    await investInLocation(site);
    expect(site.compound.solarPanels, isTrue);
    expect(site.compound.aaGun, isFalse);
    expect(ledger.totalExpense, CompoundUpgrade.solarPanels.price);
  });

  test(
    'only supplies can be bought repeatedly and diesel needs a generator',
    () async {
      ledger.forceSetFunds(500000);
      console = _Input(['d', 'g', 'd', 'd', 'r', 'r', 'Enter']);
      await investInLocation(sites.first);
      expect(sites.first.compound.diesel, 10);
      expect(sites.first.compound.rations, 40);
    },
  );
}
