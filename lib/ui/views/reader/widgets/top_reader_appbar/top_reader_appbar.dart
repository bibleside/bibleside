import 'package:material_ui/material_ui.dart';
import 'package:stacked/stacked.dart';

import '../../../../../common/themes.dart';
import 'top_reader_appbar_model.dart';

class TopReaderAppbar extends StackedView<TopReaderAppbarModel> {
  TopReaderAppbar({
    super.key,
    this.isReaderAreaPopupActive = true,
    required this.onTapBook,
    required this.onTapBibleVersion,
    required this.book,
    required this.chapter,
    required this.verse,
    required this.primaryVersion,
    required this.secondaryVersion,
  });

  final bool isReaderAreaPopupActive;
  final Function() onTapBook;
  final Function() onTapBibleVersion;
  final String book;
  final int chapter;
  final int verse;
  final String primaryVersion;
  final String? secondaryVersion;

  @override
  Widget builder(
    BuildContext context,
    TopReaderAppbarModel viewModel,
    Widget? child,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          height: 30,
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          decoration: BoxDecoration(
            color: context.appColors.surface,
          ),
          child: Center(
            child: Text(
              viewModel.getSectionPrimaryORSecondary(primaryVersion, secondaryVersion, book, chapter, verse),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15.0,
                color: context.appColors.textOnDark,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  TopReaderAppbarModel viewModelBuilder(
    BuildContext context,
  ) =>
      TopReaderAppbarModel();
}
