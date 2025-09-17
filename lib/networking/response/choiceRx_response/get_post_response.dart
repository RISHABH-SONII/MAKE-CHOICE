import 'package:json_annotation/json_annotation.dart';

part 'get_post_response.g.dart';

@JsonSerializable()
class GetPostResponse {
  String? category;
  List<Posts>? posts;

  GetPostResponse({this.category, this.posts});
  factory GetPostResponse.fromJson(Map<String, dynamic> json) => _$GetPostResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetPostResponseToJson(this);
}

@JsonSerializable()
class Posts {
  List<Answers>? answers;
  int? answers_count;
  String? content;
  String? date_posted;
  int? id;
  int? personality_id;
  int? posted_by;

  Posts({this.answers, this.answers_count, this.content, this.date_posted, this.id, this.personality_id, this.posted_by});
  factory Posts.fromJson(Map<String, dynamic> json) => _$PostsFromJson(json);
  Map<String, dynamic> toJson() => _$PostsToJson(this);
}

@JsonSerializable()
class Answers {
  String? content;
  String? date_posted;
  int? id;
  int? reaction_count;

  Answers({this.content, this.date_posted, this.id, this.reaction_count});
  factory Answers.fromJson(Map<String, dynamic> json) => _$AnswersFromJson(json);
  Map<String, dynamic> toJson() => _$AnswersToJson(this);
}
