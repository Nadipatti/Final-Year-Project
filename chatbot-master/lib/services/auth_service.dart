import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  final bool success;
  final String? message;

  AuthResult({required this.success, this.message});
}

class AuthService {
  // Validate email format
  bool validateEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return emailRegex.hasMatch(email);
  }

  // Check if a user is already logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('loggedInEmail') != null;
  }

  // Save user data during sign-up
  Future<void> saveUser(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('email', email);
    prefs.setString('password', password);
  }

  // Log in a user
  Future<AuthResult> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('email');
    final savedPassword = prefs.getString('password');

    if (email == savedEmail && password == savedPassword) {
      prefs.setString('loggedInEmail', email); // Mark user as logged in
      return AuthResult(success: true);
    } else {
      return AuthResult(success: false, message: "Invalid email or password.");
    }
  }

  // Sign up a user
  Future<AuthResult> signUp(String email, String password, String confirmPassword) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('email');

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      return AuthResult(success: false, message: "Please fill all fields.");
    } else if (!validateEmail(email)) {
      return AuthResult(success: false, message: "Invalid email. Enter a valid one.");
    } else if (password != confirmPassword) {
      return AuthResult(success: false, message: "Passwords do not match.");
    } else if (savedEmail == email) {
      return AuthResult(success: false, message: "This email is already registered.");
    } else {
      await saveUser(email, password);
      return AuthResult(success: true);
    }
  }

  // Log out a user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('loggedInEmail'); // Remove logged-in user
  }
}