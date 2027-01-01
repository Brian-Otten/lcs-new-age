import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:lcs_new_age/terra/console_view.dart';
import 'package:lcs_new_age/terra/terminal.dart';
import 'package:lcs_new_age/utils/game_options.dart';

@JS('terraHost.start')
external void _start(JSFunction draw, JSFunction status);

@JS('terraHost.input')
external void _input(int key, bool repeat);

@JS('terraHost.click')
external void _click(int key);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Hover only over shortcuts explicitly offered by the campaign.
  gameOptions.mouseInput = true;
  runApp(
    const MaterialApp(
      title: 'Terra Vitae',
      debugShowCheckedModeBanner: false,
      home: _Game(),
    ),
  );
}

class _Game extends StatefulWidget {
  const _Game();

  @override
  State<_Game> createState() => _GameState();
}

class _GameState extends State<_Game> {
  // dart2js disallows tear-offs of external JS members.
  late final _terminal = TerraConsole(
    // ignore: unnecessary_lambdas
    (key, repeat) => _input(key, repeat),
    // ignore: unnecessary_lambdas
    onChoice: (key) => _click(key),
  );
  late final _view = TerraConsoleView(_terminal);
  String? _message = 'Loading Terra Vitae…';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _view.requestFocus();
      _start(_draw.toJS, _status.toJS);
    });
  }

  void _draw(JSUint8Array bytes, int position, JSInt16Array? choices) {
    if (!mounted) return;
    if (_message != null) setState(() => _message = null);
    _terminal.render(bytes.toDart, position, choices?.toDart);
  }

  void _status(String message) {
    if (mounted) setState(() => _message = message.isEmpty ? null : message);
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      _view,
      if (_message != null)
        ColoredBox(
          color: Colors.black,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'SourceCodePro',
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
