typedef JsonObject = Map<String, Object?>;

typedef SchemaMigrationStep = JsonObject Function(JsonObject json);

const _schemaVersionKey = 'schemaVersion';

final class SchemaMigrationRegistry {
  const SchemaMigrationRegistry({
    required this.latestVersion,
    this.steps = const {},
  });

  final int latestVersion;

  // Maps a schema version to the step producing the next version.
  final Map<int, SchemaMigrationStep> steps;

  bool supports(int version) {
    if (version >= latestVersion) return false;
    for (var step = version; step < latestVersion; step++) {
      if (!steps.containsKey(step)) return false;
    }
    return true;
  }

  JsonObject migrate(JsonObject json) {
    final version = json[_schemaVersionKey];
    if (version is! int || !supports(version)) {
      throw FormatException('Unsupported schema version $version');
    }
    var migrated = json;
    for (var step = version; step < latestVersion; step++) {
      migrated = {...?steps[step]?.call(migrated), _schemaVersionKey: step + 1};
    }
    return migrated;
  }
}
