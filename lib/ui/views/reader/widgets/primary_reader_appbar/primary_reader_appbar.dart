import 'package:material_ui/material_ui.dart';
import 'package:stacked/stacked.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import '../../../../../common/enums.dart';
import '../../../../../common/themes.dart';
import '../reader_selector_btn/reader_selector_btn.dart';
import 'primary_reader_appbar_model.dart';

class PrimaryReaderAppbar extends StackedView<PrimaryReaderAppbarModel> {
  const PrimaryReaderAppbar({
    super.key,
    required this.isReaderAreaPopupActive,
    required this.onTapSearch,
    required this.onTapBook,
    required this.onTapBibleVersion,
    this.onTapMenu,
    this.showLinkButton = false,
    this.linkReaderAreaScrolling = false,
    this.onToggleLinkedScrolling,
    this.onTapAddSecondary,
  });

  final bool isReaderAreaPopupActive;
  final Function() onTapSearch;
  final Function() onTapBook;
  final Function() onTapBibleVersion;
  final Function()? onTapMenu;
  final bool showLinkButton;
  final bool linkReaderAreaScrolling;
  final Function()? onToggleLinkedScrolling;
  final Function()? onTapAddSecondary;

  @override
  Widget builder(
    BuildContext context,
    PrimaryReaderAppbarModel viewModel,
    Widget? child,
  ) {
    return SafeArea(
      child: Container(
        color: context.appColors.surface,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTapSearch,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: PhosphorIcon(
                    PhosphorIconsBold.magnifyingGlass,
                    color: context.appColors.iconOnDark,
                    size: 20.0,
                    semanticLabel: 'Search',
                  ),
                ),
              ),
            ),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: ReaderSelectorBtn(
                      readerArea: Area.primary,
                      isActive: isReaderAreaPopupActive,
                      onTapBook: onTapBook,
                      onTapBibleVersion: onTapBibleVersion,
                    ),
                  ),
                  if (onTapAddSecondary != null)
                    Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: onTapAddSecondary,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 9.0),
                          child: PhosphorIcon(
                            PhosphorIconsBold.plus,
                            color: context.appColors.iconOnDark,
                            size: 20.0,
                            semanticLabel: 'Add secondary',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showLinkButton && onToggleLinkedScrolling != null)
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: onToggleLinkedScrolling,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: PhosphorIcon(
                          linkReaderAreaScrolling
                              ? PhosphorIcons.linkSimpleHorizontal
                              : PhosphorIcons.linkSimpleHorizontalBreak,
                          color: context.appColors.iconOnDark,
                          size: 22.0,
                          semanticLabel: 'Link',
                        ),
                      ),
                    ),
                  ),
                if (onTapMenu != null)
                  Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: onTapMenu,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: PhosphorIcon(
                          PhosphorIconsBold.list,
                          color: context.appColors.iconOnDark,
                          size: 20.0,
                          semanticLabel: 'Menu',
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 52.0),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  PrimaryReaderAppbarModel viewModelBuilder(
    BuildContext context,
  ) =>
      PrimaryReaderAppbarModel();
}
