import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _Host extends SimulationHost {
  final List<int> keys = [];
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async => keys.removeAt(0);
  @override
  Future<void> persist(Map<String, Uint8List> snapshot) =>
      throw StateError('Unexpected save');
}

void main() {
  late TerraSimulation game;
  late _Host host;
  setUp(() {
    host = _Host();
    game = TerraSimulation(host, {}, initialSeed: 42);
    final unique = game.uniqueCreatures;
    unique.ceoId = unique.storedCeo.id;
    unique.presID = unique.storedPres.id;
    unique.tvLeaderID = unique.storedTvLeader.id;
  });

  test('tree rescue considers all six living members and skips gaps', () {
    final team = game.activeSquad = Squad();
    for (int i = 0; i < 6; i++) {
      team.squad[i] = Creature(game)
        ..attributes[ATTRIBUTE_INTELLIGENCE].value = 10;
    }
    final last = team.squad.last!..skills[SKILL_SCIENCE].value = 5;
    expect(game.trainWildernessScience(), same(last));
    for (final member in team.squad) {
      expect(member!.getSkillIp(SKILL_SCIENCE), greaterThan(0));
    }
    team.squad[1] = null;
    final dead = team.squad[2]!
      ..alive = false
      ..skills[SKILL_SCIENCE].value = 8;
    final oldExperience = dead.getSkillIp(SKILL_SCIENCE);
    expect(game.trainWildernessScience(), same(last));
    expect(dead.getSkillIp(SKILL_SCIENCE), oldExperience);
  });

  test('studio offices select independent roles across eligible films', () {
    final actor = Creature(game);
    game.pool.add(actor);
    final first = Movie()
      ..releasestage = MOVIERELEASE_WRITING
      ..leadid = actor.id
      ..directorid = -1;
    final second = Movie()
      ..releasestage = MOVIERELEASE_EDITING
      ..leadid = -1
      ..directorid = 3;
    game.films.addAll([first, second]);
    for (int i = 0; i < 8; i++) {
      expect(game.findOpenMovieRole(director: true), same(first));
      expect(game.findOpenMovieRole(director: false), same(second));
    }
    second.releasestage++;
    expect(game.findOpenMovieRole(director: false), isNull);
  });

  test(
    'an occupied office preserves its director and existing encounters',
    () async {
      final movie = Movie()
        ..releasestage = MOVIERELEASE_WRITING
        ..leadid = -1
        ..directorid = 3;
      game.films.add(movie);
      game.siteStory = NewsStory();
      game.encounters[0].exists = true;
      host.keys.add(32);
      await game.specialMoviesDirector();
      expect(movie.directorid, 3);
      expect(game.encounters[0].exists, isTrue);
      expect(host.keys, isEmpty);
    },
  );

  test('an abandoned lair clears the trap without a debug pause', () async {
    game.locations.add(Location(game)..type = SITE_EVIL_SUPERVILLAIN);
    game.uniqueCreatures.supervillain1Type = SUPERVILLAIN_TYPE_NOVILLAIN;
    final tile = game.levelMap[0][0][0]..special = SPECIAL_EVIL_TRAP;
    await game.specialEvilTrap();
    expect(tile.special, -1);
  });

  test(
    'trap casualties leave a compact party and a single death report',
    () async {
      final victim = game.uniqueCreatures.tvLeader()
        ..type = CREATURE_TERRAVITAE_LEADER
        ..align = ALIGN_LIBERAL
        ..squadId = 1;
      final survivor = Creature(game);
      game.activeSquad = Squad()
        ..id = 1
        ..squad[0] = victim
        ..squad[1] = survivor;
      await game.resolveTrapFatality(victim);
      expect(victim.alive, isFalse);
      expect(victim.squadId, -1);
      expect(game.activeSquad!.squad.first, same(survivor));
      expect(game.statDead, 1);
      expect(game.newsStories.single.deathType, TVDEATH_TRAP);
    },
  );

  test(
    'arrest injuries report only fatal outcomes for the TV leader',
    () async {
      final leader = game.uniqueCreatures.tvLeader()
        ..type = CREATURE_TERRAVITAE_LEADER
        ..blood = 1;
      await game.resolveArrestInjury(leader);
      expect(leader.alive, isTrue);
      expect(game.newsStories, isEmpty);
      leader.blood = 0;
      await game.resolveArrestInjury(leader);
      expect(leader.alive, isFalse);
      expect(game.newsStories.single.deathType, TVDEATH_KILLED_DURING_ARREST);
    },
  );

  test('siege defense rewards accumulate up to the encounter cap', () {
    game.terraVitaeJuice = 0;
    game.rewardTerraVitaeDefense(25);
    expect(game.terraVitaeJuice, 25);
    game.rewardTerraVitaeDefense(50);
    expect(game.terraVitaeJuice, 75);
    game.terraVitaeJuice = 990;
    game.rewardTerraVitaeDefense(25);
    expect(game.terraVitaeJuice, 1000);
    game.terraVitaeJuice = 1025;
    game.rewardTerraVitaeDefense(25);
    expect(game.terraVitaeJuice, 1025);
  });

  test('offscreen siege story retains its battlefield and original leader', () {
    game.locations.add(Location(game));
    game.locations.add(
      Location(game)
        ..type = SITE_BUSINESS_TERRAVITAE
        ..siege.siege = 1
        ..siege.siegetype = SIEGE_FIREMEN,
    );
    final leader = game.uniqueCreatures.tvLeader();
    leader.properName.setText('Original');
    game.reportTerraVitaeSiegeDeath(1, TVDEATH_BURNED);
    leader.properName.setText('Successor');
    final story = game.newsStories.single;
    expect(story.loc, 1);
    expect(story.siegetype, SIEGE_FIREMEN);
    expect(story.deathType, TVDEATH_BURNED);
    expect(story.leaderName.toString(), 'Original');
    expect(game.curSite, 0);
  });

  test(
    'revolutionary units use parent control even when city ID is out of range',
    () async {
      final city = Location(game)
        ..type = SITE_CITY_MOBILE
        ..armyController = 0;
      game.locations.add(city);
      game.locations.add(
        Location(game)
          ..type = SITE_BUSINESS_TERRAVITAE
          ..city = 42
          ..parent = 0
          ..siege.siege = 1
          ..siege.siegetype = SIEGE_REVOLUTIONARYARMY,
      );
      game.revolutionaryArmies.add(
        RevolutionaryArmy()..creatures[CREATURE_MERC] = 1,
      );
      game.curSite = 1;
      expect(game.revolutionarySiegeUnit(1), CREATURE_MERC);
      city.armyController = -1;
      for (final encounter in game.encounters) {
        encounter.exists = false;
      }
      expect(await game.addsiegeencounter(SIEGEFLAG_UNIT), 0);
      city.armyController = 1;
      expect(game.revolutionarySiegeUnit(1), isNull);
    },
  );

  test('solo pursuit starts fresh and releases its temporary driver', () async {
    final car = Vehicle.fromXml(game, '<vehicle><id>4</id></vehicle>');
    game.vehicles.add(car);
    game.chase.friendcar.add(car);
    game.chase.enemycar.add(car);
    game.chase.canpullover = 1;
    await game.makeChasers(-1, 0);
    expect(game.chase.friendcar, isEmpty);
    expect(game.chase.enemycar, isEmpty);
    expect(game.chase.canpullover, 0);
    final driver = Creature(game)..prefCarid = car.id();
    expect(await game.chaseWithVehicle(driver, car), isTrue);
    expect(driver.carId, -1);
    expect(driver.isDriver, 0);
    expect(driver.prefCarid, car.id());
    expect(game.vehicles.single, same(car));
  });

  test('only the first ignition on a clean tile can award arson credit', () {
    final tile = game.levelMap[0][0][0]..flag = SITEBLOCK_RESTRICTED;
    expect(game.igniteAttackTile(), isTrue);
    expect(tile.flag, SITEBLOCK_RESTRICTED | SITEBLOCK_FIRE_START);
    expect(game.igniteAttackTile(), isFalse);
    for (final flag in [
      SITEBLOCK_FIRE_END,
      SITEBLOCK_FIRE_PEAK,
      SITEBLOCK_DEBRIS,
    ]) {
      tile.flag = flag;
      expect(game.igniteAttackTile(), isFalse);
      expect(tile.flag, flag);
    }
  });
}
