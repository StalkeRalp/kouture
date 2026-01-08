enum UserRole { client, tailor }

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? profileImage;
  final String? bio;
  final String? phoneNumber;
  final Map<String, dynamic>? measurements;
  final List<String>? favorites;
  final bool isVerified;
  final Map<String, dynamic>? availability;
  final List<String>? favoriteTailors;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImage,
    this.bio,
    this.phoneNumber,
    this.measurements,
    this.favorites,
    this.isVerified = false,
    this.availability,
    this.favoriteTailors,
  });

  // Convert User object to a Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      'profileImage': profileImage,
      'bio': bio,
      'phoneNumber': phoneNumber,
      'measurements': measurements,
      'favorites': favorites,
      'isVerified': isVerified,
      'availability': availability,
      'favoriteTailors': favoriteTailors,
    };
  }

  // Create User object from Map
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.client,
      ),
      profileImage: json['profileImage'],
      bio: json['bio'],
      phoneNumber: json['phoneNumber'],
      measurements: json['measurements'] as Map<String, dynamic>?,
      favorites: json['favorites'] != null ? List<String>.from(json['favorites']) : [],
      isVerified: json['isVerified'] ?? false,
      availability: json['availability'] as Map<String, dynamic>?,
      favoriteTailors: json['favoriteTailors'] != null ? List<String>.from(json['favoriteTailors']) : [],
    );
  }

  // Copy with method to update user data
  User copyWith({
    String? name,
    String? email,
    String? profileImage,
    String? bio,
    String? phoneNumber,
    Map<String, dynamic>? measurements,
    List<String>? favorites,
    bool? isVerified,
    Map<String, dynamic>? availability,
    List<String>? favoriteTailors,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      measurements: measurements ?? this.measurements,
      favorites: favorites ?? this.favorites,
      isVerified: isVerified ?? this.isVerified,
      availability: availability ?? this.availability,
      favoriteTailors: favoriteTailors ?? this.favoriteTailors,
    );
  }

  // Alias for backward compatibility
  String? get profileImageUrl => profileImage;
}
