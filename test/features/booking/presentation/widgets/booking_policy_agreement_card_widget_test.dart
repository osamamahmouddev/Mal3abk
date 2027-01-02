import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/widgets/custom_skeleton_widget.dart';
import 'package:mal3abk/features/booking/presentation/widgets/booking_policy_agreement_card_widget.dart';
import 'package:mal3abk/features/explore/data/models/public_deposit_policy_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

PublicDepositPolicyModel _policy(String refund, String noShow) =>
    PublicDepositPolicyModel(
      depositType: 'Percentage',
      depositValue: 30,
      proofSubmissionWindowMinutes: 15,
      cancellationDeadlineHours: 24,
      refundEligibility: refund,
      refundPercentage: 50,
      noShowRule: noShow,
      lateArrivalGraceMinutes: 10,
      allowReschedule: false,
      rescheduleDeadlineHours: 0,
    );

Future<void> _pump(
  WidgetTester tester, {
  PublicDepositPolicyModel? policy,
  bool isLoading = false,
  List<String> summary = const [],
}) async {
  // Cached assets belong to the previous test's zone and never complete.
  rootBundle.clear();
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    EasyLocalization(
      key: UniqueKey(),
      supportedLocales: const [Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('ar'),
      startLocale: const Locale('ar'),
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: Scaffold(
            body: BookingPolicyAgreementCardWidget(
              agreedToPolicy: false,
              onChanged: (_) {},
              policy: policy,
              isPolicyLoading: isLoading,
              policySummary: summary,
            ),
          ),
        ),
      ),
    ),
  );
  for (var i = 0; i < 20 && find.byType(Scaffold).evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  final fullRefund = find.textContaining('استرداد كامل للعربون');
  final halfRefund = find.textContaining('٥٠٪ من العربون');
  final standard = find.textContaining('السياسة الافتراضية');

  testWidgets('shows the refund rule of this venue only', (tester) async {
    await _pump(tester, policy: _policy('FullRefund', 'ForfeitDeposit'));
    expect(fullRefund, findsOneWidget);
    expect(find.textContaining('٢٤'), findsOneWidget);

    await _pump(tester, policy: _policy('PartialRefund', 'NoPenalty'));
    expect(halfRefund, findsOneWidget);
    expect(fullRefund, findsNothing);

    await _pump(tester, policy: _policy('NoRefund', 'ForfeitFullAmount'));
    expect(halfRefund, findsNothing);
    expect(fullRefund, findsNothing);
    expect(standard, findsNothing);
  });

  testWidgets('promises nothing of its own without the policy', (tester) async {
    await _pump(tester, summary: const ['Refund 50% up to 24h before.']);
    expect(find.textContaining('Refund 50% up to 24h'), findsOneWidget);
    expect(fullRefund, findsNothing);

    await _pump(tester);
    expect(standard, findsOneWidget);
    expect(fullRefund, findsNothing);

    await _pump(tester, isLoading: true);
    expect(find.byType(CustomSkeletonWidget), findsNWidgets(3));
    expect(standard, findsNothing);
  });
}
