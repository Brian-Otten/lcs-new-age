import 'dart:io';

import 'package:lcs_new_age/content/content_catalog.dart';
import 'package:xml/xml.dart';

Future<void> main(List<String> args) async {
  if (args.length > 1 || args.contains('--help')) {
    stdout.writeln(
      'Run dart run tool/check_content.dart [pack] from the project root.',
    );
    if (args.length > 1) exitCode = 64;
    return;
  }
  try {
    final catalog = await ContentCatalog.load(
      (path) => File(path).readAsString(),
      pack: args.firstOrNull ?? '',
    );
    final counts = <String, int>{};
    for (final entry in catalog.entries) {
      counts.update(entry.localName, (n) => n + 1, ifAbsent: () => 1);
      if (entry.localName == 'flagtype') {
        final asset = entry.getElement('asset')?.innerText;
        if (asset == null || !File('assets/flags/$asset').existsSync()) {
          throw FormatException(
            'Missing flag asset for ${entry.getAttribute("idname")}: $asset',
          );
        }
      }
    }
    stdout.writeln('Layers: ${["base", ...catalog.layers].join(" -> ")}');
    for (final count in counts.entries) {
      stdout.writeln('${count.key}: ${count.value}');
    }
    stdout.writeln('OK: ${catalog.entries.length} definitions.');
  } on FormatException catch (error) {
    stderr.writeln('Content validation failed. ${error.message}');
    exitCode = 1;
  }
}
