import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../map/index.dart';
import '../theme/index.dart';
import '../view/index.dart';
import 'assemble_batch_print_pages.dart';
import 'puzzle_sheet.dart';

const _pageSize = Size(PuzzleSheet.widthPoints, PuzzleSheet.heightPoints);
const _maxDialogWidthPixels = 760.0;
const _maxDialogHeightPixels = 920.0;
const _narrowBreakpointPixels = 600.0;
const _narrowInsetPaddingPixels = 12.0;
const _wideInsetPaddingPixels = 24.0;
const _dialogPaddingPixels = 16.0;
const _sectionSpacingPixels = 12.0;
const _actionSpacingPixels = 8.0;
const _previewPaddingPixels = 12.0;
const _previewCornerRadiusPixels = 12.0;
const _sheetElevationPixels = 2.0;

class PrintPreviewDialog extends StatefulWidget {
  const PrintPreviewDialog({super.key, required this.puzzles});

  final List<Puzzle> puzzles;

  @override
  State<PrintPreviewDialog> createState() => _PrintPreviewDialogState();
}

class _PrintPreviewDialogState extends State<PrintPreviewDialog> {
  final _transformController = ViewTransformController();
  late List<PrintPage> _pages = assembleBatchPrintPages(widget.puzzles);
  var _pageIndex = 0;

  @override
  void didUpdateWidget(PrintPreviewDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.puzzles != oldWidget.puzzles) {
      _pages = assembleBatchPrintPages(widget.puzzles);
      _pageIndex = _pageIndex.clamp(0, _pages.length - 1);
      _transformController.value = defaultViewTransform;
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    setState(() => _pageIndex = index);
    _transformController.value = defaultViewTransform;
  }

  Size _fittedPageSize(Size slotSize) {
    final available = Size(
      max(0, slotSize.width - _previewPaddingPixels * 2),
      max(0, slotSize.height - _previewPaddingPixels * 2),
    );
    return applyBoxFit(BoxFit.contain, _pageSize, available).destination;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final insetPadding = EdgeInsets.all(
      screenWidth < _narrowBreakpointPixels
          ? _narrowInsetPaddingPixels
          : _wideInsetPaddingPixels,
    );
    final theme = Theme.of(context);
    final page = _pages[_pageIndex];
    final pageColorScheme = page.colorScheme;
    final pageTheme = pageColorScheme == null
        ? theme
        : buildTheme(pageColorScheme);
    final firstFrames = AnimatedRoomTextureScope.firstFramesOf(context);

    return Dialog(
      insetPadding: insetPadding,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: _maxDialogWidthPixels,
          maxHeight: _maxDialogHeightPixels,
        ),
        child: Padding(
          padding: const EdgeInsets.all(_dialogPaddingPixels),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _sectionSpacingPixels,
            children: [
              Text('Druckvorschau', style: theme.textTheme.headlineSmall),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(
                      _previewCornerRadiusPixels,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      _previewCornerRadiusPixels,
                    ),
                    child: TransformableView(
                      controller: _transformController,
                      singlePointerPan: true,
                      contentSizeFor: _fittedPageSize,
                      child: Padding(
                        padding: const EdgeInsets.all(_previewPaddingPixels),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: Theme(
                              data: pageTheme,
                              child: RoomTextureScope(
                                images: firstFrames,
                                child: Material(
                                  elevation: _sheetElevationPixels,
                                  color: pageTheme.scaffoldBackgroundColor,
                                  child: page.sheet,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: _actionSpacingPixels,
                children: [
                  IconButton(
                    tooltip: 'Vorherige Seite',
                    onPressed: _pageIndex > 0
                        ? () => _goToPage(_pageIndex - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${_pageIndex + 1} / ${_pages.length}'),
                  IconButton(
                    tooltip: 'Nächste Seite',
                    onPressed: _pageIndex < _pages.length - 1
                        ? () => _goToPage(_pageIndex + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: _actionSpacingPixels,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Abbrechen'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Drucken'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
