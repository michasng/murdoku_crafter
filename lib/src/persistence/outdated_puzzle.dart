import 'dart:convert';

final class OutdatedPuzzle {
  const OutdatedPuzzle({
    required this.id,
    required this.name,
    required this.schemaVersion,
    required this.upgradeable,
    required this.json,
  });

  final String id;

  final String name;

  final int schemaVersion;

  final bool upgradeable;

  final String json;

  OutdatedPuzzle copyWith({required String id}) {
    final decoded = jsonDecode(json) as Map<String, Object?>;
    return OutdatedPuzzle(
      id: id,
      name: name,
      schemaVersion: schemaVersion,
      upgradeable: upgradeable,
      json: jsonEncode({...decoded, 'id': id}),
    );
  }
}
