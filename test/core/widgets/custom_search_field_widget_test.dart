import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/styles/app_colors.dart';
import 'package:mal3abk/core/widgets/custom_search_field_widget.dart';

void main() {
  testWidgets('keeps one full-height focused border in dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.darkAccent,
              surface: AppColors.darkSurface,
              surfaceContainerHighest: AppColors.darkInputBackground,
              outline: AppColors.darkBorder,
              onSurfaceVariant: AppColors.darkTextMuted,
            ),
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: CustomSearchFieldWidget(hintText: 'Search teams'),
            ),
          ),
        ),
      ),
    );

    final fieldFinder = find.byType(TextField);
    final surfaceFinder = find.byKey(
      const ValueKey('custom-search-field-surface'),
    );
    final unfocusedSurface = tester.widget<Container>(surfaceFinder);
    final unfocusedDecoration = unfocusedSurface.decoration! as BoxDecoration;
    expect(unfocusedDecoration.border!.top.color, AppColors.darkBorder);

    await tester.tap(fieldFinder);
    await tester.pump();

    final field = tester.widget<TextField>(fieldFinder);
    final surface = tester.widget<Container>(surfaceFinder);
    final surfaceDecoration = surface.decoration! as BoxDecoration;
    expect(field.decoration!.filled, isFalse);
    expect(field.decoration!.border, InputBorder.none);
    expect(field.decoration!.focusedBorder, InputBorder.none);
    expect(surfaceDecoration.border!.top.color, AppColors.darkAccent);
    expect(surfaceDecoration.border!.top.width, 1.5);
    expect(tester.getSize(surfaceFinder).height, 50.h);
    expect(tester.takeException(), isNull);
  });
}
