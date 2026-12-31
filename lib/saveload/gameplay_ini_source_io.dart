import 'dart:convert';
import 'dart:io';

/// Prefer the installation's settings even when a shortcut sets a different
/// working directory. Only a missing file should cause a fallback.
Future<String?> readGameplayIni() async {
  final executable = File(Platform.resolvedExecutable);
  final besideGame = File.fromUri(executable.uri.resolve('gameplay.ini'));
  final inWorkingDirectory = File('gameplay.ini').absolute;
  for (final file in [
    besideGame,
    if (inWorkingDirectory.path != besideGame.path) inWorkingDirectory,
  ]) {
    try {
      return utf8.decode(await file.readAsBytes());
    } on PathNotFoundException {
      continue;
    }
  }
  return null;
}
