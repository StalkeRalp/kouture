import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/order.dart';
import '../../services/payment_service.dart';
import 'payment_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Order order;

  const CheckoutScreen({super.key, required this.order});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> with WidgetsBindingObserver {
  String _selectedMethod = 'MTN_Cameroon';
  bool _isProcessing = false;
  String? _transactionId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Option B logic: When user returns to app, check status automatically
    if (state == AppLifecycleState.resumed && _transactionId != null) {
      _verifyFinalStatus();
    }
  }

  Future<void> _verifyFinalStatus() async {
    final paymentService = Provider.of<PaymentService>(context, listen: false);
    // Force a status check call to Aangaraa API
    await paymentService.checkPaymentStatus(widget.order.id);
    
    // Polling will usually have updated the status via Firestore stream, 
    // but we force a check here to navigate to the confirmation screen.
    final status = await paymentService.watchPaymentStatus(widget.order.id).first;
    
    if (status != 'pending' && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentConfirmationScreen(
            order: widget.order,
            status: status ?? 'failed',
          ),
        ),
      );
    }
  }

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);
    
    final paymentService = Provider.of<PaymentService>(context, listen: false);
    final payUrl = await paymentService.initiatePayment(
      order: widget.order,
      method: _selectedMethod,
    );

    if (payUrl != null && mounted) {
      _transactionId = widget.order.id; // Or actual trans ID from response
      final uri = Uri.parse(payUrl);
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        _showPollingDialog();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Impossible d\'ouvrir la page de paiement : $e')),
          );
        }
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(paymentService.error ?? 'Erreur d\'initiation')),
      );
    }
    
    if (mounted) setState(() => _isProcessing = false);
  }

  void _showPollingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PaymentPollingDialog(orderId: widget.order.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      appBar: AppBar(
        title: Text('Finaliser la commande', style: GoogleFonts.playfairDisplay()),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(),
            const SizedBox(height: 32),
            Text(
              'Moyen de paiement',
              style: GoogleFonts.lato(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildPaymentMethod('MTN_Cameroon', 'MTN Mobile Money', Icons.phone_android, Colors.yellow[700]!),
            const SizedBox(height: 12),
            _buildPaymentMethod('Orange_Cameroon', 'Orange Money', Icons.smartphone, Colors.orange),
            const AppSpacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isProcessing 
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text('PAYER MAINTENANT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2635),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total commande', style: TextStyle(color: Colors.grey[400])),
              Text('${widget.order.price.toStringAsFixed(0)} FCFA', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Frais de service', style: TextStyle(color: Colors.grey[400])),
              const Text('0 FCFA', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod(String id, String label, IconData icon, Color color) {
    final isSelected = _selectedMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : const Color(0xFF2A2635),
          border: Border.all(color: isSelected ? color : Colors.white10, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 16),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
            const Spacer(),
            if (isSelected) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }
}

class _PaymentPollingDialog extends StatelessWidget {
  final String orderId;
  const _PaymentPollingDialog({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final paymentService = Provider.of<PaymentService>(context, listen: false);
    
    return StreamBuilder<String?>(
      stream: paymentService.watchPaymentStatus(orderId),
      builder: (context, snapshot) {
        final status = snapshot.data;
        
        if (status == 'success') {
          return AlertDialog(
            backgroundColor: const Color(0xFF2A2635),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                const Text('Paiement réussi !', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Votre commande est validée.', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pop(context); // Close checkout
                  },
                  child: const Text('RETOUR AU CATALOGUE'),
                ),
              ],
            ),
          );
        }

        return AlertDialog(
          backgroundColor: const Color(0xFF2A2635),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(0xFFD4AF37)),
              const SizedBox(height: 24),
              const Text('En attente du paiement...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Une fois payé sur votre mobile, cette fenêtre se fermera automatiquement.', 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('ANNULER', style: TextStyle(color: Colors.redAccent)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AppSpacer extends StatelessWidget {
  const AppSpacer({super.key});
  @override
  Widget build(BuildContext context) => const Expanded(child: SizedBox());
}
