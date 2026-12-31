// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// Terra Vitae's CPC data is column-major and has four bytes per cell.
/// Work in the original arrays to avoid thousands of per-cell allocations.
final class _Pictures {
  _Pictures(this.bytes, {bool movie = false}) {
    final header = ByteData.sublistView(bytes);
    count = header.getInt32(0, Endian.little);
    width = header.getInt32(4, Endian.little);
    height = header.getInt32(8, Endian.little);
    stride = movie ? 25 : height;
    size = (movie ? 80 : width) * stride * 4;
    if (count < 0 ||
        width <= 0 ||
        height <= 0 ||
        width > 80 ||
        height > 25 ||
        end > bytes.length) {
      throw const FormatException('Invalid picture dimensions.');
    }
  }
  final Uint8List bytes;
  late final int count, width, height, stride, size;
  int get end => 12 + count * size;
  int offset(int index, int x, int y) =>
      12 + index * size + 4 * (x * stride + y);
}

extension _Graphics on TerraSimulation {
  _Pictures _sheet(String path, {bool movie = false}) {
    final bytes = content['art/$path'];
    if (bytes == null) throw FormatException('Missing picture file $path');
    return _Pictures(bytes, movie: movie);
  }

  void loadGraphics() {
    bigLetters = _sheet('largecap.cpc');
    newsTops = _sheet('newstops.cpc');
    newsPic = _sheet('newspic.cpc');
  }

  void drawCell(_Pictures sheet, int picture, int x, int y) {
    final i = sheet.offset(picture, x, y);
    final bytes = sheet.bytes;
    setColor(bytes[i + 1], bytes[i + 2], bytes[i + 3] != 0);
    addChar(bytes[i]);
  }

  /// CMV uses full screen storage even for scenes drawn in a smaller
  /// window. End times are inclusive. Skipping shows the last frame.
  Future<void> playMovie(String file, int x, int y) async {
    final sheet = _sheet(file, movie: true);
    final frames = ByteData.sublistView(sheet.bytes, sheet.end);
    final count = frames.getInt32(0, Endian.little);
    var finalFrame = 0;
    var timer = 0;
    bool more;
    do {
      alarmSet(10);
      more = false;
      bool drew = false;
      for (int f = 0; f < count; f++) {
        final pos = 4 + 18 * f;
        final stop = frames.getInt32(pos + 6, Endian.little);
        if (stop >= finalFrame) finalFrame = stop;
        if (stop < timer) continue;
        more = true;
        if (frames.getInt32(pos + 2, Endian.little) > timer) continue;
        final pic = frames.getInt16(pos, Endian.little);
        if (pic < 0) continue;
        final overlay = (frames.getUint16(pos + 16, Endian.little) & 1) != 0;
        for (int fx = 0; fx < sheet.width && fx + x < 80; fx++) {
          for (int fy = 0; fy < sheet.height && fy + y < 25; fy++) {
            final ch = sheet.bytes[sheet.offset(pic, fx, fy)];
            if (overlay && (ch == Key.space || ch == 0)) continue;
            move(fy + y, fx + x);
            drawCell(sheet, pic, fx, fy);
          }
        }
        drew = true;
      }
      if (drew) refresh();
      timer++;
      await alarmWait();
      final key = checkKey();
      // Repeated skip keys must never rewind a movie that just finished.
      if (timer < finalFrame &&
          (key == Key.x || key == ENTER || key == ESC || key == SPACEBAR)) {
        timer = finalFrame;
      }
    } while (more);
  }
}
