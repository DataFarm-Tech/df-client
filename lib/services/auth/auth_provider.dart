// interface for all authentication functionalities
abstract class AuthProvider {
  Future<void> initialise();

  Future<bool> logIn({
    required String email,
    required String password,
  });

  Future<bool> createUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  });

  Future<void> logOut();

  Future<void> sendEmailVerification();

  Future<void> sendPasswordReset({required String email});
}
