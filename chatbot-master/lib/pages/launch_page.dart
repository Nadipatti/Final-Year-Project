import 'package:flutter/material.dart';
import 'info_page.dart';

class LaunchPage extends StatelessWidget {
  final String apiKey;

  const LaunchPage({super.key, required this.apiKey});

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: Stack(
      children: [
        // Teal gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF004D40), // Dark teal
                Color(0xFF00796B), // Medium teal
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        // Content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Circular logo with gradient overlay and glow effect
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromRGBO(0, 121, 107, 0.5), // Teal glow
                      blurRadius: 30,
                      spreadRadius: 10,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Stack(
                    children: [
                      // Image with gradient overlay
                      ColorFiltered(
                        colorFilter: const ColorFilter.mode(
                          Color.fromRGBO(0, 121, 107, 0.3), // Teal tint
                          BlendMode.overlay,
                        ),
                        child: Image.asset(
                          'assets/logo.jpeg', // Replace with your logo file
                          height: 150,
                          width: 150,
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Optional gradient overlay for blending
                      Positioned.fill(
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                Colors.transparent,
                                Color.fromRGBO(0, 121, 107, 0.2), // Subtle teal gradient
                              ],
                              center: Alignment.center,
                              radius: 0.8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // App name with vibrant styling
              const Text(
                'NutriZen-Bot',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black26,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Tagline with subtle animation
              const Text(
                'Optimizing the Human Equation',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 40),
              // Get Started button with modern design
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 40,
                  ),
                  elevation: 10,
                  shadowColor: Colors.black.withAlpha(77),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InfoPage(apiKey: apiKey),
                    ),
                  );
                },
                child: const Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF004D40),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
}