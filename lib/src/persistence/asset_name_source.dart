import 'package:flutter/services.dart' show rootBundle;

import '../domain/index.dart';
import 'name_files.dart';

/// A [NameSource] reading the first-name text files from the asset bundle.
final class AssetNameSource implements NameSource {
  const AssetNameSource._(this._namesByInitialAndGender);

  /// Loads the first names of every initial and both genders from the
  /// asset bundle.
  static Future<AssetNameSource> load() async {
    final namesByInitialAndGender = <(String, Gender), List<String>>{};
    for (final initial in nameFileInitials) {
      for (final gender in Gender.values) {
        namesByInitialAndGender[(initial, gender)] = await _loadNames(
          initial,
          gender,
        );
      }
    }
    return AssetNameSource._(namesByInitialAndGender);
  }

  final Map<(String, Gender), List<String>> _namesByInitialAndGender;

  @override
  List<String> namesFor(String initial, Gender gender) =>
      _namesByInitialAndGender[(initial, gender)] ?? const [];

  static Future<List<String>> _loadNames(String initial, Gender gender) async {
    final text = await rootBundle.loadString(nameFilePath(initial, gender));
    return [
      for (final line in text.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
  }
}
