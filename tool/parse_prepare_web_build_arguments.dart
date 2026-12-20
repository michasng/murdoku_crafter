import 'package:args/args.dart';

const defaultWebBuildDirectory = 'build/web';
const _buildDirOption = 'build-dir';

final class PrepareWebBuildRequest {
  const PrepareWebBuildRequest({required this.buildDirectoryPath});

  final String buildDirectoryPath;
}

PrepareWebBuildRequest parsePrepareWebBuildArguments(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(_buildDirOption, defaultsTo: defaultWebBuildDirectory);

  final ArgResults results;
  try {
    results = parser.parse(arguments);
  } on ArgParserException catch (error) {
    throw FormatException(error.message);
  }

  if (results.rest.isNotEmpty) {
    throw FormatException(
      'Unexpected positional arguments: ${results.rest.join(', ')}',
    );
  }

  final buildDirectoryPath = (results.option(_buildDirOption) ?? '').trim();
  if (buildDirectoryPath.isEmpty) {
    throw const FormatException('Option --$_buildDirOption must not be empty.');
  }

  return PrepareWebBuildRequest(buildDirectoryPath: buildDirectoryPath);
}
