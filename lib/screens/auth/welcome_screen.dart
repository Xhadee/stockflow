import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatelessWidget {
  static const String routeName = '/welcome';
  const WelcomeScreen({super.key});

  // Palette de couleurs (cohérente avec Login et Register)
  final Color primaryColor = const Color(0xFF18534F);
  final Color secondaryColor = const Color(0xFF226D68);
  final Color backgroundColor = const Color(0xFFECF8F6);
  final Color accentColor = const Color(0xFFFEEAA1);
  final Color buttonColor = const Color(0xFFD6955B);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // 1. Décoration de l'arrière-plan (Blob décoratif)
          Positioned(
            top: -screenHeight * 0.1,
            left: -screenHeight * 0.1,
            child: Container(
              width: screenHeight * 0.4,
              height: screenHeight * 0.4,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // 2. Contenu principal
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),

                  // --- Zone Logo/Illustration ---
                  _buildLogoSection(),

                  const SizedBox(height: 30),

                  // --- Texte de Bienvenue ---
                  _buildTextSection(),

                  const Spacer(flex: 3),

                  // --- Boutons de Navigation ---
                  _buildActionButtons(context),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.storefront_rounded,
            size: 100,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTextSection() {
    return Column(
      children: [
        Text(
          'Bienvenue sur',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            color: secondaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          'StockFlow',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w900,
            color: primaryColor,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            'Votre solution complète et intuitive pour la gestion intelligente de votre inventaire, stocks, et commandes.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: secondaryColor.withOpacity(0.8),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bouton Se Connecter
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () => context.go('/login'),
          child: const Text(
            'Se connecter',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),

        // Bouton S'inscrire
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: secondaryColor, width: 2),
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () => context.go('/register'),
          child: Text(
            "S'inscrire",
            style: TextStyle(
              fontSize: 18,
              color: secondaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}