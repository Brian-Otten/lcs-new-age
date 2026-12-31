import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/map_editor/editor_tools.dart';
import 'package:lcs_new_age/map_editor/map_canvas.dart';
import 'package:lcs_new_age/map_editor/map_editor_controller.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';

void main() {
  late MapEditorController editor;

  Future<void> mount(WidgetTester tester) async {
    editor = MapEditorController(SiteType.bank)
      ..newBlankMap()
      ..selectBrush(
        terrainBrushes.firstWhere((b) => b.kind == TerrainKind.wall),
      );
    final transform = TransformationController();
    addTearDown(editor.dispose);
    addTearDown(transform.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 700,
            height: 230,
            child: MapCanvas(editor, transform),
          ),
        ),
      ),
    );
  }

  testWidgets('entering preview disables painting until preview ends', (
    tester,
  ) async {
    await mount(tester);
    final point =
        tester.getTopLeft(find.byType(MapCanvas)) + const Offset(105, 65);
    editor.enterPreview();
    await tester.pump();
    await tester.tapAt(point);
    await tester.pump();
    expect(levelMap[10][6][0].wall, isFalse);
    expect(editor.canUndo, isFalse);

    editor.exitPreview();
    await tester.pump();
    await tester.tapAt(point);
    await tester.pump();
    expect(levelMap[10][6][0].wall, isTrue);
    expect(editor.canUndo, isTrue);
  });

  testWidgets('switching tools updates viewer pan and zoom permissions', (
    tester,
  ) async {
    await mount(tester);
    InteractiveViewer viewer() =>
        tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    expect(viewer().panEnabled, isFalse);
    editor.selectTool(EditorTool.pan);
    await tester.pump();
    expect(viewer().panEnabled, isTrue);
    expect(viewer().scaleEnabled, isTrue);
    editor.selectTool(EditorTool.pencil);
    await tester.pump();
    expect(viewer().panEnabled, isFalse);
    expect(viewer().scaleEnabled, isFalse);
  });
}
