import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pdf;
import 'package:printing/printing.dart';

import '../domain/index.dart';
import '../internal/preload_pictures.dart';
import '../internal/rasterize_widget.dart';
import '../map/index.dart';
import 'puzzle_printer.dart';
import 'puzzle_sheet.dart';

const _printDotsPerInch = 300;
const _pointsPerInch = 72;
const _pixelsPerPoint = _printDotsPerInch / _pointsPerInch;
const _noViewMessage = 'No view to render the page in.';
const _encodingFailedMessage = 'The page could not be encoded.';
const _pageSize = Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints);

/// Prints puzzles through the system or browser print dialog, as one
/// rasterized A4 page, including its background, colored with the theme
/// active at print time.
class PrintingPuzzlePrinter implements PuzzlePrinter {
  /// Creates a printer that draws room textures with [textureFrames], skins
  /// with [skinImages] and
  /// colors the page with the theme [activeTheme] returns on every print.
  const PrintingPuzzlePrinter({
    required this.textureFrames,
    required this.skinImages,
    required this.activeTheme,
  });

  /// The frames of each room texture; only the first is printed.
  final Map<RoomTexture, List<ui.Image>> textureFrames;

  /// The image of each skin.
  final Map<Skin, ui.Image> skinImages;

  /// Returns the theme the app is currently colored with.
  final ThemeData Function() activeTheme;

  @override
  Future<void> printPuzzle(Puzzle puzzle) async {
    await preloadPictures();
    final theme = activeTheme();
    final view = ui.PlatformDispatcher.instance.implicitView;
    if (view == null) throw StateError(_noViewMessage);
    final image = await rasterizeWidget(
      widget: MediaQuery(
        data: const MediaQueryData(
          size: _pageSize,
          devicePixelRatio: _pixelsPerPoint,
        ),
        child: Theme(
          data: theme,
          child: RoomTextureScope(
            images: {
              for (final MapEntry(key: texture, value: frames)
                  in textureFrames.entries)
                if (frames.isNotEmpty) texture: frames.first,
            },
            child: SkinScope(
              images: skinImages,
              child: Material(
                color: theme.scaffoldBackgroundColor,
                child: PuzzleSheet(puzzle: puzzle),
              ),
            ),
          ),
        ),
      ),
      size: _pageSize,
      pixelRatio: _pixelsPerPoint,
      view: view,
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) throw StateError(_encodingFailedMessage);
    final document = pdf.Document()
      ..addPage(
        pdf.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pdf.EdgeInsets.zero,
          build: (_) => pdf.Image(
            pdf.MemoryImage(byteData.buffer.asUint8List()),
            fit: pdf.BoxFit.fill,
          ),
        ),
      );
    final documentBytes = await document.save();
    await Printing.layoutPdf(onLayout: (_) => documentBytes, name: puzzle.name);
  }
}
