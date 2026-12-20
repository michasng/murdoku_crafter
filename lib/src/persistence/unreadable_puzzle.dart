import 'dart:convert';

sealed class UnreadablePuzzle {
  const UnreadablePuzzle({
    required this.id,
    required this.name,
    required this.rawJson,
  });

  final String id;

  final String name;

  final String rawJson;
}

final class UpgradeablePuzzle extends UnreadablePuzzle {
  const UpgradeablePuzzle({
    required super.id,
    required super.name,
    required super.rawJson,
    required this.schemaVersion,
  });

  final int schemaVersion;

  UpgradeablePuzzle copyWith({required String id}) {
    final decoded = jsonDecode(rawJson);
    final updatedJson = decoded is Map<String, Object?>
        ? jsonEncode({...decoded, 'id': id})
        : rawJson;
    return UpgradeablePuzzle(
      id: id,
      name: name,
      rawJson: updatedJson,
      schemaVersion: schemaVersion,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is UpgradeablePuzzle &&
      other.id == id &&
      other.name == name &&
      other.rawJson == rawJson &&
      other.schemaVersion == schemaVersion;

  @override
  int get hashCode =>
      Object.hash(UpgradeablePuzzle, id, name, rawJson, schemaVersion);
}

final class UnsupportedVersionPuzzle extends UnreadablePuzzle {
  const UnsupportedVersionPuzzle({
    required super.id,
    required super.name,
    required super.rawJson,
    required this.schemaVersion,
  });

  final int schemaVersion;

  @override
  bool operator ==(Object other) =>
      other is UnsupportedVersionPuzzle &&
      other.id == id &&
      other.name == name &&
      other.rawJson == rawJson &&
      other.schemaVersion == schemaVersion;

  @override
  int get hashCode =>
      Object.hash(UnsupportedVersionPuzzle, id, name, rawJson, schemaVersion);
}

final class BrokenPuzzle extends UnreadablePuzzle {
  const BrokenPuzzle({
    required super.id,
    required super.name,
    required super.rawJson,
    required this.errorMessage,
  });

  final String errorMessage;

  @override
  bool operator ==(Object other) =>
      other is BrokenPuzzle &&
      other.id == id &&
      other.name == name &&
      other.rawJson == rawJson &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode =>
      Object.hash(BrokenPuzzle, id, name, rawJson, errorMessage);
}
