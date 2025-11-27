import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/services/firestore_chat_service.dart';
import '../../../../models/message.dart';

part 'chat_page_state.dart';

class ChatPageCubit extends Cubit<ChatPageState> {
  late final StreamSubscription<List<Message>?> _chatSub;
  final String _uid;

  ChatPageCubit(this._uid) : super(ChatPageInitial()) {
    _chatSub = getIt<FirestoreChatService>().messagesStream(_uid).listen(_handleChat);
  }

  void _handleChat(List<Message> snapshot) {
    emit(ChatPageLoaded(snapshot));
  }

  @override
  Future<void> close() {
    _chatSub.cancel();
    return super.close();
  }
}
