abstract interface class FileExchange {
  Future<void> downloadFile({
    required String fileName,
    required String contents,
  });

  Future<String?> pickFile();
}
