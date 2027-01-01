import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/local_storage/pending_squad_promo_attribution.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/features/booking/presentation/widgets/cancel_unpaid_box_widget.dart';
import 'package:mal3abk/features/booking/data/models/create_booking_response_model.dart';
import 'package:mal3abk/features/chat/presentation/screens/chat_settings_args.dart';
import 'package:mal3abk/features/explore/data/models/explore_filter_model.dart';
import 'package:mal3abk/features/explore/presentation/cubit/pitch_booking_cubit.dart';
import 'package:mal3abk/features/explore/presentation/screens/pitch_and_time_screen.dart';
import 'package:mal3abk/features/explore/presentation/widgets/pitch_and_time_loaded_widget.dart';
import 'package:mal3abk/features/home/presentation/screens/home_screen.dart';
import 'package:mal3abk/features/main_shell/presentation/widgets/main_shell_scope_widget.dart';
import 'package:mal3abk/features/matches/data/models/match_details_model.dart';
import 'package:mal3abk/features/matches/data/models/match_model.dart';
import 'package:mal3abk/features/notifications/data/models/notification_model.dart';
import 'package:mal3abk/features/squad_promo/presentation/cubit/squad_promo_cubit.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_booking_card_widget.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_content_bloc_builder.dart';
import 'package:mal3abk/features/squad_promo/presentation/widgets/squad_promo_share_actions_widget.dart';
import 'package:mal3abk/features/teams/data/models/team_profile_model.dart';
import 'package:mal3abk/features/teams/data/models/team_summary_model.dart';

import '../../helpers/player_api_fixtures.dart';
import '../../helpers/screen_harness.dart';

/// Opens every player screen on several phones, in both languages and with
/// large text, and fails on any layout overflow or build error.
void main() {
  setUpAll(ScreenHarness.setUpAll);
  tearDownAll(() {
    if (PlayerApiFixtures.missing.isNotEmpty) {
      debugPrint('No fixture for: ${PlayerApiFixtures.missing}');
    }
  });

  const tall = 2600.0;
  const squadCode = '0123456789ABCDEF0123456789ABCDEF';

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
        await ScreenHarness.screenshot(tester, '${device.name}/p_$name');
        if (device.isDark) {
          lost.addAll(await ScreenHarness.hardToRead(tester));
        }
      });
      expect(problems, isEmpty);
      expect(lost, isEmpty, reason: 'unreadable in dark mode');
    });
  }

  for (final device in ScreenDevice.all) {
    group(device.name, () {
      for (final isEmpty in [false, true]) {
        final suffix = isEmpty ? '_empty' : '';
        final fixtures = PlayerApiFixtures(isEmpty: isEmpty);

        for (final (i, tab) in [
          'home',
          'explore',
          'bookings',
          'teams',
          'profile',
        ].indexed) {
          screenTest(device, '$tab$suffix', fixtures, (tester) async {
            await ScreenHarness.open(
              tester,
              device,
              routeName: AppRoutes.main,
              tall: tall,
            );
            if (i == 0) return;
            // The middle button opens the quick booking sheet, not a tab.
            MainShellScopeWidget.switchTab(
              tester.element(find.byType(HomeScreen)),
              i,
            );
            await ScreenHarness.settle(tester);
          });
        }

        final mine = TeamProfileModel.fromJson(fixtures.teamProfile());
        final opponent = TeamProfileModel.fromJson(
          fixtures.teamProfile(isMine: false),
        );
        for (final (name, route, args) in <(String, String, Object?)>[
          ('venue', AppRoutes.venueProfile, 'v1'),
          ('favorites', AppRoutes.favorites, null),
          (
            'pitch_and_time',
            AppRoutes.pitchAndTime,
            const PitchAndTimeArgs(venueId: 'v1', venueName: 'ملعب النجوم'),
          ),
          ('cancel_booking', AppRoutes.cancelBooking, 'b1'),
          ('team', AppRoutes.teamProfile, 't1'),
          ('other_team', AppRoutes.teamProfile, 't2'),
          ('team_chat', AppRoutes.teamChat, 't1'),
          ('global_chat', AppRoutes.globalChat, null),
          ('invite_players', AppRoutes.invitePlayers, 't1'),
          ('manage_members', AppRoutes.manageMembers, 't1'),
          ('rankings', AppRoutes.rankings, null),
          ('tactical_board', AppRoutes.tacticalBoard, mine),
          ('leave_team', AppRoutes.leaveTeam, mine),
          ('challenge_team', AppRoutes.challengeTeam, opponent),
          ('team_challenges', AppRoutes.teamChallenges, 't1'),
          ('player_profile', AppRoutes.playerProfile, 'u2'),
          ('notifications', AppRoutes.notifications, null),
          ('settings', AppRoutes.settings, null),
          ('squad_promo', AppRoutes.squadPromo, null),
        ]) {
          screenTest(
            device,
            '$name$suffix',
            fixtures,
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

      const fixtures = PlayerApiFixtures();
      final match = MatchModel.fromJson(fixtures.matchToScore());
      final myTeam = TeamSummaryModel.fromJson(fixtures.myTeam);
      for (final (name, route, args) in <(String, String, Object?)>[
        ('welcome', AppRoutes.welcome, null),
        ('profile_setup', AppRoutes.profileSetup, null),
        ('location_permission', AppRoutes.locationPermission, null),
        ('notifications_permission', AppRoutes.notificationsPermission, null),
        ('force_update', AppRoutes.forceUpdate, null),
        (
          'filters',
          AppRoutes.filtersAndSort,
          (const ExploreFilterModel(), true),
        ),
        (
          'submit_review',
          AppRoutes.submitVenueReview,
          <String, String>{
            'venueId': 'v1',
            'bookingId': 'b1',
            'venueName': 'ملاعب نادي الشرقية الرياضي الاجتماعي',
          },
        ),
        (
          'deposit_instructions',
          AppRoutes.depositInstructions,
          CreateBookingResponseModel.fromJson(
            PlayerApiFixtures.createdBooking(),
          ),
        ),
        ('create_team', AppRoutes.createTeam, null),
        ('join_team', AppRoutes.joinTeamByCode, null),
        ('join_team_code', AppRoutes.joinTeamByCode, 'ABC234'),
        ('join_squad_link', AppRoutes.joinTeamByCode, squadCode),
        (
          'chat_settings',
          AppRoutes.chatSettings,
          const ChatSettingsArgs.team('t1'),
        ),
        ('challenge', AppRoutes.challengeDetails, 'c0'),
        ('match_upcoming', AppRoutes.matchDetails, 'm0'),
        ('match_played', AppRoutes.matchDetails, 'm1'),
        ('match_done', AppRoutes.matchDetails, 'm2'),
        (
          'submit_result',
          AppRoutes.submitResult,
          MatchDetailsModel(match: match, myTeam: myTeam),
        ),
        (
          'notification',
          AppRoutes.notificationDetail,
          NotificationModel.fromJson({
            'id': 'n1',
            'type': 'BookingConfirmed',
            'category': 'Bookings',
            'title': 'حجزك في ملاعب نادي الشرقية اتأكد',
            'body': 'ميعادك يوم الجمعة الساعة ٨ مساءً في الملعب الرئيسي.',
            'isRead': false,
            'createdAtUtc': '2026-12-24T10:00:00Z',
          }),
        ),
        ('sessions', AppRoutes.activeSessions, null),
        ('help', AppRoutes.helpAndSupport, null),
        ('change_phone', AppRoutes.changePhone, null),
        ('verify_old_phone', AppRoutes.verifyOldPhone, 'r1'),
        ('verify_new_phone', AppRoutes.verifyNewPhone, 'r1'),
        ('recover_phone', AppRoutes.recoverPhone, 'token'),
      ]) {
        screenTest(
          device,
          name,
          fixtures,
          (tester) => ScreenHarness.open(
            tester,
            device,
            routeName: route,
            arguments: args,
            tall: tall,
          ),
        );
      }

      screenTest(device, 'squad_login', fixtures, (tester) async {
        PendingSquadPromoAttribution.capture(squadCode);
        addTearDown(PendingSquadPromoAttribution.clear);
        await ScreenHarness.open(
          tester,
          device,
          routeName: AppRoutes.login,
          tall: tall,
        );
      });

      for (final status in ['available', 'consumed', 'feature_disabled']) {
        screenTest(
          device,
          'squad_promo_$status',
          PlayerApiFixtures(squadStatus: status),
          (tester) => ScreenHarness.open(
            tester,
            device,
            routeName: AppRoutes.squadPromo,
            tall: tall,
          ),
        );
      }

      screenTest(device, 'squad_promo_link', fixtures, (tester) async {
        await ScreenHarness.open(
          tester,
          device,
          routeName: AppRoutes.squadPromo,
          tall: tall,
        );
        final context = tester.element(
          find.byType(SquadPromoContentBlocBuilder),
        );
        unawaited(context.read<SquadPromoCubit>().createInvite());
        await ScreenHarness.settle(tester);
        expect(find.byType(SquadPromoShareActionsWidget), findsOneWidget);
      });

      for (final status in ['in_progress', 'available']) {
        screenTest(
          device,
          'booking_review_squad_$status',
          PlayerApiFixtures(squadStatus: status),
          (tester) async {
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
            final context = tester.element(
              find.byType(PitchAndTimeLoadedWidget),
            );
            Navigator.of(context).pushNamed(
              AppRoutes.bookingReview,
              arguments: context.read<PitchBookingCubit>(),
            );
            await ScreenHarness.settle(tester);
            expect(
              find.textContaining(
                device.locale == 'ar' ? '٥٠٪ من العربون' : '50% of the deposit',
              ),
              findsOneWidget,
              reason: "the venue's own refund rule, not a fixed text",
            );
            final card = find.byType(SquadPromoBookingCardWidget);
            if (status == 'in_progress') {
              expect(card, findsNothing);
              return;
            }
            bool isUsed() =>
                tester.widget<SquadPromoBookingCardWidget>(card).isUsed;
            expect(isUsed(), isTrue);
            expect(
              find.textContaining(device.locale == 'ar' ? '٣٧٫٥٠' : '37.50'),
              findsOneWidget,
              reason: 'the discount is shown with its piasters',
            );
            // Anywhere on the card, not only on the switch.
            await tester.tap(
              find.descendant(of: card, matching: find.byType(Text)).first,
            );
            await ScreenHarness.settle(tester);
            expect(isUsed(), isFalse);
            await tester.tap(
              find.descendant(of: card, matching: find.byType(Switch)),
            );
            await ScreenHarness.settle(tester);
            expect(isUsed(), isTrue);
          },
        );
      }

      for (final (status, name) in [
        (2, 'pending_deposit'),
        (4, 'under_review'),
        (5, 'confirmed'),
        (6, 'rejected'),
        (8, 'cancelled'),
        (9, 'completed'),
      ]) {
        for (final (page, route) in [
          ('booking', AppRoutes.bookingDetails),
          if (status == 2) ('upload_proof', AppRoutes.uploadProof),
          if (status == 2 || status == 5)
            ('cancel_booking', AppRoutes.cancelBooking),
        ]) {
          screenTest(
            device,
            '${page}_$name',
            PlayerApiFixtures(bookingStatus: status),
            (tester) async {
              await ScreenHarness.open(
                tester,
                device,
                routeName: route,
                arguments: 'b0',
                tall: tall,
              );
              if (route != AppRoutes.cancelBooking) return;
              // Money comes back only once a deposit was sent.
              final isPaid = status != 2;
              expect(
                find.byType(CancelUnpaidBoxWidget),
                isPaid ? findsNothing : findsOneWidget,
              );
              expect(
                find.text(device.locale == 'ar' ? 'هتسترد' : "You'll get back"),
                isPaid ? findsOneWidget : findsNothing,
              );
            },
          );
        }
      }
    });
  }
}
