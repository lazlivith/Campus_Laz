import 'package:flutter/material.dart';
import 'package:campus_life/screens/login_screen.dart';
import 'package:campus_life/screens/inscription_screen.dart';

class EntryScreen extends StatelessWidget {
  const EntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Récupération des dimensions pour l'adaptation écran
    final Size size = MediaQuery.of(context).size;
    final double w = size.width;
    final double h = size.height;

    return Scaffold(
      body: Stack(
        children: [
          // 1. IMAGE DE FOND
          // Assure-toi que le chemin "assets/images/school.png" est bien dans ton pubspec.yaml
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/school.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. DÉGRADÉ NOIR (Pour faire ressortir le texte blanc)
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.2), // Clair en haut
                  Colors.black.withOpacity(0.85), // Sombre en bas
                ],
              ),
            ),
          ),

          // 3. EFFET DE LUMIÈRE DANS LE COIN (Optionnel - Style Figma)
          Positioned(
            top: -h * 0.1,
            right: -w * 0.2,
            child: Container(
              width: w * 0.8,
              height: w * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF9900).withOpacity(0.1),
              ),
            ),
          ),

          // 4. CONTENU PRINCIPAL
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),

                  // LOGO
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF9900).withOpacity(0.2),
                          blurRadius: 50,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/ynov_logo.png',
                      width: w * 0.45,
                      fit: BoxFit.contain,
                      // Gestion d'erreur si le logo est manquant
                      errorBuilder: (context, error, stackTrace) => 
                        const Icon(Icons.school, size: 80, color: Colors.white),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // TITRE "Campus_Life"
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: w * 0.1,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                      children: const [
                        TextSpan(text: 'Campus', style: TextStyle(color: Colors.white)),
                        TextSpan(text: '_Life', style: TextStyle(color: Color(0xFFFF9900))),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'YNOV ÉDITION',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w300,
                    ),
                  ),

                  const Spacer(flex: 2),

                  // BOUTON LOG IN
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9900),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFFFF9900).withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Se connecter',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // BOUTON CREATE ACCOUNT
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white38, width: 1.5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Créer un compte',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}