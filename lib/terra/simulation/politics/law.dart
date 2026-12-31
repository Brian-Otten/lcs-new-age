// Terra Vitae 3.0.2 for New Age. See terra/AUTHORS and terra/COPYING.
part of '../../simulation.dart';

class LawDescription {
  // Default constructor
  LawDescription(this.game);
  final TerraSimulation game;

  List<String> lawtext = List<String>.filled(5, '');
  String defeatLawtext = '';
  int alignment = 0;

  // Adds the lawtext to the screen
  void addlawtext(bool gameover) {
    // Set the appropriate color, then add the appropriate text
    if (gameover) {
      game.setAlignmentColor(ALIGN_ARCHCONSERVATIVE, true);
      game.addText(defeatLawtext);
    } else {
      game.setAlignmentColor(alignment, true);
      game.addText(lawtext[alignment + 2]);
    }
  }

  // Set law's alignment
  void changealignment(int align) {
    alignment = align;
  }

  // Set law's text for an alignment
  void setlawtext(int align, String text) {
    if (align == -3) {
      defeatLawtext = text;
    } else {
      lawtext[align + 2] = text;
    }
  }
}
