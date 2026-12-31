import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/localization/generated/codegen_loader.g.dart';

void main() {
  for (final language in ['ar', 'en']) {
    test(
      '$language translations are complete without reading bundled assets',
      () async {
        final loaded = await const CodegenLoader().load(
          '/assets-not-present-in-an-older-release',
          Locale(language),
        );
        final source = jsonDecode(
          File('assets/translations/$language.json').readAsStringSync(),
        );
        expect(loaded, source);
      },
    );
  }
}
