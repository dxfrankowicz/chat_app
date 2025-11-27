import 'package:chat_app/theme/theme.dart';
import 'package:flutter/material.dart';

import 'chat_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold.get(
      context: context,
      body: const Center(
        child: ChatLogo(),
      ),
    );
  }
}
