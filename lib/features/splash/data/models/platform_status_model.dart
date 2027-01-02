import 'package:json_annotation/json_annotation.dart';

part 'platform_status_model.g.dart';

@JsonSerializable()
class PlatformStatusModel {
  const PlatformStatusModel({
    this.maintenance = false,
    this.message,
    this.enabledFeatures = const [],
    this.minSupportedVersion = '0.0.0',
  });

  factory PlatformStatusModel.fromJson(Map<String, dynamic> json) =>
      _$PlatformStatusModelFromJson(json);

  final bool maintenance;
  final String? message;
  final List<String> enabledFeatures;
  @JsonKey(defaultValue: '0.0.0')
  final String minSupportedVersion;

  Map<String, dynamic> toJson() => _$PlatformStatusModelToJson(this);
}
