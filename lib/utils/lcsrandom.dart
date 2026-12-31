import 'dart:math';

Random _rng = Random();
int get nextRngSeed => _rng.nextInt(0x7fffffff);
set nextRngSeed(int value) => reseedRNG(seed: value);

int rollInterval(int min, int max) {
  return min + lcsRandom(max - min);
}

extension RollInterval on (int, int) {
  int roll() => rollInterval($1, $2);
  double rollDouble() => rollIntervalDouble($1.toDouble(), $2.toDouble());
}

double rollIntervalDouble(double min, double max) {
  return min + lcsRandomDouble(max - min);
}

extension RollIntervalDouble on (double, double) {
  double roll() => rollIntervalDouble($1, $2);
}

void reseedRNG({int? seed}) => _rng = Random(seed);

/// Run synchronous validation without consuming any draws from the campaign.
/// Restoring a newly drawn seed would itself move the original stream forward.
T withValidationRandom<T>(T Function() validate) {
  final live = _rng;
  try {
    _rng = Random(0);
    return validate();
  } finally {
    _rng = live;
  }
}

int lcsRandom(int max) {
  if (max < 0) {
    return -_rng.nextInt(-max);
  }
  if (max > 0) {
    return _rng.nextInt(max);
  }
  return 0;
}

bool oneIn(int chance) => lcsRandom(chance) <= 0;

double lcsRandomDouble(double max) {
  if (max < 0) {
    return -_rng.nextDouble() * max;
  }
  if (max > 0) {
    return _rng.nextDouble() * max;
  }
  return 0;
}

extension IterableExtension<T> on Iterable<T> {
  T get random => elementAt(_rng.nextInt(length));
  T? get randomOrNull => isEmpty ? null : elementAt(_rng.nextInt(length));
  T randomWhere(bool Function(T) test) => where(test).random;
}

extension ListExtension<T> on List<T> {
  T get random => this[_rng.nextInt(length)];
  T? get randomOrNull => isEmpty ? null : this[_rng.nextInt(length)];
  T randomSeeded(int seed) => this[Random(seed).nextInt(length)];
  T randomPop() => removeAt(_rng.nextInt(length));
}

T lcsRandomWeighted<T>(Map<T, num> cr) {
  double sum = cr.values.fold(0, (a, b) => a + b);

  if (sum <= 0) return cr.keys.first;

  double roll = lcsRandomDouble(sum);
  for (final entry in cr.entries) {
    roll -= entry.value;
    if (roll < 0) return entry.key;
  }
  // Fractional weights may leave a rounding remainder.
  return cr.entries.lastWhere((entry) => entry.value > 0).key;
}
