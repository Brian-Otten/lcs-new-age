import 'dart:math';

import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/compound_upgrades.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';
import 'package:xml/xml.dart';

Economy economy = const Economy();

enum _Service { diesel, treatment, mask }

class _Price {
  const _Price(this.base, [this.law, this.levels = const {}]);

  final int base;
  final Law? law;
  final Map<DeepAlignment, int> levels;

  int get current => law == null ? base : levels[laws[law]] ?? base;
}

/// Read the law at purchase time. A lease stores the agreed dollar amount,
/// while an upgrade's liquidation value tracks the current price.
class Economy {
  const Economy() : _prices = const {};
  Economy._(this._prices);

  factory Economy.fromXml(String xml, {required void Function(String) warn}) {
    final root = XmlDocument.parse(xml).childElements.firstOrNull;
    if (root == null || root.localName != 'economy') {
      throw const FormatException('Expected <economy> in economy.xml');
    }
    final keys = _defaults.keys.asNameMap();
    final lawIds = Law.values.asNameMap();
    final tiers = DeepAlignment.values.asNameMap();
    final prices = <Enum, _Price>{};
    for (final row in root.childElements) {
      final id = row.getAttribute('idname');
      final key = keys[id];
      if (row.localName != 'price' || key == null || prices.containsKey(key)) {
        warn('economy.xml: skipping unknown or duplicate price "$id"');
        continue;
      }

      int amount(String? text) {
        final value = int.tryParse(text ?? '', radix: 10);
        final (min, max) = key is SiteType ? (2, 199999) : (0, 999999);
        if (value == null || value < min || value > max) {
          throw FormatException(
            'expected a price from $min to $max, got "$text"',
          );
        }
        return value;
      }

      try {
        final base = amount(row.getAttribute('value'));
        final lawId = row.getAttribute('law');
        final law = lawIds[lawId];
        if (lawId != null && law == null) {
          throw FormatException('unknown law "$lawId"');
        }
        final levels = <DeepAlignment, int>{};
        for (final attribute in row.attributes) {
          final name = attribute.localName;
          if (name == 'idname' || name == 'law' || name == 'value') continue;
          final tier = tiers[name];
          if (tier == null || law == null) {
            throw FormatException('invalid tier "$name" for law "$lawId"');
          }
          levels[tier] = amount(attribute.value);
        }
        prices[key] = _Price(base, law, levels);
      } on FormatException catch (error) {
        warn('economy.xml: skipping "$id": ${error.message}');
      }
    }
    return Economy._(prices);
  }

  final Map<Enum, _Price> _prices;

  // Keep the game playable with partial mods or damaged XML.
  static const _defaults = <Enum, _Price>{
    CompoundUpgrade.fortify: _Price(2000),
    CompoundUpgrade.cameras: _Price(2000),
    CompoundUpgrade.boobyTraps: _Price(3000),
    CompoundUpgrade.bollards: _Price(3000),
    CompoundUpgrade.generator: _Price(3000),
    CompoundUpgrade.solarPanels: _Price(30000, Law.pollution, {
      DeepAlignment.archConservative: 60000,
      DeepAlignment.conservative: 40000,
      DeepAlignment.liberal: 20000,
      DeepAlignment.eliteLiberal: 10000,
    }),
    CompoundUpgrade.aaGun: _Price(200000, Law.gunControl, {
      DeepAlignment.archConservative: 35000,
    }),
    CompoundUpgrade.videoRoom: _Price(2000),
    CompoundUpgrade.hackerDen: _Price(4000),
    CompoundUpgrade.businessFront: _Price(3000),
    SiteType.tenement: _Price(200),
    SiteType.apartment: _Price(650),
    SiteType.upscaleApartment: _Price(1500),
    _Service.diesel: _Price(750, Law.pollution, {
      DeepAlignment.archConservative: 300,
      DeepAlignment.conservative: 500,
      DeepAlignment.liberal: 1000,
      DeepAlignment.eliteLiberal: 2000,
    }),
    _Service.treatment: _Price(100, Law.healthcare, {
      DeepAlignment.archConservative: 300,
      DeepAlignment.conservative: 200,
      DeepAlignment.liberal: 25,
      DeepAlignment.eliteLiberal: 0,
    }),
    _Service.mask: _Price(15),
  };

  int _cost(Enum key, Rule rate) =>
      gameState.rules.scale(rate, (_prices[key] ?? _defaults[key]!).current);

  int upgrade(CompoundUpgrade item) => _cost(item, Rule.upgradeCostPercent);
  int get diesel => _cost(_Service.diesel, Rule.dieselPricePercent);
  int get treatment => _cost(_Service.treatment, Rule.hospitalBillPercent);
  int get mask => _cost(_Service.mask, Rule.shopPricePercent);

  int rent(SiteType? type) {
    final unit = type != null && _defaults.containsKey(type)
        ? type
        : SiteType.tenement;
    // Zero denotes an unpaid lease and siege checks require rent above one.
    return max(2, _cost(unit, Rule.rentPercent));
  }
}
