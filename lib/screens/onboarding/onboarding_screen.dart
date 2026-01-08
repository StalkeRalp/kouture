// lib/screens/onboarding/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';
import 'dart:ui';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Bienvenue sur Kouture',
      subtitle: 'Made in Cameroon 🇨🇲',
      description:
          'La marketplace premium qui connecte les meilleurs couturiers camerounais avec des clients exigeants pour des créations uniques et authentiques.',
      imagePath: 'assets/images/onboarding_1.jpg', // Image de couturier au travail
      backgroundColor: const Color(0xFF1A1625),
      accentColor: const Color(0xFFD4AF37),
    ),
    OnboardingData(
      title: 'Commande Sur-Mesure',
      subtitle: 'Votre style, votre vision',
      description:
          'Créez des tenues personnalisées adaptées à vos mesures exactes. Du Kaba Ngondo au costume moderne, tout est possible.',
      imagePath: 'assets/images/onboarding_2.jpg', // Image de tissus africains
      backgroundColor: const Color(0xFF2D1B3D),
      accentColor: const Color(0xFFEC4899),
    ),
    OnboardingData(
      title: 'Suivi en Temps Réel',
      subtitle: 'Transparence totale',
      description:
          'Suivez chaque étape de votre commande : de la coupe du tissu aux finitions. Photos de progression incluses.',
      imagePath: 'assets/images/onboarding_3.jpg', // Image de suivi/timeline
      backgroundColor: const Color(0xFF1E293B),
      accentColor: const Color(0xFF3B82F6),
    ),
    OnboardingData(
      title: 'Paiement Mobile Money',
      subtitle: 'Simple & Sécurisé',
      description:
          'Payez facilement avec MTN Mobile Money, Orange Money ou en espèces à la livraison. Protection Escrow garantie.',
      imagePath: 'assets/images/onboarding_4.jpg', // Image de paiement mobile
      backgroundColor: const Color(0xFF0F172A),
      accentColor: const Color(0xFF10B981),
    ),
  ];

  Future<void> _onIntroEnd() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showOnboarding', false);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _onIntroEnd();
    }
  }

  void _skipToEnd() {
    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      body: Stack(
        children: [
          // PageView principal
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return _buildPage(_pages[index], isDesktop);
            },
          ),

          // Bouton Skip (en haut à droite)
          if (_currentPage < _pages.length - 1)
            Positioned(
              top: 50,
              right: 30,
              child: TextButton(
                onPressed: _skipToEnd,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.1),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  'Passer',
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          // Indicateurs de page et bouton suivant (en bas)
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicateurs de points
                  Row(
                    children: List.generate(
                      _pages.length,
                      (index) => _buildDot(index),
                    ),
                  ),

                  // Bouton Suivant/Commencer
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pages[_currentPage].accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 8,
                      shadowColor: _pages[_currentPage].accentColor.withOpacity(0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentPage == _pages.length - 1
                              ? 'Commencer'
                              : 'Suivant',
                          style: GoogleFonts.lato(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _currentPage == _pages.length - 1
                              ? Icons.check_circle_outline
                              : Icons.arrow_forward,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingData data, bool isDesktop) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            data.backgroundColor,
            data.backgroundColor.withOpacity(0.8),
          ],
        ),
      ),
      child: SafeArea(
        child: isDesktop ? _buildDesktopLayout(data) : _buildMobileLayout(data),
      ),
    );
  }

  // Layout Desktop (côte à côte)
  Widget _buildDesktopLayout(OnboardingData data) {
    return Row(
      children: [
        // Partie gauche - Image
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(60.0),
            child: _buildImageSection(data),
          ),
        ),

        // Partie droite - Contenu
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
            child: _buildContentSection(data),
          ),
        ),
      ],
    );
  }

  // Layout Mobile (vertical)
  Widget _buildMobileLayout(OnboardingData data) {
    return Column(
      children: [
        // Image en haut
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: _buildImageSection(data),
          ),
        ),

        // Contenu en bas
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: _buildContentSection(data),
          ),
        ),

        const SizedBox(height: 100), // Espace pour les boutons en bas
      ],
    );
  }

  Widget _buildImageSection(OnboardingData data) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: data.accentColor.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            // Image de fond
            Container(
              decoration: BoxDecoration(
                color: data.accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Image.asset(
                data.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback avec icône si l'image n'existe pas
                  return Center(
                    child: Icon(
                      _getIconForPage(_currentPage),
                      size: 150,
                      color: data.accentColor.withOpacity(0.5),
                    ),
                  );
                },
              ),
            ),

            // Overlay dégradé subtil
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    data.backgroundColor.withOpacity(0.3),
                  ],
                ),
              ),
            ),

            // Badge "Made in Cameroon"
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🇨🇲', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(
                          'Made in Cameroon',
                          style: GoogleFonts.lato(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentSection(OnboardingData data) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Badge numéro de page
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: data.accentColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${_currentPage + 1}/${_pages.length}',
            style: GoogleFonts.lato(
              color: data.accentColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 30),

        // Titre principal
        Text(
          data.title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.2,
            shadows: [
              Shadow(
                color: data.accentColor.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Sous-titre
        Text(
          data.subtitle,
          style: GoogleFonts.lato(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: data.accentColor,
            letterSpacing: 0.5,
          ),
        ),

        const SizedBox(height: 24),

        // Ligne décorative
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: data.accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        const SizedBox(height: 24),

        // Description
        Text(
          data.description,
          style: GoogleFonts.lato(
            fontSize: 16,
            color: Colors.white.withOpacity(0.8),
            height: 1.8,
            letterSpacing: 0.3,
          ),
        ),

        const SizedBox(height: 40),

        // Points clés (si page spécifique)
        if (_currentPage == 0) _buildKeyFeatures(data.accentColor),
      ],
    );
  }

  Widget _buildKeyFeatures(Color accentColor) {
    final features = [
      '✓ 200+ couturiers vérifiés',
      '✓ Paiement sécurisé Escrow',
      '✓ Livraison dans tout le Cameroun',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: features.map((feature) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                feature.substring(2), // Enlever le "✓ "
                style: GoogleFonts.lato(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDot(int index) {
    final isActive = index == _currentPage;
    final data = _pages[_currentPage];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      width: isActive ? 32 : 10,
      height: 10,
      decoration: BoxDecoration(
        color: isActive ? data.accentColor : Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }

  IconData _getIconForPage(int index) {
    switch (index) {
      case 0:
        return Icons.checkroom;
      case 1:
        return Icons.straighten;
      case 2:
        return Icons.timeline;
      case 3:
        return Icons.payment;
      default:
        return Icons.star;
    }
  }
}

// Modèle de données pour l'onboarding
class OnboardingData {
  final String title;
  final String subtitle;
  final String description;
  final String imagePath;
  final Color backgroundColor;
  final Color accentColor;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imagePath,
    required this.backgroundColor,
    required this.accentColor,
  });
}