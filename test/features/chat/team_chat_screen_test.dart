import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/services/realtime_service.dart';
import 'package:mal3abk/core/styles/app_icons.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/chat/data/apis/chat_api_service.dart';
import 'package:mal3abk/features/chat/data/models/chat_message_page_model.dart';
import 'package:mal3abk/features/chat/data/models/send_chat_message_request.dart';
import 'package:mal3abk/features/chat/presentation/cubit/team_chat_cubit.dart';
import 'package:mal3abk/features/chat/presentation/screens/team_chat_screen.dart';
import 'package:mal3abk/features/teams/data/apis/teams_api_service.dart';
import 'package:mal3abk/features/teams/data/models/team_profile_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';
import '../../helpers/teams_fixtures.dart';

class _MockChatApi extends Mock implements ChatApiService {}

class _MockTeamsApi extends Mock implements TeamsApiService {}

class _FakeRealtime extends RealtimeService {
  @override
  Stream<SlotStatusUpdate> get slotUpdates => const Stream.empty();

  @override
  Stream<BookingStatusUpdate> get bookingUpdates => const Stream.empty();

  @override
  Stream<void> get reconnected => const Stream.empty();

  @override
  Future<void> watchVenue(String venueId, String date) async {}

  @override
  Future<void> leaveVenue(String venueId, String date) async {}

  @override
  Future<void> connect() async {}

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> joinTeamChat(String teamId) async {}

  @override
  Future<void> sendTeamTyping(String teamId, bool isTyping) async {}
}

void main() {
  late _MockChatApi api;
  late TeamChatCubit cubit;

  setUpAll(() async {
    CairoTime.initialize();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    registerFallbackValue(const SendChatMessageRequest(body: ''));
  });

  setUp(() {
    api = _MockChatApi();
    final teamsApi = _MockTeamsApi();
    cubit = TeamChatCubit(
      api: api,
      realtime: _FakeRealtime(),
      teamsApi: teamsApi,
    );
    when(
      () => api.getTeamMessages('t1', pageSize: any(named: 'pageSize')),
    ).thenAnswer((_) async => ChatMessagePageModel.fromJson(const {}));
    when(
      () => api.getTeamMute('t1'),
    ).thenAnswer((_) async => const ChatMuteModel(isMuted: false));
    when(
      () => api.getGlobalMute(),
    ).thenAnswer((_) async => const ChatMuteModel(isMuted: false));
    when(() => api.markTeamRead('t1')).thenAnswer((_) async {});
    when(() => teamsApi.getTeamProfile('t1')).thenAnswer(
      (_) async => const TeamProfileModel(
        id: 't1',
        name: 'Falcons',
        city: 'Cairo',
        governorate: 'Cairo',
        captainId: 'u1',
        isPublic: true,
        isRecruiting: true,
        isOpenForChallenges: true,
        canBeChallenged: true,
        isCallerMember: true,
        stats: teamStats,
      ),
    );
  });

  tearDown(() => cubit.close());

  testWidgets('an unsent message stays in the field with an error', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const TeamChatScreen(teamId: 't1'),
      ),
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.runAsync(() => cubit.load('t1'));
    await tester.pump(const Duration(seconds: 1));
    expect(cubit.state.error, isNull);

    when(
      () => api.sendTeamMessage('t1', any()),
    ).thenThrow(Exception('offline'));
    await tester.enterText(find.byType(TextField), 'see you at 8');
    await tester.tap(find.byIcon(AppIcons.arrowUpwardRounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('see you at 8'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
