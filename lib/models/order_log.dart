
enum LogType {
  statusChange, // Changement de statut automatique
  comment,      // Commentaire du couturier ou client
  photo,        // Envoi d'une photo d'avancement
  fabricOption, // Proposition de tissus
}

class OrderLog {
  final String id;
  final String orderId;
  final String senderId;
  final String message;
  final String? photoUrl;
  final DateTime timestamp;
  final LogType type;
  final List<String>? options; // Utilisé pour proposer des tissus

  OrderLog({
    required this.id,
    required this.orderId,
    required this.senderId,
    required this.message,
    this.photoUrl,
    required this.timestamp,
    required this.type,
    this.options,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'senderId': senderId,
      'message': message,
      'photoUrl': photoUrl,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'options': options,
    };
  }

  factory OrderLog.fromJson(Map<String, dynamic> json) {
    return OrderLog(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      senderId: json['senderId'] as String,
      message: json['message'] as String,
      photoUrl: json['photoUrl'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: LogType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LogType.comment,
      ),
      options: (json['options'] as List<dynamic>?)?.cast<String>(),
    );
  }

  OrderLog copyWith({
    String? id,
    String? orderId,
    String? senderId,
    String? message,
    String? photoUrl,
    DateTime? timestamp,
    LogType? type,
    List<String>? options,
  }) {
    return OrderLog(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      senderId: senderId ?? this.senderId,
      message: message ?? this.message,
      photoUrl: photoUrl ?? this.photoUrl,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      options: options ?? this.options,
    );
  }
}
