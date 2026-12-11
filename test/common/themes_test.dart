import 'package:bible_side/common/enums.dart';
import 'package:bible_side/common/themes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  AppColorsExtension tokens(AppTheme theme) => AppThemes.getTheme(theme).extension<AppColorsExtension>()!;

  test('lerp blends readerSelectorBackground with itself', () {
    final light = tokens(AppTheme.light);
    final contrast = tokens(AppTheme.contrast);

    final halfway = light.lerp(contrast, 0.5) as AppColorsExtension;

    expect(
      halfway.readerSelectorBackground,
      Color.lerp(light.readerSelectorBackground, contrast.readerSelectorBackground, 0.5),
    );
  });
}
