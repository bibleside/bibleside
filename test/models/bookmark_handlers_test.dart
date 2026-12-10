import 'dart:convert';
import 'dart:io';

import 'package:bible_side/common/enums.dart';
import 'package:bible_side/models/bibles/bsb_bible.dart';
import 'package:bible_side/models/bibles/kjv_bible.dart';
import 'package:bible_side/models/bibles/oet_lv_bible.dart';
import 'package:bible_side/models/bibles/oet_rv_bible.dart';
import 'package:bible_side/models/bibles/web_bible.dart';
import 'package:bible_side/models/json_to_bible.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parsers = <String, JsonToBible Function(Map<String, dynamic>)>{
    'BSB': (json) => BSBBibleImpl(json),
    'WEB': (json) => WEBBibleImpl(json),
    'KJV': (json) => KJVBibleImpl(json),
    'OET-RV': (json) => OETReadersBibleImpl(json),
    'OET-LV': (json) => OETLiteralBibleImpl(json),
  };
  // OET verses may use the page's double-click listener instead of inline handlers.
  // An unquoted call, or a quoted one with &quot; inside. Nested plain double quotes end the attribute early.
  final validHandler = RegExp(r'^(onCreateBookmark\("[\w-]+"\)|"onCreateBookmark\(&quot;[\w-]+&quot;\)")$');

  parsers.forEach((bibleCode, parser) {
    test('$bibleCode double-click handlers are well formed, including verse 1', () async {
      final json = jsonDecode(File('assets/bibles/$bibleCode/JHN.json').readAsStringSync()) as Map<String, dynamic>;
      final html = await (parser(json) as dynamic).getBook(Area.primary, 'JHN', <String>[], true, true) as String;

      final handlers = RegExp(r'ondblclick=(\S+)').allMatches(html).map((m) => m.group(1)!).toList();
      if (!bibleCode.startsWith('OET')) expect(handlers, isNotEmpty);
      expect(handlers.where((h) => !validHandler.hasMatch(h)), isEmpty);
    });
  });
}
