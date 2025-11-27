import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/services/firestore_chat_service.dart';
import '../../../../../models/chat.dart';

part 'chats_state.dart';

class ChatsCubit extends Cubit<ChatsState> {
  late final StreamSubscription<List<Chat>?> _chatsSub;

  ChatsCubit() : super(ChatsInitial()) {
    _chatsSub = getIt<FirestoreChatService>().getChats().listen(_handleChats);
  }

  void _handleChats(List<Chat> snapshot) {
    emit(ChatsLoaded(snapshot));
  }

  @override
  Future<void> close() {
    _chatsSub.cancel();
    return super.close();
  }
}
