import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/verdict_marker.dart';
import '../map/index.dart';
import '../view/index.dart';
import 'play_preview_badge.dart';
import 'play_session_controller.dart';
import 'submission_result.dart';
import 'submission_result_banner.dart';

/// How long each character's verdict takes to appear.
const verdictDuration = Duration(milliseconds: 400);

/// How long the victim takes to fall over in the reveal.
const victimFallDuration = Duration(milliseconds: 600);

const _mapPaddingPixels = 16.0;
const _victimFallenTurns = 0.25;
const _knifeSizeCellFraction = 0.5;

/// The map of a game: reports taps and holds to the controller, highlights
/// each character's verdict one after another after a submission, and
/// reveals the murderer once it is correct.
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
      _timeline.reset();
      return;
    }
    final verdictsDuration = verdictDuration * result.verdicts.length;
    _timeline
      ..duration = result.isCorrect
          ? verdictsDuration + victimFallDuration
          : verdictsDuration
      ..forward(from: 0);
  }

  Duration get _elapsed =>
      (_timeline.duration ?? Duration.zero) * _timeline.value;

  double _progressOf({required Duration start, required Duration duration}) {
    return ((_elapsed - start).inMicroseconds / duration.inMicroseconds).clamp(
      0.0,
      1.0,
    );
  }

  Widget _decorate(Character character, double cellSizePixels, Widget token) {
    final result = widget.controller.submissionResult;
    if (result == null) return token;
    final verdictIndex = result.verdicts.indexWhere(
      (verdict) => verdict.character.id == character.id,
    );
    if (verdictIndex < 0) return token;
    final verdictProgress = _progressOf(
      start: verdictDuration * verdictIndex,
      duration: verdictDuration,
    );
    final fallProgress = result.isCorrect
        ? _progressOf(
            start: verdictDuration * result.verdicts.length,
            duration: victimFallDuration,
          )
        : 0.0;
    final knifeSizePixels = cellSizePixels * _knifeSizeCellFraction;
    return SizedBox.square(
      dimension: cellSizePixels,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (character.isVictim)
            RotationTransition(
              turns: AlwaysStoppedAnimation(fallProgress * _victimFallenTurns),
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
          if (result.murderer == character && fallProgress > 0)
            Positioned(
              left: 0,
              bottom: 0,
              child: Opacity(
                opacity: fallProgress,
                child: KnifePicture(sizePixels: knifeSizePixels),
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
                      onCellTapped: controller.tapCell,
                      onCellHeld: controller.holdCell,
                      decoratePlacedCharacter: _decorate,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: PlayPreviewBadge(controller: controller),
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
