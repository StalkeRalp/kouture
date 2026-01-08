import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../utils/page_transitions.dart';
import 'orders_screen.dart';
import 'favorites_screen.dart';
import 'reviews_screen.dart';
import 'personal_info_screen.dart';
import 'measurements_screen.dart';
import 'addresses_screen.dart';
import 'payments_screen.dart';
import 'notifications_settings_screen.dart';
import 'language_settings_screen.dart';
import 'security_settings_screen.dart';
import 'theme_settings_screen.dart';
import 'help_screen.dart';
import 'contact_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _selectedIndex = 0;

  final List<ProfileSection> _sections = [
    ProfileSection(
      icon: Icons.person_outline,
      label: 'Informations',
      color: Color(0xFFD4AF37),
    ),
    ProfileSection(
      icon: Icons.shopping_bag_outlined,
      label: 'Mes commandes',
      color: Color(0xFFD4AF37),
    ),
    ProfileSection(
      icon: Icons.favorite_border,
      label: 'Mes favoris',
      color: Color(0xFFD4AF37),
    ),
    ProfileSection(
      icon: Icons.straighten,
      label: 'Mensurations',
      color: Color(0xFFD4AF37),
    ),
    ProfileSection(
      icon: Icons.location_on_outlined,
      label: 'Adresses',
      color: Color(0xFFD4AF37),
    ),
    ProfileSection(
      icon: Icons.payment,
      label: 'Paiements',
      color: Color(0xFFD4AF37),
    ),
    ProfileSection(
      icon: Icons.settings_outlined,
      label: 'Paramètres',
      color: Color(0xFFD4AF37),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Consumer<AuthService>(
        builder: (context, authService, _) {
          final user = authService.currentUser;
          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/profile_background.png'),
                fit: BoxFit.cover,
                opacity: 0.03,
              ),
            ),
            child: Row(
              children: [
                // Left Sidebar
                _buildSidebar(user, authService),
                
                // Right Content Area
                Expanded(
                  child: _buildContentArea(user),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSidebar(User user, AuthService authService) {
    return Container(
      width: 320,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1A1A),
            const Color(0xFF0A0A0A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          // User Avatar and Info
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFD4AF37),
                            Color(0xFFFFD700),
                          ],
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1A1A1A),
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: const Color(0xFF2A2635),
                          backgroundImage: user.profileImageUrl != null
                              ? MemoryImage(_getImageBytes(user.profileImageUrl!))
                              : null,
                          child: user.profileImageUrl == null
                              ? Text(
                                  user.name[0].toUpperCase(),
                                  style: GoogleFonts.playfairDisplay(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFD4AF37),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Bienvenue, ${user.name.split(' ')[0]}',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.isVerified) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified,
                        color: Color(0xFFD4AF37),
                        size: 18,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: GoogleFonts.lato(
                    fontSize: 13,
                    color: Colors.white60,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 20),

          // Navigation Menu
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _sections.length,
              itemBuilder: (context, index) {
                final section = _sections[index];
                final isSelected = _selectedIndex == index;
                
                return _buildMenuItem(
                  icon: section.icon,
                  label: section.label,
                  isSelected: isSelected,
                  onTap: () => setState(() => _selectedIndex = index),
                );
              },
            ),
          ),

          // Logout Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildMenuItem(
              icon: Icons.logout,
              label: 'Déconnexion',
              isSelected: false,
              isLogout: true,
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF1A1A1A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      'Déconnexion',
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    content: Text(
                      'Êtes-vous sûr de vouloir vous déconnecter ?',
                      style: GoogleFonts.lato(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          'Annuler',
                          style: GoogleFonts.lato(color: Colors.white54),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(
                          'Déconnexion',
                          style: GoogleFonts.lato(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirmed == true && mounted) {
                  await authService.logout();
                }
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(-20 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    Color(0xFFD4AF37).withOpacity(0.2),
                    Color(0xFFD4AF37).withOpacity(0.1),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFD4AF37)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: isLogout
                        ? Colors.red
                        : (isSelected ? const Color(0xFFD4AF37) : Colors.white60),
                    size: 22,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.lato(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isLogout
                            ? Colors.red
                            : (isSelected ? Colors.white : Colors.white70),
                      ),
                    ),
                  ),
                  if (!isLogout)
                    Icon(
                      Icons.chevron_right,
                      color: isSelected ? const Color(0xFFD4AF37) : Colors.white30,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContentArea(User user) {
    return Container(
      margin: const EdgeInsets.all(40),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _getContentForSection(_selectedIndex, user),
    );
  }

  Widget _getContentForSection(int index, User user) {
    switch (index) {
      case 0:
        return _buildPersonalInfoContent(user);
      case 1:
        return _buildOrdersContent();
      case 2:
        return _buildFavoritesContent();
      case 3:
        return _buildMeasurementsContent();
      case 4:
        return _buildAddressesContent();
      case 5:
        return _buildPaymentsContent();
      case 6:
        return _buildSettingsContent();
      default:
        return _buildPersonalInfoContent(user);
    }
  }

  Widget _buildPersonalInfoContent(User user) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations personnelles',
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Gérez vos informations de profil',
            style: GoogleFonts.lato(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 32),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoField('Nom complet', user.name, Icons.person_outline),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInfoField('Email', user.email, Icons.email_outlined),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoField(
                  'Téléphone',
                  user.phoneNumber ?? 'Non renseigné',
                  Icons.phone_outlined,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildInfoField(
                  'Membre depuis',
                  'Jan 2026',
                  Icons.calendar_today_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          ElevatedButton.icon(
            onPressed: () {
              PageTransitions.navigateTo(
                context,
                const PersonalInfoScreen(),
                type: PageTransitionType.fadeSlide,
              );
            },
            icon: const Icon(Icons.edit, size: 18),
            label: Text(
              'Modifier mes informations',
              style: GoogleFonts.lato(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.black.withOpacity(0.05),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  style: GoogleFonts.lato(
                    fontSize: 15,
                    color: const Color(0xFF1A1A1A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mes commandes',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Consultez l\'historique de vos commandes',
          style: GoogleFonts.lato(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            PageTransitions.navigateTo(
              context,
              const OrdersScreen(),
              type: PageTransitionType.fadeSlide,
            );
          },
          child: const Text('Voir toutes mes commandes'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildFavoritesContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mes favoris',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            PageTransitions.navigateTo(
              context,
              const FavoritesScreen(),
              type: PageTransitionType.fadeSlide,
            );
          },
          child: const Text('Voir mes favoris'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildMeasurementsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mes mensurations',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            PageTransitions.navigateTo(
              context,
              const MeasurementsScreen(),
              type: PageTransitionType.fadeSlide,
            );
          },
          child: const Text('Gérer mes mensurations'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildAddressesContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mes adresses',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            PageTransitions.navigateTo(
              context,
              const AddressesScreen(),
              type: PageTransitionType.fadeSlide,
            );
          },
          child: const Text('Gérer mes adresses'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Moyens de paiement',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () {
            PageTransitions.navigateTo(
              context,
              const PaymentsScreen(),
              type: PageTransitionType.fadeSlide,
            );
          },
          child: const Text('Gérer mes paiements'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paramètres',
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildSettingButton('Notifications', Icons.notifications_outlined, () {
              PageTransitions.navigateTo(
                context,
                const NotificationsSettingsScreen(),
                type: PageTransitionType.fadeSlide,
              );
            }),
            _buildSettingButton('Langue', Icons.language, () {
              PageTransitions.navigateTo(
                context,
                const LanguageSettingsScreen(),
                type: PageTransitionType.fadeSlide,
              );
            }),
            _buildSettingButton('Sécurité', Icons.lock_outline, () {
              PageTransitions.navigateTo(
                context,
                const SecuritySettingsScreen(),
                type: PageTransitionType.fadeSlide,
              );
            }),
            _buildSettingButton('Thème', Icons.palette_outlined, () {
              PageTransitions.navigateTo(
                context,
                const ThemeSettingsScreen(),
                type: PageTransitionType.fadeSlide,
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildSettingButton(String label, IconData icon, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFD4AF37),
        foregroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }

  Uint8List _getImageBytes(String base64String) {
    try {
      final base64Data = base64String.split(',')[1];
      return base64Decode(base64Data);
    } catch (e) {
      return Uint8List(0);
    }
  }
}

class ProfileSection {
  final IconData icon;
  final String label;
  final Color color;

  ProfileSection({
    required this.icon,
    required this.label,
    required this.color,
  });
}
