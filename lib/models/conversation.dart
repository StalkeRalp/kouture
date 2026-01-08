// lib/models/conversation.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'message.dart';

class Conversation {
  final String id;
  final List<String> participantIds;
  final Map<String, ParticipantInfo> participants;
  final Message? lastMessage;
  final DateTime lastMessageTime;
  final Map<String, int> unreadCount;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  Conversation({
    required this.id,
    required this.participantIds,
    required this.participants,
    this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
    required this.createdAt,
    this.metadata,
  });

  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    final participantsData = data['participants'] as Map<String, dynamic>? ?? {};
    final participants = participantsData.map(
      (key, value) => MapEntry(
        key,
        ParticipantInfo.fromMap(value as Map<String, dynamic>),
      ),
    );

    return Conversation(
      id: doc.id,
      participantIds: List<String>.from(data['participantIds'] ?? []),
      participants: participants,
      lastMessage: data['lastMessage'] != null
          ? Message.fromMap(data['lastMessage'] as Map<String, dynamic>)
          : null,
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unreadCount: Map<String, int>.from(data['unreadCount'] ?? {}),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'participantIds': participantIds,
      'participants': participants.map((key, value) => MapEntry(key, value.toMap())),
      'lastMessage': lastMessage?.toFirestore(),
      'lastMessageTime': Timestamp.fromDate(lastMessageTime),
      'unreadCount': unreadCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'metadata': metadata,
    };
  }

  int getUnreadCount(String userId) {
    return unreadCount[userId] ?? 0;
  }

  // Get the ID of the other participant in a 1-on-1 chat
  String getOtherUserId(String currentUserId) {
    return participantIds.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  // Get the name of a user by ID from participants map
  String getUserName(String userId) {
    return participants[userId]?.name ?? 'Utilisateur inconnue';
  }

  ParticipantInfo? getOtherParticipant(String currentUserId) {
    final otherId = getOtherUserId(currentUserId);
    return otherId.isNotEmpty ? participants[otherId] : null;
  }
}

class ParticipantInfo {
  final String id;
  final String name;
  final String? photoUrl;
  final bool isOnline;
  final DateTime? lastSeen;
  final String role; // 'client' or 'tailor'

  ParticipantInfo({
    required this.id,
    required this.name,
    this.photoUrl,
    this.isOnline = false,
    this.lastSeen,
    required this.role,
  });

  factory ParticipantInfo.fromMap(Map<String, dynamic> map) {
    return ParticipantInfo(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Unknown',
      photoUrl: map['photoUrl'],
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] != null
          ? (map['lastSeen'] as Timestamp).toDate()
          : null,
      role: map['role'] ?? 'client',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'photoUrl': photoUrl,
      'isOnline': isOnline,
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'role': role,
    };
  }
}
