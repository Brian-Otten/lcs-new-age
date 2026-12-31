import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/basemode/activate_sleepers.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Clicks extends Console {
  _Clicks(this.labels);
  final List<String> labels;

  @override
  Future<KeyEvent> getKeyEvent() {
    final label = labels.removeAt(0);
    for (var y = 0; y < buffer.length; y++) {
      final x = buffer[y].map((cell) => cell.glyph).join().indexOf(label);
      if (x == -1) continue;
      expect(buffer[y][x].mouseClickKey, isNotNull, reason: label);
      handleMouseClick(y, x);
      return super.getKeyEvent();
    }
    fail('Missing button: $label');
  }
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
    pool.add(Creature()
      ..align = Alignment.liberal
      ..name = 'Member'
      ..location = sites.first
      ..base = sites.first);
  });

  test('regulars can leave bulk orders and return to base by mouse', () async {
    final input =
        _Clicks(['Assign simple tasks in bulk', 'Enter - Back', 'Enter - Back']);
    console = input;
    await activateRegulars();
    expect(input.labels, isEmpty);
  });

  test('sleepers can leave the bulk menu and use the existing Done button',
      () async {
    pool.first
      ..sleeperAgent = true
      ..workLocation = sites.first;
    final input =
        _Clicks(['Assign tasks in bulk', 'Enter - Back', 'Enter - Done']);
    console = input;
    await activateSleepers();
    expect(input.labels, isEmpty);
  });

  test('all review lists return through their own Back control', () async {
    sites.first.loot.add(Loot(LootTypeIds.fineCloth));
    final input = _Clicks([
      'Active Liberals (1)',
      'Enter - Back',
      'Assign New Bases',
      'Enter - Back',
      'Review and Move Equipment',
      'Enter - Back',
      'Promote Liberals',
      'Enter - Back',
      'Enter - Back',
    ]);
    console = input;
    await reviewAssetsAndFormSquads();
    expect(input.labels, isEmpty);
  });

  test('promotion paging and Back stay clickable on the same row', () async {
    for (var i = 1; i < 20; i++) {
      pool.add(Creature()..align = Alignment.liberal);
    }
    final input = _Clicks(['Next Page', 'Previous Page', 'Enter - Back']);
    console = input;
    await promoteliberals();
    expect(input.labels, isEmpty);
  });
}
