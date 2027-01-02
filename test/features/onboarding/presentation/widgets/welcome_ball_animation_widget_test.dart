import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mal3abk/features/onboarding/presentation/widgets/welcome_ball_animation_widget.dart';

void main() {
  Widget app({required bool reduceMotion}) => MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: const Stack(children: [WelcomeBallAnimationWidget()]),
      ),
    ),
  );

  testWidgets('welcome ball moves when motion is enabled', (tester) async {
    await tester.pumpWidget(app(reduceMotion: false));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(Lottie), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      const MaterialApp(home: ColoredBox(color: Colors.black)),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('welcome ball stays still with Reduce Motion', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(Lottie), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
