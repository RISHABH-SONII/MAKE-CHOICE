import 'package:json_annotation/json_annotation.dart';

part 'display_poll_response.g.dart';

@JsonSerializable()
class DisplayPollResponse {
  Poll? poll;
  User? user;

  DisplayPollResponse({this.poll, this.user});
  factory DisplayPollResponse.fromJson(Map<String, dynamic> json) => _$DisplayPollResponseFromJson(json);
  Map<String, dynamic> toJson() => _$DisplayPollResponseToJson(this);
}

@JsonSerializable()
class Poll {
  String? category;
  String? choice_a;
  String? choice_b;
  String? created_at;
  String? description;
  int? id;
  String? image;
  bool? is_closed;
  bool? is_live;
  String? link;
  String? title;

  Poll({this.category, this.choice_a, this.choice_b, this.created_at, this.description, this.id, this.image, this.is_closed, this.is_live, this.link, this.title});
  factory Poll.fromJson(Map<String, dynamic> json) => _$PollFromJson(json);
  Map<String, dynamic> toJson() => _$PollToJson(this);
}

@JsonSerializable()
class User {
  bool? can_vote;
  bool? has_voted;
  dynamic? vote;

  User({this.can_vote, this.has_voted, this.vote});
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
