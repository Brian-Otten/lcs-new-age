import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/stealth.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    activeSite = Site(SiteType.publicPark);
  });

  DisguiseQuality quality(String outfit, [String? armor]) => disguiseQuality(
    Creature()..equippedClothing = Clothing(outfit, armorId: armor),
  );

  test('the Tank Suit itself is alarming even with its own armor', () {
    expect(quality('CLOTHING_HEAVYARMOR'), DisguiseQuality.alarming);
  });

  test('other intrinsic armor and permitted plates remain non-alarming', () {
    expect(quality('CLOTHING_ARMYARMOR'), isNot(DisguiseQuality.alarming));
    expect(
      quality('CLOTHING_SECURITYUNIFORM', 'ARMOR_EXTERNALPLATE'),
      isNot(DisguiseQuality.alarming),
    );
    expect(
      quality('CLOTHING_CLOTHES', 'ARMOR_EXTERNALPLATE'),
      DisguiseQuality.alarming,
    );
  });
}
