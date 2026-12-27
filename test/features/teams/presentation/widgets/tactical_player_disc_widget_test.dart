import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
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
