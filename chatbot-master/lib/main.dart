import 'package:flutter/material.dart';
import 'pages/launch_page.dart';
import 'pages/info_page.dart';
import 'pages/chat_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final apiKey = "AIzaSyC-LZOjSaVMTmL_wRilKzwUMnnw--DvAvY";

  runApp(MyApp(apiKey));
}

class MyApp extends StatelessWidget {
  final String apiKey;

  const MyApp(this.apiKey, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Chat',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        textTheme: TextTheme(
          bodyMedium: TextStyle(color: Colors.teal.shade700),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/', // Set the initial route to the LaunchPage
      routes: {
        '/': (context) => LaunchPage(apiKey: apiKey), // LaunchPage route
        '/Login': (context) => InfoPage(apiKey: apiKey), // Login/Signup page route
        '/Chat': (context) => ChatPage(apiKey: apiKey),  // Chat page route
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
