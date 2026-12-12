import 'package:stacked/stacked.dart';

import '../../../../../common/books.dart';
import '../../../../../common/oet_rv_section_headings.dart';

class TopReaderAppbarModel extends BaseViewModel {
  String getSectionPrimaryORSecondary(String primaryVersion, String? secondaryVersion, String book, int chapter, int verse) {
    // The reader view passes the chapter and verse of the area this describes.
    if (primaryVersion == 'OET-RV' || secondaryVersion == 'OET-RV') {
      return getSection(book, chapter, verse);
    }
    return '$chapter:$verse';
  }

  // Splits '1:19 Jesus did this' into (1, 19, 'Jesus did this').
  (int, int, String) parseSectionHeading(String sectionHeading) {
    String chapterVerseString = RegExp('([0-9]*:[0-9]*)').firstMatch(sectionHeading)![0]!;
    var [chapter, verse] = chapterVerseString.split(':');
    return (int.parse(chapter), int.parse(verse), sectionHeading.split(' ').sublist(1).join(' '));
  }

  String getSection(String book, int chapter, int verse) {
    final List<List<String>> sections = sectionHeadingsMappingForOET[book]!;
    String lastSectionHeading = BooksMapping.bookNameFromBookCode(book);

    // if section starts with chapter and verse
    for (var section in sections) {
      final (ch, ve, heading) = parseSectionHeading(section[0]);
      if (ch < chapter || (ch == chapter && ve < verse)) {
        lastSectionHeading = heading;
        continue; // keep looking for the section that matches the current chapter and verse
      } else if (ch == chapter && ve == verse) {
        return heading;
      } else if (ch > chapter || (ch == chapter && ve > verse)) {
        return lastSectionHeading; // return the last section heading that was before the current chapter and verse; if there was none, this is the book name
      }
    }

    // Before the book's first section this is the book name; after its last section it is that section's heading.
    return lastSectionHeading;
  }
}
