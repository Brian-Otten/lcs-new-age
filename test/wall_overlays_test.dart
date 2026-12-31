import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/site_display.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/colors.dart';

class _Wall extends SiteTile {
  _Wall(super.x, super.y, super.z) {
    known = true;
    wall = true;
  }

  int scans = 0;
  @override
  Iterable<SiteTile> neighbors({bool orthogonal = true}) {
    scans++;
    return super.neighbors(orthogonal: orthogonal);
  }
}

void main() {
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      resetSiteMap();
    });
    gameState = GameState();
    activeSite = Site(SiteType.bank);
    console = Console();
  });

  void draw(_Wall tile) {
    console.move(0, 0);
    drawTileContent(tile);
  }

  test('a plain wall checks adjacent tiles only once', () {
    final wall = _Wall(10, 10, 0);
    draw(wall);
    expect(console.buffer[0][0].glyph, ' ');
    expect(console.buffer[0][0].background, darkGray);
    expect(wall.scans, 1);
  });

  test('blood and graffiti keep their priority across different neighbors', () {
    final wall = _Wall(10, 10, 0)..inLOS = true;
    wall.left!.graffitiOther = true;
    wall.up!.graffitiCCS = true;
    wall.down!.graffitiLCS = true;
    wall.right!.megaBloody = true;
    draw(wall);
    expect(console.buffer[0][0].background, darkRed);
    wall.right!.megaBloody = false;
    draw(wall);
    expect(console.buffer[0][0].glyph, 'L');
    expect(console.buffer[0][0].background, lightGray);
    wall.down!.graffitiLCS = false;
    draw(wall);
    expect(console.buffer[0][0].glyph, 'C');
    wall.up!.graffitiCCS = false;
    draw(wall);
    expect(console.buffer[0][0].glyph, 'g');
  });

  test('a burning wall needs no neighbor information', () {
    final wall = _Wall(10, 10, 0)..firePeak = true;
    wall.left!.megaBloody = true;
    draw(wall);
    expect(console.buffer[0][0].foreground, orange);
    expect(wall.scans, 0);
  });

  test('corner walls ignore diagonal markings and off-map tiles', () {
    final wall = _Wall(MAPX - 1, MAPY - 1, 0);
    wall.up!.left!.graffitiLCS = true;
    wall.left!.graffitiCCS = true;
    draw(wall);
    expect(console.buffer[0][0].glyph, 'C');
  });
}
