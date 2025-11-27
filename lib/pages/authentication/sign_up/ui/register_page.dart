import 'package:chat_app/components/animated_loading_button.dart';
import 'package:chat_app/theme/theme.dart';
import 'package:chat_app/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../components/chat_logo.dart';
import '../../../../components/rounded_text_field.dart';
import '../../auth/ui/login_page.dart';
import '../bloc/sign_up_cubit.dart';

class RegisterPageProvider extends StatelessWidget {
  const RegisterPageProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(),
      child: const RegisterPage(),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailController = TextEditingController();
  final AnimatedLoadingButtonController _btnController = AnimatedLoadingButtonController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleAnimationButton(RegisterState state) {
    if (state is RegisterSuccess) {
      _btnController.success();
    } else if (state is RegisterFailure) {
      _btnController.error();
      Future.delayed(const Duration(seconds: 1)).then((value) => _btnController.reset());
    } else if (state is RegisterInitial) {
      _btnController.error();
      _btnController.reset();
    }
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
                BlocConsumer<SignUpCubit, RegisterState>(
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
                                  label: "Username",
                                  icon: Icons.person,
                                  context: context,
                                  validator: (s) {
                                    if (s?.isEmpty ?? true) {
                                      return "Field cannot be empty";
                                    }
                                    if (s!.length < 3) {
                                      return "Enter minimum 3 characters";
                                    }
                                    return null;
                                  },
                                  controller: _usernameController),
                              _buildTextInput(
                                  label: "Password",
                                  icon: Icons.lock,
                                  validator: validatePassword,
                                  isPassword: true,
                                  context: context,
                                  controller: _passwordController),
                              _buildSaveButton(context: context),
                              _buildSwitchLoginSignup(context: context)
                            ].map((w) => Container(margin: const EdgeInsets.only(bottom: 16), child: w)).toList(),
                          ),
                        ),
                      ),
                    );
                  },
                  listener: (BuildContext context, RegisterState state) {
                    _handleAnimationButton(state);
                    if (state is RegisterSuccess) {
                      _usernameController.clear();
                      _passwordController.clear();
                      _emailController.clear();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          showCloseIcon: true, content: Text("Sign-up successful. You can sign-in now")));
                      Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginPageProvider()),
                          (Route<dynamic> route) => false);
                    } else if (state is RegisterFailure) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(showCloseIcon: true, content: Text(state.errorMessage.toString())));
                    }
                  },
                ),
              ],
            ),
          ),
        ));
  }

  Widget _buildSaveButton({required BuildContext context}) {
    return AnimatedLoadingButton(
      controller: _btnController,
      animateOnTap: false,
      onPressed: () {
        if (_formKey.currentState!.validate()) {
          context.read<SignUpCubit>().signUp(
              email: _emailController.text, password: _passwordController.text, username: _usernameController.text);
        }
      },
      child: const Text("Register"),
    );
  }

  Widget _buildSwitchLoginSignup({required BuildContext context}) {
    return Center(
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()), (Route<dynamic> route) => false);
        },
        child: RichText(
          text: TextSpan(text: "Already have an account? ", children: [
            TextSpan(
                text: "Click here to login",
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: Theme.of(context).colorScheme.secondary))
          ]),
        ),
      ),
    );
  }

  Widget _buildTextInput(
          {required BuildContext context,
          required String label,
          required IconData icon,
          bool? isPassword,
          required TextEditingController controller,
          FormFieldValidator<String>? validator}) =>
      RoundedTextField(
          controller: controller, obscureText: isPassword, labelText: label, icon: icon, validator: validator);
}
