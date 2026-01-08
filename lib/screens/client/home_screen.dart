// lib/screens/client/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../../services/product_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/premium_product_card.dart';
import '../../widgets/skeleton_loader.dart';
import '../../widgets/responsive_layout.dart';
import '../../models/product.dart';
import '../history/tracking_screen.dart';
import '../profile/profile_screen.dart';
import '../appointment/book_appointment_screen.dart';
import 'home_tab.dart';
import '../messages/messages_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductService>(context, listen: false).fetchProducts();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      ClientHomeTab(onTabChange: _onItemTapped),
      const _CatalogueTab(),
      const TrackingScreen(),
      const ProfileScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          extendBody: !isDesktop,
          appBar: isDesktop ? _buildDesktopAppBar() : _buildMobileAppBar(),
          body: ResponsiveLayout(
            child: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
          ),
          bottomNavigationBar: isDesktop ? null : _buildModernNavBar(),
          floatingActionButton: _currentIndex == 1 ? _buildFilterFAB() : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    return AppBar(
      toolbarHeight: 70,
      backgroundColor: const Color(0xFF1A1A1A),
      elevation: 0,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD4AF37), Color(0xFFFFD700)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.diamond, color: Colors.black, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'KOUTURE',
                style: GoogleFonts.playfairDisplay(
                  color: const Color(0xFFD4AF37),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
              Text(
                'Made in Cameroon',
                style: GoogleFonts.lato(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        GestureDetector(
          onTap: () {
            _showCitySelector();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, color: Color(0xFFD4AF37), size: 16),
                const SizedBox(width: 4),
                Text(
                  'Yaoundé',
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.white54, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('3 nouvelles notifications')),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MessagesScreen()),
                );
              },
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFFE91E63),
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: const Text(
                  '3',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  PreferredSizeWidget _buildDesktopAppBar() {
    return AppBar(
      toolbarHeight: 70,
      backgroundColor: const Color(0xFF000000),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.3),
      title: Row(
        children: [
          // Logo
          Row(
            children: [
              const Icon(Icons.close, color: Color(0xFFD4AF37), size: 22),
              const SizedBox(width: 8),
              Text(
                'KOUTURE',
                style: GoogleFonts.playfairDisplay(
                  color: const Color(0xFFD4AF37),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'Made in Cameroon',
                style: GoogleFonts.lato(
                  color: Colors.white70,
                  fontSize: 9,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(width: 40),
          
          // Location Selector
          GestureDetector(
            onTap: _showCitySelector,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Ville/Région (Yaoundé...)',
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.white, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          
          // Search Bar
          Expanded(
            child: Container(
              height: 38,
              constraints: const BoxConstraints(maxWidth: 600),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: TextField(
                style: GoogleFonts.lato(color: Colors.black, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Rechercher produits, savoirs, styles...',
                  hintStyle: GoogleFonts.lato(
                    color: Colors.grey.shade500,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(Icons.search, color: Colors.black54, size: 20),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune, color: Colors.black54, size: 20),
                    onPressed: () {},
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        // Navigation items
        TextButton.icon(
          onPressed: () => _onItemTapped(0),
          icon: const Icon(Icons.grid_view, color: Colors.white, size: 18),
          label: Text(
            'Mon Combine',
            style: GoogleFonts.lato(color: Colors.white, fontSize: 13),
          ),
        ),
        TextButton.icon(
          onPressed: () => _onItemTapped(3),
          icon: const Icon(Icons.person_outline, color: Colors.white, size: 18),
          label: Text(
            'Mon Compte',
            style: GoogleFonts.lato(color: Colors.white, fontSize: 13),
          ),
        ),
        const SizedBox(width: 8),
        
        // Icons
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 22),
          onPressed: () {},
          tooltip: 'Panier',
        ),
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 22),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MessagesScreen()),
            );
          },
          tooltip: 'Messages',
        ),
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
              onPressed: () {},
              tooltip: 'Notifications',
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                child: const Text(
                  '3',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () {},
          child: Text(
            'Rester',
            style: GoogleFonts.lato(
              color: const Color(0xFFD4AF37),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white, size: 22),
          onPressed: () {},
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildDesktopNavItem(int index, String label, IconData icon) {
    return TextButton.icon(
      onPressed: () => _onItemTapped(index),
      icon: Icon(icon, color: Colors.white, size: 18),
      label: Text(
        label,
        style: GoogleFonts.lato(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildModernNavBar() {
    return Container(
      height: 75,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1A1A1A).withOpacity(0.95),
            const Color(0xFF2A2A2A).withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFFD4AF37).withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, 'Accueil', 0),
              _buildNavItem(Icons.grid_view_rounded, 'Catalogue', 1),
              _buildNavItem(Icons.local_shipping_outlined, 'Suivi', 2),
              _buildNavItem(Icons.person_rounded, 'Profil', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD4AF37).withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFFD4AF37) : Colors.white60,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.lato(
                color: isSelected ? const Color(0xFFD4AF37) : Colors.white60,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterFAB() {
    return FloatingActionButton.extended(
      onPressed: _showFilterBottomSheet,
      backgroundColor: const Color(0xFFD4AF37),
      icon: const Icon(Icons.filter_list, color: Colors.black),
      label: Text(
        'Filtres',
        style: GoogleFonts.lato(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showCitySelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sélectionner votre ville',
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ...[
              'Yaoundé',
              'Douala',
              'Bafoussam',
              'Garoua',
              'Bamenda',
              'Maroua'
            ].map((city) => ListTile(
              leading: const Icon(Icons.location_city, color: Color(0xFFD4AF37)),
              title: Text(city, style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Ville sélectionnée : $city')),
                );
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtres',
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            _buildFilterOption('Prix croissant', Icons.arrow_upward),
            _buildFilterOption('Prix décroissant', Icons.arrow_downward),
            _buildFilterOption('Nouveautés', Icons.new_releases),
            _buildFilterOption('Populaires', Icons.star),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Appliquer', style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterOption(String label, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFD4AF37)),
      title: Text(label, style: const TextStyle(color: Colors.white)),
      onTap: () {},
    );
  }
}

// Catalogue Tab
class _CatalogueTab extends StatefulWidget {
  const _CatalogueTab();

  @override
  State<_CatalogueTab> createState() => _CatalogueTabState();
}

class _CatalogueTabState extends State<_CatalogueTab> {
  String _searchQuery = '';
  String _selectedFilter = 'Tout';
  String _sortBy = 'Pertinence';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;

        return Container(
          color: const Color(0xFF0A0A0A),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isDesktop) _buildDesktopSidebar(),
              Expanded(child: _buildMainContent(isDesktop)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDesktopSidebar() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(right: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Catégories',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: const Color(0xFFD4AF37),
            ),
          ),
          const SizedBox(height: 24),
          _buildSidebarCategory('Tout', Icons.grid_view),
          _buildSidebarCategory('Vêtements Traditionnels', Icons.checkroom),
          _buildSidebarCategory('Mode & Textiles', Icons.style),
          _buildSidebarCategory('Accessoires', Icons.watch),
          _buildSidebarCategory('Livraison Rapide', Icons.local_shipping),
          _buildSidebarCategory('Acheter Étoffe', Icons.texture),
          _buildSidebarCategory('Enfants', Icons.child_care),
          _buildSidebarCategory('Connexion Artistes', Icons.palette),
          const SizedBox(height: 32),
          Text(
            'Trier par',
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          _buildSortOption('Pertinence'),
          _buildSortOption('Prix croissant'),
          _buildSortOption('Prix décroissant'),
          _buildSortOption('Nouveautés'),
        ],
      ),
    );
  }

  Widget _buildSidebarCategory(String label, IconData icon) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedFilter = label),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFD4AF37).withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? const Color(0xFFD4AF37) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? const Color(0xFFD4AF37) : Colors.white60, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.lato(
                    color: isSelected ? const Color(0xFFD4AF37) : Colors.white70,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(String label) {
    final isSelected = _sortBy == label;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RadioListTile<String>(
        value: label,
        groupValue: _sortBy,
        onChanged: (value) => setState(() => _sortBy = value!),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFFD4AF37) : Colors.white70,
            fontSize: 14,
          ),
        ),
        activeColor: const Color(0xFFD4AF37),
        dense: true,
      ),
    );
  }

  Widget _buildMainContent(bool isDesktop) {
    return Column(
      children: [
        Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Rechercher produits, savoirs, styles...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.tune, color: Color(0xFFD4AF37)),
                    onPressed: () {},
                  ),
                  filled: true,
                  fillColor: const Color(0xFF2A2A2A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
              if (!isDesktop) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 45,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildFilterChip('Tout'),
                      _buildFilterChip('Traditionnels'),
                      _buildFilterChip('Mode'),
                      _buildFilterChip('Accessoires'),
                      _buildFilterChip('Livraison Rapide'),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: Consumer<ProductService>(
            builder: (context, productService, _) {
              if (productService.isLoading) {
                return _buildLoadingGrid(isDesktop);
              }

              var products = productService.products;
              if (_searchQuery.isNotEmpty) {
                products = products.where((p) =>
                  p.name.toLowerCase().contains(_searchQuery) ||
                  p.description.toLowerCase().contains(_searchQuery)
                ).toList();
              }

              if (products.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: () => productService.fetchProducts(),
                color: const Color(0xFFD4AF37),
                backgroundColor: const Color(0xFF1A1A1A),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 4 : 2,
                    childAspectRatio: isDesktop ? 0.75 : 0.65,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) => PremiumProductCard(
                    product: products[index],
                    onBookAppointment: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookAppointmentScreen(
                            product: products[index],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => setState(() => _selectedFilter = label),
        backgroundColor: const Color(0xFF2A2A2A),
        selectedColor: const Color(0xFFD4AF37),
        labelStyle: GoogleFonts.lato(
          color: isSelected ? Colors.black : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildLoadingGrid(bool isDesktop) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 4 : 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 8,
      itemBuilder: (context, index) => const ProductCardSkeleton(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Aucun produit trouvé',
            style: GoogleFonts.lato(color: Colors.white60, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Essayez une autre recherche',
            style: GoogleFonts.lato(color: Colors.white.withOpacity(0.4), fontSize: 14),
          ),
        ],
      ),
    );
  }
}