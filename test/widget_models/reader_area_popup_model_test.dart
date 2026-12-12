import 'package:bible_side/app/app.locator.dart';
import 'package:bible_side/ui/views/reader/widgets/reader_area_popup/reader_area_popup_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('ReaderAreaPopupModel Tests -', () {
    setUp(() => registerServices());
    tearDown(() => locator.reset());

    test('lists every translation, most recently used first', () {
      final settings = getAndRegisterSettingsService();
      when(settings.recentTranslations).thenReturn(['BSB', 'OET-LV']);

      expect(ReaderAreaPopupModel().translations, ['BSB', 'OET-LV', 'OET-RV', 'KJV', 'WEB']);
    });

    test('ignores saved recents that are not a known translation', () {
      final settings = getAndRegisterSettingsService();
      when(settings.recentTranslations).thenReturn(['NIV', 'KJV']);

      expect(ReaderAreaPopupModel().translations, ['KJV', 'OET-RV', 'OET-LV', 'WEB', 'BSB']);
    });
  });
}
