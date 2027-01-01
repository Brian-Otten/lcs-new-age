import 'dart:typed_data' show Int16List;

import 'package:flutter/services.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/console_char.dart';

/// Byte order follows the original PDCurses pairs, then the intensity bit.
/// The characters at 1–31 are printable graphics on this terminal.
const _controlPictures = ' ☺☻♥♦♣♠•◘○◙♂♀♪♫☼►◄↕‼¶§▬↨↑↓→←∟↔▲▼';
const _extended =
    'ÇüéâäàåçêëèïîìÄÅÉæÆôöòûùÿÖÜ¢£¥₧ƒ'
    'áíóúñÑªº¿⌐¬½¼¡«»░▒▓│┤╡╢╖╕╣║╗╝╜╛┐'
    '└┴┬├─┼╞╟╚╔╩╦╠═╬╧╨╤╥╙╘╒╓╫╪┘┌█▄▌▐▀'
    'αßΓπΣσµτΦΘΩδ∞φε∩≡±≥≤⌠⌡÷≈°∙·√ⁿ²■\u00a0';
final _glyphs = List.generate(256, (byte) {
  if (byte < 32) return _controlPictures[byte];
  if (byte < 127) return String.fromCharCode(byte);
  if (byte == 127) return '⌂';
  return _extended[byte - 128];
}, growable: false);

const _palette = [
  Color(0xff000000),
  Color(0xff800000),
  Color(0xff008000),
  Color(0xff808000),
  Color(0xff000080),
  Color(0xff800080),
  Color(0xff008080),
  Color(0xffc0c0c0),
  Color(0xff808080),
  Color(0xffff0000),
  Color(0xff00ff00),
  Color(0xffffff00),
  Color(0xff0000ff),
  Color(0xffff00ff),
  Color(0xff00ffff),
  Color(0xffffffff),
];

/// Translate hardware input to the original integer getch() API. Letter case,
/// national keyboard remapping and menu interpretation belong to the game.
int? terraKey(KeyEvent event) {
  switch (event.logicalKey) {
    case LogicalKeyboardKey.arrowDown:
      return 258;
    case LogicalKeyboardKey.arrowUp:
      return 259;
    case LogicalKeyboardKey.arrowLeft:
      return 260;
    case LogicalKeyboardKey.arrowRight:
      return 261;
    case LogicalKeyboardKey.pageUp:
      return -61;
    case LogicalKeyboardKey.pageDown:
      return -55;
    case LogicalKeyboardKey.enter:
    case LogicalKeyboardKey.numpadEnter:
      return 10;
    case LogicalKeyboardKey.escape:
      return 27;
    case LogicalKeyboardKey.tab:
      return 9;
    case LogicalKeyboardKey.backspace:
      return 8;
    case LogicalKeyboardKey.delete:
      return 127;
    case LogicalKeyboardKey.space:
      return 32;
    default:
      final char = event.character;
      if (char == null || char.length != 1) return null;
      final unit = char.codeUnitAt(0);
      if (unit >= 32 && unit < 127) return unit;
      final index = _extended.indexOf(char);
      return index < 0 ? null : index + 128;
  }
}

class TerraConsole extends Console {
  TerraConsole(this.sendKey, {this.onChoice});
  final void Function(int)? onChoice;
  final void Function(int key, bool repeat) sendKey;

  @override
  void handleMouseClick(int y, int x) {
    if (y < 0 || y >= height || x < 0 || x >= width) return;
    final key = buffer[y][x].mouseClickKey;
    if (key != null) onChoice?.call(int.parse(key));
  }

  @override
  void keyEvent(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return;
    final value = terraKey(event);
    if (value != null) sendKey(value, event is KeyRepeatEvent);
  }

  /// Update only dirty cells. Do not retain worker buffers after rendering.
  void render(Uint8List bytes, int cursor, [Int16List? choices]) {
    if (bytes.length != width * height * 3) {
      throw const FormatException('Unexpected Terra Vitae screen size');
    }
    for (var y = 0, index = 0; y < height; y++) {
      final row = buffer[y];
      for (var x = 0; x < width; x++, index += 3) {
        final glyph = _glyphs[bytes[index]];
        var fg = _palette[bytes[index + 1]];
        var bg = _palette[bytes[index + 2]];
        if (index == cursor * 3) {
          if (fg == bg) fg = _palette[7];
          (fg, bg) = (bg, fg);
        }
        final cell = row[x];
        final shortcut = choices?[index ~/ 3] ?? 0;
        final key = shortcut == 0 ? null : shortcut.toString();
        if (cell.mouseClickKey != key ||
            cell.glyph != glyph ||
            cell.foreground != fg ||
            cell.background != bg) {
          row[x] = ConsoleChar(glyph, fg, bg, mouseClickKey: key);
        }
      }
    }
    stale = true;
    flush();
  }
}
