import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/prison.dart' show prison;
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _TestConsole extends Console {
  final output = StringBuffer();

  @override
  void addstr(String s, {String? mouseClickKey}) {
    output.write(s);
    super.addstr(s, mouseClickKey: mouseClickKey);
  }

  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _TestConsole screen;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState();
    console = screen = _TestConsole();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.whiteHouse,
      SiteType.ceoHouse,
      SiteType.prison,
      SiteType.homelessEncampment,
    ]);
    laws[Law.prisons] = DeepAlignment.archConservative;
  });

  Creature inmate() => Creature()
    ..align = Alignment.liberal
    ..location = sites[2]
    ..sentence = 2;

  test('a riot leaves the same unserved term for both escapees', () async {
    final leader = inmate();
    final other = inmate()..hireId = leader.id;
    pool.addAll([leader, other]);
    reseedRNG(seed: 11); // Labor camp riot.
    await prison(leader);

    for (final p in [leader, other]) {
      expect(p.site?.type, SiteType.homelessEncampment);
      expect(p.wantedForCrimes[Crime.escapingPrison], 1);
      expect(p.sentence, 2);
    }
    expect(screen.output.toString(), isNot(contains('due to be released')));
  });

  test('a fatal scene cannot trigger an impending release', () async {
    final leader = inmate();
    final prisoner = inmate()
      ..hireId = leader.id
      ..permanentHealthDamage = 1000;
    pool.addAll([leader, prisoner]);
    reseedRNG(seed: 28); // Fatal labor camp event at one health.
    await prison(prisoner);

    expect(prisoner.alive, isFalse);
    expect(screen.output.toString(), isNot(contains('due to be released')));
    expect(prisoner.sentence, 2);
  });

  test('ordinary time served still counts toward release', () async {
    final prisoner = inmate();
    pool.add(prisoner);
    reseedRNG(seed: 1);
    await prison(prisoner);

    expect(prisoner.sentence, 1);
    expect(screen.output.toString(), contains('due to be released'));
  });
}
