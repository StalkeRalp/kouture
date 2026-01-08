import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/app_utils.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../screens/client/product_detail_screen.dart';
import 'quick_view_modal.dart';

class PremiumProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onBookAppointment;

  const PremiumProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onBookAppointment,
  });

  @override
  State<PremiumProductCard> createState() => _PremiumProductCardState();
}

class _PremiumProductCardState extends State<PremiumProductCard> {
  bool _isHovered = false;

  Widget _buildImage(String imageUrl) {
    // ... (same image logic, abbreviated for brevity if unchanged, but I must include it if I'm replacing the whole block or be careful with ranges.
    // Since I'm replacing the whole class, I must include all methods)
    
       Widget imageWidget;
    
    // Check if it's a Base64 image
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',')[1];
        final bytes = base64Decode(base64String);
        imageWidget = Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _errorWidget('Erreur image'),
        );
      } catch (e) {
        imageWidget = _errorWidget('Erreur Base64');
      }
    } else {
      imageWidget = CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => _errorWidget('Erreur réseau'),
      );
    }

    return Hero(
      tag: AppUtils.productHeroTag(widget.product.id),
      child: imageWidget,
    );
  }

  Widget _errorWidget(String message) {
    return Container(
      color: Colors.grey[800],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.broken_image, color: Colors.grey, size: 32),
          const SizedBox(height: 4),
          Text(message, style: const TextStyle(fontSize: 10, color: Colors.white)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap ?? () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailScreen(product: widget.product),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()..scale(_isHovered ? 1.02 : 1.0, _isHovered ? 1.02 : 1.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _isHovered 
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.3) 
                    : Colors.black.withValues(alpha: 0.2),
                blurRadius: _isHovered ? 15 : 10,
                offset: _isHovered ? const Offset(0, 8) : const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Background Image
                widget.product.imageUrls.isNotEmpty
                    ? _buildImage(widget.product.imageUrls.first)
                    : Hero(
                        tag: AppUtils.productHeroTag(widget.product.id),
                        child: Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.checkroom, size: 40, color: Colors.grey),
                        ),
                      ),

                // 2. Gradient Overlay (for readability)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.8),
                      ],
                      stops: const [0.5, 1.0],
                    ),
                  ),
                ),
                
                // Hover Overlay (Darken slightly on hover)
                if (_isHovered)
                  Container(color: Colors.black.withValues(alpha: 0.1)),

                // 3. Badges (Top)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                            )
                          ],
                        ),
                        child: Text(
                          widget.product.type == ProductType.custom ? 'SUR MESURE' : 'PRÊT-À-PORTER',
                          style: GoogleFonts.lato(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (!widget.product.isAvailable) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'ÉPUISÉ',
                            style: GoogleFonts.lato(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Favorite Button (Top Right)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Consumer<AuthService>(
                    builder: (context, authService, _) {
                      final user = authService.currentUser;
                      final isFavorite = user?.favorites?.contains(widget.product.id) ?? false;
                      
                      return GestureDetector(
                        onTap: () async {
                          if (user == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Veuillez vous connecter pour ajouter aux favoris')),
                            );
                            return;
                          }
                          
                          // Toggle favorite and get updated list
                          final newFavorites = await Provider.of<ProductService>(context, listen: false)
                              .toggleFavorite(user.id, widget.product.id);
                          
                          // Update user locally for immediate UI refresh
                          if (newFavorites != null) {
                            final updatedUser = user.copyWith(favorites: newFavorites);
                            authService.updateCurrentUser(updatedUser);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isFavorite 
                                ? Colors.red.withValues(alpha: 0.1) 
                                : Colors.black.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                            border: isFavorite ? Border.all(color: Colors.red, width: 1) : null,
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                            size: 20,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Quick View Button (Center - Visible on Hover)
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _isHovered ? 1.0 : 0.0,
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => QuickViewModal(product: widget.product),
                        );
                      },
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('Aperçu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.7),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                ),

                // 4. Content (Bottom)
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                AppUtils.formatPrice(widget.product.price),
                                style: GoogleFonts.lato(
                                  color: const Color(0xFFFFD700), // Gold
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          if (widget.onBookAppointment != null && widget.product.type == ProductType.custom)
                            const SizedBox(width: 4),
                          if (widget.onBookAppointment != null && widget.product.type == ProductType.custom)
                            InkWell(
                              onTap: widget.onBookAppointment,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
