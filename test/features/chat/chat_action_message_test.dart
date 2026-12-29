import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/chat/data/models/chat_action_message.dart';

void main() {
  test('parses an encoded action with the normal wrapper', () {
    const message = ChatActionMessage(
      type: ChatActionMessageType.teamInvite,
      teamId: 'team-123',
    );

    final parsed = ChatActionMessage.tryParse(message.encode());
    expect(parsed?.type, message.type);
    expect(parsed?.teamId, message.teamId);
  });

  test('uses a lowercase-safe wire format', () {
    const message = ChatActionMessage(
      type: ChatActionMessageType.teamInvite,
      teamId: '12345678-1234-1234-1234-123456789012',
    );

    final parsed = ChatActionMessage.tryParse(message.encode().toLowerCase());
    expect(parsed?.type, message.type);
    expect(parsed?.teamId, message.teamId);
  });

  test('parses an action when the transport normalizes the marker', () {
    const message = ChatActionMessage(
      type: ChatActionMessageType.teamChallenge,
      teamId: 'team-456',
    );
    final normalized = message.encode().replaceFirst(
      'mal3abk-action:',
      'mal3abk action:',
    );

    final parsed = ChatActionMessage.tryParse(normalized);
    expect(parsed?.type, message.type);
    expect(parsed?.teamId, message.teamId);
  });

  test('parses an action when transport inserts separators in the payload', () {
    const message = ChatActionMessage(
      type: ChatActionMessageType.teamChallenge,
      teamId: 'team-789',
    );
    final payload = base64UrlEncode(
      utf8.encode(
        jsonEncode({'type': message.type.value, 'teamId': message.teamId}),
      ),
    );
    final encoded = '[[mal3abk-action:$payload]]';
    final split = encoded.indexOf('action:') + 'action:'.length + 18;
    final separated =
        '${encoded.substring(0, split)}||--${encoded.substring(split)}';

    final parsed = ChatActionMessage.tryParse(separated);
    expect(parsed?.type, message.type);
    expect(parsed?.teamId, message.teamId);
  });
}
