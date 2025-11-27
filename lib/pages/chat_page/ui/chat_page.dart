import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/models/app_user.dart';
import 'package:chat_app/models/chat.dart';
import 'package:chat_app/models/message.dart';
import 'package:chat_app/pages/chat_page/bloc/chat_page/chat_page_cubit.dart';
import 'package:chat_app/pages/chat_page/bloc/send_message/send_message_cubit.dart';
import 'package:chat_app/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ChatPageProvider extends StatelessWidget {
  final Chat chat;

  const ChatPageProvider({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final chatPageCubit = ChatPageCubit(chat.uid);
    final sendMessageCubit = SendMessageCubit();

    return MultiBlocProvider(providers: [
      BlocProvider(create: (_) => chatPageCubit),
      BlocProvider(create: (_) => sendMessageCubit),
    ], child: ChatPage(chatPageCubit, sendMessageCubit, chat));
  }
}

class ChatPage extends StatefulWidget {
  final ChatPageCubit chatPageCubit;
  final SendMessageCubit sendMessageCubit;
  final Chat chat;

  const ChatPage(this.chatPageCubit, this.sendMessageCubit, this.chat, {super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _messageController = TextEditingController();
  ScrollController? _scrollController;

  @override
  Widget build(BuildContext context) {
    final name =
        widget.chat.participants.values.firstWhere((x) => x.uid != getIt<AppUserRepository>().user!.uid).username;

    return AppScaffold.get(
      context: context,
      widgetTitle: Row(
        children: [
          CircleAvatar(
            radius: 20,
            child: Text(name[0]),
          ),
          const SizedBox(width: 16),
          Text(
            name,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<ChatPageCubit, ChatPageState>(
            bloc: widget.chatPageCubit,
            listener: (context, state) {
              if (state is ChatPageLoaded) {
                if (_scrollController?.hasClients ?? false) {
                  _scrollController!.animateTo(_scrollController!.position.maxScrollExtent + state.chatMessages.length,
                      duration: const Duration(milliseconds: 250), curve: Curves.easeIn);
                } else {
                  _scrollController = ScrollController(
                      initialScrollOffset: MediaQuery.of(context).size.height * state.chatMessages.length);
                }
              }
            },
            builder: (context, snapshot) {
              switch (snapshot.runtimeType) {
                case ChatPageLoading:
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                case ChatPageLoaded:
                  final messages = (snapshot as ChatPageLoaded).chatMessages;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            child: Column(
                              children: messages.map((message) {
                                final isReceivedMessage = message.senderUid != getIt<AppUserRepository>().user!.uid;
                                final messageAuthor = widget.chat.participants.entries
                                    .firstWhere((x) => x.key != getIt<AppUserRepository>().user!.uid)
                                    .value;

                                bool isLatMsgFromAuthor() {
                                  try {
                                    final nextMessage = messages[messages.indexOf(message) + 1];
                                    return nextMessage.senderUid != message.senderUid;
                                  } catch (e) {
                                    return true;
                                  }
                                }

                                return _buildMessage(
                                    context: context,
                                    received: isReceivedMessage,
                                    message: message,
                                    messageAuthor: messageAuthor,
                                    lastMessageFromAuthor: isLatMsgFromAuthor());
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      _buildInput(context)
                    ],
                  );
              }
              return Container();
            }),
      ),
    );
  }

  Widget _buildMessage(
      {required BuildContext context,
      required bool received,
      required Message message,
      bool lastMessageFromAuthor = false,
      AppUser? messageAuthor}) {
    double margin = MediaQuery.of(context).size.width * 0.25;

    Widget buildReceivedMessage() {
      return Align(
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            !lastMessageFromAuthor
                ? const SizedBox(width: 30)
                : CircleAvatar(
                    radius: 15,
                    child: Text(messageAuthor?.username[0] ?? ''),
                  ),
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                margin: EdgeInsets.only(right: margin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(8)), color: DefaultColors.receiverMessage),
                      padding: const EdgeInsets.all(8),
                      child: Text(message.content),
                    ),
                    Text(DateFormat(DateFormat.HOUR24_MINUTE).format(message.time),
                        style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.left)
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget buildSenderMessage() {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: EdgeInsets.only(left: margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8)), color: DefaultColors.senderMessage),
                padding: const EdgeInsets.all(8),
                child: Text(message.content),
              ),
              Text(
                DateFormat(DateFormat.HOUR24_MINUTE).format(message.time),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.right,
              )
            ],
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(bottom: lastMessageFromAuthor ? 16 : 6),
      child: received ? buildReceivedMessage() : buildSenderMessage(),
    );
  }

  Widget _buildInput(BuildContext context) {
    return BlocConsumer<SendMessageCubit, SendMessageState>(
      bloc: widget.sendMessageCubit,
      builder: (context, state) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                    color: DefaultColors.sentMessageInput,
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        child: const Icon(Icons.attach_file_rounded),
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onTapOutside: (PointerDownEvent event) {
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          style: Theme.of(context).textTheme.bodyMedium,
                          controller: _messageController,
                          decoration: InputDecoration.collapsed(
                              hintText: "Write message",
                              hintStyle: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: Theme.of(context).textTheme.bodyMedium!.color!.withOpacity(0.75))),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                  onTap: () {
                    if (_messageController.text.isNotEmpty) {
                      widget.sendMessageCubit.sendMessage(
                          chatUid: widget.chat.uid,
                          message: Message(getIt<AppUserRepository>().user!.uid, _messageController.text,
                              MessageType.text, DateTime.timestamp()));
                    }
                  },
                  child: SizedBox(
                    height: 25,
                    width: 25,
                    child: state is SendMessageInProgress ? const CircularProgressIndicator() : const Icon(Icons.send),
                  )),
            ],
          ),
        );
      },
      listener: (BuildContext context, SendMessageState state) {
        if (state is SendMessageSuccess) {
          _messageController.clear();
        }
      },
    );
  }
}
