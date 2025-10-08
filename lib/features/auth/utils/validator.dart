class Validator {
  static const String usernameRegex = r'^[a-zA-Z0-9_ ]+$';
  static const String emailRegex = r'^[^\s@]+@[^\s@]+\.[^\s@]+$';

  static String? username(String username) {
    if (username.isEmpty) {
      return 'Username is required';
    }
    if (username.length > 24) {
      return 'Username maximum length is 24 characters';
    }
    if (username.startsWith(' ') || username.endsWith(' ')) {
      return 'Username cannot start or end with spaces';
    }
    if (!RegExp(usernameRegex).hasMatch(username)) {
      return 'Username can only include English letters, numbers, underscores, and spaces';
    }

    return null;
  }

  static String? email(String email) {
    if (email.isEmpty) {
      return 'Please enter your email';
    }
    if (email.length > 320) {
      return 'Email address maximum length is 320 characters';
    }
    if (!RegExp(emailRegex).hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  static String? password(String password) {
    if (password.isEmpty) {
      return 'Please enter a password';
    }
    if (password.length < 6) {
      return 'Password minimum length is 6 characters';
    }
    if (password.length > 300) {
      return 'Password maximum length is 300 characters';
    }
    if (password.startsWith(' ') || password.endsWith(' ')) {
      return 'Password cannot start with or end with a space';
    }

    return null;
  }
}
