import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ChatLogo extends StatelessWidget {
  const ChatLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'chat_logo',
      key: UniqueKey(),
      child: SizedBox(
          height: 200,
          width: 200,
          child: Lottie.asset(
            'assets/chat_lottie.json',
          )),
    );
  }
}
