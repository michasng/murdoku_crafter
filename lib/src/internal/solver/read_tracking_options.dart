import 'dart:collection';

import '../../domain/index.dart';

/// A view of [CharacterOptions] that remembers whose options were looked up.
final class ReadTrackingOptions extends MapView<int, Set<CellPosition>> {
  /// Tracks reads of [options].
  ReadTrackingOptions(super.options);

  final Set<int> _readCharacterIds = {};

  /// The IDs of the characters whose options were looked up so far.
  Set<int> get readCharacterIds => Set.unmodifiable(_readCharacterIds);

  @override
  Set<CellPosition>? operator [](Object? key) {
    if (key is int) _readCharacterIds.add(key);
    return super[key];
  }
}
