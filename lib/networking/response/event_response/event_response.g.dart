// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EventsResponse _$EventsResponseFromJson(Map<String, dynamic> json) =>
    EventsResponse(
      allEvents: (json['allEvents'] as List<dynamic>?)
          ?.map((e) => AllEvents.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$EventsResponseToJson(EventsResponse instance) =>
    <String, dynamic>{
      'allEvents': instance.allEvents,
    };

AllEvents _$AllEventsFromJson(Map<String, dynamic> json) => AllEvents(
      link: json['link'] as String?,
      mission: json['mission'] as String?,
      name: json['name'] as String?,
    );

Map<String, dynamic> _$AllEventsToJson(AllEvents instance) => <String, dynamic>{
      'link': instance.link,
      'mission': instance.mission,
      'name': instance.name,
    };
