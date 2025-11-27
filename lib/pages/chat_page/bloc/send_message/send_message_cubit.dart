import 'package:bloc/bloc.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/models/message.dart';
import 'package:chat_app/services/firestore_chat_service.dart';
import 'package:meta/meta.dart';

part 'send_message_state.dart';

class SendMessageCubit extends Cubit<SendMessageState> {
  SendMessageCubit() : super(SendMessageInitial());

  Future<void> sendMessage({required String chatUid, required Message message}) async {
    try {
      emit(SendMessageInProgress());
      await getIt<FirestoreChatService>().sendMessage(chatUid: chatUid, message: message);
      emit(SendMessageSuccess());
      emit(SendMessageInitial());
    } catch (e) {
      SendMessageFailure(e.toString());
    }
  }
}
