import 'package:cloud_firestore/cloud_firestore.dart';

enum ProductType { custom, readyToWear }

class Product {
  final String id;
  final String tailorId;
  final String name;
  final String description;
  final String category;
  final double price;
  final List<String> imageUrls;
  final ProductType type;
  final DateTime createdAt;
  final List<String>? sizes;
  final List<String>? colors;
  final Map<String, dynamic>? measurements;
  final bool isAvailable;
  final bool requiresMeasurements; // true for custom, false for ready-to-wear

  Product({
    required this.id,
    required this.tailorId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrls,
    required this.type,
    required this.createdAt,
    this.sizes,
    this.colors,
    this.measurements,
    this.isAvailable = true,
    bool? requiresMeasurements,
  }) : requiresMeasurements = requiresMeasurements ?? (type == ProductType.custom);

  // Convert Product object to a Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tailorId': tailorId,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'imageUrls': imageUrls,
      'type': type.toString(),
      'createdAt': createdAt.toIso8601String(),
      'sizes': sizes,
      'colors': colors,
      'measurements': measurements,
      'isAvailable': isAvailable,
      'requiresMeasurements': requiresMeasurements,
    };
  }

  // Create Product object from Map
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      tailorId: json['tailorId'],
      name: json['name'],
      description: json['description'],
      category: json['category'] ?? 'Autre',
      price: (json['price'] as num).toDouble(),
      imageUrls: List<String>.from(json['imageUrls']),
      type: ProductType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => ProductType.readyToWear,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      sizes: json['sizes'] != null ? List<String>.from(json['sizes']) : null,
      colors: json['colors'] != null ? List<String>.from(json['colors']) : null,
      measurements: json['measurements'] != null
          ? Map<String, dynamic>.from(json['measurements'])
          : null,
      isAvailable: json['isAvailable'] ?? true,
      requiresMeasurements: json['requiresMeasurements'],
    );
  }

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      tailorId: data['tailorId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'Autre',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      type: ProductType.values.firstWhere(
        (e) => e.toString() == data['type'],
        orElse: () => ProductType.readyToWear,
      ),
      createdAt: data['createdAt'] is Timestamp 
          ? (data['createdAt'] as Timestamp).toDate() 
          : DateTime.parse(data['createdAt'] as String),
      sizes: data['sizes'] != null ? List<String>.from(data['sizes']) : null,
      colors: data['colors'] != null ? List<String>.from(data['colors']) : null,
      measurements: data['measurements'] != null
          ? Map<String, dynamic>.from(data['measurements'])
          : null,
      isAvailable: data['isAvailable'] ?? true,
      requiresMeasurements: data['requiresMeasurements'],
    );
  }

  // Copy with method to update product data
  Product copyWith({
    String? name,
    String? description,
    String? category,
    double? price,
    List<String>? imageUrls,
    bool? isAvailable,
    List<String>? sizes,
    List<String>? colors,
    Map<String, dynamic>? measurements,
  }) {
    return Product(
      id: id,
      tailorId: tailorId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      imageUrls: imageUrls ?? this.imageUrls,
      type: type,
      createdAt: createdAt,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      measurements: measurements ?? this.measurements,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
