import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/location/site.dart';

/// Single source of truth for the purchasable safehouse upgrades and their
/// prices. Both the investment screen (`investInLocation`) and anything that
/// needs to value installed upgrades (e.g. the medical industry liquidating a
/// dismantled safehouse) read prices from here, so the two can never drift.
enum CompoundUpgrade {
  fortify,
  cameras,
  boobyTraps,
  bollards,
  generator,
  solarPanels,
  aaGun,
  videoRoom,
  hackerDen,
  businessFront;

  /// Purchase price in dollars at the current law levels.
  int get price => economy.upgrade(this);

  /// Whether this upgrade is currently installed at [loc].
  bool isActiveOn(Site loc) {
    switch (this) {
      case CompoundUpgrade.fortify:
        return loc.compound.fortified;
      case CompoundUpgrade.cameras:
        return loc.compound.cameras;
      case CompoundUpgrade.boobyTraps:
        return loc.compound.boobyTraps;
      case CompoundUpgrade.bollards:
        return loc.compound.bollards;
      case CompoundUpgrade.generator:
        return loc.compound.generator;
      case CompoundUpgrade.solarPanels:
        return loc.compound.solarPanels;
      case CompoundUpgrade.aaGun:
        return loc.compound.aaGun;
      case CompoundUpgrade.videoRoom:
        return loc.compound.videoRoom;
      case CompoundUpgrade.hackerDen:
        return loc.compound.hackerDen;
      case CompoundUpgrade.businessFront:
        return loc.businessFront;
    }
  }

  String get label => switch (this) {
    fortify => 'Fortifications',
    cameras => 'Security cameras',
    boobyTraps => 'Booby traps',
    bollards => 'Vehicle barriers',
    generator => 'Diesel generator',
    solarPanels => 'Solar panels',
    aaGun => 'Anti-aircraft gun',
    videoRoom => 'Video studio',
    hackerDen => 'Hacker den',
    businessFront => 'Business front',
  };

  void installOn(Site loc) => _set(loc, true);

  /// Remove this upgrade when a safehouse is dismantled.
  void removeFrom(Site loc) => _set(loc, false);

  void _set(Site loc, bool installed) {
    switch (this) {
      case CompoundUpgrade.fortify:
        loc.compound.fortified = installed;
      case CompoundUpgrade.cameras:
        loc.compound.cameras = installed;
      case CompoundUpgrade.boobyTraps:
        loc.compound.boobyTraps = installed;
      case CompoundUpgrade.bollards:
        loc.compound.bollards = installed;
      case CompoundUpgrade.generator:
        loc.compound.generator = installed;
      case CompoundUpgrade.solarPanels:
        loc.compound.solarPanels = installed;
      case CompoundUpgrade.aaGun:
        loc.compound.aaGun = installed;
      case CompoundUpgrade.videoRoom:
        loc.compound.videoRoom = installed;
      case CompoundUpgrade.hackerDen:
        loc.compound.hackerDen = installed;
      case CompoundUpgrade.businessFront:
        loc.businessFront = installed;
    }
  }
}

/// Total purchase value of every upgrade currently installed at [loc].
int compoundUpgradeValue(Site loc) => CompoundUpgrade.values
    .where((u) => u.isActiveOn(loc))
    .fold(0, (total, u) => total + u.price);
