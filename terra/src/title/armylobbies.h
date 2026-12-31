// Static army/lobby associations are read once when civil war begins. Older
// Terra Vitae saves stored process-local addresses in place of these values.
#pragma once

inline int armyLobbyIndex(std::string name)
{
    std::replace(name.begin(), name.end(), '_', ' ');
    const auto end = name.find_last_not_of(" \n\r");
    if (end == std::string::npos) return -1;
    name.resize(end + 1);
    for (int i = 0; i < len(lobbies); ++i)
        if (name == lobbies[i]->LobbyName) return i;
    return -1;
}

inline bool validArmyLobby(const ArmyLobbyUse& use)
{
    return use.lobbyid >= 0 && use.lobbyid < len(lobbies) &&
           use.direction >= -1 && use.direction <= 1;
}

// Do not run initialize_revolutionary_armies during a load. It changes the RNG,
// assigns starting strength, generates sample creatures and modifies movies.
// Only a matching name and an exact count can repair an old association list.
inline bool recoverArmyLobbies(RevolutionaryArmy& army)
{
    std::fstream file;
    if (!LCSOpenFileCPP("Revolutionary_Armies.txt", std::ios::in, LCSIO_PRE_ART, file))
        return false;
    bool selected = false;
    std::vector<ArmyLobbyUse> recovered;
    std::string line;
    while (std::getline(file, line))
    {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        if (line.compare(0, 8, "NewArmy ") == 0 && line.size() > 11)
            selected = line.substr(11) == army.Name;
        if (!selected) continue;
        if (line.compare(0, 7, "EndArmy") == 0)
        {
            if (recovered.size() != army.Lobbies.size()) return false;
            army.Lobbies.swap(recovered);
            return true;
        }
        if (line.compare(0, 6, "Lobby ") != 0 || line.size() <= 8) continue;
        int direction = line[6] == '+' ? 1 : line[6] == '-' ? -1 : line[6] == '=' ? 0 : 2;
        ArmyLobbyUse use{armyLobbyIndex(line.substr(8)), direction};
        if (!validArmyLobby(use)) return false;
        recovered.push_back(use);
    }
    return false;
}
