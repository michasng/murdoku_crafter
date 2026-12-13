import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/layout/index.dart';

void main() {
  group('ResponsiveMapLayout', () {
    const mapKey = Key('map');
    const menuKey = Key('menu');

    Future<void> showLayout(WidgetTester tester, {required Size size}) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResponsiveMapLayout(
              map: const SizedBox.expand(key: mapKey),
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
      testWidgets('then the menu is beside the map and not in a sheet', (
        tester,
      ) async {
        await showLayout(tester, size: const Size(1200, 800));

        expect(
          tester.getRect(find.byKey(menuKey)).right,
          lessThanOrEqualTo(tester.getRect(find.byKey(mapKey)).left),
        );
        expect(find.byType(DraggableScrollableSheet), findsNothing);
      });
    });

    group('given a narrow window', () {
      testWidgets('then the menu is in a sheet below the map', (tester) async {
        await showLayout(tester, size: const Size(400, 800));

        expect(
          find.descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byKey(menuKey),
          ),
          findsOneWidget,
        );
        expect(
          tester.getRect(find.byKey(menuKey)).top,
          greaterThanOrEqualTo(tester.getRect(find.byKey(mapKey)).bottom),
        );
      });
    });
  });
}
