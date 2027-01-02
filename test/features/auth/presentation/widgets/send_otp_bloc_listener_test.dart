import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/auth/data/models/send_otp_response_model.dart';
import 'package:mal3abk/features/auth/domain/use_cases/send_otp_use_case.dart';
import 'package:mal3abk/features/auth/domain/use_cases/verify_otp_use_case.dart';
import 'package:mal3abk/features/auth/presentation/cubit/send_otp_cubit.dart';
import 'package:mal3abk/features/auth/presentation/cubit/verify_otp_cubit.dart';
import 'package:mal3abk/features/auth/presentation/widgets/send_otp_bloc_listener.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/pump_localized.dart';

class MockSendOtpUseCase extends Mock implements SendOtpUseCase {}

class MockVerifyOtpUseCase extends Mock implements VerifyOtpUseCase {}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('shows WhatsApp confirmation after the first OTP is sent', (
    tester,
  ) async {
    final sendOtpUseCase = MockSendOtpUseCase();
    final verifyOtpUseCase = MockVerifyOtpUseCase();
    when(() => sendOtpUseCase(any())).thenAnswer(
      (_) async => const ApiResult.success(
        SendOtpResponseModel(
          normalizedPhoneNumber: '+201012345678',
          expiresInSeconds: 300,
        ),
      ),
    );
    final sendOtpCubit = SendOtpCubit(sendOtpUseCase: sendOtpUseCase);
    final verifyOtpCubit = VerifyOtpCubit(verifyOtpUseCase: verifyOtpUseCase);
    addTearDown(sendOtpCubit.close);
    addTearDown(verifyOtpCubit.close);

    await pumpLocalized(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: sendOtpCubit),
          BlocProvider.value(value: verifyOtpCubit),
        ],
        child: const SendOtpBlocListener(child: Text('login')),
      ),
    );

    await sendOtpCubit.sendOtp('01012345678');
    await tester.pump();

    expect(find.text('تم إرسال كود التأكيد على واتساب'), findsOneWidget);
  });
}
