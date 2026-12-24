import 'dart:collection';

import '../../domain/index.dart';

final class ReadTrackingOptions extends MapView<int, Set<CellPosition>> {
  ReadTrackingOptions(super.options);

  final Set<int> _readPersonIds = {};

  Set<int> get readPersonIds => Set.unmodifiable(_readPersonIds);

  @override
  Set<CellPosition>? operator [](Object? key) {
    if (key is int) _readPersonIds.add(key);
    return super[key];
  }
}
