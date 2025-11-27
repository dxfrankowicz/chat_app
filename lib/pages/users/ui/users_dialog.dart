import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:chat_app/components/rounded_text_field.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:chat_app/models/app_user.dart';
import 'package:chat_app/pages/chat_page/ui/chat_page.dart';
import 'package:chat_app/pages/users/bloc/users_cubit.dart';
import 'package:chat_app/services/firestore_chat_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UsersDialog extends StatefulWidget {
  const UsersDialog({super.key});

  @override
  State<UsersDialog> createState() => _UsersDialogState();
}

class _UsersDialogState extends State<UsersDialog> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showUsersSearchDialog(context),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Icon(Icons.supervisor_account_rounded), Text("Users")],
        ),
      ),
    );
  }

  Widget _buildUser({required BuildContext context, required AppUser user}) {
    return ListTile(
      onTap: () async {
        Navigator.pop(context);
        final chat = await getIt<FirestoreChatService>().findOrCreateChat(user);
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ChatPageProvider(
                      chat: chat,
                    )));
      },
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(radius: 20, child: Text(user.username[0])),
      title: Text(user.username),
    );
  }

  void showUsersSearchDialog(BuildContext context) {
    final controller = TextEditingController();

    AwesomeDialog(
      context: context,
      headerAnimationLoop: false,
      dialogType: DialogType.noHeader,
      animType: AnimType.topSlide,
      title: 'Users',
      padding: const EdgeInsets.all(16),
      body: BlocProvider(
        create: (_) => UsersCubit(),
        child: Builder(builder: (context) {
          controller.addListener(() {
            context.read<UsersCubit>().searchUsers(controller.text.trim().toLowerCase());
          });

          return SizedBox(
            height: 250,
            child: Column(
              children: [
                RoundedTextField(
                  controller: controller,
                  hintText: 'Enter minimum 1 character',
                ),
                Expanded(
                  child: BlocBuilder<UsersCubit, UsersState>(
                    bloc: context.read<UsersCubit>(),
                    builder: (context, state) {
                      if (state is UsersStateLoading) {
                        return const Center(child: SizedBox(height: 50, width: 50, child: CircularProgressIndicator()));
                      } else if (state is UsersStateReady) {
                        final users = state.users;
                        return users.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [Icon(Icons.no_accounts_rounded, size: 50), Text("No users found")],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                                itemCount: users.length,
                                itemBuilder: (_, i) {
                                  final user = users[i];
                                  return Container(child: _buildUser(context: context, user: user));
                                },
                              );
                      }
                      return Container();
                    },
                  ),
                ),
              ],
            ),
          );
        }),
      ),
      showCloseIcon: true,
    ).show();
  }
}
