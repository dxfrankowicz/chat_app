import 'package:chat_app/data/user_data.dart';
import 'package:chat_app/pages/authentication/auth/bloc/auth_cubit.dart';
import 'package:chat_app/pages/authentication/auth/ui/login_page.dart';
import 'package:chat_app/pages/main_page/ui/main_page.dart';
import 'package:chat_app/services/firestore_chat_service.dart';
import 'package:chat_app/services/firestore_user_service.dart';
import 'package:chat_app/theme/theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'components/splash_screen.dart';
import 'di/di_config.dart';
import 'firebase_options.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await configureDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (_) => AuthCubit(),
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthLoading) {
              return const SplashScreen();
            }

            if (state is AuthAuthenticated) {
              return const MainPage();
            }

            return const LoginPageProvider();
          },
        ),
      ),
    );
  }
}
