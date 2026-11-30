import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:stacked/stacked.dart';

import '../../../../../common/enums.dart';
import '../../../../../common/themes.dart';
import '../reader_selector_btn/reader_selector_btn.dart';
import 'secondary_reader_appbar_model.dart';

class SecondaryReaderAppbar extends StackedView<SecondaryReaderAppbarModel> {
  const SecondaryReaderAppbar({
    super.key,
    required this.isReaderAreaPopupActive,
    required this.onTapBook,
    required this.onTapBibleVersion,
    required this.onTapClose,
    this.onTapMenu,
    this.showLinkButton = false,
    this.linkReaderAreaScrolling = false,
    this.onToggleLinkedScrolling,
  });

  final bool isReaderAreaPopupActive;
  final Function() onTapBook;
  final Function() onTapBibleVersion;
  final Function() onTapClose;
  final Function()? onTapMenu;
  final bool showLinkButton;
  final bool linkReaderAreaScrolling;
  final Function()? onToggleLinkedScrolling;

  @override
  Widget builder(
    BuildContext context,
    SecondaryReaderAppbarModel viewModel,
    Widget? child,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      color: context.appColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(
            width: 52,
            height: 29,
          ),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: ReaderSelectorBtn(
                    readerArea: Area.secondary,
                    isActive: isReaderAreaPopupActive,
                    onTapBook: onTapBook,
                    onTapBibleVersion: onTapBibleVersion,
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onTapClose,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 9.0),
                      child: PhosphorIcon(
                        PhosphorIconsBold.x,
                        color: context.appColors.iconOnDark,
                        size: 20.0,
                        semanticLabel: 'Close',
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
    );
  }

  @override
  SecondaryReaderAppbarModel viewModelBuilder(
    BuildContext context,
  ) =>
      SecondaryReaderAppbarModel();
}
