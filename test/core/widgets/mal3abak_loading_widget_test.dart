import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/widgets/mal3abak_loading_widget.dart';
import 'package:mal3abk/core/widgets/spinning_ball_widget.dart';

void main() {
  Widget app({required bool reduceMotion}) => MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: const Scaffold(
          body: Center(child: Mal3abakLoadingWidget(horizontalMovement: true)),
        ),
      ),
    ),
  );

  testWidgets('splash ball moves horizontally when motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(app(reduceMotion: false));
    await tester.pump();
    final startX = tester.getCenter(find.byType(SpinningBallWidget)).dx;

    await tester.pump(const Duration(milliseconds: 600));
    final movedX = tester.getCenter(find.byType(SpinningBallWidget)).dx;

    expect((movedX - startX).abs(), greaterThan(1));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      const MaterialApp(home: ColoredBox(color: Colors.black)),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('splash ball stays still with Reduce Motion', (tester) async {
    await tester.pumpWidget(app(reduceMotion: true));
    await tester.pump();
    final startX = tester.getCenter(find.byType(SpinningBallWidget)).dx;

    await tester.pump(const Duration(milliseconds: 600));
    final endX = tester.getCenter(find.byType(SpinningBallWidget)).dx;

    expect(endX, startX);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
