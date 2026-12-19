import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/host_scaffold.dart';
import '../helpers/test_app.dart';

void main() {
  // A list row opens through OpenContainer, which fills the moving page with
  // the page colour to hide the row below. A wallpaper makes that colour
  // transparent, so nothing is hidden and both pages show until the end.
  ThemeData transparentTheme() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4));
    return ThemeData(
      colorScheme: scheme.copyWith(
        surface: scheme.surface.withValues(alpha: 0),
        surfaceContainer: scheme.surfaceContainer.withValues(alpha: 0),
      ),
    );
  }

  Future<void> pumpTile(WidgetTester tester, {ThemeData? theme}) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      HostApp(
        theme: theme,
        home: ViewScope(
          size: const Size(1200, 800),
          isMobile: true,
          child: HostScaffold(
            body: OpenContainer<dynamic>(
              closedBuilder: (context, action) => GestureDetector(
                onTap: action,
                child: const SizedBox(height: 48, child: Text('tile')),
              ),
              openBuilder: (context, close) => const Text('page'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a transparent page surface opens a tile without the morph', (
    tester,
  ) async {
    await pumpTile(tester, theme: transparentTheme());

    await tester.tap(find.text('tile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final early = tester.getTopLeft(find.text('page'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('page')), early);
  });

  testWidgets('an opaque page surface still morphs the tile open', (
    tester,
  ) async {
    await pumpTile(tester);

    await tester.tap(find.text('tile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final early = tester.getTopLeft(find.text('page'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('page')), isNot(early));
  });
}
