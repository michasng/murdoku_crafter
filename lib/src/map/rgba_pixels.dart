import 'dart:typed_data';

const _bytesPerPixel = 4;

final class RgbaPixels {
  RgbaPixels({required this.width, required this.height, required this.bytes})
    : assert(width > 0 && height > 0),
      assert(bytes.length == width * height * _bytesPerPixel);

  final int width;

  final int height;

  // Straight (unpremultiplied) RGBA bytes in row-major order.
  final Uint8List bytes;
}
