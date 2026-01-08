import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/product_service.dart';
import '../../services/appointment_service.dart';
import '../../services/order_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/appointment_card.dart';
import '../profile/profile_screen.dart';
import 'create_project_screen.dart';
import 'orders_screen.dart';
import 'modern_dashboard_tab.dart';
import 'dart:ui';

class TailorDashboardScreen extends StatefulWidget {
  const TailorDashboardScreen({super.key});

  @override
  State<TailorDashboardScreen> createState() => _TailorDashboardScreenState();
}

class _TailorDashboardScreenState extends State<TailorDashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      final userId = authService.currentUser?.id;
      if (userId != null) {
        Provider.of<ProductService>(context, listen: false)
            .fetchTailorProducts(userId);
        Provider.of<AppointmentService>(context, listen: false)
            .fetchAppointments(userId, isTailor: true);
        Provider.of<OrderService>(context, listen: false)
            .startListeningToTailorOrders(userId);
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  List<Widget> get _screens => [
    ModernDashboardTab(onTabChange: _onItemTapped),
    const _MyProjectsTab(),
    const TailorOrdersScreen(),
    const _AppointmentsTab(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allow body to flow under blurred nav bar
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildModernNavBar(),
      floatingActionButton: _currentIndex == 1
          ? Container(
              margin: const EdgeInsets.only(bottom: 80), // Push up above nav bar
              child: FloatingActionButton.extended(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreateProjectScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Publier'),
              ),
            )
          : null,
    );
  }

  Widget _buildModernNavBar() {
    return Container(
      height: 80,
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2A2635).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.dashboard_rounded, Icons.dashboard_outlined, 0),
                _buildNavItem(Icons.inventory_2_rounded, Icons.inventory_2_outlined, 1),
                _buildNavItem(Icons.shopping_bag_rounded, Icons.shopping_bag_outlined, 2),
                _buildNavItem(Icons.calendar_month_rounded, Icons.calendar_month_outlined, 3),
                _buildNavItem(Icons.person_rounded, Icons.person_outline_rounded, 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData selectedIcon, IconData unselectedIcon, int index) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFD4AF37).withValues(alpha: 0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: isSelected ? const Color(0xFFD4AF37) : Colors.grey[400],
              size: 24,
            ),
          ),
          if (isSelected)
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Color(0xFFD4AF37),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}


class _MyProjectsTab extends StatelessWidget {
  const _MyProjectsTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes créations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateProjectScreen(),
                ),
              );
            },
            tooltip: 'Publier une création',
          ),
        ],
      ),
      body: Consumer2<AuthService, ProductService>(
        builder: (context, authService, productService, _) {
          final tailorId = authService.currentUser?.id ?? '';
          final myProducts = productService.getProductsByTailor(tailorId);

          if (myProducts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune création publiée',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateProjectScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Publier ma première création'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: myProducts.length,
            itemBuilder: (context, index) {
              final product = myProducts[index];
              return ProductCard(
                product: product,
              );
            },
          );
        },
      ),
    );
  }
}

class _AppointmentsTab extends StatelessWidget {
  const _AppointmentsTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes rendez-vous'),
      ),
      body: Consumer2<AuthService, AppointmentService>(
        builder: (context, authService, appointmentService, _) {
          final tailorId = authService.currentUser?.id ?? '';
          final appointments = appointmentService.getTailorAppointments(tailorId);
          final upcomingAppointments = appointmentService.getUpcomingAppointments(
            tailorId,
            isTailor: true,
          );
          final pastAppointments = appointmentService.getPastAppointments(
            tailorId,
            isTailor: true,
          );

          if (appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Aucun rendez-vous',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'À venir'),
                    Tab(text: 'Passés'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: upcomingAppointments.length,
                        itemBuilder: (context, index) {
                          return AppointmentCard(
                            appointment: upcomingAppointments[index],
                            onCancel: () async {
                              final success = await appointmentService
                                  .cancelAppointment(
                                upcomingAppointments[index].id,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      success
                                          ? 'Rendez-vous annulé'
                                          : 'Erreur lors de l\'annulation',
                                    ),
                                    backgroundColor:
                                        success ? Colors.green : Colors.red,
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                      ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: pastAppointments.length,
                        itemBuilder: (context, index) {
                          return AppointmentCard(
                            appointment: pastAppointments[index],
                          );
                        },
                      ),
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
}
