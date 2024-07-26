import 'dart:async';

import 'package:datafarm/constants/app_constants.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/views/auth/auth_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/auth/auth_exceptions.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/auth/bloc/auth_state.dart';
import 'package:datafarm/utils/loading/loading_screen.dart';
import 'package:datafarm/constants/theme.dart';
import 'package:datafarm/utils/dialogs/error_dialog.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  // text fields controller
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _password;
  late final TextEditingController _confirmPassword;

  //form key for registration form
  final _registrationFormkey = GlobalKey<FormState>();

  @override
  void initState() {
    // assigning the controllers as promised
    _firstName = TextEditingController();
    _lastName = TextEditingController();
    _email = TextEditingController();
    _password = TextEditingController();
    _confirmPassword = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state is Registering) {
          if (state.exception is WeakPasswordAuthException) {
            await showErrorDialog(context, 'Weak Password');
          } else if (state.exception is EmailAlreadyInUseAuthException) {
            await showErrorDialog(context, 'Email already in use');
          } else if (state.exception is InvalidEmailAuthException) {
            await showErrorDialog(context, 'Invalid email');
          } else if (state.exception is GenericAuthException) {
            await showErrorDialog(context, 'Registration failed');
          }
        }
      },
      child: Scaffold(
        // appBar: AppBar(
        //   backgroundColor: Colors.transparent,
        //   elevation: 0.0,
        // ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Register',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Enter your email address and a password',
                    style: MyTheme.myTextStyle(),
                  ),
                  const SizedBox(height: 20),
                  Form(
                    key: _registrationFormkey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _firstName,
                          enableSuggestions: false,
                          autocorrect: false,
                          autofocus: true,
                          decoration: const InputDecoration(
                            labelText: 'First Name',
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _lastName,
                          enableSuggestions: false,
                          autocorrect: false,
                          autofocus: true,
                          decoration: const InputDecoration(
                            labelText: 'Last Name',
                          ),
                        ),
                        const SizedBox(height: 20),
                        // email text field
                        TextFormField(
                          controller: _email,
                          validator: validateEmail,
                          enableSuggestions: false,
                          autocorrect: false,
                          autofocus: true,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            // helperText: 'asd',
                          ),
                        ),
                        // password text field
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _password,
                          validator: validatePassword,
                          obscureText: true,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                        ),
                        const SizedBox(height: 20),

                        //confirm password text field
                        TextFormField(
                          controller: _confirmPassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm password';
                            } else if (value != _password.text) {
                              return 'Password is not matching';
                            } else {
                              return null;
                            }
                          },
                          obscureText: true,
                          enableSuggestions: false,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Confirm Password',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          // feed the log out event in order to send user to the login
                          context.read<AuthBloc>().add(const LogOut());
                        },
                        child: const Text('Already Registered? Login'),
                      ),
                    ],
                  ),
                  // register button
                  Center(
                    child: Column(children: [
                      ElevatedButton(
                        child: const Text('Register'),
                        onPressed: () async {
                          try {
                            LoadingScreen().show(
                              context: context,
                              text: 'Registering...',
                            );

                            if (_registrationFormkey.currentState != null &&
                                _registrationFormkey.currentState!.validate()) {
                              final email = _email.text;
                              final password = _password.text;
                              final firstName = _firstName.text;
                              final lastName = _lastName.text;
                              context.read<AuthBloc>().add(Register(
                                    email,
                                    password,
                                    firstName,
                                    lastName,
                                  ));
                              final completer = Completer<void>();

                              context.read<AuthBloc>().stream.listen((state) {
                                if (state is NeedsVerification || state is Registering) {
                                  // Waiting for the asynchronous operation to complete
                                } else {
                                  completer.complete();
                                }
                              });

                              await completer.future;
                            }
                          } finally {
                            LoadingScreen().hide();
                          }
                        },
                      ),
                    ]),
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
