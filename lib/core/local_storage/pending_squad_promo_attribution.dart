import 'dart:async';

import 'package:flutter/foundation.dart';

import '../routes/squad_promo_deep_link.dart';
import 'secure_storage.dart';

/// The squad campaign code of an opened invite link, kept until its team is
/// shown to the signed-in player. It is saved on the device, so closing the
/// app before finishing sign-up does not lose the invite.
class PendingSquadPromoAttribution {
  PendingSquadPromoAttribution._();

  static const String storageKey = 'pending_squad_promo_code';

  static final ValueNotifier<String?> _code = ValueNotifier<String?>(null);

  /// The waiting code, for screens that mention the invite.
  static ValueListenable<String?> get listenable => _code;

  static String? get code => _code.value;

  /// Brings back a code saved by an earlier run of the app.
  static Future<void> restore() async {
    final saved = SquadPromoDeepLink.normalize(
      await SharedPrefHelper.getString(storageKey),
    );
    _code.value ??= saved;
  }

  static void capture(String code) {
    _code.value = code;
    unawaited(SharedPrefHelper.setData(storageKey, code));
  }

  static void clear() {
    _code.value = null;
    unawaited(SharedPrefHelper.removeData(storageKey));
  }
}
