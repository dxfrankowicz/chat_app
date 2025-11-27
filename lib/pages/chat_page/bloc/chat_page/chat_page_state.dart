part of 'chat_page_cubit.dart';

abstract class ChatPageState {}

class ChatPageInitial extends ChatPageState {}

class ChatPageLoading extends ChatPageState {}

class ChatPageLoaded extends ChatPageState {
  final List<Message> chatMessages;
  ChatPageLoaded(this.chatMessages);
}
