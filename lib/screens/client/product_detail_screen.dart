// lib/screens/products/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../models/product.dart';
import '../../models/order.dart' as app_models;
import '../payment/checkout_screen.dart';
import '../../utils/app_utils.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../../services/product_service.dart';
import '../../widgets/responsive_layout.dart';
import 'measurements_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> with SingleTickerProviderStateMixin {
  int _currentImageIndex = 0;
  final CarouselSliderController _carouselController = CarouselSliderController();
  late TabController _tabController;
  String? _selectedSize;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;
    final isOwner = user?.id == widget.product.tailorId;
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: ResponsiveLayout(
        child: isDesktop ? _buildDesktopLayout(user, isOwner) : _buildMobileLayout(user, isOwner),
      ),
      bottomNavigationBar: isOwner ? null : _buildBottomActionBar(user),
    );
  }

  Widget _buildDesktopLayout(user, bool isOwner) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(user, isOwner, true),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: _buildImageGallery(true)),
                const SizedBox(width: 40),
                Expanded(flex: 5, child: _buildProductInfo(user, isOwner, true)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildRelatedProducts()),
      ],
    );
  }

  Widget _buildMobileLayout(user, bool isOwner) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(user, isOwner, false),
        SliverToBoxAdapter(
          child: Column(
            children: [
              _buildImageGallery(false),
              _buildProductInfo(user, isOwner, false),
              _buildRelatedProducts(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar(user, bool isOwner, bool isDesktop) {
    return SliverAppBar(
      expandedHeight: isDesktop ? 0 : 400,
      pinned: true,
      backgroundColor: const Color(0xFF1A1A1A),
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        if (user != null && !isOwner) ...[
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.share, color: Colors.white),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Partage en cours...')),
              );
            },
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                user.favorites?.contains(widget.product.id) == true
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: user.favorites?.contains(widget.product.id) == true
                    ? Colors.red
                    : Colors.white,
              ),
            ),
            onPressed: () async {
              await Provider.of<ProductService>(context, listen: false)
                  .toggleFavorite(user.id, widget.product.id);
              await Provider.of<AuthService>(context, listen: false).fetchUserById(user.id);
            },
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                user.favoriteTailors?.contains(widget.product.tailorId) == true
                    ? Icons.person
                    : Icons.person_add_outlined,
                color: user.favoriteTailors?.contains(widget.product.tailorId) == true
                    ? const Color(0xFFD4AF37)
                    : Colors.white,
              ),
            ),
            onPressed: () async {
              await Provider.of<AuthService>(context, listen: false).toggleFavoriteTailor(widget.product.tailorId);
            },
          ),
        ],
      ],
      flexibleSpace: isDesktop ? null : FlexibleSpaceBar(
        background: Stack(
          children: [
            widget.product.imageUrls.isNotEmpty
                ? Hero(
                    tag: AppUtils.productHeroTag(widget.product.id),
                    child: _buildImage(widget.product.imageUrls.first),
                  )
                : Container(color: const Color(0xFF2A2A2A)),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery(bool isDesktop) {
    if (widget.product.imageUrls.isEmpty) {
      return Container(
        height: isDesktop ? 600 : 400,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: isDesktop ? BorderRadius.circular(20) : null,
        ),
        child: const Center(
          child: Icon(Icons.image, size: 100, color: Colors.white24),
        ),
      );
    }

    return Column(
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(isDesktop ? 20 : 0),
              child: CarouselSlider(
                carouselController: _carouselController,
                options: CarouselOptions(
                  height: isDesktop ? 600 : 400,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: widget.product.imageUrls.length > 1,
                  onPageChanged: (index, reason) {
                    setState(() => _currentImageIndex = index);
                  },
                ),
                items: widget.product.imageUrls.map((url) => _buildImage(url)).toList(),
              ),
            ),
            if (isDesktop && widget.product.imageUrls.length > 1) ...[
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    ),
                    onPressed: () => _carouselController.previousPage(),
                  ),
                ),
              ),
              Positioned(
                right: 20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                    ),
                    onPressed: () => _carouselController.nextPage(),
                  ),
                ),
              ),
            ],
            Positioned(
              bottom: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentImageIndex + 1}/${widget.product.imageUrls.length}',
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (widget.product.imageUrls.length > 1) ...[
          const SizedBox(height: 20),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 16),
              itemCount: widget.product.imageUrls.length,
              itemBuilder: (context, index) {
                final isSelected = _currentImageIndex == index;
                return GestureDetector(
                  onTap: () => _carouselController.animateToPage(index),
                  child: Container(
                    width: 80,
                    height: 80,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected ? const Color(0xFFD4AF37) : Colors.transparent,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _buildImage(widget.product.imageUrls[index]),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductInfo(user, bool isOwner, bool isDesktop) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 0 : 24),
      decoration: BoxDecoration(
        color: isDesktop ? Colors.transparent : const Color(0xFF1A1A1A),
        borderRadius: isDesktop ? null : const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.product.type == ProductType.custom
                        ? [const Color(0xFFE91E63), const Color(0xFFF06292)]
                        : [const Color(0xFFD4AF37), const Color(0xFFFFD700)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.product.type == ProductType.custom ? 'SUR MESURE' : 'PRÊT-À-PORTER',
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (!widget.product.isAvailable)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Text(
                    'ÉPUISÉ',
                    style: GoogleFonts.lato(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.star, color: Color(0xFFD4AF37), size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '4.8',
                    style: GoogleFonts.lato(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ' (127)',
                    style: GoogleFonts.lato(color: Colors.white60, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isOwner) _buildInventoryManagement(),
          Text(
            widget.product.name,
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFD4AF37),
                child: const Icon(Icons.person, color: Colors.black, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Par Couturier Premium',
                    style: GoogleFonts.lato(color: Colors.white70, fontSize: 13),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.verified, color: Color(0xFFD4AF37), size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Certifié Kouture',
                        style: GoogleFonts.lato(
                          color: const Color(0xFFD4AF37),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                AppUtils.formatPrice(widget.product.price),
                style: GoogleFonts.lato(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFD4AF37),
                ),
              ),
              const SizedBox(width: 12),
              if (widget.product.type == ProductType.custom)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE91E63).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Prix de base',
                    style: GoogleFonts.lato(
                      color: const Color(0xFFE91E63),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A),
              borderRadius: BorderRadius.circular(15),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: const Color(0xFFD4AF37),
                borderRadius: BorderRadius.circular(15),
              ),
              labelColor: Colors.black,
              unselectedLabelColor: Colors.white60,
              labelStyle: GoogleFonts.lato(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Description'),
                Tab(text: 'Détails'),
                Tab(text: 'Avis'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDescriptionTab(),
                _buildDetailsTab(),
                _buildReviewsTab(),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (widget.product.sizes != null && widget.product.sizes!.isNotEmpty)
            _buildSizeSelector(),
          if (widget.product.type == ProductType.readyToWear)
            _buildQuantitySelector(),
          const SizedBox(height: 120),
        ],
      ),
    );
  }

  Widget _buildInventoryManagement() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.inventory_2, color: Color(0xFFD4AF37), size: 24),
              const SizedBox(width: 12),
              Text(
                'Gestion des Stocks',
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: Text('Disponible à la vente', style: GoogleFonts.lato(color: Colors.white)),
            subtitle: Text(
              widget.product.isAvailable ? 'Produit visible' : 'Produit masqué',
              style: GoogleFonts.lato(color: Colors.white60, fontSize: 12),
            ),
            value: widget.product.isAvailable,
            activeColor: const Color(0xFFD4AF37),
            onChanged: (value) async {
              await Provider.of<ProductService>(context, listen: false)
                  .toggleProductAvailability(widget.product.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Disponibilité mise à jour')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionTab() {
    return SingleChildScrollView(
      child: Text(
        widget.product.description,
        style: GoogleFonts.lato(fontSize: 15, color: Colors.white70, height: 1.6),
      ),
    );
  }

  Widget _buildDetailsTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('Catégorie', 'Mode Camerounaise'),
          _buildDetailRow('Matériau', 'Tissu Wax Premium'),
          _buildDetailRow('Délai', '7-14 jours'),
          _buildDetailRow('Livraison', 'Yaoundé, Douala, +'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.lato(color: Colors.white60, fontSize: 14)),
          Text(
            value,
            style: GoogleFonts.lato(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsTab() {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFFD4AF37),
                    child: Text(
                      'A',
                      style: GoogleFonts.lato(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Client ${index + 1}',
                          style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (i) => const Icon(Icons.star, color: Color(0xFFD4AF37), size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Excellent travail ! La qualité est au rendez-vous.',
                style: GoogleFonts.lato(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSizeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sélectionner la taille',
          style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: widget.product.sizes!.map((size) {
            final isSelected = _selectedSize == size;
            return ChoiceChip(
              label: Text(size),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedSize = selected ? size : null);
              },
              backgroundColor: const Color(0xFF2A2A2A),
              selectedColor: const Color(0xFFD4AF37),
              labelStyle: GoogleFonts.lato(
                color: isSelected ? Colors.black : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildQuantitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quantité',
          style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
              icon: const Icon(Icons.remove_circle_outline),
              color: const Color(0xFFD4AF37),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_quantity',
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _quantity++),
              icon: const Icon(Icons.add_circle_outline),
              color: const Color(0xFFD4AF37),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildRelatedProducts() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Produits Similaires',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, index) {
                return Container(
                  width: 180,
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 150,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        child: const Center(
                          child: Icon(Icons.image, color: Colors.white24, size: 50),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Produit ${index + 1}',
                              style: GoogleFonts.lato(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(index + 1) * 15000} FCFA',
                              style: GoogleFonts.lato(
                                color: const Color(0xFFD4AF37),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (widget.product.type == ProductType.readyToWear)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Panier'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD4AF37),
                    side: const BorderSide(color: Color(0xFFD4AF37), width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            if (widget.product.type == ProductType.readyToWear) const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: widget.product.requiresMeasurements
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MeasurementsScreen(product: widget.product),
                          ),
                        );
                      }
                    : () async {
                        await _createDirectOrder(context, user!.id);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.product.type == ProductType.custom
                      ? const Color(0xFFE91E63)
                      : const Color(0xFFD4AF37),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 8,
                ),
                child: Text(
                  widget.product.requiresMeasurements ? 'COMMANDER SUR MESURE' : 'ACHETER MAINTENANT',
                  style: GoogleFonts.lato(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(String imageUrl) {
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (e) {
        return Container(
          color: const Color(0xFF2A2A2A),
          child: const Center(
            child: Icon(Icons.image, size: 80, color: Colors.white24),
          ),
        );
      }
    } else {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: const Color(0xFF2A2A2A),
            child: const Center(
              child: Icon(Icons.image, size: 80, color: Colors.white24),
            ),
          );
        },
      );
    }
  }

  Future<void> _createDirectOrder(BuildContext context, String clientId) async {
    final orderService = Provider.of<OrderService>(context, listen: false);

    final hasPending = await orderService.hasPendingOrder(clientId, widget.product.id);

    if (hasPending && context.mounted) {
      final shouldProceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Commande en cours',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Vous avez déjà une commande en attente pour cet article.\n\nVoulez-vous vraiment en créer une nouvelle ?',
            style: GoogleFonts.lato(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Voir ma commande', style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
              child: const Text('Commander à nouveau', style: TextStyle(color: Colors.black)),
            ),
          ],
        ),
      );

      if (shouldProceed != true) return;
    }

    final order = app_models.Order(
      id: const Uuid().v4(),
      clientId: clientId,
      tailorId: widget.product.tailorId,
      productId: widget.product.id,
      productName: widget.product.name,
      productImageUrl: widget.product.imageUrls.isNotEmpty ? widget.product.imageUrls.first : null,
      price: widget.product.price * _quantity,
      status: app_models.OrderStatus.pending,
      createdAt: DateTime.now(),
    );

    if (!context.mounted) return;
    final success = await orderService.createOrder(order);

    if (context.mounted) {
      if (success) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CheckoutScreen(order: order),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la création de la commande'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}