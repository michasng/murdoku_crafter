// Post-processes a Flutter web release build directory (packs static assets
// into a single binary archive and embeds the service worker asset manifest).
// Run from the repository root, e.g.:
//
// dart run tool/prepare_web_build.dart --build-dir=build/web

import 'dart:io';

import 'generate_service_worker_manifest.dart';
import 'pack_web_assets.dart';
import 'parse_prepare_web_build_arguments.dart';

const _errorExitCode = 1;

const _usage =
    'usage: dart run tool/prepare_web_build.dart [--build-dir=<path>]';

void main(List<String> arguments) {
  final PrepareWebBuildRequest request;
  try {
    request = parsePrepareWebBuildArguments(arguments);
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    stderr.writeln(_usage);
    exit(_errorExitCode);
  }

  final buildDirectory = Directory(request.buildDirectoryPath);
  if (!buildDirectory.existsSync()) {
    stderr.writeln(
      'Error: build directory not found: "${request.buildDirectoryPath}".',
    );
    exit(_errorExitCode);
  }

  final packResult = packWebAssets(buildDirectory);
  stdout.writeln(
    'Packed ${packResult.entryCount} assets into '
    '${packResult.archiveFile.path} (${packResult.archiveByteLength} bytes).',
  );

  final manifestResult = generateServiceWorkerManifest(buildDirectory);
  stdout.writeln(
    'Generated service worker manifest with '
    '${manifestResult.assetHashes.length} assets '
    '(version ${manifestResult.cacheVersion}) in '
    '${manifestResult.serviceWorkerFile.path}.',
  );
}
