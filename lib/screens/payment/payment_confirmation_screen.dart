import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/order.dart';

class PaymentConfirmationScreen extends StatelessWidget {
  final Order order;
  final String status;

  const PaymentConfirmationScreen({
    super.key,
    required this.order,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSuccess = status == 'success';

    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Icon
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isSuccess ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSuccess ? Icons.check_circle : Icons.error_outline,
                  color: isSuccess ? Colors.green : Colors.red,
                  size: 80,
                ),
              ),
              const SizedBox(height: 32),
              // Message
              Text(
                isSuccess ? 'Paiement Confirmé !' : 'Paiement Échoué',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isSuccess 
                  ? 'Votre commande a été validée avec succès.'
                  : 'Une erreur est survenue lors du traitement.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lato(color: Colors.grey[400], fontSize: 16),
              ),
              const SizedBox(height: 48),
              
              // Receipt Container
              if (isSuccess) _buildReceipt(),

              const Spacer(),
              // Actions
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('RETOUR À L\'ACCUEIL'),
                ),
              ),
              const SizedBox(height: 16),
              if (!isSuccess)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('RÉESSAYER', style: TextStyle(color: Colors.white70)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceipt() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2635),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          _buildReceiptRow('Transaction ID', order.transactionId?.substring(0, 12) ?? 'N/A'),
          const Divider(color: Colors.white10, height: 24),
          _buildReceiptRow('Produit', order.productName),
          const Divider(color: Colors.white10, height: 24),
          _buildReceiptRow('Date', DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())),
          const Divider(color: Colors.white10, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Montant payé', style: TextStyle(color: Colors.white70)),
              Text(
                '${order.price.toStringAsFixed(0)} FCFA',
                style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
