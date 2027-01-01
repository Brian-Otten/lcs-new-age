import 'package:shared_preferences/shared_preferences.dart';

enum PanelSize {
  normal(100), medium(150), large(200), extraLarge(250), fit(null);

  const PanelSize(this.percent);
  final int? percent;
  String get label => percent == null ? 'Fit to Window' : '$percent%';
  PanelSize get next => values[(index + 1) % values.length];
}

class GameOptions {
  static const String _encounterWarningsKey = 'encounterWarnings';
  static const String _mouseInputKey = 'mouseInput';
  static const String _interfacePgUpKey = 'interfacePgUp';
  static const String _fontSizeKey = 'fontSize';
  static const String _panelSizeKey = 'panelSize';
  static const String _lighterToneKey = 'lighterTone';
  static const double minFontSize = 14;
  static const double maxFontSize = 32;
  bool encounterWarnings = false;
  bool mouseInput = true;
  double fontSize = 16;
  PanelSize panelSize = PanelSize.normal;
  String interfacePgUp = "[";
  bool lighterTone = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    // A single incompatible setting should not prevent the title screen.
    bool readBool(String key, bool fallback) {
      final value = prefs.get(key);
      return value is bool ? value : fallback;
    }

    final defaults = GameOptions();
    encounterWarnings = readBool(_encounterWarningsKey, defaults.encounterWarnings);
    mouseInput = readBool(_mouseInputKey, defaults.mouseInput);
    final savedSize = prefs.get(_panelSizeKey);
    panelSize = PanelSize.values.firstWhere(
      (option) => option.name == savedSize,
      orElse: () => savedSize == null && readBool('fitWindow', false)
          ? PanelSize.fit
          : defaults.panelSize,
    );
    lighterTone = readBool(_lighterToneKey, defaults.lighterTone);
    final key = prefs.get(_interfacePgUpKey);
    interfacePgUp = key is String && const {'[', ';', ','}.contains(key)
        ? key
        : defaults.interfacePgUp;
    final size = prefs.get(_fontSizeKey);
    fontSize = size is num && size >= minFontSize && size <= maxFontSize
        ? size.toDouble()
        : defaults.fontSize;
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_encounterWarningsKey, encounterWarnings);
    await prefs.setBool(_mouseInputKey, mouseInput);
    await prefs.setString(_interfacePgUpKey, interfacePgUp);
    await prefs.setDouble(_fontSizeKey, fontSize);
    await prefs.setString(_panelSizeKey, panelSize.name);
    await prefs.setBool(_lighterToneKey, lighterTone);
  }
}

final gameOptions = GameOptions();
