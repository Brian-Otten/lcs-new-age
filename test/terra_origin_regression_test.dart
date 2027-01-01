import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _Input extends SimulationHost {
  final keys = <int>[];
  Int16List? choices;
  late Uint8List cells;
  void Function()? check;

  @override
  void frame(Uint8List cells, int cursor) => this.cells = cells;
  @override
  void menuFrame(Uint8List cells, int cursor, Int16List? choices) {
    frame(cells, cursor);
    this.choices = choices;
  }

  int choice(int row, int col) => choices?[row * 80 + col] ?? 0;
  @override
  Future<int> readKey() async {
    check?.call();
    return keys.removeAt(0);
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
  @override
  Future<void> sleep(Duration duration) async {}
}

class _Agent extends Creature {
  _Agent(super.game);

  final rolled = <int>[];
  @override
  int skillRoll(int skill) {
    rolled.add(skill);
    return 18;
  }
}

void main() {
  late _Input host;
  late TerraSimulation game;
  final files = {
    'init.txt': File('terra/init.txt').readAsBytesSync(),
    for (final file in Directory('terra/art').listSync().whereType<File>())
      'art/${file.uri.pathSegments.last}': file.readAsBytesSync(),
  };

  setUp(() {
    host = _Input();
    game = TerraSimulation(host, files, initialSeed: 12345678);
  });

  Future<void> campaign() async {
    host.keys.addAll('       a aaaaaaaa a TestFounderz\b\nx'.codeUnits);
    await game.run();
    expect(host.keys, isEmpty);
  }

  test(
    'lawyer origin gives the promised Heart floor and sleeper job',
    () async {
      host.keys.addAll('     f  aaaaaaaada \nx'.codeUnits);
      await game.run();
      final lawyer = game.pool.firstWhere(
        (person) => person.type == CREATURE_LAWYER,
      );
      expect(lawyer.flag & CREATUREFLAG_SLEEPER, isNot(0));
      expect(
        lawyer.getAttribute(ATTRIBUTE_HEART, false),
        greaterThanOrEqualTo(
          game.pool.first.getAttribute(ATTRIBUTE_HEART, false) - 2,
        ),
      );
      expect(game.locations[lawyer.workLocation].mapped, isTrue);
    },
  );

  test(
    'only confirmed restoration debits the full stated price once',
    () async {
      await campaign();
      game.pool.first.type = CREATURE_TERRAVITAE_LEADER;
      game.terraVitaeHealth = 0;
      game.ledger.forceFunds(10000);
      final before = game.ledger.expense[EXPENSE_COMPOUND];
      host.keys.addAll('atxxatc xx'.codeUnits);
      host.check = () {
        if (host.keys.length == 6) {
          expect(game.terraVitaeHealth, 0);
          expect(game.ledger.getFunds(), 10000);
        }
      };
      await game.reviewMode(REVIEWMODE_LIBERALS);
      expect(host.keys, isEmpty);
      expect(game.terraVitaeHealth, 4);
      expect(game.ledger.getFunds(), 0);
      expect(game.ledger.expense[EXPENSE_COMPOUND], before + 10000);
    },
  );

  test(
    'screen credits resolve the actual inspirer and handle departed authors',
    () async {
      game.movieFrequency = MOVIENUMBER_FREQUENT;
      game.preventnewmovies = 0;
      game.pool.addAll([
        Creature(game)..id = 5,
        Creature(game)
          ..id = 21
          ..name.setText('Lee'),
      ]);
      Future<String> inspire(int type, int id) async {
        await game.checkMovieInspiration(
          100,
          GENRE_ACTION,
          VIEW_GAY,
          VIEW_ELECTIONS,
          ALIGN_LIBERAL,
          type,
          id,
          0,
        );
        return game.films.last.originDescription.toString();
      }

      expect(await inspire(INSPIRATION_BOOKSALES, 21), "Lee's book sales.");
      expect(
        await inspire(INSPIRATION_SLEEPERADVOCACY, 21),
        "Lee's sleeper advocacy.",
      );
      expect(
        await inspire(INSPIRATION_MONTHLY, VIEW_CONSERVATIVECRIMESQUAD),
        contains('New Earth Conspiracy'),
      );
      expect(await inspire(INSPIRATION_ARTSALES, 99), "a Liberal's art sales.");
    },
  );

  test('movie impact on one faction cannot leak to the next', () async {
    final armies = game.revolutionaryArmies;
    armies.addAll([RevolutionaryArmy(), RevolutionaryArmy()]);
    armies.first.movieViews[VIEW_GAY] = 1;
    await game.movieImpactArmies(
      Movie()
        ..protagonistview = VIEW_GAY
        ..antagonistview = VIEW_ELECTIONS
        ..impactalignment = ALIGN_MODERATE
        ..impactquality = 4,
    );
    expect(armies.map((a) => a.strength), [10, 4]);
  });

  test('sleeper withdrawal only restarts unreleased films', () async {
    final actor = Creature(game)..id = 25;
    for (final stage in [
      MOVIERELEASE_SHOOTING,
      MOVIERELEASE_THEATERS,
      MOVIERELEASE_VIDEO,
    ]) {
      game.films.add(
        Movie()
          ..leadid = 25
          ..directorid = 19
          ..releasestage = stage,
      );
    }
    host.keys.add(32);
    await game.withdrawMovieSleeper(actor);
    expect(game.films.first.releasestage, MOVIERELEASE_INSPIRED);
    expect(game.films.first.leadid, -1);
    expect(game.films.skip(1).map((f) => f.releasestage), [
      MOVIERELEASE_THEATERS,
      MOVIERELEASE_VIDEO,
    ]);
    expect(game.films.skip(1).map((f) => f.leadid), [25, 25]);
  });

  test(
    'lobby detail arrows wrap and invalid rows do not consume input',
    () async {
      game.lobbies.addAll([
        Lobby()..lobbyName.setText('First'),
        Lobby()..lobbyName.setText('Second'),
      ]);
      final rows = <String>[];
      host.check = () {
        rows.add(
          String.fromCharCodes([
            for (int x = 0; x < 6; x++) host.cells[x * 3],
          ]).trim(),
        );
      };
      host.keys.addAll([115, 97, KEY_LEFT, KEY_RIGHT, 120, 120]);
      await game.viewLobbies();
      expect(rows.sublist(2, 5), ['First', 'Second', 'First']);
      expect(host.keys, isEmpty);
    },
  );

  test(
    'NEC evidence and four successes unlock Science finale with exact team',
    () async {
      final leader = _Agent(game)
        ..id = 12
        ..type = CREATURE_TERRAVITAE_LEADER
        ..setSkill(SKILL_SCIENCE, 18)
        ..setSkill(SKILL_RELIGION, 8)
        ..setSkill(SKILL_COMPUTERS, 9);
      final extra = _Agent(game)
        ..id = 13
        ..setSkill(SKILL_SCIENCE, 5);
      final rookie = _Agent(game)
        ..id = 14
        ..setSkill(SKILL_SCIENCE, 4);
      game.uniqueCreatures
        ..secretBase1Explored = 1
        ..secretBase2Explored = 1
        ..secretBase3Explored = 1;
      game.necDefeats.fillRange(0, 4, 1);
      host.keys.addAll(' 5y '.codeUnits);
      await game.doActivityPlanSecretMission([leader, extra, rookie]);
      expect(leader.rolled, [SKILL_SCIENCE, SKILL_RELIGION, SKILL_COMPUTERS]);
      expect(leader.secretMission, SKILLNUM + 1);
      expect(extra.secretMission, SKILLNUM + 1);
      expect(rookie.secretMission, 0);
      expect(extra.hiding, leader.hiding);
    },
  );

  test('the required TV leader accompanies a more skilled scientist', () async {
    final leader = _Agent(game)
      ..id = 12
      ..type = CREATURE_TERRAVITAE_LEADER;
    final scientist = _Agent(game)
      ..id = 13
      ..setSkill(SKILL_SCIENCE, 18);
    game.uniqueCreatures
      ..secretBase1Explored = 1
      ..secretBase2Explored = 1
      ..secretBase3Explored = 1;
    game.necDefeats.fillRange(0, 4, 1);
    host.keys.addAll(' 5y '.codeUnits);
    await game.doActivityPlanSecretMission([leader, scientist]);
    expect(leader.secretMission, SKILLNUM + 1);
    expect(scientist.secretMission, SKILLNUM + 1);
  });

  test(
    'returning finale team reaches victory election without a skill overrun',
    () async {
      await campaign();
      final leader = _Agent(game)
        ..id = 4321
        ..alive = true
        ..type = CREATURE_TERRAVITAE_LEADER
        ..hiding = 1
        ..secretMission = SKILLNUM + 1;
      game.pool.add(leader);
      final stop = StateError('Stop before election');
      host.keys.add(32);
      host.check = () {
        if (game.autoElection == 15) throw stop;
      };
      await expectLater(
        game.completeSecretMission(SKILLNUM + 1),
        throwsA(same(stop)),
      );
      expect(leader.rolled.first, SKILL_SCIENCE);
      expect(game.necDefeats, everyElement(0));
    },
  );

  test(
    'movie aftereffects follow the direction of theatrical influence',
    () async {
      final film = Movie()
        ..protagonistview = VIEW_GAY
        ..antagonistview = VIEW_ELECTIONS
        ..impactalignment = ALIGN_MODERATE
        ..impactquality = 3
        ..budget = 100000
        ..releasestage = MOVIERELEASE_THEATERS;
      game.attitude[VIEW_GAY] = 20;
      game.attitude[VIEW_ELECTIONS] = 80;
      await game.advanceMovie(film, 0);
      expect(game.attitude[VIEW_GAY], 23);
      expect(game.attitude[VIEW_ELECTIONS], 77);
      expect(game.backgroundLiberalInfluence[VIEW_GAY], 60);
      expect(game.backgroundLiberalInfluence[VIEW_ELECTIONS], -60);
    },
  );

  test(
    'a director can improve a film without a sleeper lead or hidden prompt',
    () async {
      await campaign();
      game.preventnewmovies = 1;
      final director = _Agent(game)
        ..id = 4301
        ..alive = true
        ..type = CREATURE_DIRECTOR;
      game.pool.add(director);
      final film = Movie()
        ..protagonistview = VIEW_GAY
        ..antagonistview = VIEW_ELECTIONS
        ..inspirationalignment = ALIGN_MODERATE
        ..initialpublicopinion = 50
        ..leadid = -1
        ..directorid = director.id
        ..budget = 1
        ..releasestage = MOVIERELEASE_EDITING;
      game.films.add(film);
      await game.advanceMovie(film, 0);
      expect(director.rolled, [SKILL_PSYCHOLOGY]);
      expect(film.impactquality, greaterThanOrEqualTo(2));
    },
  );

  test(
    'producer plays a sidekick and additional roles use character alignments',
    () async {
      await campaign();
      game.movieActors.clear();
      await game.assignMovieDirectorAndStar(
        Movie()
          ..protagonistview = VIEW_GAY
          ..antagonistview = VIEW_ELECTIONS
          ..inspirationalignment = ALIGN_ARCHCONSERVATIVE
          ..leadid = -1
          ..directorid = -1,
        0,
      );
      expect(game.movieActors[2].preferredrole, CHARACTERROLE_SIDEKICK);
      expect(
        game.movieActors.map((actor) => actor.alignment),
        everyElement(
          inInclusiveRange(CHARACTERALIGN_HERO, CHARACTERALIGN_VILLAIN),
        ),
      );
      final lover = game.assignLoverToMovieCharacter(0);
      expect(game.movieActors.first.lover, lover);
      expect(game.movieActors[lover].lover, 0);
    },
  );
}
