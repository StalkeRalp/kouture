import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../services/order_service.dart';
import '../../models/order.dart';
import '../../widgets/premium_product_card.dart';
import '../client/product_detail_screen.dart';
import 'measurement_book_screen.dart';
import '../../utils/app_utils.dart';
import '../messages/messages_screen.dart';

class ModernDashboardTab extends StatelessWidget {
  final Function(int)? onTabChange;
  const ModernDashboardTab({super.key, this.onTabChange});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1625),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final userId = authService.currentUser?.id;
            if (userId != null && context.mounted) {
              final os = Provider.of<OrderService>(context, listen: false);
              final ps = Provider.of<ProductService>(context, listen: false);
              os.startListeningToTailorOrders(userId);
              await ps.fetchProducts();
            }
          },
          color: const Color(0xFFD4AF37),
          backgroundColor: const Color(0xFF2A2635),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour,',
                            style: GoogleFonts.lato(
                              fontSize: 16,
                              color: Colors.grey[400],
                            ),
                          ),
                          Text(
                            user?.name ?? 'Couturier',
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MessagesScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFFD4AF37), size: 30),
                            tooltip: 'Messages',
                          ),
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MeasurementBookScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.menu_book, color: Color(0xFFD4AF37), size: 30),
                            tooltip: 'Cahier de mesures',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Statistics Cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Consumer2<OrderService, ProductService>(
                    builder: (context, orderService, productService, _) {
                      final orders = orderService.orders;
                      final products = productService.products;
                      
                      final pendingOrders = orders.where((o) => o.status == OrderStatus.pending).length;
                      final activeOrders = orders.where((o) => 
                        o.status == OrderStatus.confirmed || 
                        o.status == OrderStatus.inProgress || 
                        o.status == OrderStatus.fitting
                      ).length;
                      final completedOrders = orders.where((o) => o.status == OrderStatus.completed).length;
                      final totalRevenue = orders
                          .where((o) => o.status == OrderStatus.completed)
                          .fold(0.0, (sum, order) => sum + order.price);

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  title: 'Nouvelles',
                                  value: pendingOrders.toString(),
                                  subtitle: 'commandes',
                                  color: Colors.orange,
                                  icon: Icons.fiber_new,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  title: 'En cours',
                                  value: activeOrders.toString(),
                                  subtitle: 'commandes',
                                  color: const Color(0xFFE91E63),
                                  icon: Icons.pending_actions,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  title: 'Terminées',
                                  value: completedOrders.toString(),
                                  subtitle: 'commandes',
                                  color: Colors.green,
                                  icon: Icons.check_circle,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  title: 'Créations',
                                  value: products.length.toString(),
                                  subtitle: 'produits',
                                  color: const Color(0xFFD4AF37),
                                  icon: Icons.inventory_2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _RevenueCard(revenue: totalRevenue),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // Recent Orders Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Commandes récentes',
                        style: GoogleFonts.lato(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          onTabChange?.call(2); // Index 2 is Orders in TailorDashboard
                        },
                        child: Text(
                          'Voir tout',
                          style: GoogleFonts.lato(
                            color: const Color(0xFFD4AF37),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Recent Orders List (Restored)
              Consumer<OrderService>(
                builder: (context, orderService, _) {
                  final recentOrders = orderService.orders.take(3).toList();

                  if (recentOrders.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'Aucune commande récente',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final order = recentOrders[index];
                          return _RecentOrderCard(order: order);
                        },
                        childCount: recentOrders.length,
                      ),
                    ),
                  );
                },
              ),

              // Mes Créations Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Mes Créations',
                        style: GoogleFonts.lato(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          onTabChange?.call(1); // Index 1 is usually Catalogue/Products
                        },
                        child: Text(
                          'Voir tout',
                          style: GoogleFonts.lato(
                            color: const Color(0xFFD4AF37),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Products Grid (Same as client home)
              Consumer<ProductService>(
                builder: (context, productService, _) {
                  final products = productService.getProductsByTailor(user?.id ?? "").take(4).toList();

                  if (products.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text(
                            'Aucune création disponible',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    );
                  }

                  final screenWidth = MediaQuery.of(context).size.width;

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: AppUtils.getGridCrossAxisCount(screenWidth),
                        childAspectRatio: AppUtils.getGridChildAspectRatio(screenWidth),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return PremiumProductCard(
                            product: products[index],
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProductDetailScreen(product: products[index]),
                                ),
                              );
                            },
                          );
                        },
                        childCount: products.length,
                      ),
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.2),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.lato(
                  fontSize: 12,
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            subtitle,
            style: GoogleFonts.lato(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  final double revenue;

  const _RevenueCard({required this.revenue});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD4AF37), Color(0xFFE91E63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.trending_up, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(
                'Revenus totaux',
                style: GoogleFonts.lato(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${revenue.toStringAsFixed(0)} FCFA',
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            'Commandes terminées',
            style: GoogleFonts.lato(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  final Order order;

  const _RecentOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2635),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: _getStatusColor(order.status),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.productName,
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  order.statusLabel,
                  style: GoogleFonts.lato(
                    fontSize: 12,
                    color: _getStatusColor(order.status),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${order.price.toStringAsFixed(0)} F',
            style: GoogleFonts.lato(
              color: const Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.inProgress:
        return const Color(0xFFE91E63);
      case OrderStatus.fitting:
        return Colors.purple;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }
}
