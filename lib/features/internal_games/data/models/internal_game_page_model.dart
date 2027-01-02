import 'package:json_annotation/json_annotation.dart';
import 'internal_game_model.dart';

part 'internal_game_page_model.g.dart';

@JsonSerializable(explicitToJson: true)
class InternalGamePageModel {
  const InternalGamePageModel({
    this.items = const [],
    this.totalCount = 0,
    this.page = 1,
    this.pageSize = 20,
  });

  final List<InternalGameModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  factory InternalGamePageModel.fromJson(Map<String, dynamic> json) =>
      _$InternalGamePageModelFromJson(json);
  Map<String, dynamic> toJson() => _$InternalGamePageModelToJson(this);
}
