import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/sitemode/sitemap_from_dame.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (map, type) in [
    ('BarAndGrill', SiteType.barAndGrill),
    ('BombShelter', SiteType.bombShelter),
    ('Bunker', SiteType.bunker),
  ]) {
    test(
      'an alarm ends the forced bouncer action in $map without granting entry',
      () async {
        final oldState = gameState;
        final position = (locx, locy, locz);
        addTearDown(() {
          gameState = oldState;
          locx = position.$1;
          locy = position.$2;
          locz = position.$3;
          resetSiteMap();
        });
        gameState = GameState();
        activeSite = Site(type)..controller = SiteController.ccs;
        expect(await readDAMEMap(map), isTrue);
        final post = levelMap.all.singleWhere(
          (t) => t.special == TileSpecial.clubBouncer,
        );
        locx = post.x;
        locy = post.y;
        locz = post.z;
        final door = post.down!;
        expect(door.door, isTrue);
        final flags = door.flag;
        siteAlarm = true;

        await specialBouncerAssessSquad();

        expect(currentTile.special, TileSpecial.none);
        expect(encounter, isEmpty);
        expect(door.flag, flags);
      },
    );
  }
}
