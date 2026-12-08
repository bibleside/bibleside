import 'package:bible_side/app/app.locator.dart';
import 'package:bible_side/ui/views/reader/widgets/primary_reader_appbar/primary_reader_appbar.dart';
import 'package:bible_side/ui/views/reader/widgets/secondary_reader_appbar/secondary_reader_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../helpers/test_helpers.dart';

// Half of a 501 px window, just over the wide-layout switch
const _columnWidth = 250.0;

Future<void> _pumpInColumn(WidgetTester tester, Widget appbar) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: _columnWidth, child: appbar),
      ),
    ),
  ));
}

void main() {
  group('Reader appbars at 501 px with long names -', () {
    setUp(() {
      registerServices();
      final bibles = getAndRegisterBiblesService();
      when(bibles.bookCode).thenReturn('TH1');
      when(bibles.primaryBible).thenReturn('OET-RV');
      when(bibles.secondaryBible).thenReturn('OET-LV');
    });
    tearDown(() => locator.reset());

    testWidgets('secondary appbar does not overflow', (tester) async {
      await _pumpInColumn(
        tester,
        SecondaryReaderAppbar(
          onTapBook: () {},
          onTapBibleVersion: () {},
          onTapClose: () {},
          onTapMenu: () {},
          showLinkButton: true,
          onToggleLinkedScrolling: () {},
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('primary appbar does not overflow', (tester) async {
      await _pumpInColumn(
        tester,
        PrimaryReaderAppbar(
          onTapSearch: () {},
          onTapBook: () {},
          onTapBibleVersion: () {},
          onTapAddSecondary: () {},
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
