import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mal3abk/features/teams/domain/use_cases/join_team_by_code_use_case.dart';
import 'package:mal3abk/features/teams/domain/use_cases/preview_team_invite_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockTeamsRepo extends Mock implements TeamsRepo {}

void main() {
  const code = '0123456789ABCDEF0123456789ABCDEF';
  const failure = AppApiFailure(message: 'x');
  late _MockTeamsRepo repo;

  setUp(() {
    repo = _MockTeamsRepo();
    when(
      () => repo.acceptInvitation(any()),
    ).thenAnswer((_) async => const ApiResult.failure(failure));
    when(
      () => repo.previewInvitation(any()),
    ).thenAnswer((_) async => const ApiResult.failure(failure));
  });

  test('a squad link code is previewed and joined like a team code', () async {
    await PreviewTeamInviteUseCase(teamsRepo: repo)(code.toLowerCase());
    await JoinTeamByCodeUseCase(teamsRepo: repo)(' $code ');

    verify(() => repo.previewInvitation(code)).called(1);
    verify(() => repo.acceptInvitation(code)).called(1);
  });

  test('a code of neither shape never reaches the server', () async {
    for (final bad in ['', 'ABC12', '${code}0', 'G' * 32, '../../admin']) {
      await PreviewTeamInviteUseCase(teamsRepo: repo)(bad);
      await JoinTeamByCodeUseCase(teamsRepo: repo)(bad);
    }

    verifyNever(() => repo.previewInvitation(any()));
    verifyNever(() => repo.acceptInvitation(any()));
  });
}
