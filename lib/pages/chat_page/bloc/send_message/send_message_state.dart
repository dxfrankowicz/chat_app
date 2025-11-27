part of 'send_message_cubit.dart';

abstract class SendMessageState {}

class SendMessageInitial extends SendMessageState {}

class SendMessageInProgress extends SendMessageState {}

class SendMessageSuccess extends SendMessageState {}

class SendMessageFailure extends SendMessageState {
  final errorMessage;
  SendMessageFailure(this.errorMessage);
}
