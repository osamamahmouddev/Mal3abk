import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/widgets/animated_splash_content.dart';
import 'package:mal3abk/core/widgets/app_state_screen.dart';

void main() {
  testWidgets('splash mode renders the animated splash content', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(393, 852),
        builder: (context, _) => const MaterialApp(
          home: AppStateScreen(mode: AppStateScreenMode.splash),
        ),
      ),
    );

    expect(find.byType(AnimatedSplashContent), findsOneWidget);
    expect(
      tester.getSize(find.byType(AnimatedSplashContent)).width,
      tester.getSize(find.byType(AppStateScreen)).width,
    );
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.byKey(const ValueKey('splash-ball-lottie')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2200));
    expect(find.byKey(const ValueKey('splash-wordmark')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
