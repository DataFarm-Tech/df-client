import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:datafarm/constants/app_settings.dart';
import 'package:datafarm/services/auth/df_auth_provider.dart';
import 'package:datafarm/services/notification/notification_service.dart';
import 'package:datafarm/views/data/main_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:datafarm/constants/routes.dart';
import 'package:datafarm/utils/loading/loading_screen.dart';
import 'package:datafarm/services/auth/bloc/auth_bloc.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/auth/bloc/auth_state.dart';
import 'package:datafarm/views/auth/forgot_password_view.dart';
import 'package:datafarm/views/auth/login_view.dart';
import 'package:datafarm/views/auth/register_view.dart';
import 'package:datafarm/views/auth/verify_email_view.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest.dart' as tz;

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // TODO: Handle receive msg
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  tz.initializeTimeZones();
  await AppSettings().initSession();
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppSettings(),
      child: BlocProvider(
        create: (context) => AuthBloc(DFAuthProvider()),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DataFarm',
      theme: Provider.of<AppSettings>(context).themeData,
      home: const HomePage(),
      routes: {
        forgotPasswordRoute: (context) => const ForgotPasswordView(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late StreamSubscription<ConnectivityResult> subscription;

  @override
  void initState() {
    super.initState();

    subscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      if (result == ConnectivityResult.none) {
        LoadingScreen().show(context: context, text: 'Waiting for Internet');
      } else {
        LoadingScreen().hide();
      }
    });

    initNotificationService();
  }

  Future<void> initNotificationService() async {
    NotificationService.requestPermissions();
    String token = await NotificationService.getToken();
    // TODO: Send this token to netlink
    NotificationService.setupMessageHandlers();
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // at this point, the authbloc is injected in the 'context'
    // syntax to feed event to auth bloc
    context.read<AuthBloc>().add(const Initialise());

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
        if (state is LoggedIn) {
          return const UserDevicesView();
        } else if (state is NeedsVerification) {
          return VerifyEmailView(
            userEmail: state.email,
          );
        } else if (state is LoggedOut) {
          return const LoginView();
        } else if (state is Registering) {
          return const RegisterView();
        } else {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}
