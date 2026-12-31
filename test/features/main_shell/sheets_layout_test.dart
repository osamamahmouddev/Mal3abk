import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/di/service_locator.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/widgets/age_range_picker_sheet_widget.dart';
import 'package:mal3abk/core/widgets/custom_button.dart';
import 'package:mal3abk/core/widgets/image_source_sheet_widget.dart';
import 'package:mal3abk/core/widgets/login_required_bottom_sheet.dart';
import 'package:mal3abk/core/widgets/searchable_picker_sheet_widget.dart';
import 'package:mal3abk/features/auth/presentation/widgets/restore_account_dialog_widget.dart';
import 'package:mal3abk/features/chat/data/apis/chat_api_service.dart';
import 'package:mal3abk/features/chat/data/models/chat_message_model.dart';
import 'package:mal3abk/features/chat/presentation/screens/team_chat_screen.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_global_action_sheet_widget.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_message_actions_sheet.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_message_readers_sheet.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_reaction_picker_widget.dart';
import 'package:mal3abk/features/explore/presentation/screens/pitch_and_time_screen.dart';
import 'package:mal3abk/features/explore/presentation/widgets/pitch_time_slot_tile_widget.dart';
import 'package:mal3abk/features/home/data/models/play_time_model.dart';
import 'package:mal3abk/features/home/presentation/widgets/home_area_sheet_widget.dart';
import 'package:mal3abk/features/home/presentation/widgets/home_booking_bottom_sheet_widget.dart';
import 'package:mal3abk/features/home/presentation/widgets/home_play_time_sheet_widget.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_game_form_route_model.dart';
import 'package:mal3abk/features/internal_games/data/models/internal_games_route_model.dart';
import 'package:mal3abk/features/internal_games/presentation/widgets/internal_game_create_dialog_widget.dart';
import 'package:mal3abk/features/main_shell/presentation/widgets/whats_new_dialog.dart';
import 'package:mal3abk/features/matches/data/models/global_challenge_model.dart';
import 'package:mal3abk/features/matches/presentation/widgets/challenge_matchup_bottom_sheet_widget.dart';
import 'package:mal3abk/features/reference/presentation/cubit/governorates_cubit.dart';
import 'package:mal3abk/features/step_up/presentation/widgets/step_up_sheet_widget.dart';
import 'package:mal3abk/features/teams/data/models/team_profile_model.dart';
import 'package:mal3abk/features/venue_shell/presentation/widgets/venue_reason_sheet_widget.dart';

import '../../helpers/player_api_fixtures.dart';
import '../../helpers/screen_harness.dart';

/// Opens the sheets and dialogs, and the internal games, support and booking
/// review screens, the way the player and venue layout tests open pages.
void main() {
  setUpAll(ScreenHarness.setUpAll);

  const fixtures = PlayerApiFixtures();
  const tall = 2000.0;

  void screenTest(
    ScreenDevice device,
    String name,
    PlayerApiFixtures fixtures,
    Future<void> Function(WidgetTester tester) open,
  ) {
    testWidgets(name, (tester) async {
      ScreenHarness.answerWith(fixtures.respond);
      final lost = <String>[];
      final problems = await ScreenHarness.collectProblems(tester, () async {
        await open(tester);
        await ScreenHarness.screenshot(tester, '${device.name}/s_$name');
        if (device.isDark) {
          lost.addAll(await ScreenHarness.hardToRead(tester));
        }
      });
      expect(problems, isEmpty);
      expect(lost, isEmpty, reason: 'unreadable in dark mode');
    });
  }

  final message = ChatMessageModel.fromJson(fixtures.chatMessage());
  final challenge = GlobalChallengeModel.fromJson({
    'id': 'c1',
    'challengerTeamId': 't1',
    'challengerTeamName': 'فريق نجوم مدينة نصر الرياضي',
    'challengedTeamId': 't2',
    'challengedTeamName': 'صقور التجمع',
    'proposedDateUtc': '2027-01-20T18:00:00Z',
    'proposedDurationMinutes': 60,
    'proposedVenueName': 'ملعب النجوم',
    'status': 1,
    'createdAtUtc': '2026-12-20T18:00:00Z',
  });

  final sheets = <String, Future<void> Function(BuildContext context)>{
    'whats_new': WhatsNewDialog.show,
    'quick_booking': HomeBookingBottomSheetWidget.show,
    'play_time': (c) => HomePlayTimeSheetWidget.show(
      c,
      initial: const PlayTimeModel(dayOffset: 1, hour: 20),
    ),
    'area': (c) =>
        HomeAreaSheetWidget.show(c, governorates: c.read<GovernoratesCubit>()),
    'image_source': (c) => ImageSourceSheetWidget.show(
      c,
      title: 'صورة البروفايل',
      subtitle: 'اختار صورة واضحة لوشك',
      removeLabel: 'شيل الصورة',
    ),
    'step_up': (c) => StepUpSheetWidget.show(c, scope: 'phone_change'),
    'login_required': (c) => LoginRequiredBottomSheet.show(
      c,
      descriptionKey: 'auth.login_required.title',
    ),
    'age_range': (c) => AgeRangePickerSheetWidget.show(c, selectedIndex: 1),
    'reactions': ChatReactionPickerWidget.show,
    'message_actions': (c) => ChatMessageActionsSheet.show(c, message),
    'message_readers': (c) => ChatMessageReadersSheet.show(
      c,
      api: sl<ChatApiService>(),
      message: message,
    ),
    'chat_actions': (c) =>
        ChatGlobalActionSheetWidget.show(context: c, onSelected: (_) {}),
    'restore_account': (c) => RestoreAccountDialogWidget.show(
      context: c,
      onRestore: () {},
      onCancel: () {},
    ),
    'picker': (c) => SearchablePickerSheetWidget.show(
      c,
      title: 'المحافظة',
      options: const ['القاهرة', 'الجيزة', 'الإسكندرية'],
      searchHint: 'ابحث',
      emptyText: 'مفيش نتايج',
      selectedIndex: 1,
    ),
    'venue_reason': (c) => VenueReasonSheetWidget.show(
      c,
      title: 'إلغاء الحجز',
      presets: const ['صيانة', 'اللاعب طلب الإلغاء'],
      note: 'اللاعب هيوصله إشعار بالسبب.',
      confirmText: 'تأكيد الإلغاء',
    ),
    'matchup': (c) =>
        ChallengeMatchupBottomSheetWidget.show(c, challenge: challenge),
    'internal_game_create': (c) =>
        InternalGameCreateDialogWidget.show(c, teamId: 't1'),
  };

  for (final device in ScreenDevice.all) {
    group(device.name, () {
      for (final MapEntry(key: name, value: show) in sheets.entries) {
        screenTest(device, name, fixtures, (tester) async {
          await ScreenHarness.open(
            tester,
            device,
            routeName: AppRoutes.settings,
          );
          final context = tester.element(find.byType(ListView).first);
          show(context).ignore();
          await ScreenHarness.settle(tester);
        });
      }

      for (final isEmpty in [false, true]) {
        final suffix = isEmpty ? '_empty' : '';
        for (final (name, route, args) in <(String, String, Object?)>[
          (
            'internal_games',
            AppRoutes.internalGames,
            const InternalGamesRouteModel(teamId: 't1', canCreate: true),
          ),
          ('support_tickets', AppRoutes.supportTickets, null),
          if (!isEmpty) ...[
            ('internal_game', AppRoutes.internalGameDetails, 'g0'),
            (
              'internal_game_form',
              AppRoutes.internalGameForm,
              const InternalGameFormRouteModel(teamId: 't1'),
            ),
            ('support_new_ticket', AppRoutes.supportNewTicket, null),
            ('support_thread', AppRoutes.supportTicketThread, 's0'),
            (
              'edit_team',
              AppRoutes.editTeamProfile,
              TeamProfileModel.fromJson(fixtures.teamProfile()),
            ),
            (
              'direct_chat',
              AppRoutes.teamDirectChat,
              const TeamDirectChatArgs(teamId: 't1', otherTeamId: 't2'),
            ),
          ],
        ]) {
          screenTest(
            device,
            '$name$suffix',
            PlayerApiFixtures(isEmpty: isEmpty),
            (tester) => ScreenHarness.open(
              tester,
              device,
              routeName: route,
              arguments: args,
              tall: tall,
            ),
          );
        }
      }

      screenTest(device, 'booking_review', fixtures, (tester) async {
        await ScreenHarness.open(
          tester,
          device,
          routeName: AppRoutes.pitchAndTime,
          arguments: const PitchAndTimeArgs(
            venueId: 'v1',
            venueName: 'ملعب النجوم',
          ),
          tall: tall,
        );
        await tester.tap(
          find
              .byWidgetPredicate(
                (w) => w is PitchTimeSlotTileWidget && !w.isBooked,
              )
              .at(2),
        );
        await ScreenHarness.settle(tester);
        await tester.tap(find.byType(CustomButton).last);
        await ScreenHarness.settle(tester);
      });
    });
  }
}
