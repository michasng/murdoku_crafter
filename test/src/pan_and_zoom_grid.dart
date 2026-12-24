import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

import 'grid_rect_of.dart';

Future<void> panAndZoomGrid(WidgetTester tester, Finder staysFixed) async {
  const panByPixels = Offset(-100, 0);
  final fixedTopRight = tester.getTopRight(staysFixed);
  final rectBeforePan = mapRectOf(tester);

  final pan = await tester.startGesture(
    mapRectOf(tester).topLeft,
    kind: PointerDeviceKind.mouse,
    buttons: kSecondaryButton,
  );
  await pan.moveBy(panByPixels);
  await pan.up();
  await tester.pump();

  expect(
    mapRectOf(tester).left,
    closeTo(rectBeforePan.left + panByPixels.dx, 0.01),
  );
  expect(tester.getTopRight(staysFixed), fixedTopRight);

  final rectAfterPan = mapRectOf(tester);
  await tester.sendEventToBinding(
    PointerScrollEvent(
      position: mapRectOf(tester).center,
      scrollDelta: const Offset(0, -100),
    ),
  );
  await tester.pump();

  expect(mapRectOf(tester), isNot(rectAfterPan));
  expect(tester.getTopRight(staysFixed), fixedTopRight);
}
