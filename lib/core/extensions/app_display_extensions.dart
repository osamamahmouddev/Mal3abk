extension StringNullOrEmpty on String? {
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;
  bool get isNotNullOrEmpty => !isNullOrEmpty;
}

extension DisplaySafeString on String {
  /// Replaces unpaired UTF-16 surrogates while preserving valid Unicode text.
  ///
  /// API or realtime text can contain malformed surrogate code units. Flutter's
  /// paragraph builder rejects those values, so sanitize untrusted text before
  /// passing it to a text widget.
  String toDisplaySafeString() {
    final buffer = StringBuffer();
    final units = codeUnits;
    for (var index = 0; index < units.length; index++) {
      final unit = units[index];
      if (unit >= 0xD800 && unit <= 0xDBFF) {
        if (index + 1 < units.length &&
            units[index + 1] >= 0xDC00 &&
            units[index + 1] <= 0xDFFF) {
          final codePoint =
              0x10000 + ((unit - 0xD800) << 10) + (units[++index] - 0xDC00);
          buffer.writeCharCode(codePoint);
        } else {
          buffer.writeCharCode(0xFFFD);
        }
      } else if (unit >= 0xDC00 && unit <= 0xDFFF) {
        buffer.writeCharCode(0xFFFD);
      } else {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString();
  }
}

extension ListNullOrEmpty<T> on List<T>? {
  bool get isNullOrEmpty => this == null || this!.isEmpty;
  bool get isNotNullOrEmpty => !isNullOrEmpty;
}

extension LocalizedArabicString on String {
  static const _latinChars = [
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '.',
  ];
  static const _arabicChars = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
    '٫',
  ];

  /// Converts Latin digits and decimal points to Arabic-Indic digits.
  String toArabicDigits() {
    var result = this;
    for (var i = 0; i < _latinChars.length; i++) {
      result = result.replaceAll(_latinChars[i], _arabicChars[i]);
    }
    return result;
  }
}

extension LocalizedAmount on num {
  /// An amount of money exactly as the server has it: whole pounds stay whole
  /// and piasters are kept, so the lines of a summary always add up.
  String toLocalizedAmount(String languageCode) {
    final isWhole = (this * 100).round() % 100 == 0;
    final latin = isWhole ? round().toString() : toStringAsFixed(2);
    return languageCode == 'ar' ? latin.toArabicDigits() : latin;
  }
}

extension LocalizedDigits on int {
  static const _arabicDigits = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  /// Renders the number with Arabic-Indic digits when [languageCode] is `ar`.
  String toLocalizedDigits(String languageCode) {
    final latin = toString();
    if (languageCode != 'ar') return latin;
    return latin.split('').map((d) => _arabicDigits[int.parse(d)]).join();
  }
}

extension LatinDigits on String {
  static const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  static const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

  /// Converts Arabic-Indic and Persian digits to Latin digits, so input typed
  /// on an Arabic keyboard reaches the API as `0-9`.
  String toLatinDigits() {
    final buffer = StringBuffer();
    for (final char in split('')) {
      final arabicIndex = _arabicDigits.indexOf(char);
      final persianIndex = _persianDigits.indexOf(char);
      if (arabicIndex >= 0) {
        buffer.write(arabicIndex);
      } else if (persianIndex >= 0) {
        buffer.write(persianIndex);
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }
}

extension NameInitials on String {
  /// First letters of up to the first two words: "فريق النجوم" -> "فن".
  String get initials {
    final words = trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => String.fromCharCode(w.runes.first)).join();
  }
}
