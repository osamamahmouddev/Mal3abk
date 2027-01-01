import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/domain/use_cases/create_team_story_use_case.dart';
import 'package:mal3abk/features/teams/presentation/cubit/my_teams_cubit.dart';
import 'package:mal3abk/features/teams/presentation/cubit/team_social_cubit.dart';
import 'package:mal3abk/features/teams/presentation/widgets/team_stories_feed_widget.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_localized.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

void main() {
  testWidgets('keeps the story area visible with a retry when loading fails', (
    tester,
  ) async {
    final repo = _MockTeamsRepo();
    when(
      () => repo.getMyTeams(),
    ).thenAnswer((_) async => const ApiResult.success([]));
    when(() => repo.getActiveTeamStories()).thenAnswer(
      (_) async => const ApiResult.failure(
        AppApiFailure(message: 'common.unexpected_error', statusCode: 404),
      ),
    );

    final myTeamsCubit = MyTeamsCubit(teamsRepo: repo);
    final socialCubit = TeamSocialCubit(
      teamsRepo: repo,
      createTeamStoryUseCase: CreateTeamStoryUseCase(teamsRepo: repo),
    );
    addTearDown(myTeamsCubit.close);
    addTearDown(socialCubit.close);
    await myTeamsCubit.load();
    await socialCubit.loadStories();

    await pumpLocalized(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: myTeamsCubit),
          BlocProvider.value(value: socialCubit),
        ],
        child: const TeamStoriesFeedWidget(),
      ),
    );

    expect(socialCubit.state.storiesErrorMessage, 'common.unexpected_error');
    expect(find.text('حالات الفرق'), findsOneWidget);
    expect(
      find.text('حدث خطأ غير متوقع. يرجى المحاولة لاحقاً.'),
      findsOneWidget,
    );

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pumpAndSettle();

    verify(() => repo.getActiveTeamStories()).called(2);
    expect(find.text('حالات الفرق'), findsOneWidget);
  });
}
