import 'package:json_annotation/json_annotation.dart';
part 'get_poll_response.g.dart';
@JsonSerializable()
class GetPollResponse {
  List<Polls>? polls;
  List<Scholarpolls>? scholarpolls;
  String? status;

  GetPollResponse({this.polls, this.scholarpolls, this.status});
  factory GetPollResponse.fromJson(Map<String, dynamic> json) => _$GetPollResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetPollResponseToJson(this);

}
@JsonSerializable()
class Polls {
  String? created_at;
  String? created_by;
  dynamic?  ends_in;
  int? id;
  String? image;
  String? link;
  String? status;
  String? title;

  Polls({this.created_at,this.created_by, this.ends_in,this.id,  this.image, this.link, this.status, this.title});
  factory Polls.fromJson(Map<String, dynamic> json) => _$PollsFromJson(json);
  Map<String, dynamic> toJson() => _$PollsToJson(this);

}
@JsonSerializable()
class Scholarpolls {
  String? created_at;
  int? id;
  String? status;
  String? title;

  Scholarpolls({this.created_at, this.id, this.status, this.title});

  factory Scholarpolls.fromJson(Map<String, dynamic> json) => _$ScholarpollsFromJson(json);
  Map<String, dynamic> toJson() => _$ScholarpollsToJson(this);
}