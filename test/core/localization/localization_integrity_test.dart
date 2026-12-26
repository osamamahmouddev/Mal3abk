import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show rootBundle;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Arabic and English translations have matching keys and placeholders',
    () async {
      final arabic = _flatten(
        jsonDecode(await rootBundle.loadString('assets/translations/ar.json'))
            as Map<String, dynamic>,
      );
      final english = _flatten(
        jsonDecode(await rootBundle.loadString('assets/translations/en.json'))
            as Map<String, dynamic>,
      );

      expect(arabic.keys.toSet(), english.keys.toSet());
      for (final key in arabic.keys) {
        expect(
          _placeholders(arabic[key]!),
          _placeholders(english[key]!),
          reason: 'Placeholder mismatch for $key',
        );
        expect(
          arabic[key]!.trim(),
          isNotEmpty,
          reason: 'Empty Arabic key $key',
        );
        expect(
          english[key]!.trim(),
          isNotEmpty,
          reason: 'Empty English key $key',
        );
      }
    },
  );

  test(
    'login-required sheet strings are localized in both languages',
    () async {
      final arabic = _flatten(
        jsonDecode(await rootBundle.loadString('assets/translations/ar.json'))
            as Map<String, dynamic>,
      );
      final english = _flatten(
        jsonDecode(await rootBundle.loadString('assets/translations/en.json'))
            as Map<String, dynamic>,
      );
      const required = [
        'explore.pitch_type',
        'auth.login_required.title',
        'auth.login_required.booking_description',
        'auth.login_required.favorite_description',
        'auth.login_required.venue_description',
        'auth.login_required.sign_in',
        'auth.login_required.later',
      ];

      for (final key in required) {
        expect(arabic[key], isNotEmpty, reason: 'Missing Arabic $key');
        expect(english[key], isNotEmpty, reason: 'Missing English $key');
      }
    },
  );
}

Map<String, String> _flatten(
  Map<String, dynamic> source, [
  String prefix = '',
]) {
  final result = <String, String>{};
  for (final entry in source.entries) {
    final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map<String, dynamic>) {
      result.addAll(_flatten(value, key));
    } else {
      result[key] = value.toString();
    }
  }
  return result;
}

List<String> _placeholders(String value) =>
    RegExp(r'\{[^{}]*\}').allMatches(value).map((match) => match[0]!).toList()
      ..sort();
