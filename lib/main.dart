import 'package:datafarm_client/views/add_device_view.dart';
import 'package:datafarm_client/views/device_view.dart';
import 'package:datafarm_client/views/main_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm_client/constants/routes.dart';
import 'package:datafarm_client/helpers/loading/loading_screen.dart';
import 'package:datafarm_client/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm_client/services/auth/bloc/auth_event.dart';
import 'package:datafarm_client/services/auth/bloc/auth_state.dart';
import 'package:datafarm_client/services/auth/firebase_auth_provider.dart';
import 'package:datafarm_client/themes/theme.dart';
import 'package:datafarm_client/views/forgot_password_view.dart';
import 'package:datafarm_client/views/login_view.dart';
import 'package:datafarm_client/views/register_view.dart';
import 'package:datafarm_client/views/verify_email_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Color themeColor = Color.fromRGBO();
  Color themeColor = Colors.greenAccent;

  runApp(
    MaterialApp(
      title: 'My Notes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor),
        useMaterial3: true,
        primarySwatch: Colors.blue,
        inputDecorationTheme: MyTheme.myInputDecoration(themeColor),
        elevatedButtonTheme: MyTheme.myElevatedButtonTheme(),
        appBarTheme: AppBarTheme(
          color: themeColor,
          titleTextStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 22,
            color: Colors.black,
          ),
        ),
      ),
      home: BlocProvider(
        // creating the bloc instance
        create: (context) => AuthBloc(FirebaseAuthProvider()),
        child: const HomePage(),
      ),
      routes: {
        forgotPasswordRoute: (context) => const ForgotPasswordView(),
        addDeviceRoute: (context) => const AddDeviceView(),
        deviceViewRoute: (context) => const DeviceView(),
      },
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // at this point, the authbloc is injected in the 'context'
    // syntax to feed event to auth bloc
    context.read<AuthBloc>().add(const AuthEventInitialise());

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isLoading) {
          LoadingScreen().show(
            context: context,
            text: state.loadingText ?? 'Please wait a moment',
          );
        } else {
          LoadingScreen().hide();
        }
      },
      // bloc styled routing
      builder: (context, state) {
        if (state is AuthStateLoggedIn) {
          return const MainView();
        } else if (state is AuthStateNeedsVerification) {
          return const VerifyEmailView();
        } else if (state is AuthStateLoggedOut) {
          return const LoginView();
        } else if (state is AuthStateRegistering) {
          return const RegisterView();
        } else {
          return const Scaffold(
            body: CircularProgressIndicator(),
          );
        }
      },
    );
  }
}
