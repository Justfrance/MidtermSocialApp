import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../screens/chat_page.dart';
import '../screens/post_detail_page.dart';
import '../data/mock_data.dart';
import 'full_screen_image_view.dart';

// Mark's Note: Dito ko ginawa yung hitsura ng bawat post. 
// Ginawa ko itong reusable para isang beses ko lang idedesign pero pwede sa Home at Profile.
class PostWidget extends StatefulWidget {
  final Map<String, dynamic> post;
  final bool isDetailView;
  final bool showOptions; // Kung lalabas yung tatlong dot (sa Profile ko lang ito pinagana).
  final VoidCallback? onDelete; // Logic para sa pag-remove ng post.

  const PostWidget({
    super.key, 
    required this.post, 
    this.isDetailView = false,
    this.showOptions = false,
    this.onDelete,
  });

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  // Mark's Note: Dito ko binibilang lahat ng comments pati yung mga reply sa loob ng comment.
  // Recursion tawag dito kasi tinatawag nung function yung sarili niya para mabilang pati yung mga nested data.
  int _getTotalComments(List replies) {
    int count = replies.length;
    for (var reply in replies) {
      if (reply["replies"] != null && (reply["replies"] as List).isNotEmpty) {
        count += _getTotalComments(reply["replies"]);
      }
    }
    return count;
  }

  // Mark's Note: State Management ito. Ginamit ko ang setState para mag-refresh agad yung icon 
  // at yung count kapag pinindot yung heart.
  void _toggleLike() {
    setState(() {
      if (widget.post["isLiked"] == true) {
        widget.post["isLiked"] = false;
        widget.post["likes"] = (widget.post["likes"] ?? 1) - 1;
      } else {
        widget.post["isLiked"] = true;
        widget.post["likes"] = (widget.post["likes"] ?? 0) + 1;
      }
    });
  }

  // Mark's Note: Eto yung transition papunta sa details page.
  // Nagpapasa ako ng 'post' data para alam nung kabilang screen kung ano yung ipapakita.
  void _navigateToDetailPage() {
    if (!widget.isDetailView) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PostDetailPage(post: widget.post),
        ),
      ).then((_) => setState(() {})); // Pagbalik ko dito, mag-re-refresh para updated yung comment count.
    }
  }

  // Mark's Note: Eto yung lalabas na menu sa baba kapag pinindot yung tatlong dot.
  // Nilagyan ko ng check para siguradong ako lang (Mark) ang pwedeng mag-remove ng sarili kong post.
  void _showMoreOptions() {
    final bool isMyPost = widget.post["username"] == currentUserData["name"] || widget.post["username"] == "You";
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMyPost)
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text("Remove Post", style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                if (widget.onDelete != null) {
                  widget.onDelete!();
                }
              },
            ),
          ListTile(leading: const Icon(Icons.report_gmailerrorred), title: const Text("Report Post"), onTap: () => Navigator.pop(context)),
          ListTile(leading: const Icon(Icons.copy), title: const Text("Copy Link"), onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  // Mark's Note: Share options na "Copy Link" at "Send Message".
  void _showShareOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text("Copy Link"),
            onTap: () {
              Navigator.pop(context);
              _copyPostLink();
            },
          ),
          ListTile(
            leading: const Icon(Icons.send),
            title: const Text("Send via Message"),
            onTap: () {
              Navigator.pop(context);
              _showRecipientPicker();
            },
          ),
        ],
      ),
    );
  }

  void _copyPostLink() {
    final String postLink = _generatePostLink();
    Clipboard.setData(ClipboardData(text: postLink));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Link copied!")));
  }

  String _generatePostLink() {
    final int uid = widget.post.hashCode;
    return 'https://threvia.app/post/$uid';
  }

  void _showRecipientPicker() {
    final List<String> candidates = stories.map((s) => s['username'] ?? '').where((u) => u.isNotEmpty && u != 'You').toList();

    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(title: Text('Send post to')),
          ...candidates.map((username) => ListTile(
                leading: const Icon(Icons.person),
                title: Text(username),
                onTap: () {
                  Navigator.pop(context);
                  _sendPostViaMessage(username);
                },
              )),
          ListTile(
            leading: const Icon(Icons.close),
            title: const Text('Cancel'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _sendPostViaMessage(String username) {
    final String postLink = _generatePostLink();
    final String messageText = 'Hey, check this post: $postLink';

    final String imageUrl = stories.firstWhere((s) => s['username'] == username, orElse: () => {'imageUrl': ''})['imageUrl'] ?? '';

    final now = DateTime.now();
    final timeStr = DateFormat('hh:mm a').format(now);

    if (!allMessages.containsKey(username)) {
      allMessages[username] = [];
    }

    allMessages[username]!.add({
      'text': messageText,
      'isMe': true,
      'time': timeStr,
      'imageContext': widget.post['content'],
    });

    lastMessages[username] = 'You: $messageText';
    chatTimestamps[username] = now.millisecondsSinceEpoch;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Message sent to $username!'),
        action: SnackBarAction(
          label: 'View Chat',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => IndividualChatScreen(username: username, imageUrl: imageUrl),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isLiked = widget.post["isLiked"] ?? false;
    int likesCount = widget.post["likes"] ?? 0;
    int totalComments = _getTotalComments(widget.post["replies"] ?? []);
    
    String displayAvatar = (widget.post["username"] == currentUserData["name"] || widget.post["username"] == "You")
        ? myAvatarUrl 
        : (widget.post["avatarUrl"] ?? "");

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(backgroundImage: NetworkImage(displayAvatar)),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.post["username"], style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (widget.post["timestamp"] != null)
                          Text(widget.post["timestamp"], style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),
                if (widget.showOptions)
                  IconButton(icon: const Icon(Icons.more_horiz), onPressed: _showMoreOptions),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.post["type"] == "text") Text(widget.post["content"]),
            if (widget.post["type"] == "image") ...[
              if (widget.post["caption"] != null) Text(widget.post["caption"]),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FullScreenImageView(post: widget.post),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: () {
                    final String content = widget.post["content"].toString();

                    if (content.startsWith('data:')) {
                      try {
                        final uri = Uri.parse(content);
                        final data = uri.data;
                        if (data != null) {
                          return Image.memory(
                            data.contentAsBytes(),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 200,
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image, size: 50),
                              );
                            },
                          );
                        }
                      } catch (_) {
                        // fall through to web/network fallback
                      }
                    }

                    if (kIsWeb || content.startsWith('http')) {
                      return Image.network(
                        content,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 200,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 200,
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image, size: 50),
                          );
                        },
                      );
                    }

                    return Image.file(
                      File(content),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image, size: 50),
                        );
                      },
                    );
                  }(),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                InkWell(onTap: _toggleLike, child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.red : null)),
                const SizedBox(width: 5), Text("$likesCount"),
                const SizedBox(width: 20),
                InkWell(onTap: _navigateToDetailPage, child: const Icon(Icons.chat_bubble_outline)),
                const SizedBox(width: 5), Text("$totalComments"),
                const Spacer(),
                IconButton(icon: const Icon(Icons.share_outlined), onPressed: _showShareOptions),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
