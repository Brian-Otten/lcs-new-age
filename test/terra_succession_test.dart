import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/terra/simulation.dart';

class _Host extends SimulationHost {
  @override
  void frame(Uint8List cells, int cursor) {}
  @override
  Future<int> readKey() async => 32;
  @override
  Future<void> persist(Map<String, Uint8List> snapshot) async {}
}

void main() {
  test(
    'two successive leaders replace Vivian and keep their identities',
    () async {
      final game = TerraSimulation(_Host(), {}, initialSeed: 42)
        ..vivianPinesSpawned = 1
        ..terraVitaeJuice = 50;
      final ids = game.uniqueCreatures;
      ids.ceoId = ids.storedCeo.id;
      ids.presID = ids.storedPres.id;
      ids.storedTvLeader.name.setText('Vivian Pines');
      ids.tvLeaderID = ids.storedTvLeader.id;
      ids.tvLeaderState = UNIQUECREATURE_DEAD;
      Creature agent(int juice, String name) {
        final person = Creature(game)
          ..type = CREATURE_TERRAVITAE_AGENT
          ..typeIdname = 'CREATURE_TERRAVITAE_AGENT'
          ..alive = true
          ..align = ALIGN_LIBERAL
          ..juice = juice;
        person.name.setText(name);
        game.pool.add(person);
        return person;
      }

      final first = agent(200, 'First');
      final second = agent(110, 'Second');
      await game.endCheck(-2);
      expect(ids.tvLeaderID, first.id);
      expect(ids.tvLeader().name.toString(), 'First');
      expect(first.typeIdname, 'CREATURE_TERRAVITAE_LEADER');
      await first.die();
      expect(ids.tvLeaderState, UNIQUECREATURE_DEAD);
      await game.endCheck(-2);
      expect(ids.tvLeaderID, second.id);
      expect(ids.tvLeader().name.toString(), 'Second');
      expect(ids.tvLeaderState, UNIQUECREATURE_LIBERAL);
      final restored = UniqueCreatures.fromXml(game, ids.showXml());
      expect(restored.tvLeader().id, second.id);
      expect(restored.tvLeader().name.toString(), 'Second');
    },
  );
}
