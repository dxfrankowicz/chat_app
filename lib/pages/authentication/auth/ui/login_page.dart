import 'package:chat_app/theme/theme.dart';
import 'package:chat_app/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../components/animated_loading_button.dart';
import '../../../../components/chat_logo.dart';
import '../../../../components/rounded_text_field.dart';
import '../../sign_up/ui/register_page.dart';
import '../bloc/auth_cubit.dart';

class LoginPageProvider extends StatelessWidget {
  const LoginPageProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => AuthCubit(), child: const LoginPage());
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _btnController = AnimatedLoadingButtonController();
  final _formKey = GlobalKey<FormState>();

  void _handleAnimationButton(AuthState state) {
    if (state is AuthAuthenticated) {
      _btnController.success();
    } else if (state is AuthFailure) {
      _btnController.error();
      Future.delayed(const Duration(seconds: 1)).then((value) => _btnController.reset());
    } else if (state is AuthStateInitial) {
      _btnController.error();
      _btnController.reset();
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold.get(
      context: context,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ChatLogo(),
              const SizedBox(height: 16),
              BlocConsumer<AuthCubit, AuthState>(
                builder: (context, snapshot) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildTextInput(
                                label: "E-mail",
                                icon: Icons.alternate_email_rounded,
                                context: context,
                                validator: validateEmail,
                                controller: _emailController),
                            _buildTextInput(
                                label: "Password",
                                icon: Icons.lock,
                                isPassword: true,
                                context: context,
                                validator: validatePassword,
                                controller: _passwordController),
                            _buildSaveButton(context: context),
                            _buildSwitchLoginSignIn(context: context)
                          ].map((w) => Container(margin: const EdgeInsets.only(bottom: 16), child: w)).toList(),
                        ),
                      ),
                    ),
                  );
                },
                listener: (BuildContext context, AuthState state) {
                  _handleAnimationButton(state);
                  if (state is AuthAuthenticated) {
                    _passwordController.clear();
                    _emailController.clear();
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(showCloseIcon: true, content: Text("Sign-In successful")));
                  } else if (state is AuthFailure) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(showCloseIcon: true, content: Text(state.errorMessage.toString())));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput(
          {required BuildContext context,
          required String label,
          required IconData icon,
          bool? isPassword,
          FormFieldValidator<String>? validator,
          required TextEditingController controller}) =>
      RoundedTextField(
          controller: controller, obscureText: isPassword, labelText: label, icon: icon, validator: validator);

  Widget _buildSaveButton({required BuildContext context}) {
    final isLoading = context.watch<AuthCubit>().state is AuthLoading;

    return AnimatedLoadingButton(
        controller: _btnController,
        animateOnTap: false,
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            context.read<AuthCubit>().signIn(password: _passwordController.text, email: _emailController.text);
          }
        },
        child: isLoading ? const CircularProgressIndicator() : const Text("Login"));
  }

  Widget _buildSwitchLoginSignIn({required BuildContext context}) {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const RegisterPageProvider()), (Route<dynamic> route) => false);
        },
        child: RichText(
          text: TextSpan(text: "Don't have an account? ", children: [
            TextSpan(
                text: "Click here to register",
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Theme.of(context).colorScheme.secondary))
          ]),
        ),
      ),
    );
  }
}
