import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_message_body_widget.dart';

void main() {
  testWidgets('renders a message containing malformed UTF-16 safely', (
    tester,
  ) async {
    final malformed = String.fromCharCodes([0x41, 0xD800, 0x42]);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatMessageBodyWidget(
            body: malformed,
            textColor: Colors.black,
            mentionColor: Colors.blue,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('A\uFFFDB'), findsOneWidget);
  });
}
