// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

extension DailyStoresRules on TerraSimulation {
  Future<void> hospital(int loc) async {
    music.play(MUSIC_SHOPPING);
    locateSquad(activeSquad, loc);
    final partysize = squadSize(activeSquad);
    while (true) {
      erase();
      locationHeader();
      printParty();
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(10, 1);
      addText("F - Go in and fix up Conservative wounds");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(12, 1);
      addText("Enter - Leave");
      if (partysize > 0 && (partyStatus == -1 || partysize > 1)) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(13, 1);
      addText("# - Check the status of a squad Liberal");
      if (partyStatus != -1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(14, 1);
      addText("0 - Show the squad's Liberal status");
      final c = await getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      if (c == Key.num0) {
        partyStatus = -1;
      }
      if (c >= Key.num1 && c <= Key.num6 && activeSquad != null) {
        if (activeSquad!.squad[c - Key.num1] != null) {
          if (partyStatus == c - Key.num1) {
            await fullStatus(partyStatus);
          } else {
            partyStatus = (c - Key.num1).toSigned(16);
          }
        }
      }
      if (c == Key.f) {
        for (int p = 5; p >= 0; p--) {
          if (activeSquad!.squad[p] == null) {
            continue;
          }
          await hospitalize(loc, activeSquad!.squad[p]!);
        }
        break;
      }
    }
  }

  Future<void> armsDealer(int loc) async {
    music.play(MUSIC_SHOPPING);
    locateSquad(activeSquad, loc);
    final armsDealer = Shop(this, readText("art/armsdealer.xml"));
    await armsDealer.enter(activeSquad!);
  }

  Future<void> pawnShop(int loc) async {
    music.play(MUSIC_SHOPPING);
    locateSquad(activeSquad, loc);
    final pawnShop = Shop(this, readText("art/pawnshop.xml"));
    await pawnShop.enter(activeSquad!);
  }

  Future<void> dealership(int loc) async {
    music.play(MUSIC_SHOPPING);
    final buyer = Value<int>(0);
    locateSquad(activeSquad, loc);
    final partysize = squadSize(activeSquad);
    while (true) {
      erase();
      locationHeader();
      printParty();
      Creature? sleepercarsalesman;
      for (int p = 0; p < pool.length; p++) {
        if (pool[p].alive &&
            pool[p].flag & CREATUREFLAG_SLEEPER != 0 &&
            pool[p].type == CREATURE_CARSALESMAN &&
            locations[pool[p].location].city == locations[loc].city) {
          sleepercarsalesman = pool[p];
        }
      }
      Vehicle? carToSell;
      int price = 0;
      for (int v = vehicles.length - 1; v >= 0; v--) {
        if (vehicles[v].id() == activeSquad!.squad[buyer.value]!.carId) {
          carToSell = vehicles[v];
        }
      }
      if (carToSell == null) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(10, 1);
      addText("G - Get a Liberal car");
      move(11, 1);
      if (carToSell != null) {
        price = (0.80000000000000004 * carToSell.price().toDouble()).truncate();
        if (carToSell.getHeat() != 0) {
          price ~/= 10;
        }
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        addText("S - Sell the ${carToSell.fullname(false)} (\$$price)");
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        addText("S - Sell a car");
      }
      if (partysize >= 2) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(16, 1);
      addText("B - Choose a buyer");
      setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      move(16, 40);
      addText("Enter - Leave");
      if (partyStatus != -1) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(15, 1);
      addText("0 - Show the squad's Liberal status");
      if (partysize > 0 && (partyStatus == -1 || partysize > 1)) {
        setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      move(15, 40);
      addText("# - Check the status of a squad Liberal");
      final c = await getKey();
      // Leave
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      // Sell the car
      if (c == Key.s && carToSell != null) {
        ledger.addFunds(price, INCOME_CARS);
        for (int v = vehicles.length - 1; v >= 0; v--) {
          if (vehicles[v] == carToSell) {
            removeEntry(vehicles, v);
            break;
          }
        }
      }
      // Get a car
      if (c == Key.g && carToSell == null) {
        int carchoice = 0;
        final availablevehicle = <int>[];
        final vehicleoption = <String>[];
        for (int i = 0; i < vehicleTypes.length; i++) {
          if (vehicleTypes[i].availableatshop()) {
            availablevehicle.add(i);
            vehicleoption.add(
              "${vehicleTypes[i].longname()} (\$${sleepercarsalesman != null ? vehicleTypes[i].sleeperprice() : vehicleTypes[i].price()})",
            );
          }
        }
        while (true) {
          carchoice = await choicePrompt(
            "Choose a vehicle",
            "",
            vehicleoption,
            "Vehicle",
            true,
            "We don't need a Conservative car",
          );
          if (carchoice != -1 &&
              (sleepercarsalesman != null
                      ? vehicleTypes[availablevehicle[carchoice]].sleeperprice()
                      : vehicleTypes[availablevehicle[carchoice]].price()) >
                  ledger.getFunds()) {
            setColor(COLOR_RED, COLOR_BLACK, false, false);
            move(1, 1);
            addText("You don't have enough money!");
            await getKey();
          } else {
            break;
          }
        }
        if (carchoice == -1) {
          continue;
        }
        // Picked a car, pick color
        int colorchoice = 0;
        colorchoice = await choicePrompt(
          "Choose a color",
          "",
          vehicleTypes[availablevehicle[carchoice]].color(),
          "Color",
          true,
          "These colors are Conservative",
        );
        if (colorchoice == -1) {
          continue;
        }
        final v = Vehicle.custom(
          this,
          vehicleTypes[availablevehicle[carchoice]],
          vehicleTypes[availablevehicle[carchoice]].color()[colorchoice],
          year,
        );
        activeSquad!.squad[buyer.value]!.prefCarid = v.id();
        vehicles.add(v);
        ledger.subtractFunds(
          sleepercarsalesman != null ? v.sleeperprice() : v.price(),
          EXPENSE_CARS,
        );
      }
      if (c == Key.b) {
        await chooseBuyer(buyer);
      }
      if (c == Key.num0) {
        partyStatus = -1;
      }
      if (c >= Key.num1 && c <= Key.num6 && activeSquad != null) {
        if (activeSquad!.squad[c - Key.num1] != null) {
          if (partyStatus == c - Key.num1) {
            await fullStatus(partyStatus);
          } else {
            partyStatus = (c - Key.num1).toSigned(16);
          }
        }
      }
    }
  }

  Future<void> deptStore(int loc) async {
    music.play(MUSIC_SHOPPING);
    locateSquad(activeSquad, loc);
    final deptStore = Shop(this, readText("art/deptstore.xml"));
    await deptStore.enter(activeSquad!);
  }

  Future<void> halloweenStore(int loc) async {
    music.play(MUSIC_SHOPPING);
    locateSquad(activeSquad, loc);
    final oubliette = Shop(this, readText("art/oubliette.xml"));
    await oubliette.enter(activeSquad!);
  }

  Future<void> chooseBuyer(Value<int> buyer) async {
    partyStatus = -1;
    final partysize = squadSize(activeSquad);
    if (partysize <= 1) {
      return;
    }
    while (true) {
      printParty();
      move(8, 20);
      setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      addText("Choose a Liberal squad member to SPEND.");
      final c = await getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return;
      }
      if (c >= Key.num1 && c <= partysize + Key.num1 - 1) {
        buyer.value = (c - Key.num1).toSigned(16);
        return;
      }
    }
  }
}
