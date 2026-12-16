import 'package:stacked/stacked.dart';

import '../../../../../app/app.locator.dart';
import '../../../../../common/bibles.dart';
import '../../../../../services/settings_service.dart';

class ReaderAreaPopupModel extends ReactiveViewModel {
  final _settingsService = locator<SettingsService>();

  String get primaryBible => _settingsService.primaryBible;
  String get secondaryBible => _settingsService.secondaryBible;

  bool get showSecondaryArea => _settingsService.showSecondaryArea;

  /// Every translation, most recently used first.
  List<String> get translations {
    final recent = _settingsService.recentTranslations.where(bibleVersions.contains);
    return [...recent, ...bibleVersions.where((t) => !recent.contains(t))];
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [_settingsService];
}
