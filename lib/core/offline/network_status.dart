import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// What the offline banner shows.
@immutable
class NetworkStatusState {
  const NetworkStatusState({
    this.deviceOffline = false,
    this.serverUnreachable = false,
    this.showingCachedSince,
  });

  /// The phone has no network at all (Wi-Fi and mobile data off or absent).
  final bool deviceOffline;

  /// The phone has a network but the API did not answer (no internet behind
  /// the Wi-Fi, server down).
  final bool serverUnreachable;

  /// The oldest saved answer on screen since the last fresh one, or null when
  /// every answer is fresh.
  final DateTime? showingCachedSince;

  bool get isOffline => deviceOffline || serverUnreachable;

  NetworkStatusState copyWith({
    bool? deviceOffline,
    bool? serverUnreachable,
    DateTime? Function()? showingCachedSince,
  }) => NetworkStatusState(
    deviceOffline: deviceOffline ?? this.deviceOffline,
    serverUnreachable: serverUnreachable ?? this.serverUnreachable,
    showingCachedSince: showingCachedSince == null
        ? this.showingCachedSince
        : showingCachedSince(),
  );

  @override
  bool operator ==(Object other) =>
      other is NetworkStatusState &&
      other.deviceOffline == deviceOffline &&
      other.serverUnreachable == serverUnreachable &&
      other.showingCachedSince == showingCachedSince;

  @override
  int get hashCode =>
      Object.hash(deviceOffline, serverUnreachable, showingCachedSince);
}

/// Tracks whether the app can reach the API.
///
/// `connectivity_plus` only says whether the phone has a network; a Wi-Fi
/// without internet still looks connected. So request results count too: a
/// network failure marks the server unreachable and any answer marks it
/// reachable again.
class NetworkStatus {
  NetworkStatus({Connectivity? connectivity}) : _connectivity = connectivity;

  final Connectivity? _connectivity;
  final ValueNotifier<NetworkStatusState> state = ValueNotifier(
    const NetworkStatusState(),
  );
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool get deviceOffline => state.value.deviceOffline;

  /// Starts listening to the phone's network. Safe to call more than once.
  Future<void> start() async {
    final connectivity = _connectivity ?? Connectivity();
    if (_subscription != null) return;
    _subscription = connectivity.onConnectivityChanged.listen(
      onConnectivityChanged,
    );
    try {
      onConnectivityChanged(await connectivity.checkConnectivity());
    } catch (_) {
      // Unknown: requests decide.
    }
  }

  @visibleForTesting
  void onConnectivityChanged(List<ConnectivityResult> results) {
    final none =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    // A new network may have internet: let the next request find out.
    state.value = state.value.copyWith(
      deviceOffline: none,
      serverUnreachable: none ? null : false,
    );
  }

  void reportUnreachable() {
    state.value = state.value.copyWith(serverUnreachable: true);
  }

  /// The API answered: back online, and the next offline spell starts
  /// counting old answers from scratch.
  void reportReachable() {
    state.value = const NetworkStatusState();
  }

  void reportShowingCached(DateTime fetchedAt) {
    final since = state.value.showingCachedSince;
    if (since != null && !fetchedAt.isBefore(since)) return;
    state.value = state.value.copyWith(showingCachedSince: () => fetchedAt);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    state.dispose();
  }
}
