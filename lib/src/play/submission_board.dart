import 'package:material_ui/material_ui.dart';

import '../connected_textures/index.dart';
import '../domain/index.dart';
import '../internal/verdict_marker.dart';
import '../map/index.dart';
import '../view/index.dart';
import 'blood_splash_cells.dart';
import 'knife_swing.dart';
import 'murderer_to_victim_turns.dart';
import 'play_preview_badge.dart';
import 'play_session_controller.dart';
import 'reveal_timeline.dart';
import 'screen_splash.dart';
import 'submission_result.dart';
import 'submission_result_banner.dart';
import 'victim_fall_turns.dart';

const _mapPaddingPixels = 16.0;

/// The map of a game: reports taps, holds and the hovered cell to the
/// controller, shows the cursor preview of the selected tool at the
/// hovered cell, highlights each character's verdict one after another
/// after a submission, and reveals the murderer once it is correct.
class SubmissionBoard extends StatefulWidget {
  /// Creates the board backed by [controller], panning and zooming the
  /// map through [viewTransformController], that calls [onLeave] to
  /// return to the menu.
  const SubmissionBoard({
    super.key,
    required this.controller,
    required this.viewTransformController,
    required this.onLeave,
  });

  /// Holds the game's progress and the submission result.
  final PlaySessionController controller;

  /// Drives the map's view transform.
  final ViewTransformController viewTransformController;

  /// Returns to the menu.
  final VoidCallback onLeave;

  @override
  State<SubmissionBoard> createState() => _SubmissionBoardState();
}

class _SubmissionBoardState extends State<SubmissionBoard>
    with SingleTickerProviderStateMixin {
  late final _timeline = AnimationController(vsync: this);
  SubmissionResult? _animatedResult;
  RevealTimeline _reveal = const RevealTimeline(
    verdictCount: 0,
    includesMurderScene: false,
  );
  double? _knifeAimTurns;
  double _victimFallTurns = 0;
  Set<CellPosition> _bloodSplashCells = const {};
  CellPosition? _hoveredCell;

  void _hoverCell(CellPosition? cell) => setState(() => _hoveredCell = cell);

  CursorPreview _cursorPreview() => switch (_hoveredCell) {
    null => const NoCursorPreview(),
    final hoveredCell => widget.controller.cursorPreviewAt(hoveredCell),
  };

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onSessionChanged);
  }

  @override
  void didUpdateWidget(SubmissionBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_onSessionChanged);
    widget.controller.addListener(_onSessionChanged);
    _onSessionChanged();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onSessionChanged);
    _timeline.dispose();
    super.dispose();
  }

  void _onSessionChanged() {
    final result = widget.controller.submissionResult;
    if (identical(result, _animatedResult)) return;
    _animatedResult = result;
    if (result == null) {
      _knifeAimTurns = null;
      _victimFallTurns = 0;
      _bloodSplashCells = const {};
      _timeline.reset();
      return;
    }
    final scene = _findMurderScene(result);
    _knifeAimTurns = scene == null
        ? null
        : murdererToVictimTurns(
            murdererCell: scene.murdererCell,
            victimCell: scene.victimCell,
          );
    _victimFallTurns = scene == null
        ? 0
        : victimFallTurns(
            murdererCell: scene.murdererCell,
            victimCell: scene.victimCell,
          );
    final puzzle = widget.controller.puzzle;
    _bloodSplashCells = scene == null
        ? const {}
        : bloodSplashCells(
            // The puzzle's id seeds the pattern so that every game
            // splashes a little differently, yet always the same.
            seed: puzzle.id.hashCode,
            puzzle: puzzle,
            victimCell: scene.victimCell,
          );
    _reveal = RevealTimeline(
      verdictCount: result.verdicts.length,
      includesMurderScene: result.isCorrect,
    );
    _timeline
      ..duration = _reveal.totalDuration
      ..forward(from: 0);
  }

  Duration get _elapsed =>
      (_timeline.duration ?? Duration.zero) * _timeline.value;

  ({CellPosition murdererCell, CellPosition victimCell})? _findMurderScene(
    SubmissionResult result,
  ) {
    final murderer = result.murderer;
    if (!result.isCorrect || murderer == null) return null;
    final placements = widget.controller.placements;
    CellPosition? murdererCell;
    CellPosition? victimCell;
    for (final entry in placements.entries) {
      if (entry.value.id == murderer.id) murdererCell = entry.key;
      if (entry.value.isVictim) victimCell = entry.key;
    }
    if (murdererCell == null || victimCell == null) return null;
    return (murdererCell: murdererCell, victimCell: victimCell);
  }

  Widget _decorate(Character character, double cellSizePixels, Widget token) {
    final result = widget.controller.submissionResult;
    if (result == null) return token;
    final verdictIndex = result.verdicts.indexWhere(
      (verdict) => verdict.character.id == character.id,
    );
    if (verdictIndex < 0) return token;
    final elapsed = _elapsed;
    final verdictProgress = _reveal.verdictProgress(verdictIndex, elapsed);
    final fallProgress = _reveal.victimFallProgress(elapsed);
    final knifeAimTurns = _knifeAimTurns;
    final knifeVisible =
        knifeAimTurns != null && _reveal.knifeWindupProgress(elapsed) > 0;
    return SizedBox.square(
      dimension: cellSizePixels,
      child: Stack(
        // The swinging blade reaches beyond the murderer's cell, and
        // the toppling victim leans over its cell's edge.
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (character.isVictim)
            RotationTransition(
              turns: AlwaysStoppedAnimation(fallProgress * _victimFallTurns),
              child: token,
            )
          else
            token,
          if (verdictProgress > 0)
            Opacity(
              opacity: verdictProgress,
              child: Transform.scale(
                scale: verdictProgress,
                child: VerdictMarker(
                  isCorrect: result.verdicts[verdictIndex].isCorrect,
                  cellSizePixels: cellSizePixels,
                ),
              ),
            ),
          if (result.murderer == character && knifeVisible)
            KnifeSwingPicture(
              sizePixels: cellSizePixels,
              turns: knifeSwingTurns(
                windupProgress: _reveal.knifeWindupProgress(elapsed),
                sweepProgress: _reveal.knifeSweepProgress(elapsed),
                aimTurns: knifeAimTurns,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([widget.controller, _timeline]),
    builder: (context, _) {
      final controller = widget.controller;
      final result = controller.submissionResult;
      final screenSplashOpacity = _reveal.screenSplashOpacity(_elapsed);
      return Column(
        crossAxisAlignment: .stretch,
        children: [
          if (result != null && _timeline.value == _timeline.upperBound)
            SubmissionResultBanner(
              result: result,
              onLeave: widget.onLeave,
              onStartOver: controller.startOver,
              onKeepTrying: controller.keepTrying,
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(_mapPaddingPixels),
              child: Stack(
                children: [
                  TransformableView(
                    controller: widget.viewTransformController,
                    contentSizeFor: (slotSize) => mapViewContentSize(
                      slotSize,
                      columnCount: controller.puzzle.columnCount,
                      rowCount: controller.puzzle.rowCount,
                    ),
                    child: MapView(
                      puzzle: controller.puzzle,
                      placements: controller.placements,
                      candidateMarks: controller.candidateMarks,
                      blockedCells: controller.blockedCells,
                      exclusionMarks: controller.exclusionMarks,
                      bloodSplashCells:
                          _reveal.knifeImpactProgress(_elapsed) > 0
                          ? _bloodSplashCells
                          : const {},
                      hoveredCell: _hoveredCell,
                      cursorPreview: _cursorPreview(),
                      onCellTapped: controller.tapCell,
                      onCellHeld: controller.holdCell,
                      onHoveredCell: _hoverCell,
                      decoratePlacedCharacter: _decorate,
                      objectTexture: const ConnectedObjectTexture(),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: PlayPreviewBadge(controller: controller),
                  ),
                  if (screenSplashOpacity > 0)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ScreenSplash(opacity: screenSplashOpacity),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}
