import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/name.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/utils/interface_options.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

Future<void> investInLocation(Site loc) async {
  final rules = gameState.rules;
  final dieselCost = economy.diesel;
  final dieselDays = rules[Rule.dieselDays];
  final rationPrice = rules[Rule.rationPrice];
  final rations = rules[Rule.rationPackSize];

  while (true) {
    erase();
    locHeader(loc);
    printLocation(loc);
    // Register the price and action together when drawing an enabled choice.
    final offers = <int, (int, void Function())>{};
    void offer(int row, String key, CompoundUpgrade upgrade, String label,
        void Function() install) {
      if (upgrade.isActiveOn(loc)) return;
      final price = upgrade.price;
      final affordable = ledger.funds >= price;
      final amount = price >= 10000 && price < 1000000 && price % 1000 == 0
          ? "${price ~/ 1000},000"
          : "$price";
      addOptionText(row, 1, key, "$key - $label (\$$amount)",
          enabledWhen: affordable);
      if (affordable) offers[key.codePoint] = (price, install);
    }

    if (loc.upgradable) {
      final compound = loc.compound;
      final fortifyText = switch (loc.type) {
        SiteType.bunker => "Repair the bunker fortifications",
        SiteType.bombShelter => "Fortify the bomb shelter entrances",
        _ => "Fortify the compound for a siege",
      };
      offer(8, "W", CompoundUpgrade.fortify, fortifyText,
          () => compound.fortified = true);
      offer(9, "C", CompoundUpgrade.cameras,
          "Place Security Cameras around the compound",
          () => compound.cameras = true);
      offer(10, "T", CompoundUpgrade.boobyTraps,
          "Place Booby Traps throughout the compound",
          () => compound.boobyTraps = true);
      offer(11, "B", CompoundUpgrade.bollards,
          "Install heavy Bollards to keep vehicles away",
          () => compound.bollards = true);
      offer(12, "G", CompoundUpgrade.generator,
          "Install a backup diesel generator for the compound",
          () => compound.generator = true);
      if (!compound.aaGun && !compound.solarPanels) {
        offer(13, "P", CompoundUpgrade.solarPanels,
            "Install a battery and Solar Panel array on the roof",
            () => compound.solarPanels = true);
        offer(14, "A", CompoundUpgrade.aaGun,
            laws[Law.gunControl] == DeepAlignment.archConservative
                ? "Install a perfectly legal Anti-Aircraft gun on the roof"
                : "Install and conceal an illegal Anti-Aircraft gun on the roof",
            () => compound.aaGun = true);
      }
      offer(15, "V", CompoundUpgrade.videoRoom,
          "Prepare a room as a Video Studio", () => compound.videoRoom = true);
      offer(16, "H", CompoundUpgrade.hackerDen,
          "Prepare a room as a Hacker Den", () => compound.hackerDen = true);
      if (!loc.businessFront && !loc.discreet) {
        addOptionText(
          17,
          1,
          "F",
          "F - Set up a Business Front to ward off suspicion (\$${CompoundUpgrade.businessFront.price})",
          enabledWhen: ledger.funds >= CompoundUpgrade.businessFront.price,
        );
      }
    }
    if (loc.compound.generator) {
      addOptionText(
        18,
        1,
        "D",
        "D - Stockpile $dieselDays ${dieselDays == 1 ? 'day' : 'days'} of diesel for the generator (\$$dieselCost)",
        enabledWhen: ledger.funds >= dieselCost,
      );
    }
    addOptionText(
      19,
      1,
      "R",
      "R - Stockpile $rations daily ${rations == 1 ? 'ration' : 'rations'} of food (\$$rationPrice)",
      enabledWhen: ledger.funds >= rationPrice,
    );
    addOptionText(20, 1, "Enter", "Enter - Done");
    int c = await getKey();
    if (isBackKey(c)) break;
    final purchase = offers[c];
    if (purchase != null) {
      final (price, install) = purchase;
      ledger.subtractFunds(price, Expense.compoundUpgrades);
      install();
    }
    if (c == Key.d && ledger.funds >= dieselCost) {
      if (loc.compound.generator) {
        ledger.subtractFunds(dieselCost, Expense.compoundUpgrades);
        loc.compound.diesel += dieselDays;
      }
    }
    if (c == Key.r && ledger.funds >= rationPrice) {
      ledger.subtractFunds(rationPrice, Expense.compoundUpgrades);
      loc.compound.rations += rations;
    }
    if (c == Key.f) {
      int price = CompoundUpgrade.businessFront.price;
      if (!loc.businessFront && !loc.discreet && ledger.funds >= price) {
        ledger.subtractFunds(price, Expense.compoundUpgrades);
        loc.businessFront = true;
        final used = {
          for (final site in sites)
            if (site != loc) site.getName(short: true),
        };
        final first = lastName(), second = lastName(), third = lastName();
        final names = [
          ("Life Ins.", "$first Life Insurance"),
          ("Manpower", "$first Manpower, LLC"),
          ("Holding", "$first Holding Company"),
          ("Services", "$first Elite Services"),
          ("Design", "$first Design Agency"),
          ("Realty", "$first Real Estate"),
          ("Disposal", "$first Waste Disposal"),
          ("Accounts", "$first & $second Accounts"),
          ("Advisory", "$first Advisory"),
          ("Finance", "$first $second Finance"),
          ("Legal", "$first & $second Legal"),
          ("Software", "$first Software"),
          ("Technic", "$first Technical"),
          ("Global", "$first Global"),
          ("Partners", "$first $second $third Partnership"),
          ("Acme", "Acme LLC Co. Inc."),
        ].where((name) => !used.contains(name.$1)).toList();
        final (short, long) =
            names.randomOrNull ?? ("Front ${loc.id}", "$first Enterprises");
        loc.frontName = long;
        loc.frontShortName = short;
      }
    }
  }
}
