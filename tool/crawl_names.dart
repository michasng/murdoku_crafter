import 'dart:convert';
import 'dart:io';

import 'parse_first_names.dart';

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

Future<String> _fetchPage(HttpClient client, Uri url) async {
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('GET $url answered with ${response.statusCode}');
  }
  return utf8.decodeStream(response);
}
