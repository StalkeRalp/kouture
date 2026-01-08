import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async'; // Added for StreamSubscription
import '../models/order.dart' as app_models;
import '../models/order_log.dart';
import 'package:uuid/uuid.dart';
import 'notification_service.dart';
import 'local_storage_service.dart';

class OrderService with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  LocalStorageService? _localStorage;
  List<app_models.Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<QuerySnapshot>? _ordersSubscription;

  // Getters
  List<app_models.Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Initialize local storage
  Future<void> initialize() async {
    _localStorage = await LocalStorageService.init();
    
    // Load cached orders for offline access
    final cachedOrders = _localStorage?.getCachedOrders() ?? [];
    if (cachedOrders.isNotEmpty) {
      _orders = cachedOrders;
      debugPrint('✅ Loaded ${cachedOrders.length} orders from cache');
      notifyListeners();
    }
  }

  // Start listening to client orders (Real-time)
  void startListeningToClientOrders(String clientId) {
    _stopListening(); // Cancel previous subscription if any
    
    _isLoading = true;
    notifyListeners();

    _ordersSubscription = _firestore
        .collection('orders')
        .where('clientId', isEqualTo: clientId)
        .snapshots() // Stream
        .listen((snapshot) {
      // 1. Handle Notifications for Status Changes
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          final newOrder = app_models.Order.fromJson(change.doc.data() as Map<String, dynamic>);
          // We can't easily access the "old" document here without keeping state,
          // but if it's modified, it's likely impactful.
          // We trigger notification if status is not cancelled (unless we want to notify cancel too)
          NotificationService().showOrderStatusNotification(newOrder);
        }
      }

      // 2. Update local list
      _orders = snapshot.docs
          .map((doc) => app_models.Order.fromJson(doc.data()))
          .where((order) => order.status != app_models.OrderStatus.cancelled) 
          .toList();
      
      _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      // Cache orders locally for offline access
      _localStorage?.saveOrders(_orders);
      
      _isLoading = false;
      _error = null;
      notifyListeners();
      notifyListeners();
    }, onError: (e) {
      _error = 'Erreur de chargement (Stream): $e';
      _isLoading = false;
      debugPrint('Stream client orders error: $e');
      notifyListeners();
    });

    // Safety fallback: if stream doesn't emit within 5 seconds (e.g. offline/empty/permission)
    // and we are still loading, force stop loading.
    Future.delayed(const Duration(seconds: 5), () {
      if (_isLoading && _orders.isEmpty) {
        // Only force off if we haven't received data yet.
        // It's possible the stream is just slow, but better to show "Empty" than infinite spinner.
        debugPrint('Force stopping loader due to timeout');
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  // Start listening to tailor orders (Real-time)
  void startListeningToTailorOrders(String tailorId) {
    _stopListening();
    
    _isLoading = true;
    notifyListeners();

    _ordersSubscription = _firestore
        .collection('orders')
        .snapshots()
        .listen((snapshot) {
      // Filter functionality is same, but we can also add notifications for Tailors if needed
      // (e.g., "New Order Received")
      
      // For Tailor: Check for ADDED documents (New Orders)
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
           final newOrder = app_models.Order.fromJson(change.doc.data() as Map<String, dynamic>);
           if (newOrder.tailorId == tailorId) {
             // Optional: Notify tailor of new order. 
             // NotificationService().showNewOrderNotification(newOrder);
           }
        }
      }

      _orders = snapshot.docs
          .map((doc) => app_models.Order.fromJson(doc.data()))
          .where((order) => order.tailorId == tailorId)
          .toList();

      _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      _isLoading = false;
      _error = null;
      notifyListeners();
    }, onError: (e) {
       _error = 'Erreur de chargement (Stream): $e';
       _isLoading = false;
       debugPrint('Stream tailor orders error: $e');
       notifyListeners();
    });
  }

  // Check for duplicate pending orders (Smart Ordering)
  Future<bool> hasPendingOrder(String clientId, String productId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('clientId', isEqualTo: clientId)
          .where('productId', isEqualTo: productId)
          .where('status', isEqualTo: 'pending')
          .get();
      
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Check pending order error: $e');
      return false;
    }
  }

  void _stopListening() {
    _ordersSubscription?.cancel();
    _ordersSubscription = null;
  }

  // Create a new order
  Future<bool> createOrder(app_models.Order order) async {
    try {
      await _firestore
          .collection('orders')
          .doc(order.id)
          .set(order.toJson());
      
      _orders.insert(0, order);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Create order error: $e');
      return false;
    }
  }

  // Update order status
  Future<bool> updateOrderStatus(String orderId, app_models.OrderStatus newStatus) async {
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({
        'status': newStatus.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        final oldOrder = _orders[index];
        _orders[index] = _orders[index].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
        notifyListeners();

        // Add log entry
        final log = OrderLog(
          id: const Uuid().v4(),
          orderId: orderId,
          senderId: 'system',
          message: 'Statut changé : ${oldOrder.statusLabel} -> ${newStatus.name}', // Better to use labels but status is enum
          timestamp: DateTime.now(),
          type: LogType.statusChange,
        );
        
        // Use a descriptive message
        String statusLabel(app_models.OrderStatus s) {
          switch (s) {
            case app_models.OrderStatus.pending: return 'En attente';
            case app_models.OrderStatus.confirmed: return 'Confirmée';
            case app_models.OrderStatus.inProgress: return 'En couture';
            case app_models.OrderStatus.fitting: return 'Essayage';
            case app_models.OrderStatus.completed: return 'Livrées';
            case app_models.OrderStatus.cancelled: return 'Annulée';
          }
        }

        final logFinal = log.copyWith(
          message: 'Le statut est passé de "${statusLabel(oldOrder.status)}" à "${statusLabel(newStatus)}".',
        );

        await addLogEntry(logFinal);
      }
      return true;
    } catch (e) {
      debugPrint('Update order status error: $e');
      return false;
    }
  }

  // Cancel order
  Future<bool> cancelOrder(String orderId) async {
    return await updateOrderStatus(orderId, app_models.OrderStatus.cancelled);
  }

  // Get order by ID
  app_models.Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // Get orders by status
  List<app_models.Order> getOrdersByStatus(app_models.OrderStatus status) {
    return _orders.where((o) => o.status == status).toList();
  }

  // --- Order Log & Timeline ---

  // Add a log entry to an order
  Future<bool> addLogEntry(OrderLog log) async {
    try {
      await _firestore
          .collection('orders')
          .doc(log.orderId)
          .collection('logs')
          .doc(log.id)
          .set(log.toJson());
      return true;
    } catch (e) {
      debugPrint('Add order log error: $e');
      return false;
    }
  }

  // Fetch log entries for an order
  Future<List<OrderLog>> fetchOrderLogs(String orderId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .doc(orderId)
          .collection('logs')
          .orderBy('timestamp', descending: false)
          .get();
      
      return snapshot.docs
          .map((doc) => OrderLog.fromJson(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Fetch order logs error: $e');
      return [];
    }
  }

  // --- Advanced Order Logic ---

  // Validate deposit (acompte) payment
  Future<bool> validateAcompte(String orderId, double amount) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'isAcomptePaid': true,
        'acompteAmount': amount,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(
          isAcomptePaid: true,
          acompteAmount: amount,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      // Add log entry
      final log = OrderLog(
        id: const Uuid().v4(),
        orderId: orderId,
        senderId: 'system',
        message: 'Acompte de ${amount.toStringAsFixed(0)} FCFA validé.',
        timestamp: DateTime.now(),
        type: LogType.statusChange,
      );
      await addLogEntry(log);

      return true;
    } catch (e) {
      debugPrint('Validate acompte error: $e');
      return false;
    }
  }

  // Suggest fabric options
  Future<bool> suggestFabrics(String orderId, List<String> fabricUrls) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'availableFabrics': fabricUrls,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(
          availableFabrics: fabricUrls,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      // Add log entry
      final log = OrderLog(
        id: const Uuid().v4(),
        orderId: orderId,
        senderId: 'system',
        message: 'Le couturier a proposé de nouveaux tissus.',
        timestamp: DateTime.now(),
        type: LogType.fabricOption,
        options: fabricUrls,
      );
      await addLogEntry(log);

      return true;
    } catch (e) {
      debugPrint('Suggest fabrics error: $e');
      return false;
    }
  }
}
