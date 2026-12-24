import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/extensions/app_display_extensions.dart';

/// How a venue's pitch sizes ("5v5") read to a player.
extension PitchTypesText on List<String> {
  static final _versus = RegExp(r'^(\d+)v(\d+)$');

  /// "٥ ضد ٥ · ٧ ضد ٧" in Arabic, "5v5 · 7v7" in English. Isolated, so it keeps
  /// its order next to a place name in the other script.
  String pitchTypesLabel(BuildContext context) {
    final lang = context.locale.languageCode;
    String digits(String value) => int.parse(value).toLocalizedDigits(lang);

    return map((type) {
      final match = _versus.firstMatch(type);
      final label = match == null
          ? type
          : 'explore.pitch_type'.tr(
              context: context,
              args: [digits(match[1]!), digits(match[2]!)],
            );
      return '\u2068$label\u2069';
    }).join(' · ');
  }
}
