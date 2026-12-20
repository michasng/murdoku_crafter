import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../domain/index.dart';
import 'name_files.dart';

final class AssetNameSource implements NameSource {
  const AssetNameSource._(this._namesByInitialAndGender);

  static Future<AssetNameSource> load({AssetBundle? bundle}) async {
    final effectiveBundle = bundle ?? rootBundle;
    final entries = await Future.wait([
      for (final initial in nameFileInitials)
        for (final gender in Gender.values)
          _loadEntry(effectiveBundle, initial, gender),
    ]);
    return AssetNameSource._(Map.fromEntries(entries));
  }

  final Map<(String, Gender), List<String>> _namesByInitialAndGender;

  @override
  List<String> namesFor(String initial, Gender gender) =>
      _namesByInitialAndGender[(initial, gender)] ?? const [];

  static Future<MapEntry<(String, Gender), List<String>>> _loadEntry(
    AssetBundle bundle,
    String initial,
    Gender gender,
  ) async {
    final text = await bundle.loadString(nameFilePath(initial, gender));
    return MapEntry(
      (initial, gender),
      [
        for (final line in text.split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ],
    );
  }
}
