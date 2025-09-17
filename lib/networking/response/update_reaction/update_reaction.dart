import 'package:json_annotation/json_annotation.dart';
part 'update_reaction.g.dart';
@JsonSerializable()
class ReactionResponse {
  String? message;
  int? reactionCount;
  bool? status;

  ReactionResponse({this.message, this.reactionCount, this.status});
  factory ReactionResponse.fromJson(Map<String, dynamic> json) => _$ReactionResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ReactionResponseToJson(this);

}