import 'package:lcs_new_age/politics/alignment.dart';

bool? parseBool(String value) {
  bool? result = bool.tryParse(value);
  if (result != null) return result;
  int? intResult = int.tryParse(value);
  if (intResult == 1) return true;
  if (intResult == 0) return false;
  return null;
}

(int, int)? parseRange(String value) {
  final text = value.trim();
  if (text.isEmpty) return null;
  // A leading minus belongs to the lower bound (or single value).
  final separator = text.indexOf('-', 1);
  final min = int.tryParse(separator < 0 ? text : text.substring(0, separator));
  if (min == null) return null;
  final max = separator < 0 ? min : int.tryParse(text.substring(separator + 1));
  return (min, max ?? min);
}

DeepAlignment? parseAlignment(String value) {
  return switch (value.toLowerCase()) {
    "l+" || "elite liberal" => DeepAlignment.eliteLiberal,
    "l" || "liberal" => DeepAlignment.liberal,
    "m" || "moderate" => DeepAlignment.moderate,
    "c" || "conservative" => DeepAlignment.conservative,
    "c+" || "arch conservative" => DeepAlignment.archConservative,
    _ => null
  };
}
