import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/product_service.dart';
import '../../widgets/premium_product_card.dart';
import '../../widgets/empty_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Mes Favoris',
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Consumer<ProductService>(
        builder: (context, productService, _) {
          // For now, show first 3 products as favorites (mock)
          final favorites = productService.products.take(3).toList();

          if (favorites.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'Aucun favori',
              message: 'Explorez notre catalogue et ajoutez vos produits préférés à vos favoris',
              actionLabel: 'Explorer le catalogue',
              onAction: () => Navigator.pop(context),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 300 + (index * 100)),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: PremiumProductCard(
                product: favorites[index],
                onBookAppointment: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Réserver un rendez-vous')),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

