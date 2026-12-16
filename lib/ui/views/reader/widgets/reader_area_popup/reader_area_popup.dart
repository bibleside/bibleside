import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:stacked/stacked.dart';

import '../../../../../common/bibles.dart';
import '../../../../../common/enums.dart';
import '../../../../../common/themes.dart';
import '../../../../common/ui_helpers.dart';
import 'reader_area_popup_model.dart';

class ReaderAreaPopup extends StackedView<ReaderAreaPopupModel> {
  const ReaderAreaPopup({
    super.key,
    required this.readerArea,
    required this.onClosePopup,
    required this.onSelectTranslation,
  });

  final Area readerArea;
  final Function() onClosePopup;
  final Function(Area, String) onSelectTranslation;

  @override
  Widget builder(
    BuildContext context,
    ReaderAreaPopupModel viewModel,
    Widget? child,
  ) {
    final showBothAreas = viewModel.showSecondaryArea && shouldSwitchToWideLayout(context);
    return Container(
      color: context.appColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      child: showBothAreas
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _translationList(context, viewModel, Area.primary)),
                const SizedBox(width: 12.0),
                Expanded(child: _translationList(context, viewModel, Area.secondary)),
              ],
            )
          : _translationList(context, viewModel, readerArea, markOtherArea: true),
    );
  }

  String _title(ReaderAreaPopupModel viewModel, Area area) {
    if (!viewModel.showSecondaryArea) return 'Translations';
    return area == Area.primary ? 'Primary' : 'Secondary';
  }

  Widget _translationList(
    BuildContext context,
    ReaderAreaPopupModel viewModel,
    Area area, {
    bool markOtherArea = false,
  }) {
    final selected = area == Area.primary ? viewModel.primaryBible : viewModel.secondaryBible;
    final selectedByOther = area == Area.primary ? viewModel.secondaryBible : viewModel.primaryBible;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
          child: Text(
            _title(viewModel, area),
            style: TextStyle(
              color: context.appColors.textOnDark.withAlpha(150),
              fontSize: 12.0,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: viewModel.translations.map((translation) {
                final isSelected = translation == selected;
                final isSelectedByOther =
                    markOtherArea && viewModel.showSecondaryArea && !isSelected && translation == selectedByOther;

                return Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () {
                      onSelectTranslation(area, translation);
                      onClosePopup();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: (isSelected || isSelectedByOther)
                            ? context.appColors.readerSelectorBackground
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  translation,
                                  style: TextStyle(
                                    color: context.appColors.textOnDark,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                                Text(
                                  '${bibleVersionsMapping[translation]}',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: context.appColors.textOnDark.withAlpha(180),
                                    fontSize: 10.0,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            PhosphorIcon(
                              PhosphorIconsBold.check,
                              color: context.appColors.iconOnDark,
                              size: 16.0,
                            )
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  @override
  ReaderAreaPopupModel viewModelBuilder(
    BuildContext context,
  ) =>
      ReaderAreaPopupModel();
}
