// lib/services/chat_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../models/conversation.dart';

class ChatService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Conversation> _conversations = [];
  int _totalUnreadCount = 0;
  
  List<Conversation> get conversations => _conversations;
  int get totalUnreadCount => _totalUnreadCount;

  // Get or create conversation between two users
  Future<String> getOrCreateConversation(
    String currentUserId,
    String otherUserId,
    ParticipantInfo currentUserInfo,
    ParticipantInfo otherUserInfo,
  ) async {
    try {
      // Check if conversation already exists
      final existingConversation = await _firestore
          .collection('conversations')
          .where('participantIds', arrayContains: currentUserId)
          .get();

      for (var doc in existingConversation.docs) {
        final participantIds = List<String>.from(doc.data()['participantIds']);
        if (participantIds.contains(otherUserId)) {
          return doc.id;
        }
      }

      // Create new conversation
      final conversationData = {
        'participantIds': [currentUserId, otherUserId],
        'participants': {
          currentUserId: currentUserInfo.toMap(),
          otherUserId: otherUserInfo.toMap(),
        },
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount': {currentUserId: 0, otherUserId: 0},
        'createdAt': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('conversations').add(conversationData);
      return docRef.id;
    } catch (e) {
      debugPrint('Error creating conversation: $e');
      rethrow;
    }
  }

  // Send message
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
    required String receiverId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    try {
      final message = Message(
        id: '',
        conversationId: conversationId,
        senderId: senderId,
        senderName: senderName,
        senderPhotoUrl: senderPhotoUrl,
        receiverId: receiverId,
        content: content,
        type: type,
        timestamp: DateTime.now(),
        isRead: false,
      );

      // Add message to messages collection
      await _firestore.collection('messages').add(message.toFirestore());

      // Update conversation
      await _firestore.collection('conversations').doc(conversationId).update({
        'lastMessage': message.toFirestore(),
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unreadCount.$receiverId': FieldValue.increment(1),
      });
    } catch (e) {
      debugPrint('Error sending message: $e');
      rethrow;
    }
  }

  // Stream messages for a conversation
  Stream<List<Message>> streamMessages(String conversationId) {
    return _firestore
        .collection('messages')
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList();
    });
  }

  // Stream conversations for a user
  Stream<List<Conversation>> streamConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) {
      _conversations = snapshot.docs.map((doc) => Conversation.fromFirestore(doc)).toList();
      _calculateUnreadCount(userId);
      notifyListeners();
      return _conversations;
    });
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String conversationId, String userId) async {
    try {
      // Update conversation unread count
      await _firestore.collection('conversations').doc(conversationId).update({
        'unreadCount.$userId': 0,
      });

      // Update individual messages
      final messages = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .where('receiverId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in messages.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error marking messages as read: $e');
    }
  }

  // Update user online status
  Future<void> updateOnlineStatus(String userId, bool isOnline) async {
    try {
      final conversations = await _firestore
          .collection('conversations')
          .where('participantIds', arrayContains: userId)
          .get();

      final batch = _firestore.batch();
      for (var doc in conversations.docs) {
        batch.update(doc.reference, {
          'participants.$userId.isOnline': isOnline,
          'participants.$userId.lastSeen': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error updating online status: $e');
    }
  }

  // Delete conversation
  Future<void> deleteConversation(String conversationId) async {
    try {
      // Delete all messages
      final messages = await _firestore
          .collection('messages')
          .where('conversationId', isEqualTo: conversationId)
          .get();

      final batch = _firestore.batch();
      for (var doc in messages.docs) {
        batch.delete(doc.reference);
      }
      
      // Delete conversation
      batch.delete(_firestore.collection('conversations').doc(conversationId));
      await batch.commit();
    } catch (e) {
      debugPrint('Error deleting conversation: $e');
      rethrow;
    }
  }

  void _calculateUnreadCount(String userId) {
    _totalUnreadCount = _conversations.fold(
      0,
      (sum, conversation) => sum + conversation.getUnreadCount(userId),
    );
  }

  // Search conversations
  List<Conversation> searchConversations(String query, String currentUserId) {
    if (query.isEmpty) return _conversations;
    
    return _conversations.where((conversation) {
      final otherParticipant = conversation.getOtherParticipant(currentUserId);
      return otherParticipant?.name.toLowerCase().contains(query.toLowerCase()) ?? false;
    }).toList();
  }
}
