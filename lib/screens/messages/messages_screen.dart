import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../models/conversation.dart';
import '../../widgets/conversation_card.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Color goldColor = const Color(0xFFD4AF37);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final chatService = Provider.of<ChatService>(context);
    final currentUser = authService.currentUser;

    if (currentUser == null) {
      return const Scaffold(backgroundColor: Colors.black, body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // BACKGROUND IMAGE : Texture tissu Africain sombre
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage('https://images.unsplash.com/photo-1590736962236-4091ca2f9699?ixlib=rb-1.2.1&auto=format&fit=crop&w=1974&q=80'), // Image de texture textile premium
                fit: BoxFit.cover,
                opacity: 0.15, // Très subtil pour ne pas gêner la lecture
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildSearchBar(),
                _buildActiveTailors(), // Nouveauté : Couturiers actifs (Style Stories)
                
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: _buildConversationList(chatService, currentUser.id),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      // Floating Action Button pour démarrer une nouvelle commande/discussion
      floatingActionButton: FloatingActionButton(
        backgroundColor: goldColor,
        child: const Icon(Icons.edit_square, color: Colors.black),
        onPressed: () {},
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Kouture Chat',
            style: GoogleFonts.playfairDisplay(
              color: goldColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: goldColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.camera_alt_rounded, color: goldColor),
              onPressed: () {}, // Transfert photo direct
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            color: Colors.white.withOpacity(0.1),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher un artisan...',
                hintStyle: GoogleFonts.lato(color: Colors.white38),
                prefixIcon: Icon(Icons.search, color: goldColor),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTailors() {
    return Container(
      height: 120,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        scrollDirection: Axis.horizontal,
        itemCount: 8, // Simulé
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: goldColor,
                      child: const CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage('https://placehold.co/150'),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        height: 14,
                        width: 14,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text('Couturier', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildConversationList(ChatService chatService, String uid) {
    return StreamBuilder<List<Conversation>>(
      stream: chatService.streamConversations(uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
        }

        final conversations = snapshot.data!;
        if (conversations.isEmpty) return _buildEmptyState();

        return ListView.builder(
          itemCount: conversations.length,
          itemBuilder: (context, index) {
            final conv = conversations[index];
            return _buildSlidableConversation(conv, uid);
          },
        );
      },
    );
  }

  Widget _buildSlidableConversation(Conversation conv, String uid) {
    // Intégration du ConversationCard avec un style "Messenger"
    return Dismissible(
      key: Key(conv.id),
      background: Container(
        color: Colors.red.withOpacity(0.2),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_sweep, color: Colors.redAccent),
      ),
      direction: DismissDirection.endToStart,
      child: ConversationCard(
        conversation: conv,
        currentUserId: uid,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ChatScreen(conversation: conv, currentUserId: uid)),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome, size: 100, color: goldColor.withOpacity(0.2)),
          const SizedBox(height: 20),
          Text(
            'Aucune discussion,\ncréez votre style aujourd\'hui !',
            textAlign: TextAlign.center,
            style: GoogleFonts.lato(color: Colors.white54, fontSize: 16),
          ),
        ],
      ),
    );
  }
}