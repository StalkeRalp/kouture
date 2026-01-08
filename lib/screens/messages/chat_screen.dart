import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/conversation.dart';
import '../../models/message.dart';
import '../../services/chat_service.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final Conversation conversation;
  final String currentUserId;

  const ChatScreen({
    super.key,
    required this.conversation,
    required this.currentUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  
  bool _isTyping = false;
  bool _isRecordingVoice = false;
  String? _replyingToMessageId;
  
  final Color goldColor = const Color(0xFFD4AF37);

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage({MessageType type = MessageType.text, String? content}) async {
    final chatService = Provider.of<ChatService>(context, listen: false);
    final messageText = content ?? _messageController.text.trim();
    
    if (messageText.isEmpty && type == MessageType.text) return;

    await chatService.sendMessage(
      conversationId: widget.conversation.id,
      senderId: widget.currentUserId,
      receiverId: widget.conversation.getOtherUserId(widget.currentUserId),
      content: messageText,
      type: type,
      senderName: 'Moi', // TODO: Get actual user name from provider
    );

    _messageController.clear();
    setState(() {
      _isTyping = false;
      _replyingToMessageId = null;
    });
    
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  Future<void> _pickImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    
    if (image != null) {
      // TODO: Upload image to storage and get URL
      await _sendMessage(
        type: MessageType.image,
        content: 'image_url_placeholder', // Replace with actual uploaded URL
      );
    }
  }

  Future<void> _takePhoto() async {
    final XFile? photo = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    
    if (photo != null) {
      // TODO: Upload photo to storage and get URL
      await _sendMessage(
        type: MessageType.image,
        content: 'photo_url_placeholder',
      );
    }
  }

  void _startVoiceRecording() {
    setState(() => _isRecordingVoice = true);
    // TODO: Implement actual voice recording
  }

  void _stopVoiceRecording() {
    setState(() => _isRecordingVoice = false);
    // TODO: Stop recording and upload
    _sendMessage(
      type: MessageType.voice,
      content: 'voice_url_placeholder',
    );
  }

  @override
  Widget build(BuildContext context) {
    final otherUserId = widget.conversation.getOtherUserId(widget.currentUserId);
    final otherUserName = widget.conversation.getUserName(otherUserId);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/chat_background.png'),
                fit: BoxFit.cover,
                opacity: 0.15,
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildHeader(otherUserName),
                Expanded(child: _buildMessagesList()),
                _buildInputArea(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String otherUserName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        border: Border(
          bottom: BorderSide(color: goldColor.withOpacity(0.2)),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Stack(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: goldColor,
                    child: Text(
                      otherUserName[0].toUpperCase(),
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      otherUserName,
                      style: GoogleFonts.lato(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'En ligne',
                      style: GoogleFonts.lato(
                        color: Colors.green,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.videocam, color: goldColor),
                onPressed: () {
                  // TODO: Video call
                },
              ),
              IconButton(
                icon: Icon(Icons.call, color: goldColor),
                onPressed: () {
                  // TODO: Voice call
                },
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onPressed: () {
                  _showOptionsMenu();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessagesList() {
    final chatService = Provider.of<ChatService>(context);
    
    return StreamBuilder<List<Message>>(
      stream: chatService.streamMessages(widget.conversation.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: goldColor),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState();
        }

        final messages = snapshot.data!;
        
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final isMe = message.senderId == widget.currentUserId;
            final showAvatar = index == messages.length - 1 ||
                messages[index + 1].senderId != message.senderId;
            
            return _buildMessageBubble(message, isMe, showAvatar);
          },
        );
      },
    );
  }

  Widget _buildMessageBubble(Message message, bool isMe, bool showAvatar) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isMe && showAvatar)
              CircleAvatar(
                radius: 16,
                backgroundColor: goldColor,
                child: Text(
                  message.senderName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.black, fontSize: 12),
                ),
              )
            else if (!isMe)
              const SizedBox(width: 32),
            
            const SizedBox(width: 8),
            
            Flexible(
              child: GestureDetector(
                onLongPress: () => _showMessageOptions(message),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isMe
                        ? LinearGradient(
                            colors: [goldColor, goldColor.withOpacity(0.8)],
                          )
                        : null,
                    color: isMe ? null : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(isMe ? 20 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 20),
                    ),
                    border: Border.all(
                      color: isMe ? Colors.transparent : Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMessageContent(message, isMe),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat('HH:mm').format(message.timestamp),
                            style: TextStyle(
                              color: isMe ? Colors.black54 : Colors.white54,
                              fontSize: 10,
                            ),
                          ),
                          if (isMe) ...[
                            const SizedBox(width: 4),
                            Icon(
                              message.isRead ? Icons.done_all : Icons.done,
                              size: 14,
                              color: message.isRead ? Colors.blue : Colors.black54,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 8),
            
            if (isMe && showAvatar)
              CircleAvatar(
                radius: 16,
                backgroundColor: goldColor,
                child: const Icon(Icons.person, size: 16, color: Colors.black),
              )
            else if (isMe)
              const SizedBox(width: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(Message message, bool isMe) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.content,
          style: GoogleFonts.lato(
            color: isMe ? Colors.black : Colors.white,
            fontSize: 15,
          ),
        );
      
      case MessageType.image:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 200, maxHeight: 200),
                color: Colors.grey.shade800,
                child: const Center(
                  child: Icon(Icons.image, size: 50, color: Colors.white54),
                ),
              ),
            ),
            if (message.content.isNotEmpty && message.content != 'image_url_placeholder')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  message.content,
                  style: GoogleFonts.lato(
                    color: isMe ? Colors.black : Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        );
      
      case MessageType.voice:
        return Container(
          width: 200,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Icon(
                Icons.play_circle_filled,
                color: isMe ? Colors.black : goldColor,
                size: 32,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 2,
                      decoration: BoxDecoration(
                        color: (isMe ? Colors.black : Colors.white).withOpacity(0.3),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '0:15',
                      style: TextStyle(
                        color: isMe ? Colors.black54 : Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      
      default:
        return Text(
          message.content,
          style: GoogleFonts.lato(
            color: isMe ? Colors.black : Colors.white,
            fontSize: 15,
          ),
        );
    }
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        border: Border(
          top: BorderSide(color: goldColor.withOpacity(0.2)),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_replyingToMessageId != null) _buildReplyPreview(),
              Row(
                children: [
                  // Attach button
                  IconButton(
                    icon: Icon(Icons.add_circle, color: goldColor, size: 28),
                    onPressed: _showAttachmentOptions,
                  ),
                  
                  // Text input
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TextField(
                        controller: _messageController,
                        style: const TextStyle(color: Colors.white),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Message...',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onChanged: (text) {
                          setState(() => _isTyping = text.isNotEmpty);
                        },
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  // Send/Voice button
                  if (_isTyping)
                    IconButton(
                      icon: Icon(Icons.send, color: goldColor, size: 28),
                      onPressed: () => _sendMessage(),
                    )
                  else
                    GestureDetector(
                      onLongPressStart: (_) => _startVoiceRecording(),
                      onLongPressEnd: (_) => _stopVoiceRecording(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _isRecordingVoice ? Colors.red : goldColor.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isRecordingVoice ? Icons.stop : Icons.mic,
                          color: _isRecordingVoice ? Colors.white : goldColor,
                          size: 24,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: goldColor, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Répondre à',
                  style: TextStyle(color: goldColor, fontSize: 12),
                ),
                const Text(
                  'Message preview...',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            onPressed: () => setState(() => _replyingToMessageId = null),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 80, color: goldColor.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Commencez la conversation',
            style: GoogleFonts.lato(
              color: Colors.white54,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttachmentOption(
              icon: Icons.photo_library,
              label: 'Galerie',
              color: Colors.purple,
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
            _buildAttachmentOption(
              icon: Icons.camera_alt,
              label: 'Appareil photo',
              color: Colors.blue,
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            _buildAttachmentOption(
              icon: Icons.insert_drive_file,
              label: 'Document',
              color: Colors.orange,
              onTap: () {
                Navigator.pop(context);
                // TODO: Pick document
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        label,
        style: GoogleFonts.lato(color: Colors.white),
      ),
      onTap: onTap,
    );
  }

  void _showMessageOptions(Message message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.reply, color: Colors.white),
              title: Text('Répondre', style: GoogleFonts.lato(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                setState(() => _replyingToMessageId = message.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, color: Colors.white),
              title: Text('Copier', style: GoogleFonts.lato(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Copy to clipboard
              },
            ),
            if (message.senderId == widget.currentUserId)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text('Supprimer', style: GoogleFonts.lato(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Delete message
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.search, color: goldColor),
              title: Text('Rechercher', style: GoogleFonts.lato(color: Colors.white)),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.notifications_off, color: goldColor),
              title: Text('Désactiver notifications', style: GoogleFonts.lato(color: Colors.white)),
              onTap: () {},
            ),
            ListTile(
              leading: Icon(Icons.block, color: Colors.red),
              title: Text('Bloquer', style: GoogleFonts.lato(color: Colors.red)),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
