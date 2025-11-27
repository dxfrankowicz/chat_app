// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
      json['senderUid'] as String,
      json['content'] as String,
      $enumDecode(_$MessageTypeEnumMap, json['messageType']),
      const TimestampConverter().fromJson(json['time'] as Timestamp),
    );

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
      'senderUid': instance.senderUid,
      'content': instance.content,
      'messageType': _$MessageTypeEnumMap[instance.messageType]!,
      'time': const TimestampConverter().toJson(instance.time),
    };

const _$MessageTypeEnumMap = {
  MessageType.text: 'text',
  MessageType.image: 'image',
};
