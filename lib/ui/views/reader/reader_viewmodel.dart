import 'dart:convert';
import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../../app/app.locator.dart';
import '../../../app/app.router.dart';
import '../../../common/enums.dart';
import '../../../common/themes.dart';
import '../../../common/toast.dart';
import '../../../services/bibles_service.dart';
import '../../../services/reader_service.dart';
import '../../../services/settings_service.dart';
import '../../../services/theme_service.dart';

class ReaderViewModel extends ReactiveViewModel {
  final _biblesService = locator<BiblesService>();
  final _readerService = locator<ReaderService>();
  final _settingsService = locator<SettingsService>();
  final _navigationService = locator<NavigationService>();
  final _themeService = locator<ThemeService>();

  String get primaryAreaBible => _settingsService.primaryBible;
  String get secondaryAreaBible => _settingsService.secondaryBible;
  String get bookCode => _biblesService.bookCode;
  int get chapterNumber => _biblesService.chapterNumber;
  int get verseNumber => _biblesService.verseNumber;

  ViewBy get viewBy => _biblesService.viewBy;

  AppTheme get activeTheme => _themeService.activeTheme;
  double get textScaling => _settingsService.textScaling;
  bool get showMarks => _settingsService.showMarks;
  bool get showChaptersAndVerses => _settingsService.showChaptersAndVerses;

  bool get showSecondaryArea => _settingsService.showSecondaryArea;
  bool get linkReaderAreaScrolling => _settingsService.linkReaderAreaScrolling;

  List<String> get bookmarks => _settingsService.bookmarks;

  ReaderViewModel({required this.context});

  final BuildContext context;

  late WebViewController webviewController;

  bool isPrimaryReaderAreaPopupActive = false;
  bool isSecondaryReaderAreaPopupActive = false;
  bool scrollUp = false;
  String aboveSectionHeader =
      ''; // sectionHeader earlier in the Bible (so if current is 1:10, this could be the section header for 1:1-1:9 for example)
  String currentSectionHeader = '';

  Future<void> initilize() async {
    setBusy(true);
    await setupWebviewController();
    await _reloadReaderAreas();
    setBusy(false);
  }

  Future<void> _reloadReaderAreas() async {
    await _biblesService.reloadBiblesJson();

    String primaryAreaHTML = await _readerService.getReaderBookHTML(
      Area.primary,
      viewBy,
      primaryAreaBible,
      bookCode,
      bookmarks,
      showMarks,
      showChaptersAndVerses,
    );

    String secondaryAreaHTML = await _readerService.getReaderBookHTML(
      Area.secondary,
      viewBy,
      secondaryAreaBible,
      bookCode,
      bookmarks,
      showMarks,
      showChaptersAndVerses,
    );

    await initilizeReaderWebview(
      primaryAreaHTML,
      secondaryAreaHTML,
      showSecondaryArea,
      linkReaderAreaScrolling,
    );
  }

  Future<void> setupWebviewController() async {
    PlatformWebViewControllerCreationParams params = const PlatformWebViewControllerCreationParams();
    webviewController = WebViewController.fromPlatformCreationParams(params)
      ..setBackgroundColor(const Color(0x00000000))
      ..enableZoom(false)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'OnDoubleClickVerseEvent',
        onMessageReceived: (message) async {
          log('<OnDoubleClickVerseEvent> ${message.message}');
          await setBookmark(message.message);
        },
      )
      // ..addJavaScriptChannel(
      //   'onScrolltoNewSection',
      //   onMessageReceived: (message) async {
      //     log('<onScrolltoNewSection> ${message.message}');
      //     if (!scrollUp) { // if scroll down, section passed should be new section header
      //       aboveSectionHeader = currentSectionHeader;
      //       currentSectionHeader = message.message;
      //     }
      //     if (scrollUp && message.message == currentSectionHeader) { // if scroll up one section, section header should be the earlier section header
      //       currentSectionHeader = aboveSectionHeader;
      //     }
      //     else if (scrollUp && message.message != currentSectionHeader) { // if scroll up multiple sections, only have next version's section header // TODO: make it show the right section header. perhaps make aboveSectionHeader a stack? will only work if already scrolled down past the section header
      //       currentSectionHeader = message.message; // will update to section below section shown
      //     }
      //     rebuildUi();
      //   },
      // )
      ..addJavaScriptChannel(
        'OnScrollEvent',
        onMessageReceived: (message) async {
          log('<OnScrollEvent> ${message.message}');
          try {
            final data = jsonDecode(message.message);
            final rawId = data['id'] ?? message.message;
            final cleaned = rawId.replaceAll('primary-', '').replaceAll('secondary-', '');
            final parts = cleaned.split('-');
            if (parts.length >= 3) {
              final chap = int.tryParse(parts[1]) ?? chapterNumber;
              final verse = int.tryParse(parts[2]) ?? verseNumber;
              _biblesService.setChapter(chap);
              _biblesService.setVerse(verse);
            } else if (parts.length == 2) {
              final chap = int.tryParse(parts[1]) ?? chapterNumber;
              _biblesService.setChapter(chap);
            }
          } catch (e) {
            final rawId = message.message;
            final cleaned = rawId.replaceAll('primary-', '').replaceAll('secondary-', '');
            final parts = cleaned.split('-');
            if (parts.length >= 3) {
              final chap = int.tryParse(parts[1]) ?? chapterNumber;
              final verse = int.tryParse(parts[2]) ?? verseNumber;
              _biblesService.setChapter(chap);
              _biblesService.setVerse(verse);
            }
          }
          rebuildUi();
        },
      )
      ..addJavaScriptChannel(
        'OnScrollDirection',
        onMessageReceived: (message) async {
          if (message.message == 'down') {
            scrollUp = false;
            rebuildUi();
          } else if (message.message == 'up') {
            scrollUp = true;
            rebuildUi();
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
            rebuildUi();
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: (WebResourceError error) {
            log('''
              Page resource error:
              code: ${error.errorCode}
              description: ${error.description}
              errorType: ${error.errorType}
              isForMainFrame: ${error.isForMainFrame}
            ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('http')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );
    await AndroidWebViewController.enableDebugging(true);
  }

  /// Initializes the webview html with everything except for the reader area contents.
  Future<void> initilizeReaderWebview(
      String primaryAreaHTML, String secondaryAreaHTML, bool showSecondaryArea, bool linkReaderAreaScrolling) async {
    // Load font
    ByteData fontData = await rootBundle.load('assets/fonts/Merriweather/Merriweather-Regular.ttf');
    String fontUri = getFontUri(fontData, 'font/truetype').toString();

    // Theme
    String themeName = activeTheme.displayName.toLowerCase();

    // When scrolling is linked, only ``primaryScrollToId`` is used
    // so that even with different contents lengths the primary reader
    // area will still be scrolled to the right place.
    String scrollToId = '$bookCode-$chapterNumber-$verseNumber';
    String primaryScrollToId = 'primary-$scrollToId';
    String secondaryScrollToId = 'secondary-$scrollToId';

    log('Primary ID->: $primaryScrollToId | Secondary ID->: $secondaryScrollToId');

    String html = """
<!DOCTYPE html>
<html lang="en">
<head>
  <title></title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
</head>
<body class="$themeName">
  <style>
    :root {
      /* Mirrors colors from themes.dart */
      --red-letter: #C24545;
      --add-article: #CB9169;
      --add-extra: #5EC651;
      --add-copula: #C260B1;

      --light-theme-white: #fff;
      --light-theme-white-70: rgba(255, 255, 255, 0.7);
      --light-theme-light-blue: #DAEDFC;
      --light-theme-medium-blue: #1F3D57;
      --light-theme-dark-blue: #193247;
      --light-theme-medium-slate: #515358;
      --light-theme-medium-slate-10: rgba(81, 83, 88, 0.1);
      --light-theme-medium-dark-slate: #414548;

      --dark-theme-white: #fff;
      --dark-theme-white-10: rgba(255, 255, 255, 0.1);
      --dark-theme-white-70: rgba(255, 255, 255, 0.7);
      --dark-theme-medium-light-gray: #A9ADB1;
      --dark-theme-dark-gray: #1F2123;
      --dark-theme-almost-black: #161718;

      --sepia-theme-white: #fff;
      --sepia-theme-almost-white-tan: #FBF8E9;
      --sepia-theme-light-tan: #EBDFC7;
      --sepia-theme-medium-brown: #8E8367;
      --sepia-theme-medium-dark-brown: #655F49;
      --sepia-theme-medium-gray: #5E6166;
      --sepia-theme-medium-dark-gray: #414546;

      --contrast-theme-white: #fff;
      --contrast-theme-black: #000;
    }

    @font-face {
      font-family: 'Merriweather';
      src: url('$fontUri');
    }

    body.hidden {
      opacity: 0;
    }

    body.visible {
      opacity: 1;
      transition: opacity 1s ease-out;
    }

    body.light {
      color: var(--light-theme-medium-slate); 
      background-color: var(--light-theme-white);
    }

    body.dark {
      color: var(--dark-theme-medium-light-gray);
      background-color: var(--dark-theme-dark-gray);
    }

    body.sepia {
      color: var(--sepia-theme-medium-gray);
      background-color: var(--sepia-theme-almost-white-tan);
    }

    body.contrast {
      color: var(--contrast-theme-white);
      background-color: var(--contrast-theme-black);
    }

    body {
      margin: 0;
    }

    #primaryReader {
      font-family: 'Merriweather';
      font-size: ${0.9 * textScaling}rem;
      letter-spacing: 0.3px;
      line-height: 155%;
      flex: 1;
      padding-top: 20px;
      scroll-padding-top: 20px;
      padding-bottom: 100px;
      margin-left: 1rem;
      margin-right: 1rem;
    }

    #secondaryReader {
      font-family: 'Merriweather';
      font-size: ${0.9 * textScaling}rem;
      letter-spacing: 0.3px;
      line-height: 155%;
      flex: 1;
      padding-top: 20px;
      scroll-padding-top: 20px;
      padding-bottom: 100px;
      margin-left: 1rem;
      margin-right: 1rem;
    }

    .container {
      display: flex;
      flex-direction: column;
      height: 100vh;
      margin: 0;
    }

    .container.hidden #primaryReader {
      flex: 1;
    }

    .container.hidden #secondaryReader {
      flex: 0;
      display: none;
    }

    .container.hidden .separator {
      display: none;
    }

    .scrollable {
      overflow: auto;
    }

    hr {
      margin-top: 8px;
      margin-bottom: 8px;
      width: 100%;
    }

    .light hr {
      border-color: var(--light-theme-medium-slate-10)
    }

    .dark hr {
      border-color: var(--dark-theme-white-10)
    }

    .sepia hr {
      border-color: var(--sepia-theme-light-tan)
    }

    .contrast hr {
      border-color: var(--contrast-theme-white)
    }

    p.p {
      margin-top: 0.2rem;
      margin-bottom: 0.2rem;
    }

    .svg {
      visibility: hidden !important;
      display: inline-block !important;
    }

    .svg.bookmarked {
      visibility: visible !important;
      fill: black !important;
    }

    sup {
      font-size: ${0.6 * textScaling}rem;
      margin-left: 0.0rem;
      margin-right: 0.0rem;
    }

    .untr {
      font-size: 0.75em;
    }

    .c {
      font-size: ${1.6 * textScaling}rem;
      margin-right: 0.1rem;
      margin-left: 0.0rem;
    }

    a {
      color: blue;
    }

    .section-box {
      float: right;
      width: 40%;
      border-width: 2px;
      border-style: solid;
      padding: 0.2rem;
      font-size: ${0.8 * textScaling}rem;
      font-weight: bold;
      line-height: normal;
      padding: 0.6rem;
      margin-left: 0.3rem;
      border-radius: 2px;
    }

    .section-box sup {
      font-size: ${0.6 * textScaling}rem;
      margin-left: 0rem;
      margin-right: 0.0rem;
    }

    .section-box p {
      display: inline-block;
      line-height: normal;
      margin: 0px;
    }

    .light .section-box {
      border-color: var(--light-theme-medium-slate-10);
    }

    .dark .section-box {
      border-color: var(--dark-theme-medium-light-gray);
    }

    .sepia .section-box {
      border-color: var(--sepia-theme-medium-gray);
    }

    .contrast .section-box {
      border-color: var(--contrast-theme-white);
    }

    @media screen and (min-width: 500px) {
      .container {
        flex-direction: row;
        align-items: stretch;
      }
      #primaryReader {
        width: 50vw;
        flex: none;
        height: 100%;
        padding-top: 20px;
        scroll-padding-top: 20px;
        padding-bottom: 100px;
        order: 1;
      }
      #secondaryReader {
        width: 50vw;
        flex: none;
        height: 100%;
        padding-top: 20px;
        scroll-padding-top: 20px;
        padding-bottom: 100px;
        order: 3;
      }
      hr {
        align-self: stretch;
        height: auto;
        max-width: 0.5px;
        margin-top: 0px;
        margin-bottom: 0px;
        order: 2;
      }
    }
  </style>

  <div class="container ${showSecondaryArea == false ? "hidden" : ""}" id="container">
    <div id="secondaryReader" class="scrollable">
      $secondaryAreaHTML
    </div>

    <hr class="separator" />

    <div id="primaryReader" class="scrollable">
      $primaryAreaHTML
    </div>
  </div>

  <script>
    document.body.className = 'hidden';
    // console.log('||||hello from initilizeReaderWebview function (in script) in ReaderViewModel!');

    var elements = null;
    var handleScroll = null;

    document.addEventListener("DOMContentLoaded", () => {
      const container = document.getElementById("container");
      elements = [...container.querySelectorAll(".scrollable")];

      var lastScrollTop = 0;
      // console.log('||||last scrollTop variable initialized: ' + lastScrollTop);

      const syncScroll = (scrolledEle, ele) => {
        const scrolledPercent = scrolledEle.scrollTop / (scrolledEle.scrollHeight - scrolledEle.clientHeight);
        const top = scrolledPercent * (ele.scrollHeight - ele.clientHeight);

        const scrolledWidthPercent = scrolledEle.scrollLeft / (scrolledEle.scrollWidth - scrolledEle.clientWidth);
        const left = scrolledWidthPercent * (ele.scrollWidth - ele.clientWidth);

        ele.scrollTo({
          behavior: "instant",
          top,
          left,
        });
      };

      handleScroll = (e) => {
        const scrolledEle = e.target;
        elements.filter((item) => item !== scrolledEle).forEach((ele) => {
          ele.removeEventListener("scroll", handleScroll);
          syncScroll(scrolledEle, ele);
          window.requestAnimationFrame(() => {
            ele.addEventListener("scroll", handleScroll);
          });
        });

        // determine if pass a section header and if so, send a message to Flutter to display the section header in the top app bar
        // console.log('||||e.target:' + e.target);
        const sectionHeaders = scrolledEle.getElementsByClassName('section-box');

        // determine scroll direction and notify Flutter
        try {
          const cur = scrolledEle.scrollTop || 0;
          const last = lastScrollTop || 0;
          const delta = cur - last;
          lastScrollTop = cur;
          if (delta > 10) {
            OnScrollDirection.postMessage('down');
          } else if (delta < -10) {
            OnScrollDirection.postMessage('up');
          }
        } catch (e) {
          // ignore
        }

        // TODO: optimize by only checking elements near the current scroll position instead of all section headers in the scrolled element or by only checking every 5ish handleScroll calls or by having section headers also send a message when they are scrolled past instead of relying on the reader area to detect when a section header is scrolled past
        // determine the top-visible verse id inside the scrolled reader area and notify Flutter
        try {
          // console.log('||||hello from handleScroll function in ReaderViewModel!');
          // console.log('||||scrolled element id: ' + scrolledEle.id);
          const areaPrefix = scrolledEle.id === 'primaryReader' ? 'primary-' : 'secondary-';
          function getTopVisibleId(container, prefix) {
            const items = container.querySelectorAll('[id^="' + prefix + '"]');
            let topId = null;
            let minOffset = Infinity;
            const cRect = container.getBoundingClientRect();
            items.forEach((it) => {
              const r = it.getBoundingClientRect();
              const offset = r.top - cRect.top;
              if (offset >= -10 && offset < minOffset) {
                minOffset = offset;
                topId = it.id;
              }
            });
            return topId;
          }
          const topId = getTopVisibleId(scrolledEle, areaPrefix);
          if (topId) {
            try {
              OnScrollEvent.postMessage(JSON.stringify({
                area: scrolledEle.id === 'primaryReader' ? 'primary' : 'secondary',
                id: topId
              }));
              // console.log('||||topId:' + topId);
              // console.log('||||message posted to OnScrollEvent channel with topId');
              // console.log('||||message content: ' + JSON.stringify({
              //   area: scrolledEle.id === 'primaryReader' ? 'primary' : 'secondary',
              //   id: topId
              // }));
            } catch (err) {
              // ignore posting errors
            }
          }
        } catch (err) {
          // ignore any errors computing top id
        }
      };
      
      ${linkReaderAreaScrolling == true ? """
        elements.forEach((ele) => {
          ele.addEventListener("scroll", handleScroll);
        });
      """ : ""}

      scrollToVerse("$primaryScrollToId");
      ${linkReaderAreaScrolling == false ? """
        scrollToVerse("$secondaryScrollToId");
      """ : ""}

      document.body.className = '$themeName visible';
    });

    // A verse range (e.g. 5-7) or a verse this translation doesn't have falls back to the range or the chapter.
    function scrollToVerse(verseId) {
      const element = document.getElementById(verseId) ||
        document.querySelector('[id^="' + verseId + '-"]') ||
        document.getElementById(verseId.substring(0, verseId.lastIndexOf('-')));
      if (element) {
        element.scrollIntoView();
      }
    }

    function onCreateBookmark(bookmark) {
      OnDoubleClickVerseEvent.postMessage(bookmark);
    }
  </script>
</body>
</html>
""";

    await webviewController.loadHtmlString(html);

    rebuildUi();
  }

  String getFontUri(ByteData data, String mime) {
    final buffer = data.buffer;
    return Uri.dataFromBytes(buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), mimeType: mime).toString();
  }

  Future<void> updateReaderAreaHTMLContent(Area area, String htmlContent) async {
    String areaId;
    if (area == Area.primary) {
      areaId = 'primaryReader';
    } else {
      areaId = 'secondaryReader';
    }
    // jsonEncode makes a safely escaped JS string literal.
    final encoded = jsonEncode(htmlContent);
    await webviewController.runJavaScript('document.getElementById("$areaId").innerHTML = $encoded;');
    rebuildUi();
  }

  Future<void> jumpToHTMLId(String id) async {
    await webviewController.runJavaScript('document.getElementById("$id").scrollIntoView();');
  }

  Future<void> toggleSecondaryAreaHTML(bool showSecondaryArea) async {
    if (showSecondaryArea == false) {
      await webviewController.runJavaScript('document.getElementById("container").classList.add("hidden");');
    } else {
      await webviewController.runJavaScript('document.getElementById("container").classList.remove("hidden");');
    }
  }

  Future<void> toggleLinkedScrollingHTML(bool linkScrolling) async {
    if (linkScrolling == true) {
      await webviewController
          .runJavaScript('elements.forEach((ele) => {ele.addEventListener("scroll", handleScroll);});');
    } else {
      await webviewController
          .runJavaScript('elements.forEach((ele) => {ele.removeEventListener("scroll", handleScroll);});');
    }
  }

  Future<void> updateReaderAreas() async {
    await _biblesService.reloadBiblesJson();

    String primaryAreaHTML = await _readerService.getReaderBookHTML(
      Area.primary,
      viewBy,
      primaryAreaBible,
      bookCode,
      bookmarks,
      showMarks,
      showChaptersAndVerses,
    );
    await updateReaderAreaHTMLContent(Area.primary, primaryAreaHTML);
    if (showSecondaryArea == true) {
      String secondaryAreaHTML = await _readerService.getReaderBookHTML(
        Area.secondary,
        viewBy,
        secondaryAreaBible,
        bookCode,
        bookmarks,
        showMarks,
        showChaptersAndVerses,
      );
      await updateReaderAreaHTMLContent(Area.secondary, secondaryAreaHTML);
    }

    log('$bookCode$chapterNumber');
    await jumpToHTMLId('$bookCode${chapterNumber.toString()}');
  }

  void onRefreshDebug() async {
    await updateReaderAreas();
  }

  @override
  void dispose() {
    webviewController.clearCache();
    super.dispose();
  }

  Future<void> setBookmark(String bookmarkId) async {
    // Save ids without a specific reader area identifier.
    bookmarkId = bookmarkId.replaceAll('primary-', '').replaceAll('secondary-', '');

    // Update the icons in both reader areas.
    await webviewController.runJavaScript('''
      var svgElements = [...document.getElementsByClassName("$bookmarkId-svg")];

      svgElements.forEach((ele) => {
        ele.classList.toggle("bookmarked");
      });
    ''');

    List<String> existingBookmarks = await _settingsService.getBookmarks();

    // If the bookmark already exists, remove it.
    if (existingBookmarks.contains(bookmarkId)) {
      existingBookmarks.remove(bookmarkId);
    } else {
      existingBookmarks.add(bookmarkId);
    }
    await _settingsService.setBookmarks(existingBookmarks);
    rebuildUi();
  }

  void setChapter(dynamic chapter) {
    if (chapter is String) {
      _biblesService.setChapter(int.parse(chapter));
    } else if (chapter is int) {
      _biblesService.setChapter(chapter);
    }
    rebuildUi();
  }

  void onTapCloseSecondaryArea() async {
    onToggleSecondaryArea();
    isPrimaryReaderAreaPopupActive = false;
    isSecondaryReaderAreaPopupActive = false;
    rebuildUi();
  }

  void onTapBook(Area area) {
    _navigationService.clearStackAndShow(
      Routes.navigationBibleDivisionsView,
      arguments: NavigationBibleDivisionsViewArguments(readerArea: area),
    );
  }

  void onTapBibleVersion(Area? area) {
    if (area == Area.primary) {
      isPrimaryReaderAreaPopupActive = !isPrimaryReaderAreaPopupActive;
      isSecondaryReaderAreaPopupActive = false;
    } else if (area == Area.secondary) {
      isSecondaryReaderAreaPopupActive = !isSecondaryReaderAreaPopupActive;
      isPrimaryReaderAreaPopupActive = false;
    } else {
      isPrimaryReaderAreaPopupActive = false;
      isSecondaryReaderAreaPopupActive = false;
    }
    rebuildUi();
  }

  void onTapSearch() {
    _navigationService.clearStackAndShow(Routes.searchView);
  }

  Future<void> onEnableSecondaryArea() async {
    await _settingsService.setShowSecondaryArea(true);
    // Full reload so the secondary area content renders correctly.
    await onChangeTranslationInline(Area.secondary, secondaryAreaBible);
  }

  void onToggleSecondaryArea() async {
    _settingsService.setShowSecondaryArea(!showSecondaryArea);
    await toggleSecondaryAreaHTML(showSecondaryArea);
    rebuildUi();
  }

  void onToggleLinkedScrolling() async {
    _settingsService.setLinkReaderAreaScrolling(!linkReaderAreaScrolling);
    await toggleLinkedScrollingHTML(linkReaderAreaScrolling);
    showToastMsg(linkReaderAreaScrolling == true ? 'Scrolling is linked' : 'Scrolling is unlinked');
    rebuildUi();
  }

  Future<void> onChangeTranslationInline(Area area, String translation) async {
    if (area == Area.primary) {
      await _settingsService.setPrimaryAreaBible(translation);
    } else {
      await _settingsService.setSecondaryAreaBible(translation);
    }

    // Full reload, as on start-up.
    await _reloadReaderAreas();
    rebuildUi();
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [_settingsService, _biblesService];
}
