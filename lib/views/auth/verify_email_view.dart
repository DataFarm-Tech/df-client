import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';

class VerifyEmailView extends StatefulWidget {
  final String userEmail;

  const VerifyEmailView({super.key, required this.userEmail});

  @override
  State<VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends State<VerifyEmailView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Verify Email',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'Verification email has been sent your email address - ${widget.userEmail} . Please verify.'),
              const SizedBox(height: 20),
              Center(
                child: Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // send verification email
                        context.read<AuthBloc>().add(const SendEmailVerification());
                      },
                      child: const Text('Send again'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () async {
                        context.read<AuthBloc>().add(const LogOut());
                      },
                      child: const Text('Back to Login'),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
