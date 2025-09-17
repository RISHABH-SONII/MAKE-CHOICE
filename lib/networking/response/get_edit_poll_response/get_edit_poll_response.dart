import 'package:json_annotation/json_annotation.dart';

part 'get_edit_poll_response.g.dart';

@JsonSerializable()
class GetEditPollResponse {
  EditsPoll? poll;

  GetEditPollResponse({this.poll});

  factory GetEditPollResponse.fromJson(Map<String, dynamic> json) => _$GetEditPollResponseFromJson(json);
  Map<String, dynamic> toJson() => _$GetEditPollResponseToJson(this);
}

@JsonSerializable()
class EditsPoll {
  String? category;
  String? choice_a;
  String? choice_b;
  String? created_at;
  String? description;
  int? id;
  String? image;
  String? title;

  EditsPoll({this.category, this.choice_a, this.choice_b, this.created_at, this.description, this.id, this.image, this.title});
  factory EditsPoll.fromJson(Map<String, dynamic> json) => _$EditsPollFromJson(json);
  Map<String, dynamic> toJson() => _$EditsPollToJson(this);
}
