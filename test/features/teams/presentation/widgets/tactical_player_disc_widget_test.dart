import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/theme/app_theme.dart';
import 'package:mal3abk/core/theme/app_theme_preference.dart';
import 'package:mal3abk/features/teams/presentation/widgets/tactical_pitch_painter.dart';
import 'package:mal3abk/features/teams/presentation/widgets/tactical_player_disc_widget.dart';

void main() {
  testWidgets('empty formation slot uses an add icon and empty label', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TacticalPlayerDiscWidget(
                slot: 2,
                label: '+',
                name: 'فاضي',
                isSelected: false,
                isGoalkeeper: false,
                isEmptySlot: true,
                onTap: _noop,
                onSwap: _noopSwap,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(find.text('فاضي'), findsOneWidget);
    expect(find.text('+'), findsNothing);
  });

  testWidgets('dark empty formation slot has dashed circle and label', (
    tester,
  ) async {
    AppThemePreference.mode.value = ThemeMode.dark;
    addTearDown(() => AppThemePreference.mode.value = ThemeMode.light);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.dark,
          home: const Scaffold(
            body: Center(
              child: TacticalPlayerDiscWidget(
                slot: 2,
                label: '+',
                name: 'فاضي',
                isSelected: false,
                isGoalkeeper: false,
                isEmptySlot: true,
                onTap: _noop,
                onSwap: _noopSwap,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.byKey(const ValueKey('tactical-empty-slot-circle')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('tactical-empty-slot-label')),
      findsOneWidget,
    );
    expect(find.text('فاضي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('tactical pitch painter repaints when its theme changes', () {
    const light = TacticalPitchPainter();
    const dark = TacticalPitchPainter(isDark: true);

    expect(dark.shouldRepaint(light), isTrue);
    expect(dark.shouldRepaint(dark), isFalse);
  });

  testWidgets('entrance progress fades and scales a player slot', (
    tester,
  ) async {
    Widget buildDisc(double progress) => ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: TacticalPlayerDiscWidget(
              slot: 1,
              label: 'A',
              name: 'Player',
              isSelected: false,
              isGoalkeeper: false,
              entranceProgress: progress,
              onTap: _noop,
              onSwap: _noopSwap,
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(buildDisc(0));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

    await tester.pumpWidget(buildDisc(1));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
  });
}

void _noop() {}

void _noopSwap(int from, int to) {}
