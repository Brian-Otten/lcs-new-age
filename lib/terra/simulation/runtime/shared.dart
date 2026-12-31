// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// A value shared by a group of related actions during a turn. In particular
/// several daily activities share one "clear before the next message" flag.
final class Value<T> {
  Value(this.value);
  T value;
}

final class Activity {
  Activity();
  Activity.copy(Activity other)
    : type = other.type,
      arg = other.arg,
      arg2 = other.arg2,
      interrogation = other.interrogation;

  int type = 0;
  int arg = 0;
  int arg2 = 0;
  Interrogation? interrogation;
}

final class Interrogation {
  final techniques = <bool>[true, true, false, false, false, false];
  int druguse = 0;
  final rapport = Rapport();
}

/// The original ordered map constructs missing entries with a zero score.
final class Rapport {
  final _scores = SplayTreeMap<int, double>();
  int get length => _scores.length;
  Iterable<MapEntry<int, double>> get entries => _scores.entries;
  double operator [](int key) => _scores.putIfAbsent(key, () => 0);
  void operator []=(int key, double value) {
    _scores[key] = float32(value);
  }
}

final _float = Float32List(1);
double float32(double value) {
  _float[0] = value;
  return _float[0];
}

void resizeList<T>(List<T> list, int length, T fill) {
  if (list.length > length) {
    list.length = length;
  } else if (list.length < length) {
    list.addAll(List<T>.filled(length - list.length, fill));
  }
}

void clearValues(Object values) {
  if (values is FixedText) {
    values.bytes.fillRange(0, values.bytes.length, 0);
  } else if (values is List<int>) {
    values.fillRange(0, values.length, 0);
  } else if (values is List<bool>) {
    values.fillRange(0, values.length, false);
  } else if (values is List<double>) {
    values.fillRange(0, values.length, 0);
  } else {
    throw ArgumentError('Unexpected list type');
  }
}

void removeEntry<T>(List<T> list, int index) {
  if (index >= 0) list.removeAt(index);
}

void removeEntries<T>(List<T> first, int i, List<T> second, int j) {
  if (i < 0 || j < 0) return;
  first.removeAt(i);
  if (!identical(first, second) || i != j) second.removeAt(j);
}

void removeCommon<T>(List<T> first, List<T> second) {
  for (int i = first.length - 1; i >= 0; i--) {
    final j = second.lastIndexOf(first[i]);
    if (j >= 0) removeEntries(first, i, second, j);
  }
}

/// Most lists in the original game are short and contain ties. Keep the
/// existing relative order for entries with equal rank.
void sortByRule<T>(List<T> list, bool Function(T, T) before) {
  for (int i = 1; i < list.length; i++) {
    final current = list[i];
    int pos = i;
    while (pos > 0 && before(current, list[pos - 1])) {
      list[pos] = list[pos - 1];
      pos--;
    }
    list[pos] = current;
  }
}

void sortFirst(List<int> list, int count) {
  list.setRange(0, count, list.sublist(0, count)..sort());
}

void swapAt<T>(List<T> list, int a, int b) {
  final old = list[a];
  list[a] = list[b];
  list[b] = old;
}

Never invalidRule(String rule, String reason, Object name, int value) =>
    throw StateError('$rule ($name) $reason ($value)');
