import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

import 'file_exchange.dart';

/// A [FileExchange] for JSON files: a browser download on web, a save dialog
/// on desktop, and a file picker for uploads.
final class FileSelectorFileExchange implements FileExchange {
  /// Creates the file exchange.
  const FileSelectorFileExchange();

  static const _mimeType = 'application/json';
  static const _typeGroup = XTypeGroup(
    label: 'JSON',
    extensions: ['json'],
    mimeTypes: [_mimeType],
    uniformTypeIdentifiers: ['public.json'],
  );

  @override
  Future<void> downloadFile({
    required String fileName,
    required String contents,
  }) async {
    final file = XFile.fromData(
      utf8.encode(contents),
      name: fileName,
      mimeType: _mimeType,
    );
    if (kIsWeb) return file.saveTo(fileName);
    final location = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: [_typeGroup],
    );
    if (location == null) return;
    await file.saveTo(location.path);
  }

  @override
  Future<String?> pickFile() async {
    final file = await openFile(acceptedTypeGroups: [_typeGroup]);
    return file?.readAsString();
  }
}
