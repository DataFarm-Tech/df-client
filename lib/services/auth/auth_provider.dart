// interface for all authentication functionalities
abstract class AuthProvider {
  Future<void> initialise();

  Future<bool> createUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  });

  Future<bool> deleteUser(String email);

  Future<String> getUserDisplayName(String email);

  Future<String> updateUserDetails(String currEmail, String newFirstName, String newLastName);

  Future<bool> logIn({
    required String email,
    required String password,
  });
  Future<void> logOut();

  Future<void> sendEmailVerification();

  Future<void> sendPasswordReset({required String email});
}
