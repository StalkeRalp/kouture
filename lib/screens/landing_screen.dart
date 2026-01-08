import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../widgets/responsive_layout.dart';
import 'auth/login_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Dynamic Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1625), // Dark Purple
                  Color(0xFF0D0D0D), // Black
                  Color(0xFF2D1B4E), // Deep Purple Accent
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          
          // 2. Abstract shapes/blobs (blur effect)
          Positioned(
            top: -100,
            right: -100,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 500,
                height: 500,
                decoration: const BoxDecoration(
                  color: Color(0x0DD4AF37), // 0.05 alpha approx
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: Container(
                width: 300,
                height: 300,
                decoration: const BoxDecoration(
                  color: Color(0x0DE91E63), // 0.05 alpha approx
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),

          // 3. Content
          SafeArea(
            child: ResponsiveLayout(
              maxWidth: 1400, // Wider for landing
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                child: Column(
                  children: [
                    _buildNavBar(),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // Desktop View
                          if (constraints.maxWidth > 900) {
                            return Row(
                              children: [
                                Expanded(child: _buildHeroText(isDesktop: true)),
                                Expanded(child: _buildHeroImage(isDesktop: true)),
                              ],
                            );
                          }
                          // Mobile/Tablet View
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildHeroText(isDesktop: false),
                              const SizedBox(height: 40),
                              Expanded(child: _buildHeroImage(isDesktop: false)),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavBar() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Logo placeholder or Icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                  shape: BoxShape.circle,
                ),
                child: const Text('K', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Text(
                'KOUTURE',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4AF37),
                  letterSpacing: 3.0,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            icon: const Icon(Icons.login, color: Colors.white),
            tooltip: 'Connexion',
          ),
        ],
      ),
    );
  }

  Widget _buildHeroText({required bool isDesktop}) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: isDesktop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
              ),
              child: Text(
                'LA MODE CAMEROUNAISE REINVENTÉE',
                style: GoogleFonts.lato(
                  color: const Color(0xFFD4AF37),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            Text(
              "L'ÉLÉGANCE DU\nCAMEROUN,\nCOUSUE POUR\nLE MONDE",
              textAlign: isDesktop ? TextAlign.start : TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: isDesktop ? 64 : 42,
                fontWeight: FontWeight.bold,
                height: 1.1,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                    offset: const Offset(2, 2),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Découvrez des pièces uniques, conçues par les meilleurs artisans.\nDu prêt-à-porter au sur-mesure d'exception.",
              textAlign: isDesktop ? TextAlign.start : TextAlign.center,
              style: GoogleFonts.lato(
                fontSize: isDesktop ? 18 : 16,
                color: Colors.grey[400],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 48),
            
            // Action Buttons
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37), // Gold
                    foregroundColor: Colors.black,
                    elevation: 10,
                    shadowColor: const Color(0xFFD4AF37).withValues(alpha: 0.4),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text(
                    'DÉCOUVRIR LA COLLECTION',
                    style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24, width: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: Text(
                    'EN SAVOIR PLUS',
                    style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 48),
            // Stats
            Row(
              mainAxisAlignment: isDesktop ? MainAxisAlignment.start : MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat("+500", "ARTISANS"),
                if (isDesktop) const SizedBox(width: 40),
                _buildStat("+2000", "CRÉATIONS"),
                if (isDesktop) const SizedBox(width: 40),
                _buildStat("24/7", "SUPPORT"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroImage({required bool isDesktop}) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Circle Glow
          Container(
            width: isDesktop ? 500 : 300,
            height: isDesktop ? 500 : 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFD4AF37).withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Illustration / Icon
          // In a real app, this would be a high-quality photo or 3D model
          isDesktop
              ? Icon(Icons.diamond_outlined, size: 400, color: Colors.white.withValues(alpha: 0.05))
              : Icon(Icons.diamond_outlined, size: 200, color: Colors.white.withValues(alpha: 0.05)),
          
          // Floating Cards (Mockup)
          if (isDesktop)
            Positioned(
              right: 0,
              top: 50,
              child: _buildFloatingCard(Icons.checkroom, "Sur mesure", Colors.purpleAccent),
            ),
          if (isDesktop)
            Positioned(
              left: 20,
              bottom: 80,
              child: _buildFloatingCard(Icons.shopping_bag, "Prêt-à-porter", Colors.orangeAccent),
            ),
        ],
      ),
    );
  }

  Widget _buildFloatingCard(IconData icon, String text, Color accent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildStat(String number, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: const Color(0xFFD4AF37),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 12,
            color: Colors.grey,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}
