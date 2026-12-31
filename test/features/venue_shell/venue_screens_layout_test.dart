import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/routes/routes.dart';
import 'package:mal3abk/core/styles/app_icons.dart';
import 'package:mal3abk/core/widgets/custom_bottom_nav_bar_item_widget.dart';
import 'package:mal3abk/features/settings/presentation/widgets/settings_action_tile_widget.dart';
import 'package:mal3abk/features/venue_bookings/presentation/widgets/venue_bookings_list_widget.dart';
import 'package:mal3abk/features/venue_setup/presentation/cubit/venue_setup_cubit.dart';
import 'package:mal3abk/features/venue_setup/presentation/widgets/venue_setup_steps_header_widget.dart';
import 'package:mal3abk/features/venue_shell/data/models/venue_model.dart';
import 'package:mal3abk/features/venue_shell/presentation/screens/venue_more_screen.dart';

import '../../helpers/screen_harness.dart';
import '../../helpers/venue_api_fixtures.dart';

/// Opens every venue owner screen on several phones, in both languages and
/// with large text, and fails on any layout overflow or build error.
void main() {
  setUpAll(ScreenHarness.setUpAll);

  const tall = 2600.0;

  void screenTest(
    ScreenDevice device,
    String name,
    VenueApiFixtures fixtures,
    Future<void> Function(WidgetTester tester) open,
  ) {
    testWidgets(name, (tester) async {
      ScreenHarness.answerWith(fixtures.respond);
      final lost = <String>[];
      final problems = await ScreenHarness.collectProblems(tester, () async {
        await open(tester);
        await ScreenHarness.screenshot(tester, '${device.name}/$name');
        if (device.isDark) {
          lost.addAll(await ScreenHarness.hardToRead(tester));
        }
      });
      expect(problems, isEmpty);
      expect(lost, isEmpty, reason: 'unreadable in dark mode');
    });
  }

  Future<void> openShellTab(WidgetTester tester, int index) async {
    await tester.tap(find.byType(CustomBottomNavBarItemWidget).at(index));
    await ScreenHarness.settle(tester);
  }

  Future<void> openMorePage(
    WidgetTester tester,
    ScreenDevice device,
    String key,
  ) async {
    await ScreenHarness.open(
      tester,
      device,
      routeName: AppRoutes.venueShell,
      tall: tall,
    );
    await openShellTab(tester, 3);
    final index = VenueMoreScreen.items.indexWhere((i) => i.key == key);
    await tester.tap(find.byType(SettingsActionTileWidget).at(index));
    await ScreenHarness.settle(tester);
  }

  for (final device in ScreenDevice.all) {
    group(device.name, () {
      for (final isEmpty in [false, true]) {
        final suffix = isEmpty ? '_empty' : '';
        final fixtures = VenueApiFixtures(isEmpty: isEmpty);

        for (final (i, tab) in [
          'overview',
          'calendar',
          'bookings',
          'more',
        ].indexed) {
          screenTest(device, '$tab$suffix', fixtures, (tester) async {
            await ScreenHarness.open(
              tester,
              device,
              routeName: AppRoutes.venueShell,
              tall: i == 1 ? null : tall,
            );
            if (i > 0) await openShellTab(tester, i);
          });
        }

        for (final item in VenueMoreScreen.items) {
          screenTest(
            device,
            '${item.key}$suffix',
            fixtures,
            (tester) => openMorePage(tester, device, item.key),
          );
        }
      }

      const fixtures = VenueApiFixtures();
      final venue = VenueModel.fromJson(fixtures.venue.cast<String, dynamic>());
      for (final (name, route, args) in <(String, String, Object?)>[
        ('login', AppRoutes.login, null),
        ('register', AppRoutes.venueRegister, null),
        ('forgot_password', AppRoutes.venueForgotPassword, null),
        ('setup_new', AppRoutes.venueSetup, null),
        ('setup_edit', AppRoutes.venueSetup, venue),
        ('manual_booking', AppRoutes.venueManualBooking, venue),
        (
          'booking_detail',
          AppRoutes.venueBookingDetail,
          const VenueBookingDetailArgs(
            venueId: 'v1',
            bookingId: 'b0',
            canApprove: true,
          ),
        ),
      ]) {
        screenTest(device, name, fixtures, (tester) async {
          if (route == AppRoutes.venueSetup) {
            await ScreenHarness.authenticateVenue();
          }
          await ScreenHarness.open(
            tester,
            device,
            routeName: route,
            arguments: args,
            tall: tall,
          );
        });
      }

      // Sheets, inner tabs and steps that open from those screens.
      Future<void> tap(WidgetTester tester, Finder finder) async {
        await tester.ensureVisible(finder.first);
        await tester.tap(finder.first);
        await ScreenHarness.settle(tester);
      }

      Future<void> tapKey(WidgetTester tester, String key) =>
          tap(tester, find.text(key.tr()));

      for (final (name, page, steps)
          in <(String, String, Future<void> Function(WidgetTester))>[
            (
              'pitch_editor',
              'pitches',
              (t) => tap(t, find.byIcon(AppIcons.editOutlined)),
            ),
            (
              'branches',
              'pitches',
              (t) => tapKey(t, 'venue.pitches.tab_branches'),
            ),
            (
              'closures',
              'schedule',
              (t) => tapKey(t, 'venue.schedule.tab_closures'),
            ),
            (
              'booking_rules',
              'schedule',
              (t) => tapKey(t, 'venue.schedule.tab_rules'),
            ),
            (
              'price_rule_editor',
              'pricing',
              (t) => tapKey(t, 'venue.pricing.add_rule'),
            ),
            (
              'discount_editor',
              'pricing',
              (t) => tapKey(t, 'venue.pricing.add_discount'),
            ),
            ('customer', 'customers', (t) => tap(t, find.text('كريم سامي'))),
            (
              'reports_custom',
              'reports',
              (t) => tapKey(t, 'venue.reports.preset_custom'),
            ),
          ]) {
        screenTest(device, name, fixtures, (tester) async {
          await openMorePage(tester, device, page);
          await steps(tester);
        });
      }

      for (final (name, steps)
          in <(String, Future<void> Function(WidgetTester))>[
            ('calendar_week', (t) => tapKey(t, 'venue.calendar.view_week')),
            ('calendar_month', (t) => tapKey(t, 'venue.calendar.view_month')),
            (
              'calendar_picking',
              (t) => tap(t, find.byIcon(AppIcons.checklistRounded)),
            ),
            ('calendar_slot', (t) => tap(t, find.textContaining('كريم'))),
          ]) {
        screenTest(device, name, fixtures, (tester) async {
          await ScreenHarness.open(
            tester,
            device,
            routeName: AppRoutes.venueShell,
          );
          await openShellTab(tester, 1);
          await steps(tester);
        });
      }

      for (final step in [2, 3, 4]) {
        screenTest(device, 'setup_step$step', fixtures, (tester) async {
          await ScreenHarness.authenticateVenue();
          await ScreenHarness.open(
            tester,
            device,
            routeName: AppRoutes.venueSetup,
            arguments: venue,
            tall: tall,
          );
          tester
              .element(find.byType(VenueSetupStepsHeaderWidget))
              .read<VenueSetupCubit>()
              .goTo(step);
          await ScreenHarness.settle(tester);
        });
      }

      screenTest(device, 'owner_login', fixtures, (tester) async {
        await ScreenHarness.open(tester, device, routeName: AppRoutes.login);
        await tapKey(tester, 'venue_auth.role.owner');
      });

      for (final status in [
        'Draft',
        'Submitted',
        'NeedsInfo',
        'Rejected',
        'Suspended',
      ]) {
        final waiting = VenueApiFixtures(approvalStatus: status);
        screenTest(device, 'overview_$status', waiting, (tester) async {
          await ScreenHarness.open(
            tester,
            device,
            routeName: AppRoutes.venueShell,
          );
        });
      }
    });
  }
}
