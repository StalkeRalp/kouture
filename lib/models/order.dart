import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus {
  pending,      // En attente
  confirmed,    // Validée
  inProgress,   // En confection
  fitting,      // Essayage
  completed,    // Livrée
  cancelled,    // Annulée
}

class Order {
  final String id;
  final String clientId;
  final String tailorId;
  final String productId;
  final String productName;
  final String? productImageUrl;
  final double price;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? measurements; // Client measurements
  final String? notes;
  final double? acompteAmount;
  final bool isAcomptePaid;
  final String? selectedFabricUrl;
  final List<String>? availableFabrics;
  final DateTime? estimatedFittingDate;
  final String? transactionId;
  final String? paymentStatus; // 'pending', 'success', 'failed', 'canceled'

  Order({
    required this.id,
    required this.clientId,
    required this.tailorId,
    required this.productId,
    required this.productName,
    this.productImageUrl,
    required this.price,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.measurements,
    this.notes,
    this.acompteAmount,
    this.isAcomptePaid = false,
    this.selectedFabricUrl,
    this.availableFabrics,
    this.estimatedFittingDate,
    this.transactionId,
    this.paymentStatus,
  });

  // Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'tailorId': tailorId,
      'productId': productId,
      'productName': productName,
      'productImageUrl': productImageUrl,
      'price': price,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'measurements': measurements,
      'notes': notes,
      'transactionId': transactionId,
      'paymentStatus': paymentStatus,
    };
  }

  // Create from Firestore JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      } else if (value is String) {
        return DateTime.parse(value);
      }
      return DateTime.now(); // Fallback
    }

    return Order(
      id: json['id'] as String,
      clientId: json['clientId'] as String,
      tailorId: json['tailorId'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productImageUrl: json['productImageUrl'] as String?,
      price: (json['price'] as num).toDouble(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: parseDate(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? parseDate(json['updatedAt']) : null,
      measurements: json['measurements'] as Map<String, dynamic>?,
      notes: json['notes'] as String?,
      acompteAmount: (json['acompteAmount'] as num?)?.toDouble(),
      isAcomptePaid: json['isAcomptePaid'] as bool? ?? false,
      selectedFabricUrl: json['selectedFabricUrl'] as String?,
      availableFabrics: (json['availableFabrics'] as List<dynamic>?)?.cast<String>(),
      estimatedFittingDate: json['estimatedFittingDate'] != null
          ? parseDate(json['estimatedFittingDate'])
          : null,
      transactionId: json['transactionId'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
    );
  }

  // Copy with method for updates
  Order copyWith({
    String? id,
    String? clientId,
    String? tailorId,
    String? productId,
    String? productName,
    String? productImageUrl,
    double? price,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? measurements,
    String? notes,
    double? acompteAmount,
    bool? isAcomptePaid,
    String? selectedFabricUrl,
    List<String>? availableFabrics,
    DateTime? estimatedFittingDate,
    String? transactionId,
    String? paymentStatus,
  }) {
    return Order(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      tailorId: tailorId ?? this.tailorId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      price: price ?? this.price,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      measurements: measurements ?? this.measurements,
      notes: notes ?? this.notes,
      acompteAmount: acompteAmount ?? this.acompteAmount,
      isAcomptePaid: isAcomptePaid ?? this.isAcomptePaid,
      selectedFabricUrl: selectedFabricUrl ?? this.selectedFabricUrl,
      availableFabrics: availableFabrics ?? this.availableFabrics,
      estimatedFittingDate: estimatedFittingDate ?? this.estimatedFittingDate,
      transactionId: transactionId ?? this.transactionId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }

  // Helper to get status label in French
  String get statusLabel {
    switch (status) {
      case OrderStatus.pending:
        return 'En attente';
      case OrderStatus.confirmed:
        return 'Validée';
      case OrderStatus.inProgress:
        return 'En confection';
      case OrderStatus.fitting:
        return 'Essayage';
      case OrderStatus.completed:
        return 'Livrée';
      case OrderStatus.cancelled:
        return 'Annulée';
    }
  }
}
