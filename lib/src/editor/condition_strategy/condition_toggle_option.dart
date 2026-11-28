/// One option in a segmented [ConditionToggle].
final class ConditionToggleOption {
  /// Creates a toggle option with a stable [id] and visible [label].
  const ConditionToggleOption({required this.id, required this.label});

  /// Stable identifier stored in the form state.
  final String id;

  /// Text shown on the segment button.
  final String label;
}
