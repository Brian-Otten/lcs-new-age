import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/flag.dart';
import 'package:lcs_new_age/items/flag_type.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Report extends Console {
  _Report([this.keys = const []]);
  final List<String> keys;
  int index = 0;

  @override
  Future<String> getkey() async => index < keys.length ? keys[index++] : 'Enter';

  int value(String caption) {
    final row = buffer.map((r) => r.map((c) => c.glyph).join())
        .singleWhere((text) => text.startsWith(caption));
    return int.parse(row.split(r'$').last.trim());
  }
}

class _Warehouse extends Site {
  _Warehouse() : super(SiteType.warehouse);
  int reads = 0;

  @override
  List<Item> get loot {
    reads++;
    return super.loot;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    ledger.forceSetFunds(0);
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
  });

  test('the clothing line reflects quality, armor and sale eligibility',
      () async {
    final stock = sites.single.loot;
    stock.addAll([
      Clothing('CLOTHING_SWATARMOR', stackSize: 3),
      Clothing('CLOTHING_CHEAPSUIT')..quality = 2,
      Clothing('CLOTHING_CHEAPSUIT')..bloody = true,
      Clothing('CLOTHING_CHEAPSUIT')..damaged = true,
    ]);
    final expected = pawnAll([...stock], Key.c);
    expect(expected, greaterThanOrEqualTo(6600));
    final report = _Report();
    console = report;
    await fundReport(false);
    expect(report.value('Clothing and Armor'), expected);
    expect(report.value('Total Liquid Assets'), expected);
    expect(stock, hasLength(4));
  });

  test('stored saleable flags count with loot, outside property does not',
      () async {
    final flag = Flag.fromType(
      flagTypes.values.firstWhere((f) => f.fenceValue > 0),
      stackSize: 2,
    );
    final stock = sites.single.loot;
    stock.addAll([flag, Loot(LootTypeIds.cheapJewelry)]);
    cities.single.districts.single.addSites([SiteType.bank]);
    sites.last.loot.add(Loot(LootTypeIds.cheapJewelry));
    ledger.forceSetFunds(10);
    final report = _Report();
    console = report;
    await fundReport(false);
    final loot = flag.stackFenceValue.round() + 50;
    expect(report.value('Miscellaneous Loot'), loot);
    expect(report.value('Total Liquid Assets'), 10 + loot);
  });

  test('fractional ammunition prices round per stack like bulk sales',
      () async {
    final stock = sites.single.loot;
    stock.addAll([
      Ammo('AMMO_22', stackSize: 9),
      Ammo('AMMO_22', stackSize: 9),
      Weapon('WEAPON_9MM_HANDGUN'),
    ]);
    final weapons = pawnAll([...stock], Key.w);
    final ammo = pawnAll([...stock], Key.a);
    final report = _Report();
    console = report;
    await fundReport(false);
    expect(report.value('Ammunition'), ammo);
    expect(report.value('Tools and Weapons'), weapons);
    expect(report.value('Total Liquid Assets'), ammo + weapons);
  });

  test('paging through one report only reads stored items once', () async {
    final base = _Warehouse();
    cities.single.districts.single.sites.add(base);
    for (final item in Income.values) {
      ledger.addFunds(1, item);
    }
    final report = _Report([']', '[']);
    console = report;
    await fundReport(false);
    expect(report.index, 2);
    expect(base.reads, 1);
  });
}
