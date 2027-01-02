import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/animations/ball_loader_widget.dart';
import 'package:mal3abk/core/animations/pitch_line_draw_widget.dart';
import 'package:mal3abk/core/animations/scoreboard_flip_widget.dart';
import 'package:mal3abk/core/animations/turf_shimmer.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  Widget app(Widget child, {bool reduced = false}) => MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );

  testWidgets('ball loader runs only while active', (tester) async {
    await tester.pumpWidget(app(const BallLoader()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(app(const BallLoader(active: false)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('pitch lines finish drawing and stay still', (tester) async {
    await tester.pumpWidget(app(const PitchLineDraw()));
    expect(find.byType(PitchLineDraw), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('all four primitives honor Reduce Motion', (tester) async {
    await tester.pumpWidget(
      app(
        const Column(
          children: [
            BallLoader(),
            PitchLineDraw(),
            ScoreboardFlip(
              value: '2',
              style: TextStyle(),
              tileColor: Colors.black,
            ),
            TurfShimmer(child: SizedBox(width: 80, height: 30)),
          ],
        ),
        reduced: true,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('2'), findsOneWidget);
    expect(tester.widget<Shimmer>(find.byType(Shimmer)).enabled, isFalse);
  });

  testWidgets('turf shimmer follows right-to-left direction', (tester) async {
    await tester.pumpWidget(
      app(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: TurfShimmer(child: SizedBox(width: 80, height: 30)),
        ),
      ),
    );
    expect(
      tester.widget<Shimmer>(find.byType(Shimmer)).direction,
      ShimmerDirection.rtl,
    );
  });
}
