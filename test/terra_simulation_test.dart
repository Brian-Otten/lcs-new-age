import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';
import 'package:lcs_new_age/terra/simulation/random.dart';

// Recorded from the 32-bit Terra Vitae 3.0.2 reference with TV_REPLAY_SEED.
// Inputs include editing the alias. Check the last HQ frame including colors,
// the entire binary file (all actors, maps and politics) and monthly record.
// Only the HQ screen expectations include the new T command and date preview.
const _first = 'n  a aaaaaaaa a TestFounderz\b\nx';
const _war = 'ndwww  aaaaaaaaaa  TestFounderz\b\nx';
const _slot = 'saveTV3.0.dat';

final class _Player extends SimulationHost {
  _Player(this.keys, {this.rejectSave = false});

  final String keys;
  final bool rejectSave;
  final tracks = <String?>[];
  int consumed = 0;
  void Function()? beforeExit;
  void Function(int, String)? beforeKey;
  int Function()? onPoll;
  int Function(String)? playDay;
  @override
  int poll() => onPoll?.call() ?? -1;

  String get text => String.fromCharCodes([
    for (int i = 0; i < screen.length; i += 3) screen[i],
  ]);
  int commits = 0;
  int lastPrompt = 0;
  late Uint8List screen;
  Map<String, Uint8List> saved = {};

  @override
  void frame(Uint8List cells, int cursor) {
    if (cells.length != 80 * 25 * 3 || cursor < -1 || cursor >= 2000) {
      throw StateError('Invalid terminal frame');
    }
    screen = cells;
  }

  @override
  Future<int> readKey() async {
    if (consumed == keys.length && playDay != null) return playDay!(text);
    if (consumed == keys.length) throw StateError('Unexpected prompt: $text');
    beforeKey?.call(consumed, text);
    lastPrompt = getCrc32(screen);
    final key = keys.codeUnitAt(consumed++);
    if (consumed == keys.length && key == 120) beforeExit?.call();
    return key;
  }

  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {
    commits++;
    if (rejectSave) throw StateError('Storage rejected the write');
    saved = snapshot;
  }

  @override
  void music(String? file) => tracks.add(file);

  @override
  Future<void> sleep(Duration duration) async {}

  void check(int frame, int save, int record) {
    expect(consumed, keys.length);
    expect(lastPrompt, frame, reason: 'HQ screen');
    expect(getCrc32(saved[_slot]!), save, reason: 'Version 40705 save');
    expect(getCrc32(saved['TVRecord.txt']!), record, reason: 'Monthly record');
    expect(
      tracks.firstWhere((file) => file != null),
      './art/ogg/titlemode.ogg',
    );
    expect(tracks.last, isNull);
  }
}

void main() {
  late Map<String, Uint8List> files;

  setUpAll(() {
    files = {
      'init.txt': File('terra/init.txt').readAsBytesSync(),
      'art/animals.xml': File('terra/animals.xml').readAsBytesSync(),
      for (final file in Directory('terra/art').listSync().whereType<File>())
        'art/${file.uri.pathSegments.last}': file.readAsBytesSync(),
    };
  });

  test('secret mission progress survives exit and a second save', () async {
    final player = _Player(_first);
    final game = TerraSimulation(player, files, initialSeed: 12345678);
    final counts = List.generate(SKILLNUM, (i) => i + 1);
    counts[SKILL_DRIVING] = 65539;
    player.beforeExit = () => game.necDefeats.setAll(0, counts);
    await game.run();
    var saved = player.saved;
    for (var i = 0; i < 2; i++) {
      final next = _Player('cx');
      final loaded = TerraSimulation(next, files, restored: saved);
      await loaded.run();
      expect(loaded.necDefeats, counts);
      saved = next.saved;
    }
    final partial = Map.of(saved);
    partial[_slot] = Uint8List.sublistView(
      saved[_slot]!,
      0,
      saved[_slot]!.length - 1,
    );
    final rejected = _Player(' ');
    await expectLater(
      TerraSimulation(rejected, files, restored: partial).run(),
      throwsFormatException,
    );
    expect(rejected.commits, 0);
  });

  group('month wait', () {
    final setup = _first.substring(0, _first.length - 1);

    test(
      'T matches 31 individual W turns including the full save and record',
      () async {
        final quick = _Player('${setup}t\rx');
        final game = TerraSimulation(quick, files, initialSeed: 12345678);
        quick.beforeKey = (i, screen) {
          if (i == setup.length) {
            expect(screen, contains('T - To next month'));
            game.pool.first.activity.type = ACTIVITY_DONATIONS;
          }
          if (i == setup.length + 1) {
            expect(screen, contains('MONTH COMPLETE'));
            expect(screen, contains('31 / 31 days'));
            expect(screen, contains('Net: +\$36'));
            expect(screen, contains('Soliciting Donations'));
          }
        };
        await game.run();
        expect([game.year, game.month, game.day], [2009, 2, 1]);
        expect(game.pool.first.activity.type, ACTIVITY_DONATIONS);
        final ordinary = _Player(setup);
        final baseline = TerraSimulation(
          ordinary,
          files,
          initialSeed: 12345678,
        );
        // Passive reports can occur between any two waits.
        int prompts = 0;
        ordinary.playDay = (screen) {
          if (++prompts > 100) throw StateError('Unexpected prompt: $screen');
          if (prompts == 1) {
            baseline.pool.first.activity.type = ACTIVITY_DONATIONS;
          }
          if (!screen.contains('W - Wait a day')) return 32;
          return (baseline.month == 2 ? 'x' : 'w').codeUnitAt(0);
        };
        await baseline.run();
        expect(quick.saved[_slot], orderedEquals(ordinary.saved[_slot]!));
        expect(
          quick.saved['TVRecord.txt'],
          orderedEquals(ordinary.saved['TVRecord.txt']!),
        );
        expect(quick.commits, ordinary.commits);
      },
    );

    test(
      'T keeps the latest survey and matches 31 ordinary polling days',
      () async {
        final quick = _Player('${setup}t');
        final pages = <String>[];
        final game = TerraSimulation(quick, files, initialSeed: 12345678);
        quick.beforeKey = (i, screen) {
          if (i == setup.length) game.pool.first.activity.type = ACTIVITY_POLLS;
        };
        quick.playDay = (screen) {
          if (screen.contains('W - Wait a day')) return 'x'.codeUnitAt(0);
          expect(screen, contains('MONTH COMPLETE'));
          final pager = RegExp(r'Page (\d+) of (\d+)').firstMatch(screen)!;
          final page = int.parse(pager[1]!);
          expect(page, pages.length + 1);
          pages.add(screen);
          return page < int.parse(pager[2]!) ? 'n'.codeUnitAt(0) : 13;
        };
        await game.run();
        final report = pages.join(' ');
        expect(pages.length, greaterThan(1));
        expect('Latest poll by'.allMatches(report), hasLength(1));
        expect(report, contains('Latest poll by TestFounder (1/31)'));
        expect(report, contains('favorable opinion'));
        expect(report, contains('Survey margin'));
        expect(report, contains('think of Terra Vitae as heroes'));
        expect(game.pool.first.activity.type, ACTIVITY_POLLS);
        final ordinary = _Player(setup);
        final baseline = TerraSimulation(
          ordinary,
          files,
          initialSeed: 12345678,
        );
        int prompts = 0, surveys = 0;
        ordinary.playDay = (screen) {
          if (++prompts > 180) throw StateError('Unexpected prompt: $screen');
          if (prompts == 1) baseline.pool.first.activity.type = ACTIVITY_POLLS;
          if (screen.contains('Survey of Public Opinion')) surveys++;
          if (!screen.contains('W - Wait a day') ||
              screen.contains('surfs the Net')) {
            return 32;
          }
          return (baseline.month == 2 ? 'x' : 'w').codeUnitAt(0);
        };
        await baseline.run();
        expect(surveys, 31);
        expect(quick.saved[_slot], orderedEquals(ordinary.saved[_slot]!));
        expect(
          quick.saved['TVRecord.txt'],
          orderedEquals(ordinary.saved['TVRecord.txt']!),
        );
        expect(quick.commits, ordinary.commits);
      },
    );

    test('monthly medical choice is never auto-answered', () async {
      final host = _Player('${setup}tb\rx');
      final game = TerraSimulation(host, files, initialSeed: 12345678);
      host.beforeKey = (i, screen) {
        if (i == setup.length) game.pool.first.medicalBills = 50;
        if (i == setup.length + 1) {
          expect(screen, contains('Defer until next month'));
        }
        if (i == setup.length + 2) expect(screen, contains('MONTH COMPLETE'));
      };
      await game.run();
      expect(game.pool.first.medicalBills, 50);
      expect(game.month, 2);
    });

    test('cancel before Jan 3 and return to normal W', () async {
      final host = _Player('${setup}t\rwx');
      final game = TerraSimulation(host, files, initialSeed: 12345678);
      bool canceled = false;
      host.onPoll = () {
        if (!canceled &&
            game.day == 3 &&
            host.text.contains('Esc - Stop at headquarters')) {
          canceled = true;
          return 27;
        }
        return -1;
      };
      host.beforeKey = (i, screen) {
        if (i == setup.length + 1) {
          expect(screen, contains('FAST-FORWARD STOPPED'));
        }
      };
      await game.run();
      expect(canceled, isTrue);
      expect(game.day, 4);
    });
  });

  group('day one site visits', () {
    late Map<String, Uint8List> checkpoint;
    setUpAll(() async {
      final local = _Player(_first);
      await TerraSimulation(local, files, initialSeed: 12345678).run();
      checkpoint = local.saved;
    });

    // Same starting world, same day. Several routes give the same visible
    // HQ screen but leave different map, experience and random state.
    for (final (label, keys, frame, save) in [
      ('church lock', 'cfajw xxxy xwwwx', 0xb6d8281f, 0x3df02a0a),
      ('office conversation', 'cfcjw xxtaa  wwwx', 0xb6d8281f, 0x4c432ba4),
      (
        'fight, retreat and newspaper',
        'cfcjw xxf      vw    ww x',
        0xb6d8281f,
        0xcd6fa32d,
      ),
      (
        'bank teller and newspaper',
        'cfaew xxxxxxxxx tda    wwwwwwwww  x',
        0x3d4d3689,
        0x240e6081,
      ),
    ]) {
      test(label, () async {
        final host = _Player(keys);
        final game = TerraSimulation(
          host,
          files,
          restored: checkpoint,
          initialSeed: 7,
        );
        await game.run();
        expect([game.day, game.month, game.year], [2, 1, 2009]);
        host.check(frame, save, 0x8675a253);
        expect(getCrc32(checkpoint[_slot]!), 0xca28275c);
      });
    }
  });

  test(
    'movie commands handle the end of an alias without a trailing space',
    () async {
      final host = _Player(_first);
      final game = TerraSimulation(host, files, initialSeed: 12345678);
      await game.run();
      final founder = game.pool.first;
      final film = Movie()..identifier = 93;
      game.films
        ..clear()
        ..add(film);
      Future<void> command(String value) async {
        founder.name.setText(value);
        await game.cheatCodeActivation(founder);
      }

      await command('Cheat Script Movie 93');
      expect(film.liberalscriptediting, 0);
      await command('Cheat Script Movie 93 4');
      expect(film.liberalscriptediting, 4);
      await command('Cheat Kill Movie');
      await command('Cheat Kill Movie 99999999999999999999');
      expect(game.films.single, same(film));
      await command('Cheat Kill Movie 0');
      expect(game.films, isEmpty);
      final loot = game.locations[founder.location].loot;
      final before = loot.length;
      await command('Cheat Make Loot INVALID');
      expect(loot.length, before);
      await command('Cheat Set Age \x8227');
      expect(founder.age, 27);
    },
  );

  test(
    'the original calendar allows leap days without accepting invalid dates',
    () async {
      final fresh = _Player(_first);
      await TerraSimulation(fresh, files, initialSeed: 12345678).run();
      final bytes = Uint8List.fromList(fresh.saved[_slot]!);
      final fields = ByteData.sublistView(bytes)
        ..setInt32(30, 29, Endian.little)
        ..setInt32(34, 2, Endian.little);
      final invalid = _Player('');
      await expectLater(
        TerraSimulation(invalid, files, restored: {_slot: bytes}).run(),
        throwsFormatException,
      );
      expect(invalid.commits, 0);
      fields.setInt32(38, 2012, Endian.little);
      final valid = _Player('cx');
      final next = TerraSimulation(
        valid,
        files,
        restored: {...fresh.saved, _slot: bytes},
        initialSeed: 321,
      );
      await next.run();
      expect([next.day, next.month, next.year], [29, 2, 2012]);
      expect(next.monthDay(), 29);
    },
  );

  test('the original four word stream advances on zero and signed bounds', () {
    final random = CampaignRandom(12345678);
    expect(random.words, [2826014362, 3463537793, 946904044, 1030547019]);
    expect([0, 5, -12, 1, 1000000000, 0x7fffffff].map(random.draw).toList(), [
      0,
      1,
      -10,
      0,
      807159559,
      1059354849,
    ]);
    expect(random.words, [3763265402, 3125420934, 3466723911, 2118709701]);
  });

  test(
    'concurrent local and national campaigns retain independent snapshots',
    () async {
      final local = _Player(_first);
      final national = _Player(_war);
      final first = TerraSimulation(local, files, initialSeed: 12345678);
      final second = TerraSimulation(national, files, initialSeed: 4278190917);
      await Future.wait([first.run(), second.run()]);
      expect(first.multipleCityMode, isFalse);
      expect(second.multipleCityMode, isTrue);
      expect(first.locations, hasLength(56));
      expect(second.locations, hasLength(158));
      expect(first.revolutionaryArmies, isEmpty);
      expect(second.revolutionaryArmies, hasLength(12));
      // The reference save (0x52f04e73) allocated 184% of the map.
      // Only the national save fixture changes. Its frame and record still match.
      expect(
        second.revolutionaryArmies.fold<int>(
          0,
          (n, army) => n + army.mapcoverage,
        ),
        100,
      );
      local.check(0x657a51fb, 0xca28275c, 0x8675a253);
      national.check(0x3a353ad2, 0xb54a62b1, 0x3d4bbbeb);
      await expectLater(first.run(), throwsStateError);

      final resume = _Player('cwwwx');
      final next = TerraSimulation(
        resume,
        files,
        initialSeed: 321,
        restored: local.saved,
      );
      await next.run();
      expect([next.day, next.month, next.year], [4, 1, 2009]);
      resume.check(0x1960d487, 0x48206f99, 0x8675a253);
      // Starting another session must leave both snapshots untouched.
      local.check(0x657a51fb, 0xca28275c, 0x8675a253);
      national.check(0x3a353ad2, 0xb54a62b1, 0x3d4bbbeb);
    },
  );

  test('a rejected checkpoint stops the session at the failed write', () async {
    final host = _Player(_first, rejectSave: true);
    final session = TerraSimulation(host, files, initialSeed: 12345678);
    await expectLater(
      session.run(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'error',
          contains('Storage rejected'),
        ),
      ),
    );
    expect(host.commits, 1);
    expect(host.saved, isEmpty);
    expect(host.consumed, lessThan(_first.length));
    expect(host.tracks.last, isNull);
  });

  test(
    'a partial legacy file never opens a fresh campaign or writes back',
    () async {
      final broken = Uint8List(123);
      ByteData.sublistView(broken).setInt32(0, 40705, Endian.little);
      final host = _Player('');
      final session = TerraSimulation(host, files, restored: {_slot: broken});
      await expectLater(session.run(), throwsFormatException);
      expect(host.consumed, 0);
      expect(host.commits, 0);
      expect(host.saved, isEmpty);
    },
  );

  test(
    'nested weapon XML is a record and its children are distinct fields',
    () {
      final xml = XmlRecord()
        ..setDoc('<weapon><type>rifle</type><clip>6</clip></weapon>');
      expect(xml.findElem('weapon'), isTrue);
      expect(xml.getData(), isEmpty);
      expect(xml.intoElem(), isTrue);
      expect(xml.findElem('type'), isTrue);
      expect(xml.getData(), 'rifle');
      expect(xml.findElem('clip'), isTrue);
      expect(xml.getData(), '6');
    },
  );
}
