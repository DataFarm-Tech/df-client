import 'package:datafarm/services/data/df_data_provider.dart';
import 'package:datafarm/views/data/add_device_view.dart';
import 'package:datafarm/views/data/device_data_view.dart';
import 'package:datafarm/views/data/user_devices_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/constants/routes.dart';
import 'package:datafarm/helpers/loading/loading_screen.dart';
import 'package:datafarm/services/bloc/df_bloc.dart';
import 'package:datafarm/services/bloc/df_event.dart';
import 'package:datafarm/services/bloc/df_state.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';
import 'package:datafarm/themes/theme.dart';
import 'package:datafarm/views/auth/forgot_password_view.dart';
import 'package:datafarm/views/auth/login_view.dart';
import 'package:datafarm/views/auth/register_view.dart';
import 'package:datafarm/views/auth/verify_email_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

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
        create: (context) => DFBloc(FirebaseAuthProvider(), DFDataProvider()),
        child: const HomePage(),
      ),
      routes: {
        forgotPasswordRoute: (context) => const ForgotPasswordView(),
        addDeviceRoute: (context) => const AddDeviceView(),
        deviceViewRoute: (context) => const DeviceDataView(),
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
    context.read<DFBloc>().add(const Initialise());

    return BlocConsumer<DFBloc, DFState>(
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
        if (state is LoggedIn) {
          return const UserDevicesView();
        } else if (state is NeedsVerification) {
          return const VerifyEmailView();
        } else if (state is LoggedOut) {
          return const LoginView();
        } else if (state is Registering) {
          return const RegisterView();
        } else if (state is DisplayDeviceData) {
          return const DeviceDataView();
        } else {
          return const Scaffold(
            body: CircularProgressIndicator(),
          );
        }
      },
    );
  }
}
