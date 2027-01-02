import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/styles/app_colors.dart';
import 'package:mal3abk/core/theme/app_theme_preference.dart';
import 'package:mal3abk/core/widgets/theme_refresh_widget.dart';

class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: AppColors.cardBackground);
}

void main() {
  tearDown(() => AppThemePreference.mode.value = ThemeMode.light);

  testWidgets('an open page takes the new colours when the mode changes', (
    tester,
  ) async {
    AppThemePreference.mode.value = ThemeMode.light;
    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: AppThemePreference.mode,
        // The page is const, so only the refresh can rebuild it.
        child: const _Card(),
        builder: (context, mode, child) =>
            ThemeRefreshWidget(mode: mode, child: child!),
      ),
    );
    Color shown() => tester.widget<ColoredBox>(find.byType(ColoredBox)).color;
    final light = shown();

    AppThemePreference.mode.value = ThemeMode.dark;
    await tester.pump();

    expect(shown(), isNot(light));
    expect(shown(), AppColors.cardBackground);
  });
}
