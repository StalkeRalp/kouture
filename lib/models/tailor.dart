// lib/models/tailor.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class Tailor {
  final String id;
  final String name;
  final String? photoUrl;
  final String? bio;
  final List<String> specialties;
  final double rating;
  final int reviewCount;
  final String? location;
  final String? city;
  final double? latitude;
  final double? longitude;
  final List<String> portfolioImages;
  final Map<String, dynamic>? pricing;
  final Map<String, String>? workingHours;
  final bool isAvailable;
  final bool isVerified;
  final DateTime joinedDate;
  final int completedOrders;
  final String? phoneNumber;
  final String? email;
  final List<String> categories;

  Tailor({
    required this.id,
    required this.name,
    this.photoUrl,
    this.bio,
    this.specialties = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.location,
    this.city,
    this.latitude,
    this.longitude,
    this.portfolioImages = const [],
    this.pricing,
    this.workingHours,
    this.isAvailable = true,
    this.isVerified = false,
    required this.joinedDate,
    this.completedOrders = 0,
    this.phoneNumber,
    this.email,
    this.categories = const [],
  });

  factory Tailor.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Tailor(
      id: doc.id,
      name: data['name'] ?? 'Unknown Tailor',
      photoUrl: data['photoUrl'],
      bio: data['bio'],
      specialties: List<String>.from(data['specialties'] ?? []),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      location: data['location'],
      city: data['city'],
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      portfolioImages: List<String>.from(data['portfolioImages'] ?? []),
      pricing: data['pricing'] as Map<String, dynamic>?,
      workingHours: data['workingHours'] != null
          ? Map<String, String>.from(data['workingHours'])
          : null,
      isAvailable: data['isAvailable'] ?? true,
      isVerified: data['isVerified'] ?? false,
      joinedDate: (data['joinedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedOrders: data['completedOrders'] ?? 0,
      phoneNumber: data['phoneNumber'],
      email: data['email'],
      categories: List<String>.from(data['categories'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'photoUrl': photoUrl,
      'bio': bio,
      'specialties': specialties,
      'rating': rating,
      'reviewCount': reviewCount,
      'location': location,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'portfolioImages': portfolioImages,
      'pricing': pricing,
      'workingHours': workingHours,
      'isAvailable': isAvailable,
      'isVerified': isVerified,
      'joinedDate': Timestamp.fromDate(joinedDate),
      'completedOrders': completedOrders,
      'phoneNumber': phoneNumber,
      'email': email,
      'categories': categories,
    };
  }

  String get displayLocation {
    if (city != null && city!.isNotEmpty) return city!;
    if (location != null && location!.isNotEmpty) return location!;
    return 'Cameroun';
  }

  String get ratingDisplay {
    return rating.toStringAsFixed(1);
  }

  bool hasPortfolio() {
    return portfolioImages.isNotEmpty;
  }
}
