import 'condition_toggle_option.dart';

/// A segmented toggle that switches between mutually exclusive variants.
final class ConditionToggle {
  /// Creates a toggle identified by [id] with [options]; the first option is
  /// used when no selection is stored yet.
  const ConditionToggle({required this.id, required this.options});

  /// Key used to store the active option id in the form state.
  final String id;

  /// The mutually exclusive options shown in display order.
  final List<ConditionToggleOption> options;
}
