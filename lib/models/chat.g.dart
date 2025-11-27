// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Chat _$ChatFromJson(Map<String, dynamic> json) => Chat(
      (json['participants'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, AppUser.fromJson(e as Map<String, dynamic>)),
      ),
      json['lastMessage'] == null
          ? null
          : Message.fromJson(json['lastMessage'] as Map<String, dynamic>),
      (json['participantsIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      json['uid'] as String,
    );

Map<String, dynamic> _$ChatToJson(Chat instance) => <String, dynamic>{
      'uid': instance.uid,
      'participants': instance.participants,
      'participantsIds': instance.participantsIds,
      'lastMessage': instance.lastMessage,
    };
