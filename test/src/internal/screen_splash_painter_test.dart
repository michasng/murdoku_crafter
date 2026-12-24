import 'dart:typed_data' show ByteData;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/rasterize_widget.dart';
import 'package:murdoku_crafter/src/play/index.dart';

void main() {
  group('ScreenSplashPainter', () {
    const screenSize = Size(300, 200);
    late ByteData pixels;

    Future<void> rasterizeSplash(WidgetTester tester) async {
      final image = await tester.runAsync(
        () => rasterizeWidget(
          widget: const ScreenSplash(opacity: 1),
          size: screenSize,
          pixelRatio: 1,
          view: tester.view,
        ),
      );
      final bytes = await tester.runAsync<ByteData?>(
        () async => image == null
            ? null
            : await image.toByteData(format: ImageByteFormat.rawRgba),
      );
      pixels = bytes!;
    }

    int splashPixelCountIn(Rect region) {
      // The flat red of the splatter's pixels, matching the grid art's blood
      // fills: red, green, blue and alpha channel.
      const expectedSplashChannels = [0xB0, 0x3A, 0x3A, 0xFF];
      var count = 0;
      for (var y = region.top; y < region.bottom; y++) {
        for (var x = region.left; x < region.right; x++) {
          final offset = ((y * screenSize.width) + x).round() * 4;
          final isSplashRed = [
            for (var channel = 0; channel < 4; channel++)
              pixels.getUint8(offset + channel) ==
                  expectedSplashChannels[channel],
          ].every((matches) => matches);
          if (isSplashRed) count++;
        }
      }
      return count;
    }

    testWidgets('then the splatter reaches all four screen edges', (
      tester,
    ) async {
      await rasterizeSplash(tester);

      // How deep into the screen the test searches for splatter along each edge.
      const edgeBandPixels = 6.0;
      final width = screenSize.width;
      final height = screenSize.height;
      final edgeBands = [
        Rect.fromLTWH(0, 0, edgeBandPixels, height),
        Rect.fromLTWH(width - edgeBandPixels, 0, edgeBandPixels, height),
        Rect.fromLTWH(0, 0, width, edgeBandPixels),
        Rect.fromLTWH(0, height - edgeBandPixels, width, edgeBandPixels),
      ];
      for (final band in edgeBands) {
        expect(splashPixelCountIn(band), greaterThan(0));
      }
    });

    testWidgets('then the splatter lands in all four screen quadrants', (
      tester,
    ) async {
      await rasterizeSplash(tester);

      final quadrantSize = screenSize / 2;
      for (final quadrant in [
        Offset.zero & quadrantSize,
        Offset(quadrantSize.width, 0) & quadrantSize,
        Offset(0, quadrantSize.height) & quadrantSize,
        Offset(quadrantSize.width, quadrantSize.height) & quadrantSize,
      ]) {
        expect(splashPixelCountIn(quadrant), greaterThan(0));
      }
    });
  });
}
