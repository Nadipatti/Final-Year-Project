import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_page.dart'; // Import the ChatPage class

void main() {
  runApp(const MyApp());
}

// Dummy login/signup result
class AuthResult {
  final bool success;
  final String? message;
  AuthResult({required this.success, this.message});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login/Signup Demo',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const InfoPage(apiKey: 'your_api_key'), // Add apiKey to the constructor
      debugShowCheckedModeBanner: false,
    );
  }
}

class InfoPage extends StatefulWidget {
  final String apiKey; // Add apiKey as a property

  const InfoPage({super.key, required this.apiKey}); // Add apiKey to the constructor

  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  bool _isLogin = true;
  String? _errorMessage;
  bool _isPasswordVisible = false; // For toggling password visibility
  bool _isConfirmPasswordVisible = false; // For toggling confirm password visibility

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Email validation regex
  final RegExp _emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

  // Password validation regex (7+ characters, at least 1 uppercase letter)
  final RegExp _passwordRegex = RegExp(r'^(?=.*[A-Z]).{7,}$');

  Future<void> _handleAuthAction() async {
    final prefs = await SharedPreferences.getInstance();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // Check if email and password fields are filled
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = "Please fill in all required fields.";
      });
      return;
    }

    // Validate email format
    if (!_emailRegex.hasMatch(email)) {
      setState(() {
        _errorMessage = "Invalid email address.";
      });
      return;
    }

    // Validate password format
    if (!_passwordRegex.hasMatch(password)) {
      setState(() {
        _errorMessage = "Password must be at least 7 characters long and contain at least one uppercase letter.";
      });
      return;
    }

    if (_isLogin) {
      // Login logic
      final storedPassword = prefs.getString(email);
      if (storedPassword == null) {
        setState(() {
          _errorMessage = "Email ID does not exist.";
        });
      } else if (storedPassword != password) {
        setState(() {
          _errorMessage = "Invalid password.";
        });
      } else {
        // Successful login
        setState(() {
          _errorMessage = null;
        });
        if (!mounted) return; // Check if the widget is still mounted
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(apiKey: widget.apiKey),
          ),
        );
      }
    } else {
      // Sign-up logic
      final storedPassword = prefs.getString(email);
      if (storedPassword != null) {
        setState(() {
          _errorMessage = "Email ID already exists.";
        });
      } else if (password != _confirmPasswordController.text.trim()) {
        setState(() {
          _errorMessage = "Passwords do not match.";
        });
      } else {
        // Successful sign-up
        await prefs.setString(email, password);
        setState(() {
          _errorMessage = null;
        });
        if (!mounted) return; // Check if the widget is still mounted
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(apiKey: widget.apiKey),
          ),
        );
      }
    }
  }

  Widget _buildAuthForm() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                blurRadius: 10,
                color: const Color.fromRGBO(0, 0, 0, 0.1),
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isLogin ? "LOGIN PAGE" : "CREATE ACCOUNT",
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: const OutlineInputBorder(),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  prefixIcon: const Icon(Icons.email, color: Colors.teal), // Email logo
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: const OutlineInputBorder(),
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  prefixIcon: const Icon(Icons.lock, color: Colors.teal), // Password logo
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                ),
                obscureText: !_isPasswordVisible,
              ),
              if (!_isLogin) ...[
                const SizedBox(height: 20),
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: InputDecoration(
                    labelText: "Confirm Password",
                    border: const OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    prefixIcon: const Icon(Icons.lock, color: Colors.teal), // Password logo
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                    ),
                  ),
                  obscureText: !_isConfirmPasswordVisible,
                ),
              ],
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _handleAuthAction,
                  child: Text(
                    _isLogin ? "Login" : "Sign Up",
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: GoogleFonts.poppins(
                    color: Colors.red,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLogin = !_isLogin;
                    _errorMessage = null;
                  });
                },
                child: Text(
                  _isLogin
                      ? "Don't have an account? Sign Up"
                      : "Already have an account? Login",
                  style: GoogleFonts.poppins(
                    color: Colors.teal,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      body: _buildAuthForm(),
    );
  }
}

