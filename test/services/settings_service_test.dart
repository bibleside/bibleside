import 'package:flutter_test/flutter_test.dart';
import 'package:bible_side/app/app.locator.dart';
import 'package:bible_side/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsServiceTest -', () {
    setUp(() => registerServices());
    tearDown(() => locator.reset());

    group('internet access -', () {
      test('is off and not yet asked on a fresh install', () async {
        SharedPreferences.setMockInitialValues({});
        final service = SettingsService();

        await service.initilize();

        expect(service.allowInternetAccess, isFalse);
        expect(service.hasAskedInternetAccess, isFalse);
      });

      test('keeps the answer and does not ask again', () async {
        SharedPreferences.setMockInitialValues({});
        await SettingsService().answerInternetAccess(true);

        final reopened = SettingsService();
        await reopened.initilize();

        expect(reopened.allowInternetAccess, isTrue);
        expect(reopened.hasAskedInternetAccess, isTrue);
      });
    });
  });
}
