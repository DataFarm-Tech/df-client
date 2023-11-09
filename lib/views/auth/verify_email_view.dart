import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/bloc/df_bloc.dart';
import 'package:datafarm/services/bloc/df_event.dart';

// Define the custom IconData
const IconData mark_email_read_outlined =
    IconData(0xf1b5, fontFamily: 'MaterialIcons');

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
              const Text(
                'Welcome to DataFarm!',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(
                mark_email_read_outlined,
                color: Color.fromARGB(255, 155, 211, 156),
                size: 100.0,
              ),
              const Text(
                '\nVerification email has been sent your email address: ',
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
              Text(
                widget.userEmail,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const Text(
                '\nPlease verify to continue.',
                style: TextStyle(
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        // send verification email
                        context
                            .read<DFBloc>()
                            .add(const SendEmailVerification());
                      },
                      child: const Text('Send again'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () async {
                        context.read<DFBloc>().add(const LogOut());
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
