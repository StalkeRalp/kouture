// lib/features/authentication/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../services/auth_service.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/landing_screen.dart';
import '../screens/client/home_screen.dart';
import '../screens/tailor/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    _checkNextScreen();
  }

  Future<void> _checkNextScreen() async {
    // Artificial minimum delay for the splash aesthetic
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Check Onboarding
    final prefs = await SharedPreferences.getInstance();
    final showOnboarding = prefs.getBool('showOnboarding') ?? true;

    if (showOnboarding) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
      return;
    }

    // Check Auth
    final authService = Provider.of<AuthService>(context, listen: false);

    if (authService.isAuthenticated) {
      if (authService.isTailor) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const TailorDashboardScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ClientHomeScreen()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LandingScreen()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Image occupant la moitié gauche de l'écran
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: size.width * 0.5, // 50% de la largeur
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/kouturier2.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                // Overlay dégradé pour fondre l'image avec le reste
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.3),
                        Colors.black.withOpacity(0.7),
                        Colors.black,
                      ],
                      stops: const [0.0, 0.5, 0.8, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Contenu du côté droit
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: size.width * 0.5, // 50% de la largeur
            child: Center(
              child: AnimatedBuilder(
                animation: _slideAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(_slideAnimation.value, 0),
                    child: child,
                  );
                },
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo/Icône
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFD4AF37),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD4AF37).withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.diamond_outlined,
                            size: 60,
                            color: Color(0xFFD4AF37),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Nom de l'app
                        Text(
                          'Kouture',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFD4AF37),
                            letterSpacing: 2.0,
                            shadows: [
                              Shadow(
                                color: const Color(0xFFD4AF37).withOpacity(0.5),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Sous-titre
                        Text(
                          'CAMEROONIAN FASHION',
                          style: GoogleFonts.lato(
                            fontSize: 14,
                            letterSpacing: 4.0,
                            fontWeight: FontWeight.w300,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'MARKETPLACE',
                          style: GoogleFonts.lato(
                            fontSize: 14,
                            letterSpacing: 4.0,
                            fontWeight: FontWeight.w300,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Indicateur de chargement élégant
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              const Color(0xFFD4AF37),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Texte "Made in Cameroon"
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 30,
                              height: 1,
                              color: const Color(0xFFD4AF37).withOpacity(0.5),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'MADE IN CAMEROON',
                                style: GoogleFonts.lato(
                                  fontSize: 10,
                                  letterSpacing: 2.0,
                                  color: Colors.white.withOpacity(0.6),
                                ),
                              ),
                            ),
                            Container(
                              width: 30,
                              height: 1,
                              color: const Color(0xFFD4AF37).withOpacity(0.5),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Version responsive pour mobile (stacking vertical)
          if (size.width < 600)
            Positioned.fill(
              child: Column(
                children: [
                  // Image en haut (50% de la hauteur)
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('assets/kouturier2.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.3),
                                Colors.black.withOpacity(0.7),
                                Colors.black,
                              ],
                              stops: const [0.0, 0.5, 0.8, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Contenu en bas (50% de la hauteur)
                  Expanded(
                    child: Container(
                      color: Colors.black,
                      child: Center(
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: ScaleTransition(
                            scale: _scaleAnimation,
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Logo
                                  const Icon(
                                    Icons.diamond_outlined,
                                    size: 50,
                                    color: Color(0xFFD4AF37),
                                  ),
                                  const SizedBox(height: 20),

                                  // Nom
                                  Text(
                                    'Kouture',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 42,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFD4AF37),
                                      letterSpacing: 1.5,
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  // Sous-titre
                                  Text(
                                    'CAMEROONIAN FASHION\nMARKETPLACE',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.lato(
                                      fontSize: 11,
                                      letterSpacing: 3.0,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.white.withOpacity(0.7),
                                      height: 1.5,
                                    ),
                                  ),

                                  const SizedBox(height: 32),

                                  // Loader
                                  SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        const Color(0xFFD4AF37),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // Made in Cameroon
                                  Text(
                                    'MADE IN CAMEROON',
                                    style: GoogleFonts.lato(
                                      fontSize: 9,
                                      letterSpacing: 2.0,
                                      color: Colors.white.withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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