import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/basemode/flag.dart';
import 'package:lcs_new_age/basemode/invest_in_location.dart';
import 'package:lcs_new_age/basemode/plan_site_visit.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/fundraising.dart';
import 'package:lcs_new_age/daily/activities/learning.dart';
import 'package:lcs_new_age/daily/activities/teaching.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/daily/shopsnstuff.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/economy.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:lcs_new_age/sitemode/shop.dart';
import 'package:lcs_new_age/talk/talk_outside_combat.dart';
import 'package:lcs_new_age/vehicles/vehicle.dart';
import 'package:lcs_new_age/vehicles/vehicle_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldEconomy = economy;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      economy = oldEconomy;
    });
    gameState = GameState();
    console = _Input([]);
    final city = City('Home', 'H', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.warehouse]);
  });

  Creature member() {
    final person = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first
      ..equippedClothing = Clothing('CLOTHING_CLOTHES')
      ..squad = activeSquad;
    pool.add(person);
    return person;
  }

  test('bundled prices and fallback prices agree across law levels', () {
    final prices = Economy.fromXml(
      File('assets/xml/economy.xml').readAsStringSync(),
      warn: fail,
    );
    const defaults = Economy();
    for (final level in DeepAlignment.values) {
      laws.updateAll((_, _) => level);
      for (final upgrade in CompoundUpgrade.values) {
        expect(prices.upgrade(upgrade), defaults.upgrade(upgrade));
      }
      for (final type in [
        SiteType.tenement,
        SiteType.apartment,
        SiteType.upscaleApartment,
      ]) {
        expect(prices.rent(type), defaults.rent(type));
      }
      expect(prices.diesel, defaults.diesel);
      expect(prices.treatment, defaults.treatment);
      expect(prices.mask, defaults.mask);
    }
  });

  test(
    'reject malformed rows individually and apply live laws before scaling',
    () {
      final warnings = <String>[];
      economy = Economy.fromXml('''
      <economy>
        <price idname="generator" value="800" law="privacy" liberal="410"/>
        <price idname="generator" value="1"/>
        <price idname="unknown" value="9"/>
        <price idname="cameras" value="-4"/>
        <price idname="fortify" value="10" law="fake"/>
        <price idname="apartment" value="200000"/>
        <price idname="mask" value="20" liberal="10"/>
        <price idname="tenement" value="2"/>
        <price idname="upscaleApartment" value="1275"/>
      </economy>''', warn: warnings.add);
      expect(warnings, hasLength(6));
      gameState.rules[Rule.upgradeCostPercent] = 50;
      laws[Law.privacy] = DeepAlignment.liberal;
      expect(CompoundUpgrade.generator.price, 205);
      laws[Law.privacy] = DeepAlignment.conservative;
      expect(CompoundUpgrade.generator.price, 400);
      expect(CompoundUpgrade.cameras.price, 1000);
      expect(CompoundUpgrade.fortify.price, 1000);
      expect(economy.rent(SiteType.apartment), 650);
      expect(economy.rent(SiteType.upscaleApartment), 1275);
      expect(economy.mask, 15);
      gameState.rules[Rule.rentPercent] = 1;
      expect(economy.rent(SiteType.tenement), 2);
      expect(
        () => Economy.fromXml('<other/>', warn: fail),
        throwsFormatException,
      );
      expect(() => Economy.fromXml('', warn: fail), throwsFormatException);
    },
  );

  test('upgrades, fuel and rations use quoted prices and pack sizes', () async {
    laws[Law.pollution] = DeepAlignment.moderate;
    gameState.rules
      ..[Rule.upgradeCostPercent] = 75
      ..[Rule.dieselPricePercent] = 50
      ..[Rule.dieselDays] = 9
      ..[Rule.rationPackSize] = 12
      ..[Rule.rationPrice] = 42;
    ledger.forceSetFunds(2250 + 375 + 42);
    final input = _Input(['d', 'g', 'd', 'r', 'r', 'Enter']);
    console = input;
    await investInLocation(sites.single);
    expect(input.screens.first, contains(r'($22500)'));
    expect(input.screens.first, contains(r'12 daily rations of food ($42)'));
    expect(
      input.screens[2],
      contains(r'9 days of diesel for the generator ($375)'),
    );
    expect(compoundUpgradeValue(sites.single), 2250);
    expect(sites.single.compound.diesel, 9);
    expect(sites.single.compound.rations, 12);
    expect(ledger.funds, 0);
  });

  test('the flag quote, eligibility and debit share a price', () async {
    gameState.rules[Rule.flagPrice] = 7;
    ledger.forceSetFunds(7);
    final input = _Input(['a', 'Enter']);
    console = input;
    await selectAndFlyFlag(sites.single);
    expect(input.screens.first, contains(r'Cost: $7'));
    expect(sites.single.hasFlag, isTrue);
    expect(ledger.expense[Expense.compoundUpgrades], 7);
  });

  test(
    'a lease stores the deposit quote and collects it only once per month',
    () async {
      districts.single.addSites([SiteType.apartment]);
      final apartment = sites.last;
      activeSite = apartment;
      gameState.rules[Rule.rentPercent] = 50;
      ledger.forceSetFunds(650);
      final input = _Input([' ', ' ', 'a', ' ', ' ']);
      console = input;
      await heyIWantToRentARoom(
        member(),
        Creature()..typeId = CreatureTypeIds.landlord,
      );
      expect(input.screens[1], contains(r'$325 a month'));
      expect(apartment.rent, 325);
      expect(ledger.funds, 325);
      gameState.date = DateTime(2023, 2, 3);
      apartment.newRental = false;
      await collectRent();
      expect(ledger.funds, 0);
    },
  );

  test('intercity fares are quoted and paid for every passenger', () async {
    final away = City('Away', 'A', '');
    cities.add(away);
    away.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    squads.add(Squad());
    activeSquad = squads.single;
    vehiclePool.add(Vehicle(VehicleTypeIds.suv)..location = sites.first);
    member().preferredCarId = vehiclePool.single.id;
    member();
    gameState.rules[Rule.intercityTicketPrice] = 22;
    ledger.forceSetFunds(44);
    final input = _Input(['b', 'b', 'a', 'a', ' ', ' ']);
    console = input;
    await planSiteVisit();
    expect(input.screens.first, contains(r'($44)'));
    expect(ledger.funds, 44);
    await advanceSquads();
    expect(pool.last.site, same(sites.last));
    expect(ledger.expense[Expense.travel], 44);
  });

  test(
    'the class budget covers only affordable students, including free classes',
    () async {
      final students = [
        for (var i = 0; i < 2; i++)
          member()
            ..activity = Activity(
              ActivityType.takeClass,
              skill: Skill.business,
            ),
      ];
      gameState.rules[Rule.classFee] = 9;
      ledger.forceSetFunds(9);
      await doActivityTakeClasses(students);
      expect(students.first.skillXP(Skill.business), 50);
      expect(students.last.skillXP(Skill.business), 0);
      gameState.rules[Rule.classFee] = 0;
      await doActivityTakeClasses([students.last]);
      expect(students.last.skillXP(Skill.business), 50);
      expect(ledger.expense[Expense.training], 9);
    },
  );

  for (final (activity, rate, skill) in [
    (ActivityType.teachLiberalArts, Rule.artsTeachingCost, Skill.law),
    (ActivityType.teachFighting, Rule.combatTeachingCost, Skill.dodge),
    (ActivityType.teachCovert, Rule.covertTeachingCost, Skill.security),
  ]) {
    test('${rate.name} caps the charge at ten lessons', () async {
      gameState.rules[rate] = 7;
      ledger.forceSetFunds(70);
      final teacher = member()
        ..activity = Activity(activity)
        ..rawSkill[skill] = 5;
      for (int i = 0; i < 11; i++) {
        member();
      }
      await doActivityTeach([teacher]);
      expect(pool.last.skillXP(skill), greaterThan(0));
      expect(ledger.expense[Expense.training], teachingCost(activity));
      expect(ledger.funds, 0);
    });
  }

  test('recruitment supplies and elite counsel use the quoted fees', () async {
    gameState.rules[Rule.recruitmentSupplies] = 14;
    gameState.rules[Rule.attorneyFee] = 310;
    ledger.forceSetFunds(324);
    final recruiter = member();
    final recruit = Creature()..location = sites.first;
    final meeting = _Input(['a', ' ', ' ']);
    console = meeting;
    await completeRecruitMeeting(
      RecruitmentSession(recruit, recruiter),
      recruiter,
    );
    expect(meeting.screens.first, contains(r'Spend $14'));
    expect(ledger.expense[Expense.recruitment], 14);
    districts.single.addSites([SiteType.prison, SiteType.courthouse]);
    recruiter.location = sites.last;
    recruiter.wantedForCrimes[Crime.loitering] = 1;
    final court = _Input(List.filled(32, 'd', growable: true));
    console = court;
    await trial(recruiter);
    expect(court.screens.join(), contains(r'Pay $310'));
    expect(ledger.expense[Expense.legalFees], 310);
  });

  test('fundraising previews and receipts use the same multipliers', () async {
    final fundraiser = member();
    laws[Law.drugs] = DeepAlignment.liberal;
    gameState.rules
      ..[Rule.donationIncomePercent] = 0
      ..[Rule.artsIncomePercent] = 0
      ..[Rule.brownieIncomePercent] = 200;
    expect(estimateDonationsIncome(fundraiser, estimate: true), 0);
    expect(estimateArtIncome(fundraiser, estimate: true), 0);
    expect(estimateTshirtIncome(fundraiser, estimate: true), 0);
    expect(estimateMusicIncome(fundraiser, estimate: true), 0);
    expect(estimateBrownieIncome(fundraiser, estimate: true), 21);
    await doActivitySolicitDonations([fundraiser]);
    await doActivitySellArt([fundraiser]);
    expect(ledger.funds, 0);
    await doActivitySellBrownies([fundraiser]);
    expect(ledger.income[Income.brownies], greaterThan(0));
  });

  test('shop and pawn multipliers are independent and applied once', () async {
    gameState.rules
      ..[Rule.shopPricePercent] = 50
      ..[Rule.pawnValuePercent] = 150;
    final shop = shopTypes['PAWNSHOP']!;
    final item = ShopItem('LOOT', LootTypeIds.cheapJewelry, 100, shop);
    expect(item.price(false), 50);
    expect(item.price(true), 40);
    final buyer = member();
    ledger.forceSetFunds(49);
    await item.choose(Squad(), buyer, false);
    expect(sites.single.loot, isEmpty);
    ledger.forceSetFunds(50);
    await item.choose(Squad(), buyer, false);
    expect(ledger.funds, 0);
    expect(pawnAll(sites.single.loot, Key.l), 75);
    squads.add(Squad());
    activeSquad = squads.single;
    buyer.squad = activeSquad;
    sites.single.loot.add(Loot(LootTypeIds.cheapJewelry));
    console = _Input(['a', 'a', 'a', 'Enter']);
    expect(await shop.fenceselect(squads.single), 75);
    expect(sites.single.loot, isEmpty);
  });

  test('the dealership quotes the resale price it pays', () async {
    squads.add(Squad());
    activeSquad = squads.single;
    final car = Vehicle(VehicleTypeIds.suv);
    vehiclePool.add(car);
    member().carId = car.id;
    gameState.rules[Rule.vehiclePricePercent] = 50;
    final expected = (car.type.price * 0.4).round();
    districts.single.addSites([SiteType.carDealership]);
    final input = _Input(['s', 'Enter']);
    console = input;
    await dealership(sites.last);
    expect(input.screens.first, contains('(\$$expected)'));
    expect(ledger.income[Income.cars], expected);
    expect(vehiclePool, isEmpty);
  });
}
