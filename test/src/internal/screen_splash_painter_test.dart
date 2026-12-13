import 'dart:typed_data' show ByteData;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:murdoku_crafter/src/internal/rasterize_widget.dart';
import 'package:murdoku_crafter/src/play/index.dart';

const _screenSize = Size(300, 200);
const _pixelRatio = 1.0;

// The flat red of the splatter's pixels, matching the map art's blood
// fills: red, green, blue and alpha channel.
const _expectedSplashChannels = [0xB0, 0x3A, 0x3A, 0xFF];

// How deep into the screen the test searches for splatter along each edge.
const _edgeBandPixels = 6.0;

void main() {
  group('ScreenSplashPainter', () {
    late ByteData pixels;

    Future<void> rasterizeSplash(WidgetTester tester) async {
      final image = await tester.runAsync(
        () => rasterizeWidget(
          widget: const ScreenSplash(opacity: 1),
          size: _screenSize,
          pixelRatio: _pixelRatio,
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
      var count = 0;
      for (var y = region.top; y < region.bottom; y++) {
        for (var x = region.left; x < region.right; x++) {
          final offset = ((y * _screenSize.width) + x).round() * 4;
          final isSplashRed = [
            for (var channel = 0; channel < 4; channel++)
              pixels.getUint8(offset + channel) ==
                  _expectedSplashChannels[channel],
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

      final width = _screenSize.width;
      final height = _screenSize.height;
      final edgeBands = [
        Rect.fromLTWH(0, 0, _edgeBandPixels, height),
        Rect.fromLTWH(width - _edgeBandPixels, 0, _edgeBandPixels, height),
        Rect.fromLTWH(0, 0, width, _edgeBandPixels),
        Rect.fromLTWH(0, height - _edgeBandPixels, width, _edgeBandPixels),
      ];
      for (final band in edgeBands) {
        expect(splashPixelCountIn(band), greaterThan(0));
      }
    });

    testWidgets('then the splatter lands in all four screen quadrants', (
      tester,
    ) async {
      await rasterizeSplash(tester);

      final quadrantSize = _screenSize / 2;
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
