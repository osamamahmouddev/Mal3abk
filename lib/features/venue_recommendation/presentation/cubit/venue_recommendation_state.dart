import 'package:freezed_annotation/freezed_annotation.dart';

part 'venue_recommendation_state.freezed.dart';

@freezed
abstract class VenueRecommendationState with _$VenueRecommendationState {
  const factory VenueRecommendationState.initial() = VenueRecommendationInitial;
  const factory VenueRecommendationState.submitting() =
      VenueRecommendationSubmitting;
  const factory VenueRecommendationState.success() = VenueRecommendationSuccess;
  const factory VenueRecommendationState.error(String message) =
      VenueRecommendationError;

  const VenueRecommendationState._();

  bool get isSubmitting => this is VenueRecommendationSubmitting;
  bool get isSubmitted => this is VenueRecommendationSuccess;
  String? get error => switch (this) {
    VenueRecommendationError(:final message) => message,
    _ => null,
  };
}
