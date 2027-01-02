import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/widgets/animated_brand_wordmark_widget.dart';
import 'package:mal3abk/core/widgets/brand_wordmark_widget.dart';

void main() {
  Widget app({required bool reduceMotion}) => MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: const Scaffold(
          body: Center(
            child: AnimatedBrandWordmarkWidget(
              isDarkBackground: true,
              height: 42,
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('brand wordmark animates in when motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(app(reduceMotion: false));

    expect(find.byType(BrandWordmarkWidget), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      const MaterialApp(home: ColoredBox(color: Colors.white)),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('brand wordmark is still with Reduce Motion', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(BrandWordmarkWidget), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
