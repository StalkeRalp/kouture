import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';

class ProductService with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Convert image to Base64 and return the string
  Future<String?> uploadProductImage(XFile imageFile) async {
    try {
      debugPrint('📸 Starting image conversion...');
      
      // Read image as bytes
      final bytes = await imageFile.readAsBytes();
      debugPrint('📸 Image size: ${bytes.length} bytes (${(bytes.length / 1024).toStringAsFixed(2)} KB)');
      
      // Compress image if too large (max 1MB for Firestore)
      // Firestore has a 1MB limit per document, so we need to be careful
      if (bytes.length > 500000) { // 500KB limit for safety
        debugPrint('❌ Image too large: ${bytes.length} bytes. Please use a smaller image.');
        return null;
      }
      
      // Convert to Base64
      final base64String = base64Encode(bytes);
      final dataUrl = 'data:image/jpeg;base64,$base64String';
      
      debugPrint('✅ Image converted successfully. Base64 length: ${base64String.length}');
      debugPrint('✅ Data URL preview: ${dataUrl.substring(0, 50)}...');
      
      return dataUrl;
    } catch (e) {
      debugPrint('❌ Image conversion error: $e');
      return null;
    }
  }

  // Initialize: Fetch all products (or popular ones)
  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore.collection('products').get();
      _products = snapshot.docs
          .map((doc) => Product.fromJson(doc.data()))
          .toList();
    } catch (e) {
      _error = 'Failed to fetch products';
      debugPrint('Fetch products error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get products by tailor ID
  // Note: This needs to return a Future or update internal state for a real backend call.
  // For the current sync signature compatibility, we rely on local _products if pre-fetched,
  // OR we should change signature to Future<List<Product>>.
  // For this refactor, let's keep it simple: we return what we have, but add a method to fetch specifically.
  List<Product> getProductsByTailor(String tailorId) {
    return _products.where((product) => product.tailorId == tailorId).toList();
  }
  
  // Method to fetch tailor products explicitly
  Future<void> fetchTailorProducts(String tailorId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('tailorId', isEqualTo: tailorId)
          .get();
          
      // Merge or replace? For simplicity, we just add them to the local cache if not present,
      // or we could maintain a separate list. Here we'll just return them if we changed the signature,
      // but to update the UI we might update the main _products list or a specific "tailorProducts" list.
      // Let's just update the main list with any new data found.
      final fetchedProducts = snapshot.docs
          .map((doc) => Product.fromJson(doc.data()))
          .toList();
          
      // Update local cache
      for (var p in fetchedProducts) {
        final index = _products.indexWhere((existing) => existing.id == p.id);
        if (index != -1) {
          _products[index] = p;
        } else {
          _products.add(p);
        }
      }
    } catch (e) {
      debugPrint('Fetch tailor products error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get product by ID
  Product? getProductById(String id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Add a new product
  Future<bool> addProduct(Product product) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore
          .collection('products')
          .doc(product.id)
          .set(product.toJson());
      
      _products.add(product);
      return true;
    } catch (e) {
      _error = 'Failed to add product';
      debugPrint('Add product error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update an existing product
  Future<bool> updateProduct(Product updatedProduct) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore
          .collection('products')
          .doc(updatedProduct.id)
          .update(updatedProduct.toJson());

      final index = _products.indexWhere((p) => p.id == updatedProduct.id);
      if (index != -1) {
        _products[index] = updatedProduct;
      }
      return true;
    } catch (e) {
      _error = 'Failed to update product';
      debugPrint('Update product error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a product
  Future<bool> deleteProduct(String productId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firestore.collection('products').doc(productId).delete();
      _products.removeWhere((product) => product.id == productId);
      return true;
    } catch (e) {
      _error = 'Failed to delete product';
      debugPrint('Delete product error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle product availability
  Future<bool> toggleProductAvailability(String productId) async {
    try {
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        final product = _products[index];
        final updatedProduct = product.copyWith(
          isAvailable: !product.isAvailable,
        );
        
        await _firestore
            .collection('products')
            .doc(productId)
            .update({'isAvailable': updatedProduct.isAvailable});

        _products[index] = updatedProduct;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Toggle product availability error: $e');
      return false;
    }
  }

  // Get featured products (for home screen)
  List<Product> getFeaturedProducts() {
    return _products.take(6).toList();
  }

  // Get products by type (custom or ready-to-wear)
  List<Product> getProductsByType(ProductType type) {
    return _products.where((product) => product.type == type).toList();
  }

  // Search products by name or description
  List<Product> searchProducts(String query) {
    if (query.isEmpty) return [];
    
    final lowercaseQuery = query.toLowerCase();
    return _products.where((product) {
      return product.name.toLowerCase().contains(lowercaseQuery) ||
          product.description.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Toggle product favorite for a user
  Future<List<String>?> toggleFavorite(String userId, String productId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return null;

      List<String> favorites = List<String>.from(userDoc.data()?['favorites'] ?? []);
      
      if (favorites.contains(productId)) {
        favorites.remove(productId);
      } else {
        favorites.add(productId);
      }

      await _firestore.collection('users').doc(userId).update({
        'favorites': favorites,
      });

      debugPrint('✅ Favorites updated: ${favorites.length} items');
      return favorites; // Retourner la liste mise à jour
    } catch (e) {
      debugPrint('Toggle favorite error: $e');
      return null;
    }
  }
}
