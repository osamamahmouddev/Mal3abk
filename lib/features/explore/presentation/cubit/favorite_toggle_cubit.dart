import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/repos/explore_repo.dart';
import 'favorite_toggle_state.dart';

class FavoriteToggleCubit extends Cubit<FavoriteToggleState>
    with SafeEmitCubitMixin<FavoriteToggleState> {
  FavoriteToggleCubit({required this.exploreRepo})
    : super(const FavoriteToggleState());

  final ExploreRepo exploreRepo;

  String? _unauthorizedVenueId;
  bool? _unauthorizedLoadedValue;

  bool isFavorite(String venueId, {required bool loaded}) =>
      state.overrides[venueId] ?? loaded;

  Future<void> toggle(String venueId, {required bool loaded}) async {
    _unauthorizedVenueId = null;
    _unauthorizedLoadedValue = null;
    final next = !isFavorite(venueId, loaded: loaded);
    final before = state.overrides;
    emitIfOpen(FavoriteToggleState(overrides: {...before, venueId: next}));
    final result = await exploreRepo.setFavorite(venueId, favorite: next);
    if (result case ApiFailure(:final failure)) {
      if (failure.message == 'errors.unauthorized') {
        _unauthorizedVenueId = venueId;
        _unauthorizedLoadedValue = loaded;
      }
      emitIfOpen(
        FavoriteToggleState(overrides: before, failure: failure.message),
      );
    } else {
      _unauthorizedVenueId = null;
      _unauthorizedLoadedValue = null;
    }
  }

  /// Replays the favourite action that was rolled back after sign-in was
  /// required, using the venue's server-loaded value as the starting point.
  Future<void> retryAfterSignIn() async {
    final venueId = _unauthorizedVenueId;
    final loaded = _unauthorizedLoadedValue;
    if (venueId == null || loaded == null) return;
    _unauthorizedVenueId = null;
    _unauthorizedLoadedValue = null;
    await toggle(venueId, loaded: loaded);
  }
}
