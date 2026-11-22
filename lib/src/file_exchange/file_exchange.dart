/// Exchanges text files with the user's file system.
abstract interface class FileExchange {
  /// Offers [contents] to the user as a file named [fileName].
  Future<void> downloadFile({
    required String fileName,
    required String contents,
  });

  /// The contents of a file the user picks, or `null` if they cancel.
  Future<String?> pickFile();
}
