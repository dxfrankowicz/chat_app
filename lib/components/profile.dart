import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/di/di_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/app_user.dart';
import '../pages/authentication/auth/bloc/auth_cubit.dart';

class AppUserProfile extends StatefulWidget {
  const AppUserProfile({super.key});

  @override
  State<AppUserProfile> createState() => _AppUserProfileState();
}

class _AppUserProfileState extends State<AppUserProfile> {
  late AppUser? _appUser;

  @override
  void initState() {
    super.initState();
    _appUser = getIt<AppUserRepository>().user;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (_appUser != null) {
          AwesomeDialog(
            context: context,
            customHeader: Hero(tag: 'avatar', child: Text(_appUser!.username[0])),
            animType: AnimType.topSlide,
            title: _appUser!.username,
            desc: _appUser!.email,
            showCloseIcon: true,
            btnCancelText: "Logout",
            btnCancelOnPress: () {
              context.read<AuthCubit>().signOut();
            },
          ).show();
        }
      },
      child: Hero(
        tag: 'avatar',
        child: CircleAvatar(
          radius: 15,
          child: Text(_appUser?.username[0] ?? ''),
        ),
      ),
    );
  }
}
