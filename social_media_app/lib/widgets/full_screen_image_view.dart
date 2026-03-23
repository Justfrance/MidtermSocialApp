import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_data.dart';
import '../screens/chat_page.dart';

class FullScreenImageView extends StatefulWidget {
  final Map<String, dynamic> post;

  const FullScreenImageView({super.key, required this.post});

  @override
  State<FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<FullScreenImageView> {
  final TransformationController _transformationController = TransformationController();
  final TextEditingController _messageController = TextEditingController();
  
  // List of available emojis for reactions
  final List<String> _reactionEmojis = ['❤️', '😂', '😮', '😢', '👍', '🔥'];
  String? _selectedReaction;
  
  // Store reactions for this post
  List<Map<String, dynamic>> _reactions = [];

  @override
  void initState() {
    super.initState();
    // Check if this is a story
    final bool isStory = widget.post["isStory"] == true;
    final String username = widget.post["username"] ?? "";
    
    if (isStory) {
      // Load existing reactions from storyReactions map
      if (storyReactions.containsKey(username)) {
        _reactions = List<Map<String, dynamic>>.from(storyReactions[username]!);
      }
    } else {
      // Load existing reactions from post data if available
      if (widget.post["reactions"] != null) {
        _reactions = List<Map<String, dynamic>>.from(widget.post["reactions"]);
      }
    }
  }

  ImageProvider _imageProvider(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return NetworkImage(imageUrl);
    }
    if (imageUrl.startsWith('data:')) {
      try {
        final uri = Uri.parse(imageUrl);
        final bytes = uri.data?.contentAsBytes();
        if (bytes != null) {
          return MemoryImage(bytes);
        }
      } catch (_) {}
    }
    if (kIsWeb) {
      return const NetworkImage('https://via.placeholder.com/500');
    }
    return FileImage(File(imageUrl));
  }

  Widget _buildImageWidget(String imageUrl) {
    return Image(
      image: _imageProvider(imageUrl),
      fit: BoxFit.contain,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const CircularProgressIndicator(color: Colors.white);
      },
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.broken_image, color: Colors.white, size: 50);
      },
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _addReaction(String emoji) {
    setState(() {
      // Check if user already reacted with the same emoji
      final existingIndex = _reactions.indexWhere((r) => r["username"] == "You");
      
      if (existingIndex >= 0) {
        // Check if same emoji - if yes, remove the reaction
        if (_reactions[existingIndex]["emoji"] == emoji) {
          _reactions.removeAt(existingIndex);
          _selectedReaction = null;
        } else {
          // Different emoji - update reaction
          _reactions[existingIndex] = {"emoji": emoji, "username": "You"};
          _selectedReaction = emoji;
        }
      } else {
        // Add new reaction
        _reactions.add({"emoji": emoji, "username": "You"});
        _selectedReaction = emoji;
      }
      
      // Check if this is a story and save to appropriate location
      final bool isStory = widget.post["isStory"] == true;
      final String username = widget.post["username"] ?? "";
      
      if (isStory) {
        // Save to storyReactions map
        storyReactions[username] = _reactions;
      } else {
        // Save reactions to post data
        widget.post["reactions"] = _reactions;
      }
    });
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    
    final String authorUsername = widget.post["username"];
    final now = DateTime.now();
    final timeStr = DateFormat('hh:mm a').format(now);
    
    // Add message to chat
    if (!allMessages.containsKey(authorUsername)) {
      allMessages[authorUsername] = [];
    }
    
    allMessages[authorUsername]!.add({
      'text': _messageController.text,
      'isMe': true,
      'time': timeStr,
      'imageContext': widget.post["content"], // Store image URL as context
    });
    
    lastMessages[authorUsername] = "You: ${_messageController.text}";
    chatTimestamps[authorUsername] = now.millisecondsSinceEpoch;
    
    // Clear input and show confirmation
    _messageController.clear();
    
    // Show snackbar confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Message sent to $authorUsername!"),
        action: SnackBarAction(
          label: "View Chat",
          onPressed: () {
            Navigator.pop(context); // Close full screen view
            _navigateToChat(authorUsername);
          },
        ),
      ),
    );
  }

  void _navigateToChat(String username) {
    String imageUrl = widget.post["avatarUrl"] ?? "";
    
    // Find the user in stories to get the correct image URL
    for (var story in stories) {
      if (story['username'] == username) {
        imageUrl = story['imageUrl'] ?? "";
        break;
      }
    }
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IndividualChatScreen(
          username: username,
          imageUrl: imageUrl,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    String imageUrl = widget.post["content"] ?? "";
    String username = widget.post["username"] ?? "";
    String? caption = widget.post["caption"];
    final bool isStory = widget.post["isStory"] == true;
    
    // Get avatar URL
    String avatarUrl = widget.post["avatarUrl"] ?? myAvatarUrl;
    for (var story in stories) {
      if (story['username'] == username) {
        avatarUrl = story['imageUrl'] ?? myAvatarUrl;
        break;
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            CircleAvatar(radius: 16, backgroundImage: NetworkImage(avatarUrl)),
            const SizedBox(width: 10),
            Text(
              username,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (isStory) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.pink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "STORY",
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
      body: Column(
        children: [
          // Image section with zoom
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: _buildImageWidget(imageUrl),
                ),
              ),
            ),
          ),
          
          // Bottom section with reactions and message
          Container(
            color: isDarkMode ? Colors.grey[900] : Colors.white,
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Caption
                  if (caption != null && caption.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        caption,
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  
                  // Emoji reactions display
                  if (_reactions.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Wrap(
                        spacing: 8,
                        children: _reactions.map((reaction) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${reaction['emoji']} ${reaction['username'] == 'You' ? 'You' : reaction['username']}",
                              style: TextStyle(
                                fontSize: 12,
                                color: isDarkMode ? Colors.white : Colors.black,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  
                  // Emoji reaction bar (hide for own story)
                  if (username != 'You')
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _reactionEmojis.map((emoji) {
                          final isSelected = _selectedReaction == emoji;
                          return GestureDetector(
                            onTap: () => _addReaction(emoji),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? Colors.deepPurple.withOpacity(0.2) 
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected 
                                    ? Border.all(color: Colors.deepPurple, width: 1) 
                                    : null,
                              ),
                              child: Text(
                                emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  
                  if (username != 'You') const Divider(),
                  
                  // Message input section (hide for own story)
                  if (username != 'You')
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _messageController,
                                style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                                decoration: InputDecoration(
                                  hintText: "Send message to $username...",
                                  hintStyle: TextStyle(color: Colors.grey[500]),
                                  filled: true,
                                  fillColor: isDarkMode ? Colors.black : Colors.grey[100],
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(25),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                ),
                                onSubmitted: (_) => _sendMessage(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            CircleAvatar(
                              backgroundColor: Colors.deepPurple,
                              child: IconButton(
                                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                                onPressed: _sendMessage,
                              ),
                            ),
                          ],
                        ),
                        // View chat button
                        TextButton(
                          onPressed: () => _navigateToChat(username),
                          child: Text(
                            "View Chat",
                            style: TextStyle(color: Colors.deepPurple[400]),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

