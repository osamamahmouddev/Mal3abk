import 'package:json_annotation/json_annotation.dart';

part 'venue_recommendation_request_body.g.dart';

@JsonSerializable(includeIfNull: false)
class VenueRecommendationRequestBody {
  const VenueRecommendationRequestBody({
    required this.venueName,
    required this.phoneNumber,
    this.ownerName,
    this.locationDescription,
    this.locationUrl,
  });

  final String venueName;
  final String phoneNumber;
  final String? ownerName;
  final String? locationDescription;
  final String? locationUrl;

  Map<String, dynamic> toJson() => _$VenueRecommendationRequestBodyToJson(this);
}
