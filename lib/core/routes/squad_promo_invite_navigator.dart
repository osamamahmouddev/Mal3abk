import 'dart:async';

import '../local_storage/auth_token_storage.dart';
import '../local_storage/pending_squad_promo_attribution.dart';
import 'app_navigator.dart';
import 'deep_link_resolver.dart';
import 'routes.dart';

/// Takes a player from a squad campaign link to the team it leads to. The code
/// waits in [PendingSquadPromoAttribution] until someone is signed in and the
/// shell is shown, so a new player finishes sign-up first.
class SquadPromoInviteNavigator {
  const SquadPromoInviteNavigator({required this.tokenStorage});

  final AuthTokenStorage tokenStorage;

  /// Opens the waiting team each time the shell is shown.
  void start() => AppNavigator.shellShown.addListener(_onShellChanged);

  void stop() => AppNavigator.shellShown.removeListener(_onShellChanged);

  void _onShellChanged() => unawaited(openPendingTeam());

  /// A link opened while the app is running. Someone browsing without an
  /// account goes to sign-in first.
  Future<void> onLink(String code) async {
    PendingSquadPromoAttribution.capture(code);
    if (!AppNavigator.shellShown.value) return;
    if (!await openPendingTeam()) AppNavigator.openLogin();
  }

  /// Returns whether a waiting team was opened.
  Future<bool> openPendingTeam() async {
    final code = PendingSquadPromoAttribution.code;
    if (code == null || !AppNavigator.shellShown.value) return false;
    if (!await tokenStorage.hasSession()) return false;
    PendingSquadPromoAttribution.clear();
    AppNavigator.openDeepLink(
      DeepLinkTarget(route: AppRoutes.joinTeamByCode, arguments: code),
    );
    return true;
  }
}
