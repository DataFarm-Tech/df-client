import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/auth/auth_exceptions.dart';
import 'package:datafarm/services/bloc/df_bloc.dart';
import 'package:datafarm/services/bloc/df_event.dart';
import 'package:datafarm/services/bloc/df_state.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:datafarm/utils/dialogs/error_dialog.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  // text fields controller
  late final TextEditingController _email;
  late final TextEditingController _password;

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
    return BlocListener<DFBloc, DFState>(
      listener: (context, state) async {
        if (state is Registering) {
          if (state.exception is WeakPasswordAuthException) {
            await showErrorDialog(context, 'Weak Password');
          } else if (state.exception is EmailAlreadyInUseAuthException) {
            await showErrorDialog(context,
                'Verification email already sent. Please check your email.');
          } else if (state.exception is InvalidEmailAuthException) {
            await showErrorDialog(context, 'Invalid email');
          } else if (state.exception is GenericAuthException) {
            await showErrorDialog(context, 'Registration failed');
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
                  // email text field
                  TextField(
                    controller: _email,
                    enableSuggestions: false,
                    autocorrect: false,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      helperText: '',
                    ),
                  ),
                  // password text field
                  TextField(
                    controller: _password,
                    obscureText: true,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                    ),
                  ),
                  Row(
                    children: [
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          // feed the log out event in order to send user to the login
                          context.read<DFBloc>().add(const LogOut());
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
                          //extracting text from the controllers
                          final email = _email.text;
                          final password = _password.text;
                          context.read<DFBloc>().add(Register(email, password));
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
