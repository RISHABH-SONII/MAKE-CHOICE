import 'package:json_annotation/json_annotation.dart';

part 'like_dislike_response.g.dart';

@JsonSerializable()
class LikeDislikeResponse {
  String? message;
  int? reaction_count;
  bool? status;

  LikeDislikeResponse({this.message, this.reaction_count, this.status});
  factory LikeDislikeResponse.fromJson(Map<String, dynamic> json) => _$LikeDislikeResponseFromJson(json);
  Map<String, dynamic> toJson() => _$LikeDislikeResponseToJson(this);
}
