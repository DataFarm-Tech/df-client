String? validateEmail(String? email) {
  //regex for valid email
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9.+_-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,6}$',
  );

  if (email == null || email.isEmpty) {
    return "Please type your email";
  } else if (!emailRegex.hasMatch(email)) {
    return "Please enter a valid email address";
  }
  return null;
}

String? validatePassword(String? password) {
  if (password == null || password.isEmpty) {
    return "Please type your password";
  } else if (password.length < 8) {
    return "Password must contain at least 8 characters";
  }
  return null;
}
