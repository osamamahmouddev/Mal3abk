import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/styles/app_icons.dart';
import 'package:mal3abk/features/reviews/data/repos/reviews_repo.dart';
import 'package:mal3abk/features/reviews/presentation/screens/submit_venue_review_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/pump_localized.dart';

class _MockReviewsRepo extends Mock implements ReviewsRepo {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('review dialog animates in and enables submit after a rating', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      RepositoryProvider.value(
        value: _MockReviewsRepo(),
        child: const SubmitVenueReviewScreen(
          venueId: 'venue-1',
          bookingId: 'booking-1',
          venueName: 'ملعب النجوم',
        ),
      ),
    );

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('قيّم الملعب'), findsOneWidget);
    expect(find.text('ملعب النجوم'), findsOneWidget);

    await tester.tap(find.byIcon(AppIcons.starBorder).last);
    await tester.pumpAndSettle();

    expect(find.text('تقييمك 5 من ٥ نجوم'), findsOneWidget);
    final submitButton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(submitButton.onPressed, isNotNull);
  });
}
