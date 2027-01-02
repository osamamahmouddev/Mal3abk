import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'app_display_extensions.dart';

/// Localized labels for the supported football pitch sizes.
extension PitchTypesText on List<String> {
  static final _versus = RegExp(r'^(\d+)v(\d+)$', caseSensitive: false);

  /// "٥ ضد ٥ · ٧ ضد ٧" in Arabic, "5v5 · 7v7" in English.
  String pitchTypesLabel(BuildContext context) {
    final lang = context.locale.languageCode;
    String digits(String value) => int.parse(value).toLocalizedDigits(lang);

    return map((type) {
      final normalized = type.trim();
      final match = _versus.firstMatch(normalized);
      final label = match == null
          ? normalized
          : 'explore.pitch_type'.tr(
              context: context,
              args: [digits(match[1]!), digits(match[2]!)],
            );
      return '\u2068$label\u2069';
    }).join(' · ');
  }
}
