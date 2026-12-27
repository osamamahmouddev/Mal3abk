import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:mal3abk/core/widgets/otp_code_field_widget.dart';

void main() {
  testWidgets('typed OTP digits animate into responsive cells and complete', (
    tester,
  ) async {
    final controller = TextEditingController();
    String? completedCode;

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        child: MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: OtpCodeFieldWidget(
                controller: controller,
                onCompleted: (code) => completedCode = code,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('1'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(completedCode, '123456');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    controller.dispose();
  });
}
