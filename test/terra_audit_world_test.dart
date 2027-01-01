import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _WorldHost extends SimulationHost {
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async => 32;
  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
}

void main() {
  late TerraSimulation game;
  late Creature person;
  setUp(() {
    game = TerraSimulation(_WorldHost(), {}, initialSeed: 42);
    person = Creature(game)..align = ALIGN_LIBERAL;
  });

  test('legacy president identity is recovered only with a real record', () {
    final ids = game.uniqueCreatures;
    ids.ceoId = ids.storedCeo.id;
    ids.storedPres.type = CREATURE_POLITICIAN;
    ids.presID = ids.storedPres.id;
    final old = ids.showXml();
    expect(old, contains('<Pres_ID>${ids.ceoId}</Pres_ID>'));
    final restored = UniqueCreatures.fromXml(game, old);
    expect(restored.presID, ids.storedPres.id);
    expect(restored.ceoId, ids.ceoId);
    expect(restored.presState, UNIQUECREATURE_ALIVE);
    expect(restored.secretBase1Explored, 0);
    expect(restored.showXml(), old);
    final missing = UniqueCreatures.fromXml(
      game,
      '<uniquecreatures><CEO_ID>4</CEO_ID><Pres_ID>4</Pres_ID></uniquecreatures>',
    );
    expect(missing.presID, 4);
  });

  test(
    'distinct president state and explored supervillain bases survive a reload',
    () {
      final ids = game.uniqueCreatures;
      ids.ceoId = ids.storedCeo.id;
      ids.storedPres.type = CREATURE_POLITICIAN;
      ids.presID = ids.storedPres.id;
      ids.presState = UNIQUECREATURE_LIBERAL;
      ids.secretBase1Explored = ids.secretBase2Explored =
          ids.secretBase3Explored = 1;
      final restored = UniqueCreatures.fromXml(game, ids.showXml());
      expect(restored.presID, ids.presID);
      expect(restored.presState, UNIQUECREATURE_LIBERAL);
      expect(restored.ceoState, UNIQUECREATURE_ALIVE);
      expect(restored.canDefeatNEC(), 1);
    },
  );
  test('leap birthdays and old overflow dates trigger once at rollover', () {
    expect(game.campaignBirthday(DateTime.utc(2012, 2, 29), 2, 29), isTrue);
    expect(game.campaignBirthday(DateTime.utc(2012, 3, 1), 2, 29), isFalse);
    expect(game.campaignBirthday(DateTime.utc(2013, 2, 28), 2, 29), isFalse);
    expect(game.campaignBirthday(DateTime.utc(2013, 3, 1), 2, 29), isTrue);
    expect(game.campaignBirthday(DateTime.utc(2013, 1, 1), 12, 32), isTrue);
    expect(game.campaignBirthday(DateTime.utc(2013, 2, 1), 1, 32), isTrue);
  });

  test('a vacation keeps exactly the selected middle companion', () {
    final session = DatingSession()
      ..date.addAll([Creature(game), person, Creature(game)]);
    game.startVacation(session, 1);
    expect(session.date, [person]);
    expect(session.timeleft, 7);
  });

  test('a prison transfer follows the court city even with a distant base', () {
    game.multipleCityMode = true;
    game.locations.addAll([
      Location(game)
        ..city = 1
        ..type = SITE_GOVERNMENT_PRISON,
      Location(game)
        ..city = 2
        ..type = SITE_GOVERNMENT_COURTHOUSE,
      Location(game)
        ..city = 2
        ..type = SITE_GOVERNMENT_PRISON,
    ]);
    person.location = 1;
    person.base = 0;
    game.imprison(person);
    expect(person.location, 2);
    expect(person.base, 0);
  });

  test(
    'dispersal preserves all three custody locations and prior sentence',
    () {
      final site = Location(game);
      game.locations.add(site);
      person.sentence = 23;
      for (final type in [
        SITE_GOVERNMENT_POLICESTATION,
        SITE_GOVERNMENT_COURTHOUSE,
        SITE_GOVERNMENT_PRISON,
      ]) {
        site.type = type;
        person.hiding = -1;
        game.disperseMember(person);
        expect(person.location, 0);
        expect(person.hiding, 0);
        expect(person.sentence, 23);
      }
      person.flag |= CREATUREFLAG_SLEEPER;
      expect(game.inCustody(person), isFalse);
    },
  );

  test('an ordinary member disperses to the shelter of the correct city', () {
    game.multipleCityMode = true;
    game.locations.addAll([
      Location(game)
        ..city = 1
        ..type = SITE_RESIDENTIAL_SHELTER,
      Location(game)
        ..city = 2
        ..type = SITE_RESIDENTIAL_SHELTER,
    ]);
    person.location = 1;
    game.disperseMember(person);
    expect([person.location, person.base, person.hiding], [-1, 1, -1]);
  });

  test(
    'abolition commutes pending executions but exempts TV automatic sentences',
    () async {
      person.deathPenalty = 1;
      person.sentence = 3;
      game.laws[LAW_DEATHPENALTY] = 2;
      person.name.setText('Autoexecut');
      expect(game.shouldCommuteDeathSentence(person), isFalse);
      person.name.setText('Casey');
      expect(game.shouldCommuteDeathSentence(person), isTrue);
      await game.commuteDeathSentence(person);
      expect([person.deathPenalty, person.sentence], [0, -1]);
    },
  );

  test('the team needs a present car and a mobile driver', () {
    final team = Squad();
    team.squad[0] = person;
    person.prefCarid = 4;
    expect(game.canUseTravelCar(team, 4), isFalse);
    game.vehicles.add(Vehicle.fromXml(game, '<vehicle><id>4</id></vehicle>'));
    expect(game.canUseTravelCar(team, 4), isTrue);
    person.special[SPECIALWOUND_NECK] = 0;
    expect(game.canUseTravelCar(team, 4), isFalse);
  });

  test('a staffed press only credits available writers', () {
    game.locations.add(Location(game)..compoundWalls = COMPOUND_PRINTINGPRESS);
    person.activity.type = ACTIVITY_WRITE_GUARDIAN;
    expect(game.isGuardianWriter(person), isTrue);
    person.hiding = 1;
    expect(game.isGuardianWriter(person), isFalse);
    person.hiding = 0;
    person.alive = false;
    expect(game.isGuardianWriter(person), isFalse);
  });

  test(
    'newspaper wraps long words and avoids an intervening advertisement',
    () {
      final left = List.filled(25, 4);
      final right = List.filled(25, 7)..[1] = 3;
      game.displayNewsStory(
        FixedText.fromString('ABCDEFGHIJKL'),
        left,
        right,
        0,
      );
      String row(int y) => String.fromCharCodes([
        for (int x = 4; x < 8; x++) game.screen.cells[(80 * y + x) * 3],
      ]);
      expect(
        [row(0), row(1), row(2), row(3)],
        ['ABCD', '    ', 'EFGH', 'IJKL'],
      );
    },
  );

  test(
    'equally ranked news keeps input order, including TV battle reports',
    () {
      final first = NewsStory()..type = NEWSSTORY_CIVILWAR_BATTLE;
      final second = NewsStory()..type = NEWSSTORY_MAJOREVENT;
      game.newsStories.addAll([first, second]);
      game.assignPageNumbersToNewspaperStories();
      expect(game.newsStories, [first, second]);
      expect([first.page, second.page], [1, 2]);
    },
  );

  test('CCS cannot target a world with no unclaimed sites', () {
    game.locations.add(Location(game)..renting = RENTING_CCS);
    expect(game.ccsStrikesStory(), isNull);
    game.locations.add(Location(game)..renting = RENTING_NOCONTROL);
    expect(game.ccsStrikesStory()!.loc, 1);
  });
}
