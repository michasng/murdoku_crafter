import 'dart:convert';
import 'dart:io';

/// The name pages to fetch, by their URL and file name suffix.
const gendersByFileSuffix = {'men': 'mann', 'women': 'frau'};

/// The initials whose name pages are fetched and name files written.
const pageInitials = [
  'a',
  'b',
  'c',
  'd',
  'e',
  'f',
  'g',
  'h',
  'i',
  'j',
  'k',
  'o',
];

const _lexikonUrl = 'https://www.beliebte-vornamen.de/lexikon';
const _namesDirectory = 'assets/names';
const _userAgent = 'murdoku-name-crawler/1.0';
const _requestDelay = Duration(seconds: 1);

final _entryPattern = RegExp(r'<dt>(.*?)</dt>', dotAll: true);
final _tagPattern = RegExp(r'<[^>]*>');
final _optionalLetterPattern = RegExp(r'\([^)]*\)');
final _variantSeparatorPattern = RegExp(r'[,;/–]');

/// Fetches the first-name pages of beliebte-vornamen.de for [pageInitials]
/// and both genders and writes one name file per page into the assets; run
/// from the repository root.
Future<void> main() async {
  final client = HttpClient();
  try {
    var isFirstRequest = true;
    for (final initial in pageInitials) {
      for (final MapEntry(key: fileSuffix, value: pageSuffix)
          in gendersByFileSuffix.entries) {
        if (!isFirstRequest) await Future<void>.delayed(_requestDelay);
        isFirstRequest = false;
        final html = await _fetchPage(
          client,
          Uri.parse('$_lexikonUrl/$initial-$pageSuffix'),
        );
        final names = parseFirstNames(html, initial);
        final file = File('$_namesDirectory/${initial}_$fileSuffix.txt');
        await file.create(recursive: true);
        await file.writeAsString('${names.join('\n')}\n');
        stdout.writeln('${file.path}: ${names.length} names');
      }
    }
  } finally {
    client.close();
  }
}

/// The first names in a lexikon page's [html]: the entries of the page's
/// name lists, kept when their first letter matches the page's [initial]
/// (case-insensitive), trimmed, de-duplicated and sorted ascending.
///
/// Entries may link names to their detail pages and list spelling variants
/// separated by commas, semicolons, slashes or dashes; letters marked
/// optional in parentheses are dropped.
List<String> parseFirstNames(String html, String initial) {
  final expectedInitial = initial.toLowerCase();
  final names = <String>{};
  for (final Match match in _entryPattern.allMatches(html)) {
    final entryText = (match.group(1) ?? '')
        .replaceAll(_tagPattern, '')
        .replaceAll(_optionalLetterPattern, '');
    for (final candidate in entryText.split(_variantSeparatorPattern)) {
      final name = candidate.trim();
      if (name.isEmpty) continue;
      if (name.substring(0, 1).toLowerCase() != expectedInitial) continue;
      names.add(name);
    }
  }
  return names.toList()..sort();
}

Future<String> _fetchPage(HttpClient client, Uri url) async {
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('GET $url answered with ${response.statusCode}');
  }
  return utf8.decodeStream(response);
}
