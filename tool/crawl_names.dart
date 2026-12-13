import 'dart:convert';
import 'dart:io';

import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/persistence/name_files.dart';

import 'parse_first_names.dart';

const _lexikonUrl = 'https://www.beliebte-vornamen.de/lexikon';
const _userAgent = 'murdoku-name-crawler/1.0';
const _requestDelay = Duration(seconds: 1);

/// Fetches the first-name pages of beliebte-vornamen.de for every initial
/// with a name file and both genders and writes one name file per page
/// into the assets; run from the repository root.
Future<void> main() async {
  final client = HttpClient();
  try {
    var isFirstRequest = true;
    for (final initial in nameFileInitials) {
      for (final gender in Gender.values) {
        if (!isFirstRequest) await Future<void>.delayed(_requestDelay);
        isFirstRequest = false;
        final html = await _fetchPage(
          client,
          Uri.parse(
            '$_lexikonUrl/${initial.toLowerCase()}-${_pageSuffixOf(gender)}',
          ),
        );
        final names = parseFirstNames(html, initial);
        final file = File(nameFilePath(initial, gender));
        await file.create(recursive: true);
        await file.writeAsString('${names.join('\n')}\n');
        stdout.writeln('${file.path}: ${names.length} names');
      }
    }
  } finally {
    client.close();
  }
}

/// The URL path suffix of each gender's lexikon page, e.g. "mann" in
/// "…/lexikon/a-mann".
String _pageSuffixOf(Gender gender) => switch (gender) {
  Gender.man => 'mann',
  Gender.woman => 'frau',
};

Future<String> _fetchPage(HttpClient client, Uri url) async {
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    throw HttpException('GET $url answered with ${response.statusCode}');
  }
  return utf8.decodeStream(response);
}
