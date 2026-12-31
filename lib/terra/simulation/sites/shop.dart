// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

abstract class ShopOption {
  ShopOption(this.game) {
    storedDescription = "UNDEFINED";
  }

  final TerraSimulation game;
  String storedDescription = '';
  int storedLetter = 0;
  bool storedLetterDefined = false;

  // Returns if the option should be displayed.
  bool display() {
    return true;
  }

  // Returns if the option can be chosen.
  bool isAvailable() {
    return true;
  }

  String getDescriptionHalfscreen() {
    return storedDescription;
  }

  String getDescriptionFullscreen() {
    return storedDescription;
  }

  int showletter() {
    if (storedLetter == 33) {
      return storedLetter;
    } else {
      return (storedLetter - 32).toSigned(8);
    }
  }

  Future<void> choose(Squad customers, Value<int> buyer);
}

class Shop extends ShopOption {
  Shop(super.game, String xmlstring) {
    storedOnlySellLegal = true;
    init(xmlstring);
  }

  Shop.withOptions(
    super.game,
    String xmlstring,
    bool fullscreen,
    bool onlySellLegal,
    bool increasePricesWithIllegality,
  ) {
    storedOnlySellLegal = onlySellLegal;
    storedIncreasePricesWithIllegality = increasePricesWithIllegality;
    storedFullscreen = fullscreen;
    init(xmlstring);
  }

  bool storedAllowSelling = false;
  bool storedOnlySellLegal = false;
  bool storedIncreasePricesWithIllegality = false;
  List<ShopOption> storedOptions = <ShopOption>[];
  bool storedFullscreen = false;
  String storedExit = '';
  bool storedSellMasks = false;

  void init(String xmlstring) {
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "only_sell_legal_items") {
        final b = game.parseBool(xml.getData());
        if (b == 1 || b == 0) {
          storedOnlySellLegal = b != 0;
        }
      } else if (tag == "fullscreen") {
        final b = game.parseBool(xml.getData());
        if (b == 1 || b == 0) {
          storedFullscreen = b != 0;
        }
      } else if (tag == "allow_selling") {
        final b = game.parseBool(xml.getData());
        if (b == 1 || b == 0) {
          storedAllowSelling = b != 0;
        }
      } else if (tag == "increase_prices_with_illegality") {
        final b = game.parseBool(xml.getData());
        if (b == 1 || b == 0) {
          storedIncreasePricesWithIllegality = b != 0;
        }
      } else if (tag == "department") {
        storedOptions.add(
          Shop.withOptions(
            game,
            xml.getSubDoc(),
            storedFullscreen,
            storedOnlySellLegal,
            storedIncreasePricesWithIllegality,
          ),
        );
      } else if (tag == "entry") {
        storedDescription = xml.getData();
      } else if (tag == "exit") {
        storedExit = xml.getData();
      } else if (tag == "sell_masks") {
        final b = game.parseBool(xml.getData());
        if (b == 1 || b == 0) {
          storedSellMasks = b != 0;
        }
      } else if (tag == "letter") {
        storedLetter = xml.getData().codeUnitAt(0);
        if (97 <= storedLetter && storedLetter <= 122) {
          storedLetterDefined = true;
        } else if (65 <= storedLetter && storedLetter <= 90) {
          storedLetter += 32;
          storedLetterDefined = true;
        } else if (storedLetter == 33) {
          storedLetterDefined = true;
        }
      } else if (tag == "item") {
        storedOptions.add(
          ShopItem(
            game,
            xml.getSubDoc(),
            storedOnlySellLegal,
            storedIncreasePricesWithIllegality,
          ),
        );
      }
    }
  }

  Future<void> enter(Squad customers) async {
    game.music.play(MUSIC_SHOPPING);
    final buyer = Value<int>(0);
    await choose(customers, buyer);
  }

  @override
  Future<void> choose(Squad customers, Value<int> buyer) async {
    if (storedFullscreen) {
      await browseFullscreen(customers, buyer);
    } else {
      await browseHalfscreen(customers, buyer);
    }
  }

  Future<void> browseHalfscreen(Squad customers, Value<int> buyer) async {
    const page = 0;
    final partysize = game.squadSize(customers);
    final availableOptions = storedOptions.toList();
    availableOptions.removeWhere((option) => !option.display());
    while (true) {
      game.erase();
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.locationHeader();
      game.printParty();
      game.move(8, 45);
      game.addText("Buyer: ");
      game.addText(customers.squad[buyer.value]!.name);
      // Write wares and prices
      int y = 10;
      int x = 1;
      int takenLetters = 0;
      for (
        int p = page * 19;
        p < availableOptions.length && p < page * 19 + 20;
        p++
      ) {
        if (availableOptions[p].isAvailable()) {
          game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        if (x == 1) {
          game.move(y, 1);
        } else {
          game.move(y, 40);
        }
        if (availableOptions[p].storedLetterDefined) {
          game.addChar(availableOptions[p].showletter());
        } else {
          // Find an available letter to use for this ware.
          bool done = false;
          while (takenLetters < 27 && !done) {
            done = true;
            if (Key.a + takenLetters == Key.b ||
                Key.a + takenLetters == Key.e ||
                Key.a + takenLetters == Key.s && storedAllowSelling ||
                Key.a + takenLetters == Key.m && storedSellMasks) {
              takenLetters++;
              done = false;
              continue;
            }
            for (int i = 0; i < availableOptions.length; i++) {
              if (availableOptions[i].storedLetterDefined &&
                  Key.a + takenLetters == availableOptions[i].storedLetter) {
                takenLetters++;
                done = false;
                break;
              }
            }
          }
          availableOptions[p].storedLetter = (Key.a + takenLetters).toSigned(8);
          game.addChar((upperA + takenLetters++).toSigned(8));
        }
        game.addText(" - ");
        game.addText(availableOptions[p].getDescriptionHalfscreen());
        if (x == 1) {
          x = 2;
        } else {
          y++;
          x = 1;
        }
      }
      if (storedSellMasks) {
        game.move(y, 1 + (x - 1) * 39);
        if (game.ledger.getFunds() >= 15) {
          game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        game.addText("M - Buy a Mask                (\$15)");
      }
      if (x == 2) {
        y++;
      }
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(y++, 1);
      game.addText("E - Look over Equipment");
      if (storedAllowSelling) {
        game.move(y++, 1);
        if (game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
          game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        game.addText("S - Sell something");
      }
      if (game.partyStatus != -1) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(++y, 1);
      game.addText("0 - Show the squad's Liberal status");
      if (partysize > 0 && (game.partyStatus == -1 || partysize > 1)) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(y++, 40);
      game.addText("# - Check the status of a squad Liberal");
      if (partysize >= 2) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(y, 1);
      game.addText("B - Choose a buyer");
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(y, 40);
      game.addText("Enter - ");
      game.addText(storedExit);
      final c = await game.getKey();
      for (int i = 0; i < availableOptions.length; i++) {
        if (c == availableOptions[i].storedLetter) {
          await availableOptions[i].choose(customers, buyer);
          break;
        }
      }
      if (c == Key.e && customers.squad[0]!.base != -1) {
        await game.equip(game.locations[customers.squad[0]!.base].loot, -1);
      } else if (c == Key.s &&
          storedAllowSelling &&
          game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        await sellLoot(customers);
      } else if (c == Key.m &&
          storedSellMasks &&
          game.ledger.getFunds() >= 15) {
        await maskselect(customers.squad[buyer.value]!);
      } else if (c == Key.b) {
        await chooseBuyer(customers, buyer);
      } else if (c == Key.num0) {
        game.partyStatus = -1;
      } else if (c >= Key.num1 && c <= Key.num6) {
        if (customers.squad[c - Key.num1] != null) {
          if (game.partyStatus == c - Key.num1) {
            await game.fullStatus(game.partyStatus);
          } else {
            game.partyStatus = (c - Key.num1).toSigned(16);
          }
        }
      } else if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> browseFullscreen(Squad customers, Value<int> buyer) async {
    int page = 0;
    final availableOptions = storedOptions.toList();
    availableOptions.removeWhere((option) => !option.display());
    while (true) {
      game.erase();
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(0, 0);
      game.addText("What will ");
      game.addText(customers.squad[buyer.value]!.name);
      game.addText(" buy?");
      game.move(1, 0);
      game.addText(
        "\u00c4\u00c4\u00c4\u00c4PRODUCT NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4PRICE\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      // Write wares and prices
      for (
        int p = page * 19, y = 2;
        p < availableOptions.length && p < page * 19 + 19;
        p++, y++
      ) {
        if (availableOptions[p].isAvailable()) {
          game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        } else {
          game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
        }
        game.move(y, 0);
        game.addChar((upperA + y - 2).toSigned(8));
        game.addText(" - ");
        game.addText(availableOptions[p].getDescriptionFullscreen());
      }
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(22, 0);
      game.addText("Press a Letter to select an option");
      game.move(23, 0);
      game.addPageStr();
      game.move(24, 0);
      game.addText("Enter - ${customers.squad[buyer.value]!.name} $storedExit");
      final c = await game.getKey();
      // PAGE UP
      if ((c == game.pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == game.pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < availableOptions.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < availableOptions.length && availableOptions[p].isAvailable()) {
          await availableOptions[p].choose(customers, buyer);
        }
        break;
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
  }

  Future<void> sellLoot(Squad customers) async {
    final partysize = game.squadSize(customers);
    while (true) {
      game.erase();
      game.locationHeader();
      game.printParty();
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(10, 1);
      game.addText("E - Look over Equipment");
      if (game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(10, 40);
      game.addText("F - Pawn Selectively");
      if (game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(11, 1);
      game.addText("W - Pawn all Weapons");
      if (game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(11, 40);
      game.addText("A - Pawn all Ammunition");
      if (game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(12, 1);
      game.addText("C - Pawn all Clothes");
      if (game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(12, 40);
      game.addText("L - Pawn all Loot");
      if (game.partyStatus != -1) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(15, 1);
      game.addText("0 - Show the squad's Liberal status");
      if (partysize != 0 && (game.partyStatus == -1 || partysize > 1)) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      } else {
        game.setColor(COLOR_BLACK, COLOR_BLACK, true, false);
      }
      game.move(15, 40);
      game.addText("# - Check the status of a squad Liberal");
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(16, 40);
      game.addText("Enter - Done pawning");
      int c = await game.getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      if (c == Key.e && customers.squad[0]!.base != -1) {
        await game.equip(game.locations[customers.squad[0]!.base].loot, -1);
      }
      if (c == Key.w || c == Key.a || c == Key.c) {
        game.move(18, 1);
        game.setColor(COLOR_WHITE, COLOR_BLACK, true, false);
        switch (c) {
          case Key.w:
            game.addText(
              "Really sell all weapons? (Y)es to confirm.           ",
            );
          case Key.a:
            game.addText(
              "Really sell all ammo? (Y)es to confirm.              ",
            );
          case Key.c:
            game.addText(
              "Really sell all clothes? (Y)es to confirm.           ",
            );
        }
        if (await game.getKey() != Key.y) {
          c = 0;
        }
      }
      if ((c == Key.w ||
              c == Key.c ||
              c == Key.l ||
              c == Key.a ||
              c == Key.f) &&
          game.locations[customers.squad[0]!.base].loot.isNotEmpty) {
        int fenceamount = 0;
        if (c == Key.f) {
          fenceamount = await fenceselect(customers);
        } else {
          for (
            int l = game.locations[customers.squad[0]!.base].loot.length - 1;
            l >= 0;
            l--
          ) {
            if (c == Key.w &&
                game.locations[customers.squad[0]!.base].loot[l].isWeapon() &&
                game.locations[customers.squad[0]!.base].loot[l]
                    .isGoodForSale()) {
              fenceamount +=
                  game.locations[customers.squad[0]!.base].loot[l]
                      .getFencevalue() *
                  game.locations[customers.squad[0]!.base].loot[l].getNumber();
              removeEntry(game.locations[customers.squad[0]!.base].loot, l);
            } else if (c == Key.c &&
                game.locations[customers.squad[0]!.base].loot[l].isArmor() &&
                game.locations[customers.squad[0]!.base].loot[l]
                    .isGoodForSale()) {
              fenceamount +=
                  game.locations[customers.squad[0]!.base].loot[l]
                      .getFencevalue() *
                  game.locations[customers.squad[0]!.base].loot[l].getNumber();
              removeEntry(game.locations[customers.squad[0]!.base].loot, l);
            } else if (c == Key.a &&
                game.locations[customers.squad[0]!.base].loot[l].isClip() &&
                game.locations[customers.squad[0]!.base].loot[l]
                    .isGoodForSale()) {
              fenceamount +=
                  game.locations[customers.squad[0]!.base].loot[l]
                      .getFencevalue() *
                  game.locations[customers.squad[0]!.base].loot[l].getNumber();
              removeEntry(game.locations[customers.squad[0]!.base].loot, l);
            } else if (c == Key.l &&
                game.locations[customers.squad[0]!.base].loot[l].isLoot() &&
                game.locations[customers.squad[0]!.base].loot[l]
                    .isGoodForSale()) {
              final Loot? a =
                  game.locations[customers.squad[0]!.base].loot[l] as Loot?;
              if (!a!.noQuickFencing()) {
                fenceamount +=
                    game.locations[customers.squad[0]!.base].loot[l]
                        .getFencevalue() *
                    game.locations[customers.squad[0]!.base].loot[l]
                        .getNumber();
                removeEntry(game.locations[customers.squad[0]!.base].loot, l);
              }
            }
          }
        }
        if (fenceamount != 0) {
          game.setColor(COLOR_WHITE, COLOR_BLACK, true, false);
          game.move(8, 1);
          game.addText("You add \$");
          game.addText(fenceamount);
          game.addText(" to Liberal Funds.");
          await game.getKey();
          game.ledger.addFunds(fenceamount, INCOME_PAWN);
        }
      }
    }
  }

  Future<int> fenceselect(Squad customers) async {
    int ret = 0;
    int page = 0;
    game.consolidateLoot(game.locations[customers.squad[0]!.base].loot);
    final selected = List<int>.filled(
      game.locations[customers.squad[0]!.base].loot.length,
      0,
      growable: true,
    );
    while (true) {
      game.erase();
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(0, 0);
      game.addText("What will you sell?");
      if (ret != 0) {
        game.move(0, 30);
        game.addText("Estimated Liberal Amount: \$");
        game.addText(ret);
      }
      game.printParty();
      int x = 1;
      int y = 10;
      String outstr = '';
      String itemstr = '';
      for (
        int l = page * 18;
        l < game.locations[customers.squad[0]!.base].loot.length &&
            l < page * 18 + 18;
        l++
      ) {
        if (selected[l] != 0) {
          game.setColor(COLOR_GREEN, COLOR_BLACK, true, false);
        } else {
          game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        }
        itemstr = game.locations[customers.squad[0]!.base].loot[l].equipTitle();
        if (game.locations[customers.squad[0]!.base].loot[l].getNumber() > 1) {
          if (selected[l] != 0) {
            itemstr += " ${selected[l]}/";
          } else {
            itemstr += " x";
          }
          itemstr += game.locations[customers.squad[0]!.base].loot[l]
              .getNumber()
              .toString();
        }
        outstr = (l - page * 18 + upperA).toSigned(8).toString();
        outstr += " - $itemstr";
        game.move(y, x);
        game.addText(outstr);
        x += 26;
        if (x > 53) {
          x = 1;
          y++;
        }
      }
      // PAGE UP
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      if (page > 0) {
        game.move(17, 1);
        game.addPrevPageStr();
      }
      // PAGE DOWN
      if ((page + 1) * 18 <
          game.locations[customers.squad[0]!.base].loot.length) {
        game.move(17, 53);
        game.addNextPageStr();
      }
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(23, 1);
      game.addText("Press a letter to select an item to sell.");
      game.move(24, 1);
      game.addText("Enter - Done");
      final c = await game.getKey();
      if (c >= Key.a && c <= Key.r) {
        final slot = c - Key.a + page * 18;
        if (slot >= 0 &&
            slot < game.locations[customers.squad[0]!.base].loot.length) {
          if (selected[slot] != 0) {
            ret -=
                game.locations[customers.squad[0]!.base].loot[slot]
                    .getFencevalue() *
                selected[slot];
            selected[slot] = 0;
          } else {
            if (!game.locations[customers.squad[0]!.base].loot[slot]
                .isGoodForSale()) {
              game.printParty();
              game.move(8, 15);
              game.setColor(COLOR_WHITE, COLOR_BLACK, true, false);
              game.addText(" You can't sell damaged goods.");
              await game.getKey();
            } else {
              if (game.locations[customers.squad[0]!.base].loot[slot]
                      .getNumber() >
                  1) {
                selected[slot] = await game.promptAmount(
                  0,
                  game.locations[customers.squad[0]!.base].loot[slot]
                      .getNumber(),
                );
              } else {
                selected[slot] = 1;
              }
              ret +=
                  game.locations[customers.squad[0]!.base].loot[slot]
                      .getFencevalue() *
                  selected[slot];
            }
          }
        }
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
      // PAGE UP
      if ((c == game.pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == game.pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 18 <
              game.locations[customers.squad[0]!.base].loot.length) {
        page++;
      }
    }
    for (
      int l = game.locations[customers.squad[0]!.base].loot.length - 1;
      l >= 0;
      l--
    ) {
      if (selected[l] != 0) {
        game.locations[customers.squad[0]!.base].loot[l].decreaseNumber(
          selected[l],
        );
        if (game.locations[customers.squad[0]!.base].loot[l].empty()) {
          removeEntry(game.locations[customers.squad[0]!.base].loot, l);
        }
      }
    }
    return ret;
  }

  Future<void> chooseBuyer(Squad customers, Value<int> buyer) async {
    game.partyStatus = -1;
    final partysize = game.squadSize(customers);
    if (partysize <= 1) {
      return;
    }
    while (true) {
      game.printParty();
      game.move(8, 20);
      game.setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      game.addText("Choose a Liberal squad member to SPEND.");
      final c = await game.getKey();
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        return;
      }
      if (c >= Key.num1 && c <= partysize + Key.num1 - 1) {
        buyer.value = c - Key.num1;
        return;
      }
    }
  }

  Future<void> maskselect(Creature buyer) async {
    int maskindex = -1;
    final masktype = <int>[];
    for (int a = 0; a < game.armorTypes.length; a++) {
      if (game.armorTypes[a].isMask() && !game.armorTypes[a].isSurpriseMask()) {
        masktype.add(a);
      }
    }
    int page = 0;
    while (true) {
      game.erase();
      game.setColor(COLOR_WHITE, COLOR_BLACK, true, false);
      game.move(0, 0);
      game.addText("Which mask will ");
      game.addText(buyer.name);
      game.addText(" buy?");
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(1, 0);
      game.addText(
        "\u00c4\u00c4\u00c4\u00c4PRODUCT NAME\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4DESCRIPTION\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4\u00c4",
      );
      for (
        int p = page * 19, y = 2;
        p < masktype.length && p < page * 19 + 19;
        p++, y++
      ) {
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        game.move(y, 0);
        game.addChar((y + upperA - 2).toSigned(8));
        game.addText(" - ");
        game.addText(game.armorTypes[masktype[p]].getName());
        game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
        game.move(y, 39);
        game.addText(game.armorTypes[masktype[p]].getDescription());
      }
      game.setColor(COLOR_WHITE, COLOR_BLACK, false, false);
      game.move(22, 0);
      game.addText("Press a Letter to select a Mask");
      game.move(23, 0);
      game.addPageStr();
      game.move(24, 0);
      game.addText("Z - Surprise ");
      game.addText(buyer.name);
      game.addText(" With a Random Mask");
      final c = await game.getKey();
      // PAGE UP
      if ((c == game.pageUp || c == KEY_UP || c == KEY_LEFT) && page > 0) {
        page--;
      }
      // PAGE DOWN
      if ((c == game.pageDown || c == KEY_DOWN || c == KEY_RIGHT) &&
          (page + 1) * 19 < masktype.length) {
        page++;
      }
      if (c >= Key.a && c <= Key.s) {
        final p = page * 19 + c - Key.a;
        if (p < masktype.length) {
          maskindex = masktype[p];
          break;
        }
      }
      if (c == Key.z) {
        for (int i = 0; i < game.armorTypes.length; i++) {
          if (game.armorTypes[i].isMask() &&
              game.armorTypes[i].isSurpriseMask()) {
            masktype.add(i);
          }
        }
        maskindex = game.rng.pick(masktype);
        break;
      }
      if (c == Key.x || c == ENTER || c == ESC || c == SPACEBAR) {
        break;
      }
    }
    if (maskindex != -1 && game.ledger.getFunds() >= 15) {
      final a = Armor(game, game.armorTypes[maskindex], 1, 1);
      buyer.giveArmor(a, game.locations[buyer.base].loot);
      game.ledger.subtractFunds(15, EXPENSE_SHOPPING);
    }
  }

  @override
  bool isAvailable() {
    bool r = false;
    for (
      int i = 0;
      i < storedOptions.length && !(r = storedOptions[i].display());
      i++
    ) {}
    return r;
  }
}

class ShopItem extends ShopOption {
  ShopItem(
    super.game,
    String xmlstring,
    bool onlySellLegal,
    bool increasePriceWithIllegality,
  ) {
    storedOnlySellLegal = onlySellLegal;
    storedIncreasePriceWithIllegality = increasePriceWithIllegality;
    final xml = XmlRecord();
    xml.setDoc(xmlstring);
    xml.findElem(null);
    xml.intoElem();
    while (xml.findElem(null)) {
      final tag = xml.getTagName();
      if (tag == "class") {
        if (xml.getData() == "WEAPON") {
          storedItemclass = WEAPON;
        } else if (xml.getData() == "CLIP") {
          storedItemclass = CLIP;
        } else if (xml.getData() == "ARMOR") {
          storedItemclass = ARMOR;
        } else if (xml.getData() == "LOOT") {
          storedItemclass = LOOT;
        }
      } else if (tag == "type") {
        itemTypeName = xml.getData();
      } else if (tag == "description") {
        storedDescription = xml.getData();
        storedDescriptionDefined = true;
      } else if (tag == "price") {
        storedPrice = parseInt(xml.getData());
      } else if (tag == "sleeperprice") {
        storedSleeperprice = parseInt(xml.getData());
      } else if (tag == "letter") {
        storedLetter = xml.getData().codeUnitAt(0);
        if (97 <= storedLetter && storedLetter <= 122) {
          storedLetterDefined = true;
        } else if (65 <= storedLetter && storedLetter <= 90) {
          storedLetter += 32;
          storedLetterDefined = true;
        } else if (storedLetter == 33) {
          storedLetterDefined = true;
        }
      }
    }
  }

  String itemTypeName = '';
  int storedItemclass = 0;
  int storedPrice = 0;
  int storedSleeperprice = 0;
  bool storedOnlySellLegal = false;
  bool storedIncreasePriceWithIllegality = false;
  bool storedDescriptionDefined = false;

  @override
  Future<void> choose(Squad customers, Value<int> buyer) async {
    if (!isAvailable()) {
      return;
    }
    game.ledger.subtractFunds(adjustedPrice(), EXPENSE_SHOPPING);
    switch (storedItemclass) {
      case WEAPON:
        {
          final i = Weapon(
            game,
            game.weaponTypes[game.weaponTypeIndex(itemTypeName)],
            1,
          );
          customers.squad[buyer.value]!.giveWeapon(
            i,
            game.locations[customers.squad[0]!.base].loot,
          );
          if (!i.empty()) {
            game.locations[customers.squad[0]!.base].loot.add(i);
          }
          break;
        }
      case CLIP:
        {
          final i = Clip(
            game,
            game.clipTypes[game.clipTypeIndex(itemTypeName)],
            1,
          );
          customers.squad[buyer.value]!.takeClips(i, 1);
          if (!i.empty()) {
            game.locations[customers.squad[0]!.base].loot.add(i);
          }
          break;
        }
      case ARMOR:
        {
          final i = Armor(
            game,
            game.armorTypes[game.armorTypeIndex(itemTypeName)],
            1,
            1,
          );
          customers.squad[buyer.value]!.giveArmor(
            i,
            game.locations[customers.squad[0]!.base].loot,
          );
          if (!i.empty()) {
            game.locations[customers.squad[0]!.base].loot.add(i);
          }
          break;
        }
      case LOOT:
        {
          final i = Loot(
            game,
            game.lootTypes[game.lootTypeIndex(itemTypeName)],
            1,
          );
          game.locations[customers.squad[0]!.base].loot.add(i);
          break;
        }
    }
  }

  @override
  bool isAvailable() {
    return validItem() && (!storedOnlySellLegal || legal()) && canAfford();
  }

  @override
  String getDescriptionHalfscreen() {
    String r = getDescription();
    r = resizeText(r, 26, Key.space);
    r += "(\$${adjustedPrice()})";
    return r;
  }

  @override
  String getDescriptionFullscreen() {
    String r = getDescription();
    r = resizeText(r, 35, Key.space);
    r += "\$${adjustedPrice()}";
    return r;
  }

  @override
  bool display() {
    return validItem() && (!storedOnlySellLegal || legal());
  }

  bool canAfford() {
    return adjustedPrice() <= game.ledger.getFunds();
  }

  bool legal() {
    bool r = true;
    switch (storedItemclass) {
      case WEAPON:
        r = game.weaponTypes[game.weaponTypeIndex(itemTypeName)].isLegal();
      case CLIP:
        // Decide if clip is legal by looping through all weapons and
        // testing if there exists a weapon such that it is legal and
        // it can take this clip. If no legal weapon can take this type
        // of clip, the clip is implicitly illegal as well.
        r = false;
        for (int i = 0; i < game.weaponTypes.length && !r; i++) {
          if (game.weaponTypes[i].acceptsAmmoName(itemTypeName) &&
              game.weaponTypes[i].isLegal()) {
            r = true;
          }
        }
      case ARMOR:
      case LOOT:
        break;
    }
    return r;
  }

  bool validItem() {
    int i = -1;
    switch (storedItemclass) {
      case WEAPON:
        i = game.weaponTypeIndex(itemTypeName);
      case CLIP:
        i = game.clipTypeIndex(itemTypeName);
      case ARMOR:
        i = game.armorTypeIndex(itemTypeName);
      case LOOT:
        i = game.lootTypeIndex(itemTypeName);
    }
    return i != -1;
  }

  int adjustedPrice() {
    int p = storedPrice;
    if (storedIncreasePriceWithIllegality &&
        storedItemclass == WEAPON &&
        validItem()) {
      for (
        int i = game.weaponTypes[game.weaponTypeIndex(itemTypeName)]
            .getLegality();
        i < game.laws[LAW_GUNCONTROL];
        i++
      ) {
        p *= 2;
      }
    }
    return p;
  }

  String getDescription() {
    if (storedDescriptionDefined) {
      return storedDescription;
    } else {
      switch (storedItemclass) {
        case WEAPON:
          return game.weaponTypes[game.weaponTypeIndex(itemTypeName)].getName();
        case CLIP:
          return game.clipTypes[game.clipTypeIndex(itemTypeName)].getName();
        case ARMOR:
          return game.armorTypes[game.armorTypeIndex(itemTypeName)].getName();
        case LOOT:
          return game.lootTypes[game.lootTypeIndex(itemTypeName)].getName();
        default:
          return storedDescription;
      }
    }
  }
}
