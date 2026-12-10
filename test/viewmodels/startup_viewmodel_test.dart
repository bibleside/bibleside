import 'package:flutter_test/flutter_test.dart';
import 'package:bible_side/app/app.locator.dart';
import 'package:bible_side/ui/views/startup/startup_viewmodel.dart';
import 'package:mockito/mockito.dart';
import 'package:stacked_services/stacked_services.dart';

import '../helpers/test_helpers.dart';

void main() {
  group('StartupViewModel Tests -', () {
    setUp(() => registerServices());
    tearDown(() => locator.reset());

    void answerDialog(bool? confirmed) {
      when(getAndRegisterDialogService().showCustomDialog(
        variant: anyNamed('variant'),
        title: anyNamed('title'),
        description: anyNamed('description'),
        mainButtonTitle: anyNamed('mainButtonTitle'),
        secondaryButtonTitle: anyNamed('secondaryButtonTitle'),
        barrierDismissible: anyNamed('barrierDismissible'),
      )).thenAnswer((_) async => confirmed == null ? null : DialogResponse(confirmed: confirmed));
    }

    test('asks on first launch and saves "allow"', () async {
      final settings = getAndRegisterSettingsService();
      when(settings.hasAskedInternetAccess).thenReturn(false);
      answerDialog(true);

      await StartupViewModel().runStartupLogic();

      verify(settings.answerInternetAccess(true));
    });

    test('asks on first launch and saves "don\'t allow"', () async {
      final settings = getAndRegisterSettingsService();
      when(settings.hasAskedInternetAccess).thenReturn(false);
      answerDialog(false);

      await StartupViewModel().runStartupLogic();

      verify(settings.answerInternetAccess(false));
    });

    test('does not ask once answered', () async {
      final settings = getAndRegisterSettingsService();
      when(settings.hasAskedInternetAccess).thenReturn(true);
      final dialog = getAndRegisterDialogService();

      await StartupViewModel().runStartupLogic();

      verifyZeroInteractions(dialog);
      verifyNever(settings.answerInternetAccess(any));
    });
  });
}
