import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lcs_new_age/engine/console_widget.dart';
import 'package:lcs_new_age/terra/terminal.dart';

class TerraConsoleView extends StatelessWidget {
  TerraConsoleView(this.terminal, {super.key})
    : _view = ConsoleWidget(
        terminal,
        key: ConsoleWidget.globalKey,
        captureTab: true,
      );

  final TerraConsole terminal;
  final ConsoleWidget _view;

  void requestFocus() => _view.requestFocus();

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    // On mobile the hidden text editor owns focus. Forward navigation
    // before Flutter uses it to move the caret or tab out of the game.
    // The desktop console handles these events itself before they bubble.
    onKeyEvent: (node, event) {
      const navigation = [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.pageUp,
        LogicalKeyboardKey.pageDown,
        LogicalKeyboardKey.tab,
        LogicalKeyboardKey.escape,
      ];
      if (!navigation.contains(event.logicalKey)) return KeyEventResult.ignored;
      terminal.keyEvent(event);
      return KeyEventResult.handled;
    },
    child: _view,
  );
}
