enum AppointmentStatus { pending, confirmed, completed, cancelled }

class Appointment {
  final String id;
  final String clientId;
  final String tailorId;
  final String productId;
  final DateTime dateTime;
  final String notes;
  final AppointmentStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? measurements;
  final List<String>? referenceImages;

  Appointment({
    required this.id,
    required this.clientId,
    required this.tailorId,
    required this.productId,
    required this.dateTime,
    this.notes = '',
    this.status = AppointmentStatus.pending,
    required this.createdAt,
    this.updatedAt,
    this.measurements,
    this.referenceImages,
  });

  // Convert Appointment object to a Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'tailorId': tailorId,
      'productId': productId,
      'dateTime': dateTime.toIso8601String(),
      'notes': notes,
      'status': status.toString(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'measurements': measurements,
      'referenceImages': referenceImages,
    };
  }

  // Create Appointment object from Map
  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      clientId: json['clientId'],
      tailorId: json['tailorId'],
      productId: json['productId'],
      dateTime: DateTime.parse(json['dateTime']),
      notes: json['notes'] ?? '',
      status: AppointmentStatus.values.firstWhere(
        (e) => e.toString() == json['status'],
        orElse: () => AppointmentStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      measurements: json['measurements'] != null
          ? Map<String, dynamic>.from(json['measurements'])
          : null,
      referenceImages: json['referenceImages'] != null
          ? List<String>.from(json['referenceImages'])
          : null,
    );
  }

  // Copy with method to update appointment data
  Appointment copyWith({
    DateTime? dateTime,
    String? notes,
    AppointmentStatus? status,
    Map<String, dynamic>? measurements,
    List<String>? referenceImages,
  }) {
    return Appointment(
      id: id,
      clientId: clientId,
      tailorId: tailorId,
      productId: productId,
      dateTime: dateTime ?? this.dateTime,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      measurements: measurements ?? this.measurements,
      referenceImages: referenceImages ?? this.referenceImages,
    );
  }

  // Helper methods for status
  bool get isPending => status == AppointmentStatus.pending;
  bool get isConfirmed => status == AppointmentStatus.confirmed;
  bool get isCompleted => status == AppointmentStatus.completed;
  bool get isCancelled => status == AppointmentStatus.cancelled;
}
