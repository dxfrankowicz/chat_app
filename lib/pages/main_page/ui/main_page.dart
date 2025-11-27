import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/models/chat.dart';
import 'package:chat_app/pages/chat_page/ui/chat_page.dart';
import 'package:chat_app/components/profile.dart';
import 'package:chat_app/pages/users/ui/users_dialog.dart';
import 'package:chat_app/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/chats/chats_cubit.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final ChatsCubit _messagesCubit = ChatsCubit();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _messagesCubit,
      child: AppScaffold.get(
        context: context,
        title: 'Messages',
        leading: const AppUserProfile(),
        appBarActions: [InkWell(onTap: () {}, child: const UsersDialog())],
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Material(
                color: Theme.of(context).scaffoldBackgroundColor.withAlpha(130),
                elevation: 1,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: BlocBuilder<ChatsCubit, ChatsState>(
                    bloc: _messagesCubit,
                    builder: (context, state) {
                      switch (state.runtimeType) {
                        case ChatsLoading:
                          return const CircularProgressIndicator();
                        case ChatsLoaded:
                          final chats = (state as ChatsLoaded).chats;
                          return ListView(
                            children: List.generate(chats.length, (i) {
                              final chat = chats[i];
                              return _buildMessageTile(context: context, chat: chat);
                            }),
                          );
                      }
                      return Container();
                    }),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMessageTile({required BuildContext context, required Chat chat}) {
    final name = chat.participants.values.firstWhere((x) => x.uid != getIt<AppUserRepository>().user!.uid).username;
    final message = chat.lastMessage?.content;
    final time = chat.lastMessage?.time;

    String formatTime() {
      if (time == null) return '';

      if (DateUtils.isSameDay(time, DateTime.now())) {
        return DateFormat(DateFormat.HOUR24_MINUTE).format(time);
      } else {
        return DateFormat("dd.MM").format(time);
      }
    }

    return ListTile(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ChatPageProvider(
                    chat: chat,
                  ))),
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      leading: CircleAvatar(
        radius: 25,
        child: Text(name[0]),
      ),
      title: Text(
        name,
        maxLines: 1,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        message ?? '',
        maxLines: 1,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: DefaultColors.greyText),
      ),
      trailing: Text(
        formatTime(),
        style: Theme.of(context).textTheme.bodySmall!.copyWith(color: DefaultColors.greyText),
      ),
    );
  }
}
