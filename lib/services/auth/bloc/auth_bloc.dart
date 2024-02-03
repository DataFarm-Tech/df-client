import 'package:bloc/bloc.dart';
import 'package:datafarm/services/auth/auth_provider.dart';
import 'package:datafarm/services/auth/bloc/auth_event.dart';
import 'package:datafarm/services/auth/bloc/auth_state.dart';
import 'package:datafarm/services/data/df_data_provider.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  // passing auth provider to bloc, default state loading
  AuthBloc(AuthProvider authProvider) : super(const Uninitialised(isLoading: true)) {
    // here we handle the events and produce states

    // initialise
    on<Initialise>(
      (event, emit) async {
        await authProvider.initialise();
        final user = authProvider.currentUser;
        if (user == null) {
          emit(const LoggedOut(exception: null, isLoading: false));
        } else if (!user.emailVerified) {
          emit(NeedsVerification(isLoading: false, email: user.email));
        } else {
          emit(LoggedIn(user: user, isLoading: false));
        }
      },
    );

    // log in
    on<LogIn>(
      (event, emit) async {
        emit(const LoggedOut(
          exception: null,
          isLoading: true,
          loadingText: 'Logging in...',
        ));
        final email = event.email;
        final password = event.password;
        try {
          final user = await authProvider.logIn(
            email: email,
            password: password,
          );

          if (user.emailVerified) {
            emit(const LoggedOut(exception: null, isLoading: false));
            emit(LoggedIn(user: user, isLoading: false));
          } else {
            emit(const LoggedOut(exception: null, isLoading: false));
            emit(NeedsVerification(isLoading: false, email: email));
          }
        } on Exception catch (e) {
          emit(LoggedOut(exception: e, isLoading: false));
        }
      },
    );

    // log out
    on<LogOut>(
      (event, emit) async {
        try {
          await authProvider.logOut();
          emit(const LoggedOut(exception: null, isLoading: false));
        } on Exception catch (e) {
          emit(LoggedOut(exception: e, isLoading: false));
        }
      },
    );

    // email verification
    on<SendEmailVerification>(
      (event, emit) async {
        await authProvider.sendEmailVerification();
        emit(state);
      },
    );

    //register
    on<Register>(
      (event, emit) async {
        emit(const LoggedOut(
          exception: null,
          isLoading: true,
          loadingText: 'Please wait...',
        ));
        final email = event.email;
        final password = event.password;
        try {
          await authProvider.createUser(email: email, password: password);
          await authProvider.sendEmailVerification();
          emit(NeedsVerification(isLoading: false, email: email));
        } on Exception catch (e) {
          emit(Registering(exception: e, isLoading: false));
        }
      },
    );

    on<ShouldRegister>(
      (event, emit) {
        emit(const Registering(exception: null, isLoading: false));
      },
    );

    on<DisplayData>(
      (event, emit) async {
        emit(const ViewingData(
          isLoading: true,
          deviceData: null,
          exception: null,
        ));
        // Get Device Data logic
        try {
          final deviceData = await DFDataProvider().getDeviceData(event.nodeId);
          emit(ViewingData(
            isLoading: false,
            deviceData: deviceData,
            exception: null,
          ));
        } on Exception catch (e) {
          emit(ViewingData(
            isLoading: false,
            deviceData: null,
            exception: e,
          ));
        }
      },
    );

    on<UpdateName>(
      (event, emit) async {
        final displayName = event.displayName;
        try {
          await authProvider.setDisplayName(displayName: displayName);
          emit(const Registering(exception: null, isLoading: false));
        } on Exception catch (e) {
          emit(Registering(exception: e, isLoading: false));
        }
      },
    );
  }
}
