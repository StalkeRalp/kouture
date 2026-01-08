import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/order.dart' as app_models;

class PaymentService with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  static const String _apiKey = "8SXX-7092-MGUB-5VCP";
  static const String _baseUrl = "https://aangaraa-pay.com/api/v1";

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initier un paiement avec Aangaraa Pay
  /// @param order La commande concernée
  /// @param method Le moyen de paiement (Orange_Cameroon, MTN_Cameroon)
  /// @returns L'URL de paiement Aangaraa
  Future<String?> initiatePayment({
    required app_models.Order order,
    required String method,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/redirect/payment'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "amount": order.price.toString(),
          "description": "Paiement pour la commande ${order.id}",
          "app_key": _apiKey,
          "transaction_id": order.id,
          "return_url": "https://kouture-app.web.app/payment-success", // Replace with real URL if available
          "notify_url": "https://us-central1-kouture-app.cloudfunctions.net/aangaraaWebhook",
          "operator": method,
          "devise_id": "XAF"
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final String? payUrl = data is Map ? data['payUrl'] : data as String?;

        if (payUrl == null) {
          _error = 'URL de paiement manquante dans la réponse';
          return null;
        }

        // Mettre à jour la commande avec le statut 'pending'
        await _firestore.collection('orders').doc(order.id).update({
          'transactionId': order.id, // Using order.id as transaction_id as sent to API
          'paymentStatus': 'pending',
          'updatedAt': FieldValue.serverTimestamp(),
        });

        return payUrl;
      } else {
        final errorMsg = response.body;
        _error = 'Erreur API Aangaraa ($errorMsg)';
        debugPrint('Aangaraa error: $errorMsg');
        return null;
      }
    } catch (e) {
      _error = 'Erreur réseau : $e';
      debugPrint('Initiate payment error: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Vérifier le statut d'un paiement
  Future<bool> checkPaymentStatus(String orderId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/aangaraa_check_status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "payToken": orderId, // Documentation says payToken, but for redirect it might be transaction_id
          "app_key": _apiKey,
        }),
      );

      if (response.statusCode == 200) {
        final status = jsonDecode(response.body) as String;
        if (status.toLowerCase().contains('success') || status.toLowerCase().contains('paid')) {
          await _firestore.collection('orders').doc(orderId).update({
            'paymentStatus': 'paid',
            'status': 'confirmed', // Correcting status as well
            'updatedAt': FieldValue.serverTimestamp(),
          });
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('Check status error: $e');
      return false;
    }
  }

  /// Écouter en temps réel le changement de statut d'un paiement
  Stream<String?> watchPaymentStatus(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      return data?['paymentStatus'] as String?;
    });
  }
}
