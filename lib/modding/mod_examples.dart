import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:lcs_new_age/modding/xml_mod.dart';
import 'package:lcs_new_age/saveload/load_xml_data.dart';

/// Staging an example is exactly like picking a file, including update prompts.
enum ModExample {
  neighborhood(
    'neighborhood',
    'Neighborhood Exchange',
    'Lower rent and generator prices. Add used records at the pawnshop.',
  ),
  streetMusic(
    'street_music',
    'Street Music',
    'Meet and recruit a busker. Take a class in Street Smarts.',
  ),
  bikeShop(
    'bike_shop',
    'The Bike Shop',
    'Repair bicycles in your youth. Choose a van or a set of supplies.',
  ),
  roseCity(
    'rose_city',
    'Rose City',
    'Add Portland and a community café start under New Game, then D.',
  );

  const ModExample(this.stem, this.title, this.summary);
  final String stem;
  final String title;
  final String summary;

  String get filename => '$stem.xml';
  String get path => 'mods/$filename';
  Future<XmlMod> load() async =>
      XmlMod.parse(filename, await rootBundle.loadString(path));
}

/// Include the original input XML, including comments and authoring notes.
/// The directory layout keeps the relative links in the guide usable.
Future<Uint8List> buildModKit() async {
  final archive = Archive();
  for (final path in [
    ...xmlSourceFiles,
    for (final sample in ModExample.values) sample.path,
    'mods/README.md',
    'mods/RULES.md',
  ]) {
    final bytes = utf8.encode(await rootBundle.loadString(path));
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }
  final data = ZipEncoder().encode(archive);
  if (data == null) throw const FormatException('Could not package XML files.');
  return Uint8List.fromList(data);
}
