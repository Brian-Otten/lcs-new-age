import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature first, second;
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    first = Creature();
    second = Creature();
  });

  test('merging the same incident reads its participants once', () {
    var reads = 0;
    Iterable<Creature> participants() sync* {
      reads++;
      yield first;
      yield second;
    }

    addPotentialCrime([first], Crime.assault, reasonKey: 'target');
    addPotentialCrime(participants(), Crime.assault, reasonKey: 'target');
    addPotentialCrime([second], Crime.assault, reasonKey: 'target');
    addPotentialCrime([first], Crime.assault, reasonKey: 'other target');
    addPotentialCrime([second], Crime.theft, reasonKey: 'target');
    commitPotentialCrimes();
    expect(first.wantedForCrimes[Crime.assault], 2);
    expect(second.wantedForCrimes[Crime.assault], 1);
    expect(second.wantedForCrimes[Crime.theft], 1);
    expect(gameState.potentialCrimes, isEmpty);
    expect(reads, 1);
  });

  test('ordinary incidents do not add a terrorism charge', () {
    addPotentialCrime([first], Crime.kidnapping);
    addPotentialCrime([first], Crime.kidnapping);
    for (var i = 0; i < 3; i++) {
      addPotentialCrime([first], Crime.assault);
    }
    commitPotentialCrimes();
    expect(first.wantedForCrimes[Crime.kidnapping], 2);
    expect(first.wantedForCrimes[Crime.terrorism], 0);
  });

  test('only newly involved participants move an incident to the end', () {
    addPotentialCrime([first], Crime.arson, reasonKey: 'fire');
    addPotentialCrime([first], Crime.theft);
    addPotentialCrime([first], Crime.arson, reasonKey: 'fire');
    expect(gameState.potentialCrimes.first.crime, Crime.arson);
    addPotentialCrime([second], Crime.arson, reasonKey: 'fire');
    expect(gameState.potentialCrimes.first.crime, Crime.theft);
    expect(gameState.potentialCrimes.last.perpetrators, [first, second]);
  });

  test('a violent site adds one terrorism charge per participant', () {
    for (var i = 0; i < 3; i++) {
      addPotentialCrime([first], Crime.kidnapping);
    }
    addPotentialCrime([second], Crime.theft);
    commitPotentialCrimes();
    expect(first.wantedForCrimes[Crime.terrorism], 1);
    expect(second.wantedForCrimes[Crime.terrorism], 1);
  });

  test('an explicit terrorism incident prevents the automatic charge', () {
    for (var i = 0; i < 3; i++) {
      addPotentialCrime([first], Crime.kidnapping);
    }
    addPotentialCrime([first], Crime.terrorism);
    commitPotentialCrimes();
    expect(first.wantedForCrimes[Crime.terrorism], 1);
  });
}
