import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../utils/app_utils.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (!AppUtils.isValidEmail(_emailController.text.trim())) {
      setState(() => _error = 'Veuillez entrer un email valide');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Use the link-based reset flow
    final success = await Provider.of<AuthService>(context, listen: false)
        .sendPasswordResetLink(_emailController.text.trim());

    if (mounted) {
      setState(() => _isLoading = false);
      
      if (success) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF2A2635),
            title: const Text('Email envoyé', style: TextStyle(color: Colors.white)),
            content: Text(
              'Un lien de réinitialisation a été envoyé à ${_emailController.text}.\n\nVeuillez vérifier votre boîte de réception (et vos spams).',
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close screen
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        setState(() => _error = context.read<AuthService>().error ?? 'Échec de l\'envoi du lien');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      appBar: AppBar(
        title: Text(
          'RÉINITIALISATION',
          style: GoogleFonts.lato(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                   const Icon(Icons.lock_reset, size: 48, color: Color(0xFFD4AF37)),
                   const SizedBox(height: 16),
                   Text(
                    'Mot de passe oublié ?',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Entrez votre email pour recevoir un lien de réinitialisation sécurisé.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.lato(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
              ),

             TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Adresse Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            
            const Spacer(),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _sendResetLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2)) 
                : const Text('ENVOYER LE LIEN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
