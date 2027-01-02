import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/services/realtime_service.dart';
import 'package:mal3abk/core/styles/app_icons.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/chat/data/apis/chat_api_service.dart';
import 'package:mal3abk/features/chat/data/models/chat_message_page_model.dart';
import 'package:mal3abk/features/chat/data/models/global_chat_permissions_model.dart';
import 'package:mal3abk/features/chat/data/models/send_chat_message_request.dart';
import 'package:mal3abk/features/chat/presentation/cubit/global_chat_cubit.dart';
import 'package:mal3abk/features/chat/presentation/screens/global_chat_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';

class _MockChatApi extends Mock implements ChatApiService {}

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
  Future<void> joinGlobalChat() async {}

  @override
  Future<void> sendGlobalTyping(bool isTyping) async {}
}

/// The API lists the newest message first.
ChatMessagePageModel _page(int count) => ChatMessagePageModel.fromJson({
  'items': [
    for (var i = count; i >= 1; i--)
      {
        'id': 'm$i',
        'roomId': 'room',
        'senderUserId': 'u$i',
        'senderName': 'Omar',
        'isMine': false,
        'body': 'message $i',
        'createdAtUtc': '2026-12-01T10:${'$i'.padLeft(2, '0')}:00Z',
      },
  ],
});

void main() {
  late _MockChatApi api;
  late GlobalChatCubit cubit;

  setUpAll(() async {
    CairoTime.initialize();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    registerFallbackValue(const SendChatMessageRequest(body: ''));
  });

  setUp(() {
    api = _MockChatApi();
    cubit = GlobalChatCubit(api: api, realtime: _FakeRealtime());
    when(
      () => api.getGlobalMute(),
    ).thenAnswer((_) async => const ChatMuteModel(isMuted: false));
    when(() => api.getGlobalPermissions()).thenAnswer(
      (_) async => const GlobalChatPermissionsModel(canSendLinks: false),
    );
    when(() => api.markGlobalRead()).thenAnswer((_) async {});
  });

  tearDown(() => cubit.close());

  void answerWith(Future<ChatMessagePageModel> Function() page) => when(
    () => api.getGlobalMessages(
      beforeUtc: any(named: 'beforeUtc'),
      beforeId: any(named: 'beforeId'),
      pageSize: any(named: 'pageSize'),
    ),
  ).thenAnswer((_) => page());

  // pumpLocalized mounts the app's localization once per file, so the whole
  // visit is one test.
  testWidgets('a failed load offers a retry, the chat opens on the newest '
      'message, and an unsent message stays in the field', (tester) async {
    Future<void> load() async {
      await tester.runAsync(cubit.load);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await pumpLocalized(
      tester,
      BlocProvider.value(value: cubit, child: const GlobalChatScreen()),
    );
    // A phone's height, so 20 messages do not all fit.
    tester.view.physicalSize = const Size(390, 844);

    answerWith(() async => throw Exception('offline'));
    await load();
    expect(find.byIcon(AppIcons.cloudOffRounded), findsOneWidget);

    answerWith(() async => _page(20));
    await load();
    expect(find.byIcon(AppIcons.cloudOffRounded), findsNothing);
    expect(find.text('message 20').hitTestable(), findsOneWidget);
    expect(find.text('message 1').hitTestable(), findsNothing);

    when(() => api.sendGlobalMessage(any())).thenThrow(Exception('offline'));
    await tester.enterText(find.byType(TextField), 'see you at 8');
    await tester.tap(find.byIcon(AppIcons.arrowUpwardRounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('see you at 8'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
