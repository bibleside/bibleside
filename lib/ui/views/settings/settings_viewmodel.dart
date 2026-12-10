import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';
import '../../../common/enums.dart';
import '../../../common/toast.dart';
import '../../../services/app_info_service.dart';
import '../../../services/settings_service.dart';
import '../../../services/theme_service.dart';

const _feedbackEmailMsg = 'Please email to hi@noahrahm.com to share your feedback. Thank you.';

class SettingsViewModel extends FutureViewModel<String> {
  final _settingsService = locator<SettingsService>();
  final _appInfoService = locator<AppInfoService>();
  final _navigationService = locator<NavigationService>();
  final _themeService = locator<ThemeService>();

  @override
  Future<String> futureToRun() => getAppVersion();

  double get textScaling => _settingsService.textScaling;
  bool get showMarks => _settingsService.showMarks;
  bool get showChaptersAndVerses => _settingsService.showChaptersAndVerses;
  bool get allowInternetAccess => _settingsService.allowInternetAccess;
  AppTheme get activeTheme => _themeService.activeTheme;

  Future<void> onSetAppTheme(AppTheme selectedTheme) async {
    await _themeService.setTheme(selectedTheme);
    rebuildUi();
  }

  void changeTextScaling(double value) {
    _settingsService.setTextScaling(value);
    rebuildUi();
  }

  void changeShowMarks(bool value) {
    _settingsService.setShowMarks(value);
    rebuildUi();
  }

  void changeShowChaptersAndVerses(bool value) {
    _settingsService.setShowChaptersAndVerses(value);
    rebuildUi();
  }

  void changeAllowInternetAccess(bool value) {
    _settingsService.setAllowInternetAccess(value);
    rebuildUi();
  }

  Future<void> shareFeedback() async {
    if (!allowInternetAccess) {
      showToastMsg(_feedbackEmailMsg);
      return;
    }
    try {
      await launchUrl(
        Uri(
          scheme: 'mailto',
          path: 'hi@noahrahm.com',
          queryParameters: {'subject': 'Bibleside app (alpha) feedback'},
        ),
      );
    } catch (e) {
      // Likely no email client is setup.
      showToastMsg(_feedbackEmailMsg);
    }
  }

  Future<void> visitWebsite() async {
    if (!allowInternetAccess) {
      showToastMsg('Turn on "Allow internet access" to visit the website.');
      return;
    }
    await launchUrl(Uri.https('bibleside.github.io'));
  }

  Future<String> getAppVersion() async {
    String appVersion = await _appInfoService.getAppVersion();
    return 'v$appVersion';
  }

  void onPopInvoked(bool didPop, Object? result) async {
    _navigationService.clearStackAndShow(Routes.readerView);
  }
}
