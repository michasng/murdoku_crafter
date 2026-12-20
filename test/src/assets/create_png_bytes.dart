import 'dart:typed_data';
import 'dart:ui' as ui;

const _defaultColor = ui.Color(0xFF336699);

Future<Uint8List> createPngBytes(
  int width,
  int height, {
  ui.Color color = _defaultColor,
}) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes == null ? Uint8List(0) : bytes.buffer.asUint8List();
}
