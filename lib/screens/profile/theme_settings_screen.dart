import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  String _selectedTheme = 'Sombre';

  final themes = [
    {'name': 'Sombre', 'icon': Icons.dark_mode},
    {'name': 'Clair', 'icon': Icons.light_mode},
    {'name': 'Système', 'icon': Icons.settings_brightness},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Thème',
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: themes.length,
        itemBuilder: (context, index) {
          final theme = themes[index];
          final isSelected = _selectedTheme == theme['name'];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFD4AF37)
                    : Colors.white.withOpacity(0.05),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: RadioListTile<String>(
              value: theme['name'] as String,
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() => _selectedTheme = value!);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Thème changé: ${theme['name']}'),
                    backgroundColor: const Color(0xFFD4AF37),
                  ),
                );
              },
              title: Row(
                children: [
                  Icon(
                    theme['icon'] as IconData,
                    color: const Color(0xFFD4AF37),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    theme['name'] as String,
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              activeColor: const Color(0xFFD4AF37),
            ),
          );
        },
      ),
    );
  }
}
