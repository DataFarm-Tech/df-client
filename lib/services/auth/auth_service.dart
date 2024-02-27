import 'package:datafarm/services/auth/auth_provider.dart';
import 'package:datafarm/services/auth/auth_user.dart';
import 'package:datafarm/services/auth/firebase_auth_provider.dart';

class AuthService implements AuthProvider {
  final AuthProvider provider;

  AuthService(this.provider);

  // factory constructor for firebase auth
  factory AuthService.firebase() => AuthService(FirebaseAuthProvider());

  @override
  Future<AuthUser> createUser({
    required String email,
    required String password,
  }) {
    return provider.createUser(email: email, password: password);
  }

  @override
  AuthUser? get currentUser => provider.currentUser;

  @override
  Future<AuthUser> logIn({
    required String email,
    required String password,
  }) {
    return provider.logIn(email: email, password: password);
  }

  @override
  Future<void> logOut() {
    return provider.logOut();
  }

  @override
  Future<void> sendEmailVerification() {
    return provider.sendEmailVerification();
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return provider.sendPasswordReset(email: email);
  }

  @override
  Future<void> initialise() {
    return provider.initialise();
  }

  @override
  Future<void> setDisplayName({required String displayName}) {
    return provider.setDisplayName(displayName: displayName);
  }

  @override
  Future<String> getDisplayName() {
    return provider.getDisplayName();
  }
}
