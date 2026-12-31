// Terra Vitae 3.0.2. See terra/src/compat.cpp and terra/COPYING.
import 'dart:math' as math;
import 'dart:typed_data';

/// The four 32-bit words stored by version 40705. An independent instance
/// belongs to each game, even when two campaigns run in the same isolate.
final class CampaignRandom {
  CampaignRandom([int? initialSeed]) {
    _initialize(initialSeed ?? _entropy());
  }

  static int _entropy() => math.Random().nextInt(0x100000000);

  final Uint32List words = Uint32List(4);

  void _initialize(int initialSeed) {
    var value = initialSeed.toUnsigned(32);
    for (var i = 3; i >= 0; i--) {
      // Split the multiply so the browser keeps the low bits exactly.
      const factor = 32310901;
      final low = (value & 0xffff) * factor;
      final high = ((value >>> 16) * factor) << 16;
      value = (low + high + 433494437).toUnsigned(32);
      words[i] = value;
    }
  }

  int nextWord() {
    while (true) {
      final t = (words[0] ^ (words[0] << 11)).toUnsigned(32);
      words[0] = words[1];
      words[1] = words[2];
      words[2] = words[3];
      words[3] = words[3] ^ (words[3] >>> 19) ^ t ^ (t >>> 8);
      if (words[3] != 0) return words[3];
      _initialize(_entropy());
    }
  }

  /// Every call consumes a draw, including zero and negative bounds.
  int draw(int bound) {
    final sample = nextWord() - 1;
    if (bound.abs() <= 0x1fffff) return (bound * sample) ~/ 0xffffffff;
    // Large bounds need more than the 53 integer bits available on the web.
    return (BigInt.from(bound) * BigInt.from(sample) ~/ BigInt.from(0xffffffff))
        .toInt();
  }

  T pick<T>(List<T> items) => items[draw(items.length)];

  /// Shared with map generation and the defense attorney's name generator.
  /// The original game advances the main stream on both sides of the copy.
  void branch(List<int> destination) {
    nextWord();
    destination.setRange(0, 4, words);
    nextWord();
  }
}
