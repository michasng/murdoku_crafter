import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

void main() {
  group('IronSwordSwingPicture', () {
    const cellSize = 80.0;

    Future<void> pumpSword(
      WidgetTester tester, {
      required IronSwordHand hand,
      required double turns,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox.square(
              dimension: cellSize,
              child: Center(
                child: IronSwordSwingPicture(
                  sizePixels: cellSize,
                  turns: turns,
                  hand: hand,
                ),
              ),
            ),
          ),
        ),
      );
    }

    Offset cellTopLeft(WidgetTester tester) => tester.getTopLeft(
      find
          .ancestor(
            of: find.byType(IronSwordSwingPicture),
            matching: find.byType(SizedBox),
          )
          .first,
    );

    RenderBox swordBox(WidgetTester tester) =>
        tester.renderObject<RenderBox>(find.byType(IronSwordPicture));

    group('given the right hand', () {
      testWidgets('when upright, then the pommel anchors at the right hand '
          'and the sprite is unflipped', (tester) async {
        await pumpSword(tester, hand: IronSwordHand.right, turns: 0);

        final box = swordBox(tester);
        final pommel = box.localToGlobal(const Offset(0, cellSize));
        final tip = box.localToGlobal(const Offset(cellSize, 0));
        final spriteTopLeft = box.localToGlobal(Offset.zero);
        final expectedHand = cellTopLeft(tester) + const Offset(70, -5);

        expect(pommel, offsetMoreOrLessEquals(expectedHand, epsilon: 0.01));
        expect(tip.dx, closeTo(pommel.dx, 0.01));
        expect(tip.dy, lessThan(pommel.dy));
        expect(spriteTopLeft.dx, lessThan(pommel.dx));
      });

      testWidgets('when turned east, then the blade points right from the '
          'right hand', (tester) async {
        await pumpSword(tester, hand: IronSwordHand.right, turns: 0.25);

        final box = swordBox(tester);
        final pommel = box.localToGlobal(const Offset(0, cellSize));
        final tip = box.localToGlobal(const Offset(cellSize, 0));
        final expectedHand = cellTopLeft(tester) + const Offset(70, -5);

        expect(pommel, offsetMoreOrLessEquals(expectedHand, epsilon: 0.01));
        expect(tip.dx, greaterThan(pommel.dx));
        expect(tip.dy, closeTo(pommel.dy, 0.01));
      });
    });

    group('given the left hand', () {
      testWidgets('when upright, then the pommel anchors at the left hand '
          'and the sprite is mirrored horizontally', (tester) async {
        await pumpSword(tester, hand: IronSwordHand.left, turns: 0);

        final box = swordBox(tester);
        final pommel = box.localToGlobal(const Offset(0, cellSize));
        final tip = box.localToGlobal(const Offset(cellSize, 0));
        final spriteTopLeft = box.localToGlobal(Offset.zero);
        final expectedHand = cellTopLeft(tester) + const Offset(10, -5);

        expect(pommel, offsetMoreOrLessEquals(expectedHand, epsilon: 0.01));
        expect(tip.dx, closeTo(pommel.dx, 0.01));
        expect(tip.dy, lessThan(pommel.dy));
        expect(spriteTopLeft.dx, greaterThan(pommel.dx));
      });

      testWidgets('when turned west, then the blade points left from the '
          'left hand', (tester) async {
        await pumpSword(tester, hand: IronSwordHand.left, turns: -0.25);

        final box = swordBox(tester);
        final pommel = box.localToGlobal(const Offset(0, cellSize));
        final tip = box.localToGlobal(const Offset(cellSize, 0));
        final expectedHand = cellTopLeft(tester) + const Offset(10, -5);

        expect(pommel, offsetMoreOrLessEquals(expectedHand, epsilon: 0.01));
        expect(tip.dx, lessThan(pommel.dx));
        expect(tip.dy, closeTo(pommel.dy, 0.01));
      });
    });
  });
}
