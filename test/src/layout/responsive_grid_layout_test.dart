import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/layout/index.dart';

void main() {
  group('ResponsiveGridLayout', () {
    const gridKey = Key('grid');
    const menuKey = Key('menu');

    Future<void> showLayout(WidgetTester tester, {required Size size}) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveGridLayout(
              grid: const SizedBox.expand(key: gridKey),
              menuBuilder: (context, scrollController, header) => ListView(
                controller: scrollController,
                children: [
                  ?header,
                  const Text('Menu', key: menuKey),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    group('given a wide window', () {
      testWidgets('then the menu is shown and not in a sheet', (tester) async {
        await showLayout(tester, size: const Size(1200, 800));

        expect(find.byKey(menuKey), findsOneWidget);
        expect(find.byType(DraggableScrollableSheet), findsNothing);
      });
    });

    group('given a narrow window', () {
      testWidgets('then the menu is in a sheet', (tester) async {
        await showLayout(tester, size: const Size(400, 800));

        expect(
          find.descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byKey(menuKey),
          ),
          findsOneWidget,
        );
      });
    });
  });
}
