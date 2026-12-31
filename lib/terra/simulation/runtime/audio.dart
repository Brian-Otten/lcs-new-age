// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

/// Song order follows MusicModes in the 3.0.2 data. The host plays the
/// supplied recordings. Only the game decides what to play and when.
final class _Soundtrack {
  _Soundtrack(this.session);
  final _Session session;
  static const _names = [
    'titlemode',
    'newgame',
    'basemode',
    'siege',
    'activate',
    'sleepers',
    'stopevil',
    'reviewmode',
    'liberalagenda',
    'disbanded',
    'finances',
    'cartheft',
    'elections',
    'shopping',
    'sitemode',
    'suspicious',
    'alarmed',
    'heavycombat',
    'defense',
    'conquer',
    'carchase',
    'footchase',
    'interrogation',
    'trial',
    'recruiting',
    'dating',
    'newspaper',
    'lacops',
    'newscast',
    'glamshow',
    'anchor',
    'abort',
    'victory',
    'defeat',
    'reaganified',
    'stalinized',
  ];

  int _current = MUSIC_OFF;
  int _previous = MUSIC_OFF;
  bool _enabled = true;
  final _paths = <String>[];

  /// Register the soundtrack in original order, including the loading
  /// frames shown before the title. Playback is owned by the web host.
  void initialize() {
    for (final name in _names) {
      final path = './art/ogg/$name.ogg';
      _paths.add(path);
      session.erase();
      session.textAt(
        12,
        0,
        'Loading Ogg Vorbis music (${_paths.length}/$MUSIC_OFF): $path',
      );
      session.textAt(13, 0, '(with ./art/midi/$name.mid as MIDI fallback)');
      session.refresh();
    }
    session.erase();
    session.refresh();
  }

  bool isEnabled() => _enabled;
  void enableIf(bool value) {
    _enabled = value;
    session.host.volume(value ? .5 : 0);
  }

  void play(int mode) {
    if (_paths.isEmpty) initialize();
    if (mode == MUSIC_CURRENT) return;
    if (mode == MUSIC_RANDOM) mode = session.rng.draw(MUSIC_OFF);
    if (mode == MUSIC_PREVIOUS) mode = _previous;
    if (_current == mode) return;
    _previous = _current;
    _current = mode;
    session.host.music(null);
    if (mode < 0 || mode >= MUSIC_OFF) {
      _current = MUSIC_OFF;
      return;
    }
    session.host.music(_paths[mode]);
    enableIf(_enabled);
  }
}
