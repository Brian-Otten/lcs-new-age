// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension CommonLookupRules on TerraSimulation {
  int getSquad(int id) {
    for (int i = 0; i < squads.length; i++) {
      if (squads[i].id == id) {
        return i;
      }
    }
    return -1;
  }

  Squad? squadById(int id) {
    final index = id == -1 ? -1 : getSquad(id);
    return index < 0 ? null : squads[index];
  }

  int idGetcar(int id) {
    for (int i = 0; i < vehicles.length; i++) {
      if (vehicles[i].id() == id) {
        return i;
      }
    }
    return -1;
  }

  int getPoolCreature(int id) {
    for (int i = 0; i < pool.length; i++) {
      if (pool[i].id == id) {
        return i;
      }
    }
    return -1;
  }

  int vehicleTypeIndexById(int id) {
    for (int i = 0; i < vehicleTypes.length; i++) {
      if (vehicleTypes[i].id() == id) {
        return i;
      }
    }
    return -1;
  }

  int vehicleTypeIndex(String idname) {
    for (int i = 0; i < vehicleTypes.length; i++) {
      if (vehicleTypes[i].idname() == idname) {
        return i;
      }
    }
    return -1;
  }

  int clipTypeIndexById(int id) {
    for (int i = 0; i < clipTypes.length; i++) {
      if (clipTypes[i].getId() == id) {
        return i;
      }
    }
    return -1;
  }

  int clipTypeIndex(String idname) {
    for (int i = 0; i < clipTypes.length; i++) {
      if (clipTypes[i].getIdname() == idname) {
        return i;
      }
    }
    return -1;
  }

  int weaponTypeIndexById(int id) {
    for (int i = 0; i < weaponTypes.length; i++) {
      if (weaponTypes[i].getId() == id) {
        return i;
      }
    }
    return -1;
  }

  int weaponTypeIndex(String idname) {
    for (int i = 0; i < weaponTypes.length; i++) {
      if (weaponTypes[i].getIdname() == idname) {
        return i;
      }
    }
    return -1;
  }

  int armorTypeIndexById(int id) {
    for (int i = 0; i < armorTypes.length; i++) {
      if (armorTypes[i].getId() == id) {
        return i;
      }
    }
    return -1;
  }

  int armorTypeIndex(String idname) {
    for (int i = 0; i < armorTypes.length; i++) {
      if (armorTypes[i].getIdname() == idname) {
        return i;
      }
    }
    return -1;
  }

  int lootTypeIndexById(int id) {
    for (int i = 0; i < lootTypes.length; i++) {
      if (lootTypes[i].getId() == id) {
        return i;
      }
    }
    return -1;
  }

  int lootTypeIndex(String idname) {
    for (int i = 0; i < lootTypes.length; i++) {
      if (lootTypes[i].getIdname() == idname) {
        return i;
      }
    }
    return -1;
  }

  CreatureType? lookupCreatureTypeById(int crtype) {
    for (int i = 0; i < creatureTypes.length; i++) {
      if (crtype == creatureTypes[i].getType()) {
        return creatureTypes[i];
      }
    }
    return null;
  }

  CreatureType? lookupCreatureType(String crtype) {
    for (int i = 0; i < creatureTypes.length; i++) {
      if (crtype == creatureTypes[i].getIdname()) {
        return creatureTypes[i];
      }
    }
    return null;
  }
}
