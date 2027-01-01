import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/squad_promo/data/models/squad_promo_invite_model.dart';
import 'package:mal3abk/features/squad_promo/data/models/squad_promo_status_model.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/create_squad_promo_invite_use_case.dart';
import 'package:mal3abk/features/squad_promo/domain/use_cases/get_squad_promo_status_use_case.dart';
import 'package:mal3abk/features/squad_promo/presentation/cubit/squad_promo_cubit.dart';
import 'package:mal3abk/features/squad_promo/presentation/cubit/squad_promo_state.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';
import 'package:mal3abk/features/teams/domain/repos/teams_repo.dart';
import 'package:mocktail/mocktail.dart';

class _TeamsRepoMock extends Mock implements TeamsRepo {}

class _GetStatusUseCaseMock extends Mock
    implements GetSquadPromoStatusUseCase {}

class _CreateInviteUseCaseMock extends Mock
    implements CreateSquadPromoInviteUseCase {}

void main() {
  late _TeamsRepoMock teamsRepo;
  late _GetStatusUseCaseMock getStatus;
  late _CreateInviteUseCaseMock createInvite;
  late SquadPromoCubit cubit;

  const team = TeamSummaryModel(
    id: 'team-1',
    name: 'Friday team',
    city: 'Cairo',
    governorate: 'Cairo',
    captainId: 'captain-1',
    memberCount: 3,
    rating: 4,
    matchesPlayed: 5,
    isRecruiting: true,
    isOpenForChallenges: true,
  );
  const status = SquadPromoStatusModel(
    status: 'in_progress',
    reasonCode: 'need_four_referred_members',
    featureEnabled: true,
    isQualified: false,
    canRedeem: false,
    activeTeamMembers: 3,
    requiredTeamMembers: 5,
    attributedActiveMembers: 2,
    requiredAttributedMembers: 4,
    discountPercent: 15,
  );

  setUp(() {
    teamsRepo = _TeamsRepoMock();
    getStatus = _GetStatusUseCaseMock();
    createInvite = _CreateInviteUseCaseMock();
    cubit = SquadPromoCubit(
      teamsRepo: teamsRepo,
      getSquadPromoStatusUseCase: getStatus,
      createSquadPromoInviteUseCase: createInvite,
    );
  });

  tearDown(() async => cubit.close());

  test('loads teams and server-owned progress', () async {
    when(
      () => teamsRepo.getMyTeams(),
    ).thenAnswer((_) async => const ApiResult.success([team]));
    when(
      () => getStatus('team-1'),
    ).thenAnswer((_) async => const ApiResult.success(status));

    final streamExpectation = expectLater(
      cubit.stream,
      emitsInOrder([
        const SquadPromoState.loading(),
        const SquadPromoState.teamsLoaded(
          teams: [team],
          selectedTeamId: 'team-1',
        ),
        const SquadPromoState.teamsLoaded(
          teams: [team],
          selectedTeamId: 'team-1',
          status: status,
        ),
      ]),
    );
    await cubit.load();
    await streamExpectation;
  });

  test('reports teams-list API failure without inventing progress', () async {
    when(() => teamsRepo.getMyTeams()).thenAnswer(
      (_) async =>
          const ApiResult.failure(AppApiFailure(message: 'errors.network')),
    );

    final streamExpectation = expectLater(
      cubit.stream,
      emitsInOrder([
        const SquadPromoState.loading(),
        const SquadPromoState.error('errors.network'),
      ]),
    );
    await cubit.load();
    await streamExpectation;
  });

  test('creates and exposes only a campaign invite link code', () async {
    when(
      () => teamsRepo.getMyTeams(),
    ).thenAnswer((_) async => const ApiResult.success([team]));
    when(
      () => getStatus('team-1'),
    ).thenAnswer((_) async => const ApiResult.success(status));
    when(() => createInvite('team-1')).thenAnswer(
      (_) async => const ApiResult.success(
        SquadPromoInviteModel(inviteId: 'invite-id', code: 'CAMPAIGNCODE'),
      ),
    );

    await cubit.load();
    await cubit.createInvite();

    final current = cubit.state;
    expect(current, isA<SquadPromoTeamsLoaded>());
    expect((current as SquadPromoTeamsLoaded).invite?.code, 'CAMPAIGNCODE');
  });

  test(
    'does not request an invite when the server disables referrals',
    () async {
      const disabledStatus = SquadPromoStatusModel(
        status: 'feature_disabled',
        reasonCode: 'feature_disabled',
        featureEnabled: false,
        isQualified: false,
        canRedeem: false,
        activeTeamMembers: 3,
        requiredTeamMembers: 5,
        attributedActiveMembers: 0,
        requiredAttributedMembers: 4,
        discountPercent: 15,
      );
      when(
        () => teamsRepo.getMyTeams(),
      ).thenAnswer((_) async => const ApiResult.success([team]));
      when(
        () => getStatus('team-1'),
      ).thenAnswer((_) async => const ApiResult.success(disabledStatus));

      await cubit.load();
      await cubit.createInvite();

      verifyNever(() => createInvite('team-1'));
      expect(
        cubit.state,
        const SquadPromoState.teamsLoaded(
          teams: [team],
          selectedTeamId: 'team-1',
          status: disabledStatus,
        ),
      );
    },
  );

  test(
    'keeps the server error visible when campaign invite creation fails',
    () async {
      when(
        () => teamsRepo.getMyTeams(),
      ).thenAnswer((_) async => const ApiResult.success([team]));
      when(
        () => getStatus('team-1'),
      ).thenAnswer((_) async => const ApiResult.success(status));
      when(() => createInvite('team-1')).thenAnswer(
        (_) async =>
            const ApiResult.failure(AppApiFailure(message: 'errors.network')),
      );

      await cubit.load();
      await cubit.createInvite();

      final current = cubit.state;
      expect(current, isA<SquadPromoTeamsLoaded>());
      expect((current as SquadPromoTeamsLoaded).message, 'errors.network');
      expect(current.invite, isNull);
    },
  );
}
