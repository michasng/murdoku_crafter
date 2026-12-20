import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/verdict_marker.dart';
import '../map/index.dart';
import '../view/index.dart';
import 'blood_splash_cells.dart';
import 'iron_sword_swing.dart';
import 'play_preview_badge.dart';
import 'play_session_controller.dart';
import 'reveal_timeline.dart';
import 'screen_splash.dart';
import 'submission_result.dart';
import 'submission_result_banner.dart';
import 'victim_fall_turns.dart';

const _mapPaddingPixels = 16.0;

class SubmissionBoard extends StatefulWidget {
  const SubmissionBoard({
    super.key,
    required this.controller,
    required this.viewTransformController,
    required this.onLeave,
  });

  final PlaySessionController controller;

  final ViewTransformController viewTransformController;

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
  double? _ironSwordAimTurns;
  IronSwordHand? _ironSwordHand;
  double _victimFallTurns = 0;
  Set<CellPosition> _bloodSplashCells = const {};
  CellPosition? _hoveredCell;

  void _hoverCell(CellPosition? cell) => setState(() => _hoveredCell = cell);

  CursorPreview _cursorPreview() => switch (_hoveredCell) {
    null => CursorPreview.none,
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
      _ironSwordAimTurns = null;
      _ironSwordHand = null;
      _victimFallTurns = 0;
      _bloodSplashCells = const {};
      _timeline.reset();
      return;
    }
    final scene = _findMurderScene(result);
    _ironSwordAimTurns = scene == null
        ? null
        : ironSwordAimTurns(
            murdererCell: scene.murdererCell,
            victimCell: scene.victimCell,
          );
    _ironSwordHand = scene == null
        ? null
        : ironSwordHandFor(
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

  ({bool isCorrect, double progress})? _verdictFor(Character character) {
    final result = widget.controller.submissionResult;
    if (result == null) return null;
    final verdictIndex = result.verdicts.indexWhere(
      (verdict) => verdict.character.id == character.id,
    );
    if (verdictIndex < 0) return null;
    final progress = _reveal.verdictProgress(verdictIndex, _elapsed);
    if (progress <= 0) return null;
    return (
      isCorrect: result.verdicts[verdictIndex].isCorrect,
      progress: progress,
    );
  }

  Widget _buildVerdictMarker({
    required bool isCorrect,
    required double progress,
    required double cellSizePixels,
  }) => Opacity(
    opacity: progress,
    child: Transform.scale(
      scale: progress,
      child: VerdictMarker(
        isCorrect: isCorrect,
        cellSizePixels: cellSizePixels,
      ),
    ),
  );

  Widget? _buildUnderlay(Character character, double cellSizePixels) {
    final verdict = _verdictFor(character);
    if (verdict == null || !verdict.isCorrect) return null;
    return _buildVerdictMarker(
      isCorrect: true,
      progress: verdict.progress,
      cellSizePixels: cellSizePixels,
    );
  }

  Widget? _buildOverlay(Character character, double cellSizePixels) {
    final result = widget.controller.submissionResult;
    if (result == null) return null;
    final verdict = _verdictFor(character);
    if (verdict != null && !verdict.isCorrect) {
      return _buildVerdictMarker(
        isCorrect: false,
        progress: verdict.progress,
        cellSizePixels: cellSizePixels,
      );
    }
    final ironSwordAimTurns = _ironSwordAimTurns;
    final ironSwordHand = _ironSwordHand;
    final elapsed = _elapsed;
    if (result.murderer == character &&
        ironSwordAimTurns != null &&
        ironSwordHand != null &&
        _reveal.ironSwordWindupProgress(elapsed) > 0) {
      return IronSwordSwingPicture(
        sizePixels: cellSizePixels,
        hand: ironSwordHand,
        turns: ironSwordSwingTurns(
          windupProgress: _reveal.ironSwordWindupProgress(elapsed),
          sweepProgress: _reveal.ironSwordSweepProgress(elapsed),
          aimTurns: ironSwordAimTurns,
          hand: ironSwordHand,
        ),
      );
    }
    return null;
  }

  Widget _decorate(Character character, double cellSizePixels, Widget token) {
    if (widget.controller.submissionResult == null || !character.isVictim) {
      return token;
    }
    return RotationTransition(
      turns: AlwaysStoppedAnimation(
        _reveal.victimFallProgress(_elapsed) * _victimFallTurns,
      ),
      child: token,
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
                          _reveal.ironSwordImpactProgress(_elapsed) > 0
                          ? _bloodSplashCells
                          : const {},
                      cursorPreview: _cursorPreview(),
                      onCellTapped: controller.tapCell,
                      onCellHeld: controller.holdCell,
                      onHoveredCell: _hoverCell,
                      decoratePlacedCharacter: _decorate,
                      buildPlacedCharacterUnderlay: _buildUnderlay,
                      buildPlacedCharacterOverlay: _buildOverlay,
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
