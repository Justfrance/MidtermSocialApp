import 'package:flutter/material.dart';
import '../widgets/post_widget.dart';
import '../data/mock_data.dart';

// ⭐ DITO LUMALABAS YUNG BUONG POST AT LAHAT NG COMMENTS. 
// 💡 DITO KO RIN GINAWA YUNG LOGIC PARA MAKAPAG-COMMENT AT MAKAPAG-REPLY.
class PostDetailPage extends StatefulWidget {
  final Map<String, dynamic> post;

  const PostDetailPage({super.key, required this.post});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  Map<String, dynamic>? _replyingTo; 

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _setupReply(Map<String, dynamic> comment) {
    setState(() {
      _replyingTo = comment;
      _commentController.text = "@${comment['username']} ";
    });
    _commentFocusNode.requestFocus();
  }

  void _submitComment() {
    if (_commentController.text.trim().isEmpty) return;

    setState(() {
      final newComment = {
        "username": currentUserData["name"],
        "avatarUrl": myAvatarUrl,
        "text": _commentController.text,
        "likes": 0,
        "isLiked": false,
        "replies": <Map<String, dynamic>>[],
      };

      if (_replyingTo != null) {
        if (_replyingTo!["replies"] == null) {
          _replyingTo!["replies"] = <Map<String, dynamic>>[];
        }
        (_replyingTo!["replies"] as List).add(newComment);
      } else {
        if (widget.post["replies"] == null) {
          widget.post["replies"] = <Map<String, dynamic>>[];
        }
        (widget.post["replies"] as List).add(newComment);
      }

      _commentController.clear();
      _replyingTo = null;
      _commentFocusNode.unfocus();
    });
  }

  Widget _buildCommentItem(Map<String, dynamic> comment, {bool isSubReply = false}) {
    bool isLiked = comment["isLiked"] ?? false;
    int likes = comment["likes"] ?? 0;
    List subReplies = comment["replies"] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: isSubReply ? 45 : 16, right: 16, top: 8, bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: isSubReply ? 12 : 16, backgroundImage: NetworkImage(comment["avatarUrl"] ?? "")),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(comment["username"], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black)),
                          const SizedBox(height: 2),
                          Text(comment["text"], style: const TextStyle(fontSize: 13, color: Colors.black87)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              comment["isLiked"] = !isLiked;
                              comment["likes"] = isLiked ? (likes > 0 ? likes - 1 : 0) : likes + 1;
                            });
                          },
                          child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, size: 16, color: isLiked ? Colors.red : Colors.grey[600]),
                        ),
                        const SizedBox(width: 20),
                        GestureDetector(
                          onTap: () => _setupReply(comment),
                          child: const Text("Reply", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (subReplies.isNotEmpty)
          ...subReplies.map((reply) => _buildCommentItem(reply, isSubReply: true)).toList(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        // ⭐ GINAWA KONG PUTI AT BOLD ANG "Comments" TITLE AT BACK BUTTON PARA VISIBLE.
        title: const Text("Comments", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), 
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                PostWidget(post: widget.post, isDetailView: true),
                const Divider(),
                if (widget.post["replies"].isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No comments yet.")))
                else
                  ...(widget.post["replies"] as List).map((comment) => _buildCommentItem(comment)).toList(),
              ],
            ),
          ),
          if (_replyingTo != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.grey[200],
              child: Row(
                children: [
                  Text("Replying to ${_replyingTo!['username']}", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close, size: 16, color: Colors.black), onPressed: () => setState(() => _replyingTo = null)),
                ],
              ),
            ),
          Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 10, left: 16, right: 16, top: 10),
            color: isDarkMode ? Colors.black : Colors.white,
            child: Row(
              children: [
                CircleAvatar(radius: 18, backgroundImage: NetworkImage(myAvatarUrl)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    focusNode: _commentFocusNode,
                    style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: "Add a comment...",
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
                    ),
                  ),
                ),
                IconButton(icon: const Icon(Icons.send, color: Colors.deepPurple), onPressed: _submitComment),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
