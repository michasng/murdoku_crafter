import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:murdoku_crafter/src/view/index.dart';

const _viewSize = Size(400, 300);

class _TransformingProbe extends StatefulWidget {
  const _TransformingProbe(this.record);

  final void Function(bool isTransforming) record;

  @override
  State<_TransformingProbe> createState() => _TransformingProbeState();
}

class _TransformingProbeState extends State<_TransformingProbe> {
  ViewTransformScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = ViewTransformScope.maybeOf(context);
    if (identical(scope, _scope)) return;
    _scope?.isTransforming.removeListener(_handleScopeChanged);
    _scope = scope;
    scope?.isTransforming.addListener(_handleScopeChanged);
    _handleScopeChanged();
  }

  @override
  void dispose() {
    _scope?.isTransforming.removeListener(_handleScopeChanged);
    super.dispose();
  }

  void _handleScopeChanged() =>
      widget.record(_scope?.isTransforming.value ?? false);

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  group('TransformableView', () {
    late List<Offset> pointedAt;
    late List<bool> isTransforming;
    late List<Offset> tappedAt;

    setUp(() {
      pointedAt = [];
      isTransforming = [];
      tappedAt = [];
    });

    Widget buildChild() => Stack(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) => tappedAt.add(details.localPosition),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) => pointedAt.add(event.localPosition),
            child: const SizedBox.expand(),
          ),
        ),
        _TransformingProbe(isTransforming.add),
      ],
    );

    Future<void> showView(
      WidgetTester tester, {
      Widget? child,
      ViewTransformController? controller,
      Size Function(Size slotSize)? contentSizeFor,
      bool singlePointerPan = false,
      Size size = _viewSize,
    }) => tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(
            size: size,
            child: TransformableView(
              controller: controller,
              contentSizeFor: contentSizeFor,
              singlePointerPan: singlePointerPan,
              child: child ?? buildChild(),
            ),
          ),
        ),
      ),
    );

    Future<void> scroll(
      WidgetTester tester,
      Offset scrollDelta, {
      Offset position = const Offset(200, 150),
      PointerDeviceKind kind = PointerDeviceKind.mouse,
    }) => tester.sendEventToBinding(
      PointerScrollEvent(
        position: position,
        scrollDelta: scrollDelta,
        kind: kind,
      ),
    );

    testWidgets('when the wheel scrolls, then the content scales toward the '
        'cursor', (tester) async {
      const focalPoint = Offset(100, 150);
      await showView(tester);

      await scroll(tester, const Offset(0, -100), position: focalPoint);
      await tester.pump();
      await tester.tapAt(focalPoint + const Offset(30, 0));
      await tester.pump();

      expect(pointedAt.last.dx, closeTo(125, 0.01));
      expect(pointedAt.last.dy, closeTo(150, 0.01));
    });

    testWidgets('given the maximum scale, when the wheel keeps scrolling, '
        'then the content stops scaling', (tester) async {
      await showView(tester);

      for (var notch = 0; notch < 10; notch++) {
        await scroll(tester, const Offset(0, -100));
      }
      await tester.pump();
      await tester.tapAt(const Offset(230, 150));
      await tester.pump();
      expect(pointedAt.last.dx, closeTo(215, 0.01));

      await scroll(tester, const Offset(0, -100));
      await tester.pump();
      await tester.tapAt(const Offset(230, 150));
      await tester.pump();
      expect(pointedAt.last.dx, closeTo(215, 0.01));
    });

    testWidgets('when the trackpad swipes, then the content moves', (
      tester,
    ) async {
      await showView(tester);

      await scroll(
        tester,
        const Offset(30, 10),
        kind: PointerDeviceKind.trackpad,
      );
      await tester.pump();
      await tester.tapAt(const Offset(100, 150));
      await tester.pump();

      expect(pointedAt.last.dx, closeTo(130, 0.01));
      expect(pointedAt.last.dy, closeTo(160, 0.01));
    });

    testWidgets('when the trackpad pinches, then the content scales toward '
        'the cursor', (tester) async {
      await showView(tester);

      await tester.sendEventToBinding(
        const PointerScaleEvent(position: Offset(100, 150), scale: 1.5),
      );
      await tester.pump();
      await tester.tapAt(const Offset(130, 150));
      await tester.pump();

      expect(pointedAt.last.dx, closeTo(120, 0.01));
      expect(pointedAt.last.dy, 150);
    });

    testWidgets('when the trackpad swipes and pinches in one gesture, then '
        'the swipe pans and the pinch scales around the gesture start', (
      tester,
    ) async {
      await showView(tester);
      final gesture = await tester.startGesture(
        const Offset(200, 150),
        kind: PointerDeviceKind.trackpad,
      );
      await gesture.panZoomUpdate(
        const Offset(200, 150),
        pan: const Offset(30, 0),
      );
      await tester.pump();
      expect(isTransforming.last, true);

      // The pan offsets of a scaling trackpad gesture only describe the
      // platform's zoom pivot; they must not move the content.
      await gesture.panZoomUpdate(
        const Offset(200, 150),
        pan: const Offset(80, 0),
        scale: 1.5,
      );
      await gesture.panZoomEnd();
      await tester.pump();
      expect(isTransforming.last, false);

      await tester.tapAt(const Offset(230, 150));
      await tester.pump();
      expect(pointedAt.last.dx, closeTo(190, 0.01));
      expect(pointedAt.last.dy, closeTo(150, 0.01));
    });

    testWidgets('when dragged with the right button, then the content moves '
        'and the gesture is reported', (tester) async {
      await showView(tester);

      final gesture = await tester.startGesture(
        const Offset(200, 150),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await tester.pump();
      expect(isTransforming, [false, true]);
      expect(
        tester
            .widget<MouseRegion>(
              find.descendant(
                of: find.byType(TransformableView),
                matching: find.byType(MouseRegion),
              ),
            )
            .cursor,
        SystemMouseCursors.grabbing,
      );

      await gesture.moveBy(const Offset(-50, 0));
      await gesture.up();
      await tester.pump();
      expect(isTransforming.last, false);
      expect(
        tester
            .widget<MouseRegion>(
              find.descendant(
                of: find.byType(TransformableView),
                matching: find.byType(MouseRegion),
              ),
            )
            .cursor,
        MouseCursor.defer,
      );

      await tester.tapAt(const Offset(100, 150));
      await tester.pump();
      expect(pointedAt.last.dx, closeTo(150, 0.01));
      expect(pointedAt.last.dy, closeTo(150, 0.01));
    });

    testWidgets('when dragged with the middle button, then the content '
        'moves', (tester) async {
      await showView(tester);

      final gesture = await tester.startGesture(
        const Offset(200, 150),
        kind: PointerDeviceKind.mouse,
        buttons: kMiddleMouseButton,
      );
      await gesture.moveBy(const Offset(0, -60));
      await gesture.up();
      await tester.pump();

      await tester.tapAt(const Offset(100, 150));
      await tester.pump();
      expect(pointedAt.last.dx, 100);
      expect(pointedAt.last.dy, closeTo(210, 0.01));
    });

    testWidgets('when dragged with the left button or one finger, then the '
        'view stays put', (tester) async {
      await showView(tester);

      final mouse = await tester.startGesture(
        const Offset(100, 150),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(100, 0));
      await mouse.up();
      final finger = await tester.startGesture(const Offset(100, 150));
      await finger.moveBy(const Offset(100, 0));
      await finger.up();
      await tester.pump();

      expect(isTransforming, [false]);
      await tester.tapAt(const Offset(100, 150));
      await tester.pump();
      expect(pointedAt.last, const Offset(100, 150));
    });

    group('given singlePointerPan is enabled', () {
      testWidgets('when dragged with the left button, then the content moves '
          'and the gesture is reported', (tester) async {
        await showView(tester, singlePointerPan: true);

        final gesture = await tester.startGesture(
          const Offset(200, 150),
          kind: PointerDeviceKind.mouse,
          buttons: kPrimaryButton,
        );
        await tester.pump();
        expect(isTransforming, [false, true]);

        await gesture.moveBy(const Offset(-50, 20));
        await gesture.up();
        await tester.pump();
        expect(isTransforming.last, false);

        await tester.tapAt(const Offset(100, 150));
        await tester.pump();
        expect(pointedAt.last.dx, closeTo(150, 0.01));
        expect(pointedAt.last.dy, closeTo(130, 0.01));
      });

      testWidgets('when dragged with one finger, then the content moves and '
          'the gesture is reported', (tester) async {
        await showView(tester, singlePointerPan: true);

        final finger = await tester.startGesture(const Offset(200, 150));
        await tester.pump();
        expect(isTransforming, [false, true]);

        await finger.moveBy(const Offset(-40, 30));
        await finger.up();
        await tester.pump();
        expect(isTransforming.last, false);

        await tester.tapAt(const Offset(100, 150));
        await tester.pump();
        expect(pointedAt.last.dx, closeTo(140, 0.01));
        expect(pointedAt.last.dy, closeTo(120, 0.01));
      });

      testWidgets('when a second finger lands during a single-finger drag, '
          'then pinching scales without double-panning', (tester) async {
        final controller = ViewTransformController();
        addTearDown(controller.dispose);
        await showView(tester, controller: controller, singlePointerPan: true);

        final first = await tester.startGesture(const Offset(100, 150));
        final second = await tester.startGesture(const Offset(300, 150));
        await first.moveBy(const Offset(20, 0));
        await second.moveBy(const Offset(20, 0));
        await tester.pump();

        expect(controller.value.pan.dx, closeTo(20, 0.5));
        expect(controller.value.scale, closeTo(1.0, 0.01));

        await first.up();
        await second.up();
        await tester.pump();
      });
    });

    testWidgets('when the mouse is clicked with slight drift, then the '
        'child tap fires anyway', (tester) async {
      await showView(tester);

      final mouse = await tester.startGesture(
        const Offset(100, 150),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(3, 3));
      await mouse.up();
      await tester.pump();

      expect(tappedAt, [const Offset(103, 153)]);
      expect(isTransforming, [false]);
    });

    testWidgets('given a drifting mouse click, when a second pointer lands, '
        'then both child taps are rejected', (tester) async {
      await showView(tester);

      final mouse = await tester.startGesture(
        const Offset(100, 150),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(3, 3));
      final finger = await tester.startGesture(const Offset(300, 150));
      await tester.pump();
      expect(isTransforming.last, true);

      await mouse.up();
      await finger.up();
      await tester.pump();

      expect(tappedAt, isEmpty);
      expect(isTransforming.last, false);
    });

    testWidgets('given two fingers, when they pinch, then the content scales '
        'and the gesture is reported', (tester) async {
      await showView(tester);

      final first = await tester.startGesture(const Offset(100, 150));
      final second = await tester.startGesture(const Offset(300, 150));
      await first.moveBy(const Offset(-40, 0));
      await second.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(isTransforming.last, true);

      await tester.tapAt(const Offset(230, 150));
      await tester.pump();
      expect(pointedAt.last.dx, closeTo(200 + 30 / 1.4, 0.1));
      expect(pointedAt.last.dy, closeTo(150, 0.01));

      await first.up();
      await second.up();
      await tester.pump();
      expect(isTransforming.last, false);
    });

    testWidgets('given a second pointer, then the gesture is reported '
        'before either pointer moves', (tester) async {
      await showView(tester);

      final first = await tester.startGesture(const Offset(100, 150));
      await tester.pump();
      expect(isTransforming.last, false);

      final second = await tester.startGesture(const Offset(300, 150));
      await tester.pump();
      expect(isTransforming.last, true);

      await first.up();
      await second.up();
      await tester.pump();
      expect(isTransforming.last, false);
    });

    testWidgets('when the content is panned off the view, then a strip stays '
        'visible', (tester) async {
      const content = Key('content');
      await showView(tester, child: SizedBox.expand(key: content));

      final gesture = await tester.startGesture(
        const Offset(200, 150),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await gesture.moveBy(const Offset(100000, 0));
      await gesture.up();
      await tester.pump();

      expect(tester.getRect(find.byKey(content)).left, closeTo(352, 0.5));
    });

    testWidgets('given smaller content, when panned, then the strip is '
        'measured on the content', (tester) async {
      const content = Key('content');
      await showView(
        tester,
        child: SizedBox.expand(key: content),
        contentSizeFor: (slotSize) => const Size(200, 150),
      );

      final gesture = await tester.startGesture(
        const Offset(200, 150),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await gesture.moveBy(const Offset(100000, 0));
      await gesture.up();
      await tester.pump();

      expect(tester.getRect(find.byKey(content)).left, closeTo(252, 0.5));
    });

    testWidgets('when the view shrinks, then the pan is re-clamped', (
      tester,
    ) async {
      const content = Key('content');
      await showView(tester, child: SizedBox.expand(key: content));

      final gesture = await tester.startGesture(
        const Offset(200, 150),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await gesture.moveBy(const Offset(100000, 0));
      await gesture.up();
      await tester.pump();
      expect(tester.getRect(find.byKey(content)).left, closeTo(352, 0.5));

      await showView(
        tester,
        child: SizedBox.expand(key: content),
        size: const Size(200, 300),
      );
      await tester.pumpAndSettle();

      expect(tester.getRect(find.byKey(content)).left, closeTo(152, 0.5));
    });

    testWidgets('when a controller is injected, then it drives the view', (
      tester,
    ) async {
      final controller = ViewTransformController();
      addTearDown(controller.dispose);
      await showView(tester, controller: controller);

      await scroll(
        tester,
        const Offset(0, -100),
        position: const Offset(100, 150),
      );
      await tester.pump();

      expect(controller.value.scale, closeTo(1.2, 0.01));
      expect(controller.value.pan.dx, closeTo(20, 0.01));
      expect(controller.value.pan.dy, 0);

      controller.value = defaultViewTransform;
      await tester.pump();
      await tester.tapAt(const Offset(100, 150));
      await tester.pump();
      expect(pointedAt.last, const Offset(100, 150));
    });
  });
}
