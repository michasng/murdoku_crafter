import 'package:murdoku_crafter/src/file_exchange/index.dart';

/// A [FileExchange] that records downloads and returns [pickedContents]
/// when a file is picked.
class FileExchangeFake implements FileExchange {
  final List<({String fileName, String contents})> downloadedFiles = [];

  String? pickedContents;

  @override
  Future<void> downloadFile({
    required String fileName,
    required String contents,
  }) async => downloadedFiles.add((fileName: fileName, contents: contents));

  @override
  Future<String?> pickFile() async => pickedContents;
}
