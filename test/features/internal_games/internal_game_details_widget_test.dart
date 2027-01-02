import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/localization/generated/codegen_loader.g.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/core/widgets/custom_button.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_page_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_invite_request_body.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_invite_result_model.dart';
import 'package:mal3abk/features/internal_games/domain/repos/internal_games_repo.dart';
import 'package:mal3abk/features/internal_games/domain/use_cases/assign_internal_game_player_use_case.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_game_details_cubit.dart';
import 'package:mal3abk/features/internal_games/presentation/widgets/internal_game_details_bloc_builder.dart';
import 'package:mal3abk/features/internal_games/presentation/widgets/internal_game_invite_players_sheet_widget.dart';
import 'package:mal3abk/features/internal_games/presentation/widgets/internal_game_list_card_widget.dart';
import 'package:mal3abk/features/internal_games/presentation/screens/internal_games_screen.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_games_route_model.dart';
import 'package:mal3abk/features/internal_games/presentation/cubit/internal_games_cubit.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

class WidgetGamesRepo extends Mock implements InternalGamesRepo {}

Future<void> pumpGameDetails(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('ar')],
      path: 'assets/translations',
      startLocale: const Locale('ar'),
      fallbackLocale: const Locale('ar'),
      saveLocale: false,
      assetLoader: const CodegenLoader(),
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text('Friday game'), findsOneWidget);
}

Future<void> pumpEmptyInternalGamesScreen(
  WidgetTester tester,
  Widget child,
) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('ar')],
      path: 'assets/translations',
      startLocale: const Locale('ar'),
      fallbackLocale: const Locale('ar'),
      saveLocale: false,
      assetLoader: const CodegenLoader(),
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

InternalGameModel memberGame({
  int? attendance,
  bool leader = false,
  bool includePending = false,
}) => InternalGameModel.fromJson({
  'id': 'game-1',
  'teamId': 'team-1',
  'title': 'Friday game',
  'startsAtUtc': '2027-01-01T18:00:00Z',
  'responseDeadlineUtc': '2027-01-01T17:00:00Z',
  'durationMinutes': 60,
  'playersPerSide': 5,
  'status': 1,
  'version': 2,
  'canManage': leader,
  'canRespond': true,
  'participants': [
    {
      'playerId': 'me',
      'playerName': 'Mona',
      'isMe': true,
      'attendance': attendance,
    },
    {'playerId': 'other', 'playerName': 'Ali', 'attendance': 1, 'side': 1},
    if (includePending)
      {'playerId': 'pending', 'playerName': 'Hassan', 'attendance': null},
  ],
});

void main() {
  setUpAll(() async {
    registerFallbackValue(
      const InternalGameInviteRequestBody(version: 1, playerIds: []),
    );
    SharedPreferences.setMockInitialValues({});
    CairoTime.initialize();
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('member can RSVP and see the roster without captain controls', (
    tester,
  ) async {
    final repo = WidgetGamesRepo();
    when(
      () => repo.get('game-1'),
    ).thenAnswer((_) async => ApiResult.success(memberGame()));
    when(
      () => repo.respond('game-1', any()),
    ).thenAnswer((_) async => ApiResult.success(memberGame(attendance: 1)));
    final cubit = InternalGameDetailsCubit(
      repo: repo,
      assign: AssignInternalGamePlayerUseCase(repo: repo),
    );
    addTearDown(cubit.close);
    await cubit.load('game-1');
    await pumpGameDetails(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const InternalGameDetailsBlocBuilder(id: 'game-1'),
      ),
    );

    expect(find.text('Mona'), findsNWidgets(2));
    expect(find.byType(DropdownButton<int>), findsNothing);
    expect(find.text('اعتماد المجموعات'), findsNothing);
    await tester.tap(find.widgetWithText(CustomButton, 'جاي'));
    await tester.pumpAndSettle();

    final body = verify(
      () => repo.respond('game-1', captureAny()),
    ).captured.single;
    expect(body, {'version': 2, 'status': 1});
    expect(find.text('لسه مردّش'), findsOneWidget);
  });

  testWidgets('internal game card previews attendees and going count', (
    tester,
  ) async {
    await pumpGameDetails(
      tester,
      InternalGameListCardWidget(game: memberGame(), onTap: () {}),
    );

    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(find.text('جاي: 1'), findsOneWidget);
    expect(find.textContaining('لاعب لكل فريق'), findsOneWidget);
  });

  testWidgets('captain only sees allocation controls for confirmed players', (
    tester,
  ) async {
    final repo = WidgetGamesRepo();
    when(
      () => repo.get('game-1'),
    ).thenAnswer((_) async => ApiResult.success(memberGame(leader: true)));
    final cubit = InternalGameDetailsCubit(
      repo: repo,
      assign: AssignInternalGamePlayerUseCase(repo: repo),
    );
    addTearDown(cubit.close);
    await cubit.load('game-1');
    await pumpGameDetails(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const InternalGameDetailsBlocBuilder(id: 'game-1'),
      ),
    );

    await tester.scrollUntilVisible(
      find.byType(DropdownButton<int>),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(DropdownButton<int>), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('اعتماد المجموعات'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('اعتماد المجموعات'), findsOneWidget);
  });

  testWidgets('captain can invite an unanswered teammate to the game', (
    tester,
  ) async {
    final repo = WidgetGamesRepo();
    when(() => repo.get('game-1')).thenAnswer(
      (_) async =>
          ApiResult.success(memberGame(leader: true, includePending: true)),
    );
    when(() => repo.invite('game-1', any())).thenAnswer(
      (_) async => const ApiResult.success(
        InternalGameInviteResultModel(invitedCount: 1),
      ),
    );
    final cubit = InternalGameDetailsCubit(
      repo: repo,
      assign: AssignInternalGamePlayerUseCase(repo: repo),
    );
    addTearDown(cubit.close);
    await cubit.load('game-1');
    await pumpGameDetails(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const InternalGameDetailsBlocBuilder(id: 'game-1'),
      ),
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(CustomButton, 'ادعُ لاعبين'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(CustomButton, 'ادعُ لاعبين'));
    await tester.pumpAndSettle();
    expect(find.text('Hassan'), findsNWidgets(3));
    expect(find.text('ادعُ لاعبين للماتش'), findsOneWidget);
    expect(find.text('ادعُ لاعبي الفريق'), findsOneWidget);
    expect(find.text('ابحث عن لاعب...'), findsOneWidget);
    expect(find.textContaining('جايين'), findsOneWidget);
    expect(find.text('اختار لاعبين الأول'), findsOneWidget);
    expect(find.text('internal_games.invite_players'), findsNothing);
    expect(find.text('internal_games.invite_players_hint'), findsNothing);
    expect(find.text('internal_games.send_invites'), findsNothing);
    final ballCenter = tester.getCenter(
      find.byKey(const ValueKey('internal-game-invite-hero-ball')),
    );
    final checkCenter = tester.getCenter(
      find.byKey(const ValueKey('internal-game-invite-hero-check')),
    );
    expect(checkCenter.dx, greaterThan(ballCenter.dx));

    await tester.tap(find.text('Hassan').last);
    await tester.pumpAndSettle();
    expect(find.text('1 محدد'), findsOneWidget);
    expect(find.textContaining('إرسال الدعوات'), findsOneWidget);
    await tester.tap(find.byType(CustomButton).last);
    await tester.pumpAndSettle();

    final request =
        verify(() => repo.invite('game-1', captureAny())).captured.single
            as InternalGameInviteRequestBody;
    expect(request.version, 2);
    expect(request.playerIds, ['pending']);
    expect(find.text('تم إرسال الدعوات ✓'), findsOneWidget);
    expect(find.text('بانتظار الرد'), findsOneWidget);
    expect(find.byType(InternalGameInvitePlayersSheetWidget), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded).last);
    await tester.pumpAndSettle();
    expect(find.byType(InternalGameInvitePlayersSheetWidget), findsNothing);
  });

  testWidgets('empty internal games show centered empty state and one CTA', (
    tester,
  ) async {
    final repo = WidgetGamesRepo();
    when(
      () => repo.list('team-1', 1),
    ).thenAnswer((_) async => const ApiResult.success(InternalGamePageModel()));
    final cubit = InternalGamesCubit(repo: repo);
    addTearDown(cubit.close);
    await cubit.load('team-1');

    await pumpEmptyInternalGamesScreen(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const InternalGamesScreen(
          args: InternalGamesRouteModel(teamId: 'team-1', canCreate: true),
        ),
      ),
    );

    expect(find.text('لسه مفيش تقسيمات'), findsOneWidget);
    expect(find.textContaining('ادعُ أعضاء فريقك'), findsOneWidget);
    expect(find.widgetWithText(CustomButton, 'إنشاء تقسيمة'), findsOneWidget);
  });
}
