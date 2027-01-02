import 'dart:convert';

class ChatActionMessage {
  const ChatActionMessage({required this.type, required this.teamId});

  static const _prefix = '[[mal3abk-action:';
  static final _plainPattern = RegExp(
    r'mal3abk(?:-|_|\s)+action:\s*(?:v1:)?(team_invite|team_challenge)[:|]([a-z0-9-]+)',
  );
  static final _markerPattern = RegExp(r'mal3abk(?:-|_|\s)+action:\s*');
  static final _payloadCleanupPattern = RegExp(r'[^A-Za-z0-9_+=\-/]');

  final ChatActionMessageType type;
  final String teamId;

  String encode() {
    // The API lowercases chat bodies, so the action wire format must be
    // lowercase-safe. Base64 is case-sensitive and cannot be used here.
    return '$_prefix${type.value}:$teamId]]';
  }

  static ChatActionMessage? tryParse(String body) {
    final plainMatch = _plainPattern.firstMatch(body);
    if (plainMatch != null) {
      final type = ChatActionMessageType.fromValue(plainMatch.group(1));
      final teamId = plainMatch.group(2);
      if (type != null && teamId != null) {
        return ChatActionMessage(type: type, teamId: teamId);
      }
    }

    // Chat transports may trim the wrapping brackets or normalize the body,
    // so identify the action by its stable marker instead of the full wrapper.
    final match = _markerPattern.firstMatch(body);
    final encoded = match == null
        ? null
        : body
              .substring(match.end)
              .replaceAll('||--', '')
              .replaceAll(_payloadCleanupPattern, '');
    if (encoded == null || encoded.isEmpty) return null;

    try {
      final json = jsonDecode(utf8.decode(_decodePayload(encoded)));
      if (json is! Map<String, dynamic>) return _legacyAction;
      final type = ChatActionMessageType.fromValue(json['type'] as String?);
      final teamId = json['teamId'] as String?;
      if (type == null || teamId == null || teamId.isEmpty) {
        return _legacyAction;
      }
      return ChatActionMessage(type: type, teamId: teamId);
    } on FormatException catch (_) {
      return _legacyAction;
    } on TypeError catch (_) {
      return _legacyAction;
    }
  }

  static List<int> _decodePayload(String encoded) {
    try {
      return base64Url.decode(base64Url.normalize(encoded));
    } on FormatException {
      return base64.decode(base64.normalize(encoded));
    }
  }

  static const _legacyAction = ChatActionMessage(
    type: ChatActionMessageType.legacy,
    teamId: '',
  );
}

enum ChatActionMessageType {
  teamInvite('team_invite'),
  teamChallenge('team_challenge'),
  legacy('legacy');

  const ChatActionMessageType(this.value);

  final String value;

  static ChatActionMessageType? fromValue(String? value) => switch (value) {
    'team_invite' => teamInvite,
    'team_challenge' => teamChallenge,
    _ => null,
  };
}
