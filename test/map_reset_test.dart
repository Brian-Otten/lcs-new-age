import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final tile = levelMap[8][8][0];
  setUp(() {
    final oldState = gameState;
    final oldGenerator = oldMapMode;
    addTearDown(() {
      gameState = oldState;
      oldMapMode = oldGenerator;
    });
    gameState = GameState();
    squads.add(Squad());
    activeSquad = squads.single;
    tile.bloodCounter = 10;
    tile.inLOS = true;
    tile.siegeTrap = true;
  });

  void expectFreshTile() {
    tile.bloody = true;
    expect(tile.megaBloody, isFalse);
    expect(tile.bloodCounter, 1);
    expect(tile.inLOS, isFalse);
    expect(tile.siegeTrap, isFalse);
  }

  test('loading a DAME map discards the previous site tile history', () async {
    expect(await readDAMEMap('Bank'), isTrue);
    expectFreshTile();
  });

  test('generated sites start clean when there is no DAME map', () async {
    oldMapMode = true;
    await initsite(Site(SiteType.nursingHome));
    expectFreshTile();
  });
}
