import 'package:datafarm/constants/app_contansts.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/views/auth/auth_utils.dart';
import 'package:flutter/material.dart';
import 'package:datafarm/constants/routes.dart';
import 'package:datafarm/services/auth/auth_exceptions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/auth/bloc/auth_state.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/dialogs/error_dialog.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // text fields controller
  late final TextEditingController _email;
  late final TextEditingController _password;

  //form key
  final _loginFormkey = GlobalKey<FormState>();

  //handle login
  Future<void> loginUser() async {
    if (_loginFormkey.currentState != null && _loginFormkey.currentState!.validate()) {
      context.read<AuthBloc>().add(LogIn(
            _email.text,
            _password.text,
          ));

      // set default bridge id
      await AppSettings().setBridgeId(defaultBridgeId);

      // User check existence
      // Create User entry routine
    } else {}
  }

  @override
  void initState() {
    // assigning the controllers as promised
    _email = TextEditingController();
    _password = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state is LoggedOut) {
          if (state.exception is UserNotFoundAuthException) {
            await showErrorDialog(context, 'User not found');
          } else if (state.exception is WrongPasswordAuthException) {
            await showErrorDialog(context, 'Wrong credentials');
          } else if (state.exception is GenericAuthException) {
            await showErrorDialog(context, 'Authentication error. Try again.');
          }
        }
      },
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome to DataFarm!',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Enter your credentials to login.',
                    style: MyTheme.myTextStyle(),
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _loginFormkey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _email,
                          validator: validateEmail,
                          enableSuggestions: false,
                          autocorrect: false,
                          autofocus: true,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _password,
                          validator: (value) {
                            if (value != null && value.isEmpty) {
                              return "Please type your password";
                            }
                            return null;
                          },
                          obscureText: true,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          // navigate to forgot password view
                          Navigator.of(context).pushNamed(forgotPasswordRoute);
                        },
                        child: const Text('Forgot Password'),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          context.read<AuthBloc>().add(const ShouldRegister());
                        },
                        child: const Text('Register here'),
                      ),
                    ],
                  ),
                  Center(
                    child: ElevatedButton(
                      onPressed: loginUser,
                      child: const Text('Login'),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
