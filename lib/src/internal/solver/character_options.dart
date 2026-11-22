import '../../domain/index.dart';

/// The cells each character can still be on, keyed by character ID.
typedef CharacterOptions = Map<int, Set<CellPosition>>;
