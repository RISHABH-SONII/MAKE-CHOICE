import 'package:json_annotation/json_annotation.dart';

part 'event_response.g.dart';

@JsonSerializable()
class EventsResponse {
  List<AllEvents>? allEvents;

  EventsResponse({this.allEvents});
  factory EventsResponse.fromJson(Map<String, dynamic> json) => _$EventsResponseFromJson(json);
  Map<String, dynamic> toJson() => _$EventsResponseToJson(this);
}

@JsonSerializable()
class AllEvents {
  String? link;
  String? mission;
  String? name;

  AllEvents({this.link, this.mission, this.name});
  factory AllEvents.fromJson(Map<String, dynamic> json) => _$AllEventsFromJson(json);
  Map<String, dynamic> toJson() => _$AllEventsToJson(this);
}
