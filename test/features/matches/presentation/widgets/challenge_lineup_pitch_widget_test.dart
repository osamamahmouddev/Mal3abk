import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mal3abk/features/matches/presentation/widgets/challenge_lineup_pitch_widget.dart';
import 'package:mal3abk/features/matches/presentation/widgets/challenge_lineup_player_position_widget.dart';
import 'package:mal3abk/features/teams/data/models/tactics_board_model.dart';
import 'package:mal3abk/features/teams/data/models/team_profile_model.dart';

import '../../../../helpers/teams_fixtures.dart';

Widget buildTestApp({required bool disableAnimations}) {
  final baseProfile = teamProfile();
  final profile = TeamProfileModel(
    id: baseProfile.id,
    name: baseProfile.name,
    city: baseProfile.city,
    governorate: baseProfile.governorate,
    captainId: baseProfile.captainId,
    isPublic: baseProfile.isPublic,
    isRecruiting: baseProfile.isRecruiting,
    isOpenForChallenges: baseProfile.isOpenForChallenges,
    canBeChallenged: baseProfile.canBeChallenged,
    isCallerMember: baseProfile.isCallerMember,
    stats: baseProfile.stats,
    roster: baseProfile.roster,
    tactics: const TacticsBoardModel(
      playersPerSide: 5,
      formationName: '1-2-1',
      slots: ['captain-1', 'player-2', null, null, null],
    ),
  );

  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (_, _) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: ChallengeLineupPitchWidget(profile: profile),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('challenge detail pitch is horizontal and has no bouncing ball', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(disableAnimations: true));

    final pitchAspect = tester.widget<AspectRatio>(find.byType(AspectRatio));
    expect(pitchAspect.aspectRatio, greaterThan(1));
    expect(find.byType(Lottie), findsNothing);
  });

  testWidgets('reduced motion shows the complete lineup without waiting', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(disableAnimations: true));
    await tester.pump();

    expect(find.text('أحمد سامي'), findsOneWidget);
    expect(find.text('كريم عادل'), findsOneWidget);
  });

  testWidgets('lineup players finish their staggered entrance', (tester) async {
    await tester.pumpWidget(buildTestApp(disableAnimations: false));
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.text('أحمد سامي'), findsOneWidget);
    expect(find.text('كريم عادل'), findsOneWidget);
  });

  testWidgets('lineup player icons enter in a visible stagger', (tester) async {
    await tester.pumpWidget(buildTestApp(disableAnimations: false));

    var players = tester.widgetList<ChallengeLineupPlayerPositionWidget>(
      find.byType(ChallengeLineupPlayerPositionWidget),
    );
    expect(players, isNotEmpty);
    expect(players.any((player) => player.progress > 0), isFalse);

    await tester.pump(const Duration(milliseconds: 420));
    players = tester.widgetList<ChallengeLineupPlayerPositionWidget>(
      find.byType(ChallengeLineupPlayerPositionWidget),
    );
    expect(players.any((player) => player.progress > 0), isTrue);
    expect(players.any((player) => player.progress == 0), isTrue);
  });
}
