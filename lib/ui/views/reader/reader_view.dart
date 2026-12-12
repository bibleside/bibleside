import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../common/themes.dart';
import '../../../common/enums.dart';
import '../../common/ui_helpers.dart';
import '../../widgets/common/side_navigation_drawer/side_navigation_drawer.dart';
import 'reader_viewmodel.dart';
import 'widgets/primary_reader_appbar/primary_reader_appbar.dart';
import 'widgets/reader_area_popup/reader_area_popup.dart';
import 'widgets/secondary_reader_appbar/secondary_reader_appbar.dart';
import 'widgets/top_reader_appbar/top_reader_appbar.dart';

final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

class ReaderView extends StackedView<ReaderViewModel> {
  const ReaderView({super.key});

  @override
  void onViewModelReady(ReaderViewModel viewModel) async {
    super.onViewModelReady(viewModel);
    await viewModel.initilize();
  }

  @override
  Widget builder(
    BuildContext context,
    ReaderViewModel viewModel,
    Widget? child,
  ) {
    // Color the statusbar based on the active theme.
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      statusBarColor: context.appColors.surface,
    ));

    final bool primaryHasRV = viewModel.primaryAreaBible == 'OET-RV';
    final bool secondaryHasRV = viewModel.showSecondaryArea && viewModel.secondaryAreaBible == 'OET-RV';

    // Phone portrait puts the primary appbar at the bottom, so the bar joins it when only the primary is OET-RV.
    final bool sectionHeaderAtBottom =
        !shouldSwitchToWideLayout(context) && viewModel.showSecondaryArea && primaryHasRV && !secondaryHasRV;

    Widget sectionHeader = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: viewModel.scrollUp ? 30 : 0,
      color: context.appColors.surface,
      child: ClipRect(
        child: OverflowBox(
          minHeight: 0,
          maxHeight: 30,
          alignment: Alignment.topCenter,
          child: TopReaderAppbar(
            book: viewModel.bookCode,
            chapter: viewModel.sectionBarChapter,
            verse: viewModel.sectionBarVerse,
            primaryVersion: viewModel.primaryAreaBible,
            secondaryVersion: viewModel.showSecondaryArea ? viewModel.secondaryAreaBible : null,
          ),
        ),
      ),
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: context.appColors.surface,
      appBar: (!shouldSwitchToWideLayout(context) && viewModel.showSecondaryArea)
          ? PreferredSize(
              preferredSize: const Size(double.infinity, 60.0),
              child: SafeArea(
                child: SecondaryReaderAppbar(
                  onTapBook: () => viewModel.onTapBook(Area.secondary),
                  onTapBibleVersion: () => viewModel.onTapBibleVersion(Area.secondary),
                  onTapClose: viewModel.onTapCloseSecondaryArea,
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Container(
                    color: context.appColors.background,
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          // The bar floats over the text so the web view never resizes.
                          child: Stack(
                            children: [
                              WebViewWidget(
                                controller: viewModel.webviewController,
                              ),
                              Positioned(
                                top: sectionHeaderAtBottom ? null : 0,
                                bottom: sectionHeaderAtBottom ? 0 : null,
                                left: 0,
                                right: 0,
                                child: sectionHeader,
                              ),
                            ],
                          ),
                        ),
                        if (viewModel.primaryAreaBible.startsWith('OET') ||
                            (viewModel.secondaryAreaBible.startsWith('OET') && viewModel.showSecondaryArea))
                          Container(
                            color: context.appColors.background,
                            padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 12.0),
                            child: Text(
                              'This is still a very early look into the unfinished text of the Open English Translation of the Bible. Please double-check the text in advance before using in public. Found a mistake or have questions about the translation? Please visit www.openenglishtranslation.bible.',
                              style: TextStyle(
                                fontSize: 8.0,
                                color: context.appColors.readerText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (viewModel.isBusy)
                    Center(
                      child: CircularProgressIndicator(
                        color: context.appColors.accent,
                      ),
                    ),
                  if (viewModel.isSecondaryReaderAreaPopupActive &&
                      !(viewModel.isPrimaryReaderAreaPopupActive))
                    Align(
                      alignment: shouldSwitchToWideLayout(context)
                          ? Alignment.bottomCenter
                          : Alignment.topCenter,
                      child: ReaderAreaPopup(
                        readerArea: Area.secondary,
                        onClosePopup: () =>
                            viewModel.onTapBibleVersion(Area.secondary),
                        onSelectTranslation: (t) => viewModel
                            .onChangeTranslationInline(Area.secondary, t),
                      ),
                    ),
                  if (viewModel.isPrimaryReaderAreaPopupActive &&
                      !(viewModel.isSecondaryReaderAreaPopupActive))
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: ReaderAreaPopup(
                        readerArea: Area.primary,
                        onClosePopup: () =>
                            viewModel.onTapBibleVersion(Area.primary),
                        onSelectTranslation: (t) => viewModel
                            .onChangeTranslationInline(Area.primary, t),
                      ),
                    ),
                ],
              ),
            ),
            if (viewModel.showSecondaryArea)
              // Wide: both appbars side by side. Phone portrait: the secondary appbar is in appBar.
              // TODO: support more than two reader areas (tertiary, quaternary, etc).
              shouldSwitchToWideLayout(context)
                  ? Row(
                      children: [
                        Expanded(
                          // Primary
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: PrimaryReaderAppbar(
                              onTapSearch: viewModel.onTapSearch,
                              onTapBook: () =>
                                  viewModel.onTapBook(Area.primary),
                              onTapBibleVersion: () =>
                                  viewModel.onTapBibleVersion(Area.primary),
                            ),
                          ),
                        ),
                        Expanded(
                          // Secondary
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: SecondaryReaderAppbar(
                              onTapBook: () =>
                                  viewModel.onTapBook(Area.secondary),
                              onTapBibleVersion: () =>
                                  viewModel.onTapBibleVersion(Area.secondary),
                              onTapClose: viewModel.onTapCloseSecondaryArea,
                              onTapMenu: () =>
                                  _scaffoldKey.currentState?.openEndDrawer(),
                              showLinkButton: viewModel.showSecondaryArea,
                              linkReaderAreaScrolling:
                                  viewModel.linkReaderAreaScrolling,
                              onToggleLinkedScrolling:
                                  viewModel.onToggleLinkedScrolling,
                            ),
                          ),
                        ),
                      ],
                    )
                  : PrimaryReaderAppbar(
                      // Phone portrait
                      onTapSearch: viewModel.onTapSearch,
                      onTapBook: () => viewModel.onTapBook(Area.primary),
                      onTapBibleVersion: () =>
                          viewModel.onTapBibleVersion(Area.primary),
                      onTapMenu: () =>
                          _scaffoldKey.currentState?.openEndDrawer(),
                      showLinkButton: viewModel.showSecondaryArea,
                      linkReaderAreaScrolling:
                          viewModel.linkReaderAreaScrolling,
                      onToggleLinkedScrolling:
                          viewModel.onToggleLinkedScrolling,
                    )
            else // No secondary area: only the primary appbar, at any width.
              PrimaryReaderAppbar(
                onTapSearch: viewModel.onTapSearch,
                onTapBook: () => viewModel.onTapBook(Area.primary),
                onTapBibleVersion: () => viewModel.onTapBibleVersion(Area.primary),
                onTapMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
                onTapAddSecondary: viewModel.onEnableSecondaryArea,
              ),
          ],
        ),
      ),
      endDrawer: SideNavigationDrawer(
        closeNavigation: () => _scaffoldKey.currentState?.closeEndDrawer(),
      ),
      // floatingActionButton: kDebugMode
      //     ? FloatingActionButton.small(
      //         backgroundColor: context.appColors.surface,
      //         onPressed: viewModel.onRefreshDebug,
      //       )
      //     : null,
    );
  }

  @override
  ReaderViewModel viewModelBuilder(
    BuildContext context,
  ) =>
      ReaderViewModel(context: context);
}
