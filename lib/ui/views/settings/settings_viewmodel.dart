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
      showToastMsg('Please visit https://github.com/bibleside/bibleside/discussions to share your feedback. Thank you.');
      return;
    }
    await launchUrl(Uri.https('https://github.com/bibleside/bibleside/discussions'));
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
