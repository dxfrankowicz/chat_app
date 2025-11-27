import 'package:json_annotation/json_annotation.dart';
import 'app_user.dart';
import 'message.dart';

part 'chat.g.dart';

@JsonSerializable()
class Chat {
  String uid;
  Map<String, AppUser> participants;
  List<String> participantsIds;
  Message? lastMessage;

  Chat(this.participants, this.lastMessage, this.participantsIds, this.uid);

  factory Chat.fromJson(Map<String, dynamic> json) => _$ChatFromJson(json);
  Map<String, dynamic> toJson() => _$ChatToJson(this);

}
