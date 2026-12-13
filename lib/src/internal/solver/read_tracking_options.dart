import 'dart:collection';

import '../../domain/index.dart';

final class ReadTrackingOptions extends MapView<int, Set<CellPosition>> {
  ReadTrackingOptions(super.options);

  final Set<int> _readCharacterIds = {};

  Set<int> get readCharacterIds => Set.unmodifiable(_readCharacterIds);

  @override
  Set<CellPosition>? operator [](Object? key) {
    if (key is int) _readCharacterIds.add(key);
    return super[key];
  }
}
