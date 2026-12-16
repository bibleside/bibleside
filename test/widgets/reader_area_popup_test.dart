import 'package:bible_side/app/app.locator.dart';
import 'package:bible_side/common/enums.dart';
import 'package:bible_side/ui/views/reader/widgets/reader_area_popup/reader_area_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../helpers/test_helpers.dart';
import '../helpers/test_helpers.mocks.dart';

Future<List<(Area, String)>> _pumpPopup(WidgetTester tester, {required double width, Area area = Area.primary}) async {
  final selections = <(Area, String)>[];
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: ReaderAreaPopup(
          readerArea: area,
          onClosePopup: () {},
          onSelectTranslation: (a, t) => selections.add((a, t)),
        ),
      ),
    ),
  ));
  return selections;
}

void main() {
  group('ReaderAreaPopup -', () {
    late MockSettingsService settings;

    setUp(() {
      registerServices();
      settings = getAndRegisterSettingsService();
      when(settings.recentTranslations).thenReturn(['OET-RV', 'OET-LV', 'BSB']);
      when(settings.primaryBible).thenReturn('OET-RV');
      when(settings.secondaryBible).thenReturn('OET-LV');
      when(settings.showSecondaryArea).thenReturn(true);
    });
    tearDown(() => locator.reset());

    testWidgets('wide: two lists of all five translations, one per area', (tester) async {
      final selections = await _pumpPopup(tester, width: 800);

      expect(find.text('Primary'), findsOneWidget);
      expect(find.text('Secondary'), findsOneWidget);
      for (final t in ['OET-RV', 'OET-LV', 'KJV', 'WEB', 'BSB']) {
        expect(find.text(t), findsNWidgets(2));
      }
      expect(find.text('More...'), findsNothing);

      await tester.tap(find.text('KJV').last);
      expect(selections, [(Area.secondary, 'KJV')]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tall: only the tapped area', (tester) async {
      final selections = await _pumpPopup(tester, width: 360, area: Area.secondary);

      expect(find.text('Secondary'), findsOneWidget);
      expect(find.text('Primary'), findsNothing);
      expect(find.text('WEB'), findsOneWidget);

      await tester.tap(find.text('WEB'));
      expect(selections, [(Area.secondary, 'WEB')]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide with no secondary area: one list', (tester) async {
      when(settings.showSecondaryArea).thenReturn(false);
      await _pumpPopup(tester, width: 800);

      expect(find.text('Translations'), findsOneWidget);
      expect(find.text('KJV'), findsOneWidget);
    });
  });
}
