import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bible_side/app/app.locator.dart';
import 'package:bible_side/ui/views/settings/settings_viewmodel.dart';
import 'package:mockito/mockito.dart';

import '../helpers/test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsViewModel Tests -', () {
    const urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');
    const toast = MethodChannel('PonnamKarthik/fluttertoast');
    late List<String> launched;
    late List<String> toasts;

    setUp(() {
      registerServices();
      launched = [];
      toasts = [];
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(urlLauncher, (call) async {
        if (call.method == 'launch') launched.add(call.arguments['url'] as String);
        return true;
      });
      messenger.setMockMethodCallHandler(toast, (call) async {
        if (call.method == 'showToast') toasts.add(call.arguments['msg'] as String);
        return true;
      });
    });

    tearDown(() {
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(urlLauncher, null);
      messenger.setMockMethodCallHandler(toast, null);
      locator.reset();
    });

    group('visitWebsite -', () {
      test('opens bibleside.com when internet access is allowed', () async {
        when(getAndRegisterSettingsService().allowInternetAccess).thenReturn(true);

        await SettingsViewModel().visitWebsite();

        expect(launched, ['https://bibleside.github.io']);
        expect(toasts, isEmpty);
      });

      test('shows a toast instead when internet access is not allowed', () async {
        when(getAndRegisterSettingsService().allowInternetAccess).thenReturn(false);

        await SettingsViewModel().visitWebsite();

        expect(launched, isEmpty);
        expect(toasts, hasLength(1));
      });
    });

    group('shareFeedback -', () {
      test('opens an email when internet access is allowed', () async {
        when(getAndRegisterSettingsService().allowInternetAccess).thenReturn(true);

        await SettingsViewModel().shareFeedback();

        expect(launched, hasLength(1));
        expect(launched.single, startsWith('mailto:hi@noahrahm.com'));
        expect(toasts, isEmpty);
      });

      test('shows the email address instead when internet access is not allowed', () async {
        when(getAndRegisterSettingsService().allowInternetAccess).thenReturn(false);

        await SettingsViewModel().shareFeedback();

        expect(launched, isEmpty);
        expect(toasts, ['Please email to hi@noahrahm.com to share your feedback. Thank you.']);
      });
    });
  });
}
