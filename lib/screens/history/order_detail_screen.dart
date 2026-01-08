import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../models/order.dart' as app_models;
import '../../models/order_log.dart';
import '../../services/order_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/order_timeline.dart';

class OrderDetailScreen extends StatefulWidget {
  final app_models.Order order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  List<OrderLog> _logs = [];
  bool _isLoadingLogs = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final orderService = Provider.of<OrderService>(context, listen: false);
    final logs = await orderService.fetchOrderLogs(widget.order.id);
    if (context.mounted) {
      setState(() {
        _logs = logs;
        _isLoadingLogs = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final isTailor = authService.isTailor;
    final currentUserId = authService.currentUser?.id ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      body: CustomScrollView(
        slivers: [
          // App Bar with Product Image
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1A1625),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  widget.order.productImageUrl != null
                      ? _buildImage(widget.order.productImageUrl!)
                      : Container(color: Colors.grey[800]),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF1A1625).withValues(alpha: 0.8),
                          const Color(0xFF1A1625),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (isTailor)
                PopupMenuButton<app_models.OrderStatus>(
                  icon: const Icon(Icons.edit, color: Color(0xFFD4AF37)),
                  onSelected: (status) async {
                    final orderService = Provider.of<OrderService>(context, listen: false);
                    final success = await orderService
                        .updateOrderStatus(widget.order.id, status);
                    if (success && context.mounted) {
                      _loadLogs();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Statut mis à jour')),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: app_models.OrderStatus.confirmed, child: Text('Confirmer la commande')),
                    const PopupMenuItem(value: app_models.OrderStatus.inProgress, child: Text('Lancer la couture')),
                    const PopupMenuItem(value: app_models.OrderStatus.fitting, child: Text('Prêt pour essayage')),
                    const PopupMenuItem(value: app_models.OrderStatus.completed, child: Text('Marquer comme livrée')),
                    const PopupMenuItem(value: app_models.OrderStatus.cancelled, child: Text('Annuler la commande')),
                  ],
                ),
            ],
          ),

          // Header Info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.order.productName,
                              style: GoogleFonts.playfairDisplay(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Commande #${widget.order.id.substring(0, 8)}',
                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      _StatusBadge(status: widget.order.status),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Acompte Info (If applicable)
                  if (!widget.order.isAcomptePaid && isTailor)
                    _buildAcompteAction()
                  else if (widget.order.acompteAmount != null)
                    _buildAcompteStatus(),

                  const SizedBox(height: 32),

                  // Timeline / Journal de bord
                  Row(
                    children: [
                      const Icon(Icons.history, color: Color(0xFFD4AF37), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'JOURNAL DE BORD',
                        style: GoogleFonts.lato(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _isLoadingLogs
                      ? const Center(child: CircularProgressIndicator())
                      : OrderTimeline(logs: _logs, currentUserId: currentUserId),
                  
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      // Action Button
      bottomNavigationBar: _buildBottomActions(isTailor),
    );
  }

  Widget _buildAcompteAction() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Acompte non validé. Souhaitez-vous le valider pour commencer la confection ?',
                  style: TextStyle(color: Colors.orange[200], fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _showValidateAcompteDialog(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 40),
            ),
            child: const Text('Valider un paiement'),
          ),
        ],
      ),
    );
  }

  Widget _buildAcompteStatus() {
    return Row(
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 16),
        const SizedBox(width: 8),
        Text(
          'Acompte payé: ${widget.order.acompteAmount?.toStringAsFixed(0)} FCFA',
          style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget? _buildBottomActions(bool isTailor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2635),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, -5)),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showMessageDialog(),
                icon: const Icon(Icons.message),
                label: const Text('Envoyer un message'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(0, 50),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (isTailor)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _takePhoto(),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Photo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    foregroundColor: Colors.black,
                    minimumSize: const Size(0, 50),
                  ),
                ),
              ),
            if (widget.order.status == app_models.OrderStatus.pending && !isTailor) ...[
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showCancelDialog(),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Annuler'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.withValues(alpha: 0.1),
                    foregroundColor: Colors.red,
                    minimumSize: const Size(0, 50),
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.startsWith('data:image')) {
      try {
        final bytes = base64Decode(imageUrl.split(',')[1]);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (e) {
        return Container(color: Colors.grey[800]);
      }
    }
    return Image.network(imageUrl, fit: BoxFit.cover);
  }

  void _showMessageDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2635),
        title: const Text('Nouveau message', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Votre message...',
            hintStyle: TextStyle(color: Colors.white24),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isEmpty) return;
              
              final authService = Provider.of<AuthService>(context, listen: false);
              final orderService = Provider.of<OrderService>(context, listen: false);
              
              final log = OrderLog(
                id: const Uuid().v4(),
                orderId: widget.order.id,
                senderId: authService.currentUser?.id ?? '',
                message: controller.text,
                timestamp: DateTime.now(),
                type: LogType.comment,
              );

              if (!context.mounted) return;
              final success = await orderService.addLogEntry(log);
              if (mounted) {
                if (success) {
                  Navigator.pop(context);
                  _loadLogs(); // Refresh logs
                }
              }
            },
            child: const Text('Envoyer'),
          ),
        ],
      ),
    );
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (image == null) return;

    if (!mounted) return;
    setState(() => _isLoadingLogs = true);

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('order_photos/${widget.order.id}/${DateTime.now().millisecondsSinceEpoch}.jpg');

      final uploadTask = await storageRef.putFile(File(image.path));
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      if (!context.mounted) return;
      final authService = Provider.of<AuthService>(context, listen: false);
      final orderService = Provider.of<OrderService>(context, listen: false);

      final log = OrderLog(
        id: const Uuid().v4(),
        orderId: widget.order.id,
        senderId: authService.currentUser?.id ?? '',
        message: 'Nouvelle photo partagée par le couturier',
        photoUrl: downloadUrl,
        timestamp: DateTime.now(),
        type: LogType.photo,
      );

      await orderService.addLogEntry(log);
      await _loadLogs();
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo envoyée avec succès'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'envoi : $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingLogs = false);
    }
  }

  void _showValidateAcompteDialog() {
    final controller = TextEditingController(text: (widget.order.price * 0.5).toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2635),
        title: const Text('Valider l\'acompte', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Montant reçu (FCFA)',
            labelStyle: TextStyle(color: Colors.white70),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount == null) return;
              
              if (!context.mounted) return;
              final orderService = Provider.of<OrderService>(context, listen: false);
              final success = await orderService.validateAcompte(widget.order.id, amount);
              
              if (context.mounted) {
                Navigator.pop(context);
                if (success) _loadLogs();
              }
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2635),
        title: const Text('Annuler la commande ?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Êtes-vous sûr de vouloir annuler cette commande ?\nCette action est irréversible.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Retour')),
          ElevatedButton(
            onPressed: () async {
              if (!context.mounted) return;
              final orderService = Provider.of<OrderService>(context, listen: false);
              
              Navigator.pop(context); // Close dialog
              
              final success = await orderService.cancelOrder(widget.order.id);
              
              if (mounted) {
                if (success) {
                  _loadLogs();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Commande annulée')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Erreur lors de l\'annulation'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer l\'annulation', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final app_models.OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    switch (status) {
      case app_models.OrderStatus.pending: color = Colors.orange; text = 'En attente'; break;
      case app_models.OrderStatus.confirmed: color = Colors.blue; text = 'Confirmée'; break;
      case app_models.OrderStatus.inProgress: color = const Color(0xFFE91E63); text = 'Couture'; break;
      case app_models.OrderStatus.fitting: color = Colors.purple; text = 'Essayage'; break;
      case app_models.OrderStatus.completed: color = Colors.green; text = 'Livrées'; break;
      case app_models.OrderStatus.cancelled: color = Colors.red; text = 'Annulée'; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }
}
