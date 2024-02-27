import 'package:datafarm/helpers/loading/loading_screen.dart';
import 'package:datafarm/views/auth/auth_utils.dart';
import 'package:flutter/material.dart';
import 'package:datafarm/services/auth/auth_provider.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:datafarm/utils/dialogs/error_dialog.dart';
import 'package:datafarm/utils/dialogs/password_reset_email_sent_dialog.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  late final TextEditingController _textController;
  AuthProvider provider = FirebaseAuthProvider();

  //form key for forgot password
  final _forgotPassFormkey = GlobalKey<FormState>();

  @override
  void initState() {
    _textController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<bool> sendResetLink(String email) async {
    bool res = true;
    try {
      await provider.sendPasswordReset(email: email);
    } on Exception catch (_) {
      res = false;
    }

    return res;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Forgot Password',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Enter email to send password reset link',
                  style: MyTheme.myTextStyle(),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _forgotPassFormkey,
                  child: TextFormField(
                    controller: _textController,
                    validator: validateEmail,
                    enableSuggestions: false,
                    autocorrect: false,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      // helperText: '',
                    ),
                  ),
                ),
                Row(
                  children: [
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('Back to Login'),
                    )
                  ],
                ),
                Center(
                  child: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          //first validate if email is correct format
                          if (_forgotPassFormkey.currentState != null &&
                              _forgotPassFormkey.currentState!.validate()) {
                            final email = _textController.text;
                            _textController.clear();
                            LoadingScreen().show(context: context, text: "Please wait...");
                            // reset process
                            bool linkSent = await sendResetLink(email);
                            LoadingScreen().hide();
                            if (context.mounted) {
                              if (linkSent) {
                                await showPasswordResetEmailSentDialog(context);
                              } else {
                                await showErrorDialog(
                                    context, 'Unable to process');
                              }
                            }
                          }
                        },
                        child: const Text('Send reset link'),
                      ),
                      // ElevatedButton(
                      //   onPressed: () {

                      //   },
                      //   child: const Text('Back to Login'),
                      // ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
    // return BlocListener<AuthBloc, AuthState>(
    //   listener: (context, state) async {
    //     if (state is AuthStateForgotPassword) {
    //       if (state.emailSent) {
    //         _textController.clear();
    //         await showPasswordResetEmailSentDialog(context);
    //       }
    //       if (state.exception != null) {
    //         if (context.mounted) {
    //           await showErrorDialog(context, 'Reset request failed.');
    //         }
    //       }
    //     }
    //   },
    //   child: ,
    // );
  }
}
