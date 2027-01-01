import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/styles/app_icons.dart';
import 'package:mal3abk/core/widgets/app_checkbox_widget.dart';

void main() {
  testWidgets('keeps the check glyph direction in an RTL layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: AppCheckboxWidget(value: true)),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final check = tester.widget<Icon>(find.byIcon(AppIcons.checkRounded));
    expect(check.textDirection, TextDirection.ltr);
    expect(tester.takeException(), isNull);
  });
}
