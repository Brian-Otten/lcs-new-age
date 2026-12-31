import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

void placeSiegeUnits(Site loc) {
  const center = MAPX ~/ 2;
  final positions = levelMap
      .range(center - 5, 0, 0, center + 6, 8, 1)
      .where(
        (tile) =>
            tile != currentTile &&
            !tile.losObstructed &&
            !tile.siegeTrap &&
            !tile.siegeUnit &&
            !tile.siegeUnitDamaged &&
            !tile.siegeHeavyUnit,
      )
      .toList();

  // A tank needs a tile of its own. Prefer the usual front entrance.
  if (!loc.compound.bollards &&
      loc.siege.activeSiegeType == SiegeType.police &&
      loc.siege.escalationState.index >= SiegeEscalation.tanks.index &&
      positions.isNotEmpty) {
    final entrance = levelMap[center][1][0];
    final tank = positions.remove(entrance) ? entrance : positions.randomPop();
    tank.siegeHeavyUnit = true;
    loc.siege.tanks = 1;
  }
  for (int i = 0; i < 6 && positions.isNotEmpty; i++) {
    positions.randomPop().siegeUnit = true;
  }
}

void moveSiegeUnits(SiteTile squadTile) {
  // Snapshot in map order so a unit moving forward never gets a second turn.
  final origins = levelMap.all
      .where((tile) => tile.siegeUnit || tile.siegeUnitDamaged)
      .toList();
  for (final origin in origins) {
    if (origin == squadTile) continue;
    if (origin.z == squadTile.z &&
        (origin.x - squadTile.x).abs() + (origin.y - squadTile.y).abs() == 1) {
      _moveUnit(origin, squadTile, ontoSquad: true);
      continue;
    }

    final target = switch (lcsRandom(4)) {
      0 => origin.left,
      1 => origin.right,
      2 => origin.down,
      _ => origin.up,
    };
    if (target == null || target.wall) continue;
    if (target.door) {
      target.door = false;
      target.locked = false;
      target.knownLock = false;
      target.cantUnlock = false;
      continue;
    }
    if (target.siegeUnit || target.siegeHeavyUnit || target.siegeUnitDamaged) {
      continue;
    }
    _moveUnit(origin, target);
  }
}

void _moveUnit(SiteTile origin, SiteTile target, {bool ontoSquad = false}) {
  final damaged = origin.siegeUnitDamaged;
  if (damaged) {
    origin.siegeUnitDamaged = false;
  } else {
    origin.siegeUnit = false;
  }

  // Fire on the squad tile sets the damaged flag independently of traps.
  if (ontoSquad && target.firePeak) target.siegeUnitDamaged = true;
  if (target.siegeTrap) {
    target.siegeTrap = false;
    target.megaBloody = true;
    if (!damaged) target.siegeUnitDamaged = true;
  } else if (damaged) {
    target.siegeUnitDamaged = true;
    target.bloody = true;
  } else {
    target.siegeUnit = true;
  }
}
