// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension StartArmyLobbiesRules on TerraSimulation {
  int armyLobbyIndex(String name) {
    name = name.replaceAll('_', ' ').replaceFirst(RegExp(r'[ \r\n]+$'), '');
    if (name.isEmpty) {
      return -1;
    }

    for (int i = 0; i < lobbies.length; ++i) {
      if (name == lobbies[i].lobbyName.toString()) {
        return i;
      }
    }
    return -1;
  }

  bool validArmyLobby(ArmyLobbyUse use) {
    return use.lobbyid >= 0 &&
        use.lobbyid < lobbies.length &&
        use.direction >= -1 &&
        use.direction <= 1;
  }

  // Do not run initialize_revolutionary_armies during a load. It changes the RNG,
  // assigns starting strength, generates sample creatures and modifies movies.
  // Only a matching name and an exact count can repair an old association list.
  bool recoverArmyLobbies(RevolutionaryArmy army) {
    const path = 'art/Revolutionary_Armies.txt';
    if (!content.containsKey(path)) {
      return false;
    }
    bool selected = false;
    final recovered = <ArmyLobbyUse>[];
    for (final line in const LineSplitter().convert(readText(path))) {
      if (textSlice(line, 0, 8).compareTo("NewArmy ") == 0 &&
          line.length > 11) {
        selected = line.substring(11) == army.name.toString();
      }
      if (!selected) {
        continue;
      }
      if (textSlice(line, 0, 7).compareTo("EndArmy") == 0) {
        if (recovered.length != army.lobbies.length) {
          return false;
        }
        army.lobbies = recovered;
        return true;
      }
      if (textSlice(line, 0, 6).compareTo("Lobby ") != 0 || line.length <= 8) {
        continue;
      }
      final direction = line.codeUnitAt(6) == Key.plus
          ? 1
          : line.codeUnitAt(6) == Key.minus
          ? -1
          : line.codeUnitAt(6) == 61
          ? 0
          : 2;
      final use = ArmyLobbyUse(armyLobbyIndex(line.substring(8)), direction);
      if (!validArmyLobby(use)) {
        return false;
      }
      recovered.add(use);
    }
    return false;
  }
}
