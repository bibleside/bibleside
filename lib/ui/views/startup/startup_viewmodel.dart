import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

import '../../../app/app.dialogs.dart';
import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';
import '../../../services/bibles_service.dart';
import '../../../services/settings_service.dart';

class StartupViewModel extends BaseViewModel {
  final _navigationService = locator<NavigationService>();
  final _settingsService = locator<SettingsService>();
  final _biblesService = locator<BiblesService>();
  final _dialogService = locator<DialogService>();

  Future runStartupLogic() async {
    await _settingsService.initilize();

    if (!_settingsService.hasAskedInternetAccess) {
      await askInternetAccess();
    }

    await _biblesService.initilize();

    _navigationService.replaceWithReaderView();
  }

  Future<void> askInternetAccess() async {
    final response = await _dialogService.showCustomDialog(
      variant: DialogType.internetAccess,
      title: 'Allow internet access?',
      description: 'Bibleside works fully offline. Allowing internet access lets the app open web URLs, '
          'such as the Bibleside website. You can change this any time in Settings.',
      mainButtonTitle: 'Allow',
      secondaryButtonTitle: "Don't allow",
      barrierDismissible: false,
    );
    await _settingsService.answerInternetAccess(response?.confirmed ?? false);
  }
}
