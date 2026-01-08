import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';
import '../../models/order.dart' as app_models;
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../history/order_detail_screen.dart';

class TailorOrdersScreen extends StatefulWidget {
  const TailorOrdersScreen({super.key});

  @override
  State<TailorOrdersScreen> createState() => _TailorOrdersScreenState();
}

class _TailorOrdersScreenState extends State<TailorOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      final userId = authService.currentUser?.id;
      if (userId != null) {
        Provider.of<OrderService>(context, listen: false)
            .startListeningToTailorOrders(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      appBar: AppBar(
        title: Text(
          'COMMANDES',
          style: GoogleFonts.lato(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: Consumer<OrderService>(
        builder: (context, orderService, _) {
          if (orderService.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
            );
          }

          final orders = orderService.orders;

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_bag_outlined,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune commande',
                    style: GoogleFonts.lato(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Group orders by status
          final pendingOrders = orders.where((o) => o.status == app_models.OrderStatus.pending).toList();
          final activeOrders = orders.where((o) => 
            o.status == app_models.OrderStatus.confirmed || 
            o.status == app_models.OrderStatus.inProgress || 
            o.status == app_models.OrderStatus.fitting
          ).toList();
          final completedOrders = orders.where((o) => o.status == app_models.OrderStatus.completed).toList();

          return DefaultTabController(
            length: 3,
            child: Column(
              children: [
                TabBar(
                  labelColor: const Color(0xFFD4AF37),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFFD4AF37),
                  tabs: [
                    Tab(text: 'Nouvelles (${pendingOrders.length})'),
                    Tab(text: 'En cours (${activeOrders.length})'),
                    Tab(text: 'Terminées (${completedOrders.length})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildOrderList(pendingOrders, true),
                      _buildOrderList(activeOrders, false),
                      _buildOrderList(completedOrders, false),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderList(List<app_models.Order> orders, bool isPending) {
    if (orders.isEmpty) {
      return Center(
        child: Text(
          'Aucune commande',
          style: GoogleFonts.lato(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _TailorOrderCard(
          order: orders[index],
          isPending: isPending,
        );
      },
    );
  }
}

class _TailorOrderCard extends StatelessWidget {
  final app_models.Order order;
  final bool isPending;

  const _TailorOrderCard({
    required this.order,
    required this.isPending,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(order: order),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2635),
          borderRadius: BorderRadius.circular(16),
        ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Product Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey[800],
                    child: order.productImageUrl != null
                        ? _buildImage(order.productImageUrl!)
                        : const Icon(Icons.checkroom, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 12),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.productName,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.price.toStringAsFixed(0)} FCFA',
                        style: GoogleFonts.lato(
                          color: const Color(0xFFD4AF37),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Commande #${order.id.substring(0, 8)}',
                        style: GoogleFonts.lato(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.statusLabel,
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Measurements (if available)
          if (order.measurements != null) ...[
            const Divider(color: Colors.grey),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mesures du client',
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildMeasurementsGrid(order.measurements!),
                ],
              ),
            ),
          ],

          // Actions
          if (isPending) ...[
            const Divider(color: Colors.grey),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _updateOrderStatus(context, order.id, app_models.OrderStatus.cancelled),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Refuser'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateOrderStatus(context, order.id, app_models.OrderStatus.confirmed),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Accepter'),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (order.status != app_models.OrderStatus.completed && order.status != app_models.OrderStatus.cancelled) ...[
            const Divider(color: Colors.grey),
            Padding(
              padding: const EdgeInsets.all(16),
              child: _buildStatusButtons(context, order),
            ),
          ],
        ],
      ),
    ),
  );
}

  Widget _buildMeasurementsGrid(Map<String, dynamic> measurements) {
    final items = <Widget>[];
    
    measurements.forEach((key, value) {
      if (value != null && value is num) {
        items.add(
          Chip(
            label: Text('$key: ${value.toStringAsFixed(0)} cm'),
            backgroundColor: const Color(0xFF1A1625),
            labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        );
      }
    });

    return Wrap(spacing: 8, runSpacing: 8, children: items);
  }

  Widget _buildStatusButtons(BuildContext context, app_models.Order order) {
    final nextStatus = _getNextStatus(order.status);
    if (nextStatus == null) return const SizedBox.shrink();

    return ElevatedButton(
      onPressed: () => _updateOrderStatus(context, order.id, nextStatus),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE91E63),
        minimumSize: const Size(double.infinity, 48),
      ),
      child: Text(_getNextStatusLabel(order.status)),
    );
  }

  app_models.OrderStatus? _getNextStatus(app_models.OrderStatus current) {
    switch (current) {
      case app_models.OrderStatus.confirmed:
        return app_models.OrderStatus.inProgress;
      case app_models.OrderStatus.inProgress:
        return app_models.OrderStatus.fitting;
      case app_models.OrderStatus.fitting:
        return app_models.OrderStatus.completed;
      default:
        return null;
    }
  }

  String _getNextStatusLabel(app_models.OrderStatus current) {
    switch (current) {
      case app_models.OrderStatus.confirmed:
        return 'Commencer la confection';
      case app_models.OrderStatus.inProgress:
        return 'Prêt pour essayage';
      case app_models.OrderStatus.fitting:
        return 'Marquer comme livrée';
      default:
        return '';
    }
  }

  Future<void> _updateOrderStatus(BuildContext context, String orderId, app_models.OrderStatus newStatus) async {
    final orderService = Provider.of<OrderService>(context, listen: false);
    final success = await orderService.updateOrderStatus(orderId, newStatus);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Statut mis à jour' : 'Erreur'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (e) {
        return const Icon(Icons.broken_image, color: Colors.grey);
      }
    } else {
      return Image.network(imageUrl, fit: BoxFit.cover);
    }
  }

  Color _getStatusColor(app_models.OrderStatus status) {
    switch (status) {
      case app_models.OrderStatus.pending:
        return Colors.orange;
      case app_models.OrderStatus.confirmed:
        return Colors.blue;
      case app_models.OrderStatus.inProgress:
        return const Color(0xFFE91E63);
      case app_models.OrderStatus.fitting:
        return Colors.purple;
      case app_models.OrderStatus.completed:
        return Colors.green;
      case app_models.OrderStatus.cancelled:
        return Colors.red;
    }
  }
}
