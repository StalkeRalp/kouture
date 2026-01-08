// lib/services/search_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tailor.dart';
import '../models/product.dart';

class SearchService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<String> _recentSearches = [];
  List<Tailor> _searchedTailors = [];
  List<Product> _searchedProducts = [];
  bool _isSearching = false;

  List<String> get recentSearches => _recentSearches;
  List<Tailor> get searchedTailors => _searchedTailors;
  List<Product> get searchedProducts => _searchedProducts;
  bool get isSearching => _isSearching;

  SearchService() {
    _loadRecentSearches();
  }

  // Load recent searches from local storage
  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _recentSearches = prefs.getStringList('recent_searches') ?? [];
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading recent searches: $e');
    }
  }

  // Save search query
  Future<void> saveSearch(String query) async {
    if (query.trim().isEmpty) return;
    
    try {
      // Remove if already exists
      _recentSearches.remove(query);
      
      // Add to beginning
      _recentSearches.insert(0, query);
      
      // Keep only last 10 searches
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.sublist(0, 10);
      }

      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('recent_searches', _recentSearches);
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving search: $e');
    }
  }

  // Clear recent searches
  Future<void> clearRecentSearches() async {
    try {
      _recentSearches.clear();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('recent_searches');
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing recent searches: $e');
    }
  }

  // Search tailors
  Future<void> searchTailors({
    String? query,
    String? category,
    String? city,
    double? minRating,
    bool? isAvailable,
  }) async {
    _isSearching = true;
    notifyListeners();

    try {
      Query tailorsQuery = _firestore.collection('users').where('role', isEqualTo: 'tailor');

      // Apply filters
      if (category != null && category.isNotEmpty) {
        tailorsQuery = tailorsQuery.where('categories', arrayContains: category);
      }

      if (city != null && city.isNotEmpty) {
        tailorsQuery = tailorsQuery.where('city', isEqualTo: city);
      }

      if (isAvailable != null) {
        tailorsQuery = tailorsQuery.where('isAvailable', isEqualTo: isAvailable);
      }

      final snapshot = await tailorsQuery.get();
      _searchedTailors = snapshot.docs
          .map((doc) => Tailor.fromFirestore(doc))
          .where((tailor) {
            // Filter by rating
            if (minRating != null && tailor.rating < minRating) {
              return false;
            }

            // Filter by search query
            if (query != null && query.isNotEmpty) {
              final lowerQuery = query.toLowerCase();
              return tailor.name.toLowerCase().contains(lowerQuery) ||
                  tailor.specialties.any((s) => s.toLowerCase().contains(lowerQuery)) ||
                  (tailor.bio?.toLowerCase().contains(lowerQuery) ?? false);
            }

            return true;
          })
          .toList();

      // Sort by rating
      _searchedTailors.sort((a, b) => b.rating.compareTo(a.rating));
    } catch (e) {
      debugPrint('Error searching tailors: $e');
      _searchedTailors = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // Search products
  Future<void> searchProducts({
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
  }) async {
    _isSearching = true;
    notifyListeners();

    try {
      Query productsQuery = _firestore.collection('products');

      if (category != null && category.isNotEmpty) {
        productsQuery = productsQuery.where('category', isEqualTo: category);
      }

      final snapshot = await productsQuery.get();
      _searchedProducts = snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .where((product) {
            // Filter by price range
            if (minPrice != null && product.price < minPrice) {
              return false;
            }
            if (maxPrice != null && product.price > maxPrice) {
              return false;
            }

            // Filter by search query
            if (query != null && query.isNotEmpty) {
              final lowerQuery = query.toLowerCase();
              return product.name.toLowerCase().contains(lowerQuery) ||
                  product.description.toLowerCase().contains(lowerQuery) ||
                  product.category.toLowerCase().contains(lowerQuery);
            }

            return true;
          })
          .toList();
    } catch (e) {
      debugPrint('Error searching products: $e');
      _searchedProducts = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // Get featured tailors
  Future<List<Tailor>> getFeaturedTailors({int limit = 5}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'tailor')
          .where('isVerified', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => Tailor.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error getting featured tailors: $e');
      return [];
    }
  }

  // Get tailors by category
  Future<List<Tailor>> getTailorsByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'tailor')
          .where('categories', arrayContains: category)
          .orderBy('rating', descending: true)
          .get();

      return snapshot.docs.map((doc) => Tailor.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error getting tailors by category: $e');
      return [];
    }
  }

  // Clear search results
  void clearResults() {
    _searchedTailors = [];
    _searchedProducts = [];
    notifyListeners();
  }
}
