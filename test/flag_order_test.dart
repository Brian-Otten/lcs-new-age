import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((r) => r.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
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

  test('confirming flag sewing names the flag and offers valid help', () async {
    final tailor = Creature()
      ..name = 'Sam'
      ..location = sites.single
      ..base = sites.single;
    final input = _Input(['d', '4', 'a', 'Enter', '?', ' ', 'Enter']);
    console = input;
    await assignTask(tailor);

    expect(tailor.activity.type, ActivityType.makeFlag);
    final footer = input.screens.last;
    expect(footer, contains(tailor.activity.flagType!.shortName));
    expect(footer, contains('Tailoring'));
    expect(footer, isNot(contains('report a bug')));
    final help = input.screens[5];
    expect(help, contains('Flag'));
    expect(help, contains('cloth'));
    expect(help, isNot(contains('Unknown Activity')));
  });

  test('reopening a pending flag order keeps its description', () async {
    final tailor = Creature()..location = sites.single;
    console = _Input(['d', '4', 'b', 'Enter', 'Enter']);
    await assignTask(tailor);
    final order = tailor.activity;
    final input = _Input(['Enter']);
    console = input;
    await assignTask(tailor);
    expect(input.screens.single, contains(order.flagType!.shortName));
    expect(tailor.activity, same(order));
  });
}
