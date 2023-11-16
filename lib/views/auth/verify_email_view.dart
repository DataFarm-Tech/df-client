import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';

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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 100),
                const Center(
                  child: Text(
                    'Welcome to DataFarm!',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Icon(
                    mark_email_read_outlined,
                    color: Color.fromARGB(255, 153, 171, 255),
                    size: 100.0,
                  ),
                ),
                const Text(
                  '\nVerification email has been sent your email address:',
                  style: TextStyle(
                    fontSize: 20,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  widget.userEmail,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                InkWell(
                  onTap: () {
                    // Navigate to the registration page here
                    context.read<DFBloc>().add(const ShouldRegister());
                  },
                  child: const Text(
                    'Incorrect email?',
                    style: TextStyle(
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w300,
                      fontSize: 18,
                      color:
                          Color.fromARGB(255, 34, 49, 61), // Set the link color
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.black, // Set the default text color
                    ),
                    children: [
                      TextSpan(
                        text:
                            'Click the link in that email to proceed. If you don\'t see it, please check your ',
                      ),
                      TextSpan(
                        text: 'spam',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: ' folder.',
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Center(
                  child: Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          // send verification email
                          context
                              .read<DFBloc>()
                              .add(const SendEmailVerification());
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Verification email has been sent again.'),
                              duration: Duration(
                                  seconds: 2), // Adjust the duration as needed
                            ),
                          );
                        },
                        style: ButtonStyle(
                          // Modify the button size
                          // minimumSize: MaterialStateProperty.all(Size(150, 40)),
                          // Modify the button's text style
                          textStyle: MaterialStateProperty.all(
                            const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        child: const Text('Resend'),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () async {
                          context.read<DFBloc>().add(const LogOut());
                        },
                        style: ButtonStyle(
                          textStyle: MaterialStateProperty.all(
                            const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        child: const Text('Login'),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
