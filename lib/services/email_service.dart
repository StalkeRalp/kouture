import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class EmailService {
  // TODO: Remplacer par vos identifiants EmailJS (https://dashboard.emailjs.com/)
  static const String _serviceId = 'service_w6o3rjb';
  static const String _templateId = 'template_ibdazmb';
  static const String _userId = 'kCxEzpjlzmuko_22G';

  // URL API EmailJS (Pas besoin de changer)
  static const String _url = 'https://api.emailjs.com/api/v1.0/email/send';

  Future<bool> sendOTP(String recipientEmail, String otpCode, {String? recipientName}) async {
    // Si les clés ne sont pas configurées, on simule l'envoi pour le développement
    if (_serviceId.startsWith('service_') && _userId.startsWith('user_')) {
      debugPrint('⚠️ EMAILJS NON CONFIGURÉ: Simulation de l\'envoi OTP: $otpCode à $recipientEmail');
      // On retourne true pour ne pas bloquer l'utilisateur pendant le test
      return true;
    }

    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'origin': 'http://localhost', // Parfois requis par EmailJS
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _userId,
          'template_params': {
            'to_email': recipientEmail,
            'user_email': recipientEmail,
            'to_name': recipientName ?? 'Client',
            'passcode': otpCode, // Matches {{passcode}} in template
            'otp_code': otpCode,
            'code': otpCode,
            'user_otp': otpCode,
            'OTP': otpCode,
            'time': DateFormat('HH:mm').format(DateTime.now().add(const Duration(minutes: 15))), // Matches {{time}}
            'message': 'Votre code de vérification Kouture est : $otpCode',
          },
        }),
      );

      debugPrint('EmailJS Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        debugPrint('✅ Email envoyé avec succès !');
        return true;
      } else {
        debugPrint('❌ Erreur EmailJS (${response.statusCode}): ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de l\'email: $e');
      return false;
    }
  }
}