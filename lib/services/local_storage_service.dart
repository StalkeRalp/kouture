import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/order.dart';

/// Service pour gérer le stockage local (cache offline)
class LocalStorageService {
  static const String _userKey = 'cached_user';
  static const String _favoritesKey = 'cached_favorites';
  static const String _ordersKey = 'cached_orders';
  static const String _lastSyncKey = 'last_sync_timestamp';
  
  final SharedPreferences _prefs;
  
  LocalStorageService(this._prefs);
  
  // Factory pour initialiser le service
  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }
  
  // ==================== USER CACHE ====================
  
  /// Sauvegarder le profil utilisateur en cache
  Future<bool> saveUser(User user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      await _prefs.setString(_userKey, userJson);
      await _updateLastSync();
      debugPrint('✅ User cached locally: ${user.id}');
      return true;
    } catch (e) {
      debugPrint('❌ Error saving user to cache: $e');
      return false;
    }
  }
  
  /// Récupérer le profil utilisateur depuis le cache
  User? getCachedUser() {
    try {
      final userJson = _prefs.getString(_userKey);
      if (userJson == null) return null;
      
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      final user = User.fromJson(userMap);
      debugPrint('✅ User loaded from cache: ${user.id}');
      return user;
    } catch (e) {
      debugPrint('❌ Error loading user from cache: $e');
      return null;
    }
  }
  
  /// Supprimer le profil utilisateur du cache
  Future<bool> removeUser() async {
    try {
      await _prefs.remove(_userKey);
      debugPrint('✅ User removed from cache');
      return true;
    } catch (e) {
      debugPrint('❌ Error removing user from cache: $e');
      return false;
    }
  }
  
  // ==================== FAVORITES CACHE ====================
  
  /// Sauvegarder la liste des favoris
  Future<bool> saveFavorites(List<String> favorites) async {
    try {
      await _prefs.setStringList(_favoritesKey, favorites);
      debugPrint('✅ Favorites cached: ${favorites.length} items');
      return true;
    } catch (e) {
      debugPrint('❌ Error saving favorites to cache: $e');
      return false;
    }
  }
  
  /// Récupérer la liste des favoris depuis le cache
  List<String> getCachedFavorites() {
    try {
      final favorites = _prefs.getStringList(_favoritesKey) ?? [];
      debugPrint('✅ Favorites loaded from cache: ${favorites.length} items');
      return favorites;
    } catch (e) {
      debugPrint('❌ Error loading favorites from cache: $e');
      return [];
    }
  }
  
  // ==================== ORDERS CACHE ====================
  
  /// Sauvegarder la liste des commandes
  Future<bool> saveOrders(List<Order> orders) async {
    try {
      final ordersJson = orders.map((order) => jsonEncode(order.toJson())).toList();
      await _prefs.setStringList(_ordersKey, ordersJson);
      debugPrint('✅ Orders cached: ${orders.length} items');
      return true;
    } catch (e) {
      debugPrint('❌ Error saving orders to cache: $e');
      return false;
    }
  }
  
  /// Récupérer la liste des commandes depuis le cache
  List<Order> getCachedOrders() {
    try {
      final ordersJson = _prefs.getStringList(_ordersKey) ?? [];
      final orders = ordersJson.map((json) {
        final orderMap = jsonDecode(json) as Map<String, dynamic>;
        return Order.fromJson(orderMap);
      }).toList();
      debugPrint('✅ Orders loaded from cache: ${orders.length} items');
      return orders;
    } catch (e) {
      debugPrint('❌ Error loading orders from cache: $e');
      return [];
    }
  }
  
  // ==================== SYNC MANAGEMENT ====================
  
  /// Mettre à jour le timestamp de dernière synchronisation
  Future<void> _updateLastSync() async {
    await _prefs.setInt(_lastSyncKey, DateTime.now().millisecondsSinceEpoch);
  }
  
  /// Récupérer le timestamp de dernière synchronisation
  DateTime? getLastSyncTime() {
    final timestamp = _prefs.getInt(_lastSyncKey);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
  
  /// Vérifier si le cache est obsolète (> 24h)
  bool isCacheStale() {
    final lastSync = getLastSyncTime();
    if (lastSync == null) return true;
    
    final now = DateTime.now();
    final difference = now.difference(lastSync);
    return difference.inHours > 24;
  }
  
  // ==================== CLEAR CACHE ====================
  
  /// Supprimer tout le cache
  Future<bool> clearAllCache() async {
    try {
      await _prefs.remove(_userKey);
      await _prefs.remove(_favoritesKey);
      await _prefs.remove(_ordersKey);
      await _prefs.remove(_lastSyncKey);
      debugPrint('✅ All cache cleared');
      return true;
    } catch (e) {
      debugPrint('❌ Error clearing cache: $e');
      return false;
    }
  }
  
  /// Obtenir la taille approximative du cache (en KB)
  int getCacheSizeKB() {
    int totalSize = 0;
    
    final userJson = _prefs.getString(_userKey);
    if (userJson != null) totalSize += userJson.length;
    
    final favorites = _prefs.getStringList(_favoritesKey);
    if (favorites != null) {
      totalSize += favorites.fold(0, (sum, item) => sum + item.length);
    }
    
    final orders = _prefs.getStringList(_ordersKey);
    if (orders != null) {
      totalSize += orders.fold(0, (sum, item) => sum + item.length);
    }
    
    return (totalSize / 1024).ceil();
  }
}
