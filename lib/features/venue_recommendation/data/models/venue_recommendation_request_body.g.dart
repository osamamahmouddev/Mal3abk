// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'venue_recommendation_request_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VenueRecommendationRequestBody _$VenueRecommendationRequestBodyFromJson(
  Map<String, dynamic> json,
) => VenueRecommendationRequestBody(
  venueName: json['venueName'] as String,
  phoneNumber: json['phoneNumber'] as String,
  ownerName: json['ownerName'] as String?,
  locationDescription: json['locationDescription'] as String?,
  locationUrl: json['locationUrl'] as String?,
);

Map<String, dynamic> _$VenueRecommendationRequestBodyToJson(
  VenueRecommendationRequestBody instance,
) => <String, dynamic>{
  'venueName': instance.venueName,
  'phoneNumber': instance.phoneNumber,
  'ownerName': ?instance.ownerName,
  'locationDescription': ?instance.locationDescription,
  'locationUrl': ?instance.locationUrl,
};
