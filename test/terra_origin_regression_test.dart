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
    'art/animals.xml': File('terra/animals.xml').readAsBytesSync(),
    for (final file in Directory('terra/art').listSync().whereType<File>())
      'art/${file.uri.pathSegments.last}': file.readAsBytesSync(),
  };

  setUp(() {
    host = _Input();
    game = TerraSimulation(host, files, initialSeed: 12345678);
  });

  Future<void> campaign() async {
    host.keys.addAll('n  a aaaaaaaa a TestFounderz\b\nx'.codeUnits);
    await game.run();
    expect(host.keys, isEmpty);
  }

  List<String> rows(Uint8List cells) => List.generate(
    25,
    (y) => String.fromCharCodes(
      List.generate(80, (x) => cells[(80 * y + x) * 3]),
    ).trimRight(),
  );

  test(
    'the childhood spy thriller wraps inside margins and keeps its colors',
    () async {
      host.keys.add(32);
      await game.checkMovieInspiration(
        100,
        GENRE_SPY,
        VIEW_CIVILRIGHTS,
        VIEW_ELECTIONS,
        ALIGN_STALINIST,
        INSPIRATION_BEGINNING,
        0,
        1,
      );
      final lines = rows(host.cells);
      expect(lines[4].trim(), 'A spy thriller has been inspired. (index 0)');
      expect(
        lines[6].trim(),
        'The producer will surely make a movie worthy of Joseph Stalin!',
      );
      expect(host.cells[(6 * 80 + 3) * 3 + 1], COLOR_RED + 8);
      expect(
        lines[8].trim(),
        'It will be about a family suffering from racial discrimination, with',
      );
      expect(
        lines[9].trim(),
        'constant political and electoral corruption in the background.',
      );
      expect(lines[11].trim(), 'Note: this is movie 0 to have been inspired.');
      expect(
        lines[12].trim(),
        "The principal inspiration is the LCS founder's tragic childhood.",
      );
      expect(lines[21].trim(), 'Press any key to continue.');
      for (final line in lines.where((line) => line.isNotEmpty)) {
        expect(line, startsWith('   '));
        expect(line, isNot(startsWith('    ')));
        expect(line.length, lessThanOrEqualTo(77));
      }
      expect(game.films.single.identifier, 0);
      expect(host.keys, isEmpty);
    },
  );

  test(
    'long movie notices leave the preceding report visible and finish on screen',
    () async {
      game.textAt(11, 0, 'Previous report');
      host.keys.add(32);
      await game.checkMovieInspiration(
        100,
        GENRE_SCIFI,
        VIEW_POLLUTION,
        VIEW_CABLENEWS,
        ALIGN_MODERATE,
        INSPIRATION_COPYCAT,
        -1,
        1,
      );
      final lines = rows(host.cells);
      expect(lines[11], 'Previous report');
      expect(lines[12], 'A science fiction movie has been inspired. (index 0)');
      final text = lines.skip(12).join(' ').trim();
      expect(
        text,
        contains(
          "destroy the hero's hometown with pollution, with major events",
        ),
      );
      expect(text, contains("television talkshows and newspaper articles."));
      expect(text, contains("a blatant attempt to copy its success."));
      expect(
        text,
        endsWith(
          game.films.single.budget < 16000
              ? 'a seasonal blockbuster.'
              : 'A lot of money is going into it.',
        ),
      );
    },
  );

  test('the complete Guardian report fits above the bottom edge', () async {
    await campaign();
    game.preventnewmovies = 1;
    host.keys.add(32);
    final loot = game.lootTypes.indexWhere(
      (item) => item.getIdname() == 'LOOT_NEC_REPORTS',
    );
    await game.printNews(loot, 1);
    final lines = rows(host.cells).where((line) => line.isNotEmpty);
    final article = lines.map((line) => line.trim()).join(' ');
    expect(article, contains('mass extinction borne out of pure malice.'));
    expect(article, contains('from the immediate public outcry'));
    expect(
      article,
      contains('Conservative and Stalinist parties denounce the NEC.'),
    );
    expect(
      lines.last.trim(),
      'No longer do good, honest Liberals stand alone.',
    );
  });

  test(
    'wrapping preserves colored text across fragments without changing the log',
    () {
      final lead = '${'a' * 74} ';
      game.move(2, 0);
      game.addText(lead, game.gameLog);
      game.setColor(COLOR_CYAN, COLOR_BLUE, true);
      game.addText('Vitae', game.gameLog);
      game.setColor(COLOR_YELLOW, COLOR_BLACK, true);
      game.addText("'s mission continues.", game.gameLog);
      game.gameLog.nextMessage();
      final cells = game.screen.cells;
      final lines = rows(cells);
      expect(lines[2], 'a' * 74);
      expect(lines[3], "Vitae's mission continues.");
      expect(cells[(3 * 80) * 3 + 1], COLOR_CYAN + 8);
      expect(cells[(3 * 80) * 3 + 2], COLOR_BLUE);
      expect(cells[(3 * 80 + 5) * 3 + 1], COLOR_YELLOW + 8);
      expect(game.gameLog.text.trim(), "${lead}Vitae's mission continues.");
    },
  );

  test(
    'exact fits, long unbroken words and positioned cells keep their boundaries',
    () {
      game.move(0, 0);
      game.addText('x' * 80);
      game.addText('  Next message.');
      game.move(3, 0);
      game.addText('y' * 165);
      game.textAt(6, 76, 'ABCD');
      game.addText('EF');
      game.move(8, 0);
      game.addText('p' * 76);
      game.addText(' correct spacing');
      game.move(10, 0);
      game.addText('n' * 80);
      game.move(11, 0);
      game.addText('  Indented.');
      final lines = rows(game.screen.cells);
      expect(lines[0], 'x' * 80);
      expect(lines[1], 'Next message.');
      expect(lines[3], 'y' * 80);
      expect(lines[4], 'y' * 80);
      expect(lines[5], 'yyyyy');
      expect(lines[6], endsWith('ABCD'));
      expect(lines[7], 'EF');
      expect(lines[8], 'p' * 76);
      expect(lines[9], 'correct spacing');
      expect(lines[11], '  Indented.');
    },
  );

  test(
    'lawyer origin gives the promised Heart floor and sleeper job',
    () async {
      host.keys.addAll('nmmmmm  aaaaaaaada \nx'.codeUnits);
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
