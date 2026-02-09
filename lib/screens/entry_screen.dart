import 'package:flutter/material.dart';
import 'package:campus_life/screens/login_screen.dart';
import 'package:campus_life/screens/inscription_screen.dart';

class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final logoSize = w * 0.60; // logo plus grand comme la maquette
          final titleSize = w * 0.075;
          final buttonHeight = h * 0.055;
          final dpr = MediaQuery.of(context).devicePixelRatio;
          final logoCache = (logoSize * dpr).round();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.08),
              child: Column(
                children: [
                  SizedBox(height: h * 0.03),
                  // Logo centré en haut
                  Image.asset(
                    'assets/images/ynov_logo.png',
                    width: logoSize,
                    height: logoSize,
                    fit: BoxFit.contain,
                    cacheWidth: logoCache,
                    cacheHeight: logoCache,
                    filterQuality: FilterQuality.low,
                  ),
                  SizedBox(height: h * 0.02),
                  // Titre
                  Text(
                    'Campus_Life\nYnov',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6F95FF),
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: h * 0.05),
                  // Bouton Log In
                  SizedBox(
                    width: double.infinity,
                    height: buttonHeight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5D8CFF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Log In', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(height: h * 0.015),
                  // Bouton Create Account
                  SizedBox(
                    width: double.infinity,
                    height: buttonHeight,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const RegisterScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1C242B),
                        foregroundColor: const Color(0xFF27B980),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  SizedBox(height: h * 0.03),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
