import 'package:bible_side/common/enums.dart';
import 'package:bible_side/common/themes.dart';
import 'package:bible_side/ui/views/search/widgets/search_filter_item/search_filter_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final theme in AppTheme.values) {
    for (final selected in [false, true]) {
      testWidgets('${theme.name} ${selected ? 'selected' : 'unselected'} chip matches the search bar', (tester) async {
        final themeData = AppThemes.getTheme(theme);
        final colors = themeData.extension<AppColorsExtension>()!;
        await tester.pumpWidget(MaterialApp(
          theme: themeData,
          home: Scaffold(body: SearchFilterItem(item: 'TORAH', isSelected: selected, onSelected: (_) {})),
        ));

        final box = tester.widget<Container>(find.byType(Container).first).decoration as BoxDecoration;
        expect(box.color, colors.inputBackground);
        expect((box.border as Border).top.color, selected ? colors.primary : colors.inputBorder);
      });
    }
  }
}
