import 'package:flutter/material.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import '../data/mock_data.dart';

//GINAMIT KO ANG 'MAP' DITO PARA MABILIS MAHANAP YUNG MESSAGES NG ISANG SPECIFIC NA USER.
Map<String, List<Map<String, dynamic>>> allMessages = {};
Map<String, String> lastMessages = {};
Map<String, int> chatTimestamps = {};

Map<String, String> userNotes = {
  'You': 'lala BWHAHAHAHAHAHA',
  'kim se-jeong': 'ako nalang pls',
  'kim min-ju': 'kelan ba magiging ako?',
  'seol in-ah': 'lft',
};

Map<String, bool> noteLikes = {};

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = ""; 

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showNoteInteraction(Map<String, String> user) {
    final String username = user['username']!;
    final bool isMe = username == 'You';
    final String imageUrl = user['imageUrl']!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          bool isLiked = noteLikes[username] ?? false;

          return Dialog(
            backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(radius: 40, backgroundImage: NetworkImage(imageUrl)),
                  const SizedBox(height: 10),
                  Text(isMe ? "Edit My Note" : username, 
                       style: TextStyle(color: isDarkMode ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 15),
                  if (isMe)
                    TextField(
                      controller: TextEditingController(text: userNotes['You']),
                      style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: "What's on your mind?",
                        filled: true,
                        fillColor: isDarkMode ? Colors.black : Colors.grey[200],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onSubmitted: (val) {
                        setState(() => userNotes['You'] = val);
                        Navigator.pop(context);
                      },
                    )
                  else ...[
                    Text(userNotes[username] ?? "No note yet", 
                         textAlign: TextAlign.center,
                         style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87, fontStyle: FontStyle.italic)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setDialogState(() => noteLikes[username] = !isLiked);
                            setState(() => noteLikes[username] = !isLiked);
                          },
                          child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.red : null, size: 30),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            _showReplySheet(user); 
                          },
                          child: const Icon(Icons.chat_bubble_outline, size: 30),
                        ),
                      ],
                    ),
                  ]
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  void _showReplySheet(Map<String, String> user) {
    final TextEditingController controller = TextEditingController();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(" Reply to ${user['username']}", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: "Send a message...",
                filled: true,
                fillColor: isDarkMode ? Colors.black : Colors.grey[200],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 15),
            IconButton(
              icon: const Icon(Icons.send, color: Colors.deepPurple, size: 30),
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  final String username = user['username']!;
                  if (!allMessages.containsKey(username)) allMessages[username] = [];
                  
                  final now = DateTime.now();
                  final timeStr = DateFormat('hh:mm a').format(now);
                  allMessages[username]!.add({
                    'text': controller.text, 
                    'isMe': true,
                    'replyToNote': userNotes[username],
                    'time': timeStr,
                  });
                  
                  lastMessages[username] = "You: ${controller.text}";
                  chatTimestamps[username] = now.millisecondsSinceEpoch;

                  Navigator.pop(context); 
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => IndividualChatScreen(
                        username: username, 
                        imageUrl: user['imageUrl']!,
                        triggerAiReply: true,
                      ),
                    ),
                  ).then((_) => setState(() {}));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allStories = stories;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final chatUsers = stories.where((user) {
      final username = user['username']!.toLowerCase();
      return username != 'you' && username.contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Messages", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white), 
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: "Search chat...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: isDarkMode ? Colors.grey[900] : Colors.grey[200],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: allStories.length,
              itemBuilder: (context, index) {
                final user = allStories[index];
                final String username = user['username']!;
                final String? note = userNotes[username];

                return Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 35),
                            child: CircleAvatar(radius: 35, backgroundImage: NetworkImage(user['imageUrl']!)),
                          ),
                          if (note != null)
                            Positioned(
                              top: 0,
                              child: GestureDetector(
                                onTap: () => _showNoteInteraction(user),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  constraints: const BoxConstraints(maxWidth: 90),
                                  decoration: BoxDecoration(
                                    color: isDarkMode ? Colors.grey[900] : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(color: isDarkMode ? Colors.black : Colors.white, width: 1),
                                  ),
                                  child: Text(note, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(username == 'You' ? 'Mark' : username, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 15), child: Text("Messages", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          Expanded(
            child: ListView.separated(
              itemCount: chatUsers.length,
              separatorBuilder: (context, index) => const SizedBox(height: 5),
              itemBuilder: (context, index) {
                final user = chatUsers[index];
                final String username = user['username']!;
                final String lastMsg = lastMessages[username] ?? "Active Now";
                
                // ⭐ MARK'S NOTE: ETO YUNG LOGIC PARA MAKUHA YUNG TIME NG LAST MESSAGE.
                String lastTime = "";
                if (allMessages[username] != null && allMessages[username]!.isNotEmpty) {
                  lastTime = allMessages[username]!.last['time'] ?? "";
                }

                return ListTile(
                  leading: CircleAvatar(radius: 28, backgroundImage: NetworkImage(user['imageUrl']!)),
                  title: Text(username, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(lastMsg, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: lastMsg == "Active Now" ? Colors.green : Colors.grey[500])),
                  // ⭐ MARK'S NOTE: TRAILING PROPERTY YUNG GINAMIT KO PARA ILAGAY YUNG TIME SA PINAKAGILID.
                  trailing: Text(lastTime, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (context) => IndividualChatScreen(username: username, imageUrl: user['imageUrl']!)));
                    setState(() {});
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class IndividualChatScreen extends StatefulWidget {
  final String username;
  final String imageUrl;
  final bool triggerAiReply;

  const IndividualChatScreen({super.key, required this.username, required this.imageUrl, this.triggerAiReply = false});

  @override
  State<IndividualChatScreen> createState() => _IndividualChatScreenState();
}

class _IndividualChatScreenState extends State<IndividualChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  late List<Map<String, dynamic>> _messages;
  bool _isTyping = false;

  final List<String> _aiReplies = [
    "Supp!!", "Damnnnnn", "Dang itttt", "OWWWWWWWWWWW", "Annyeong!", "Hello! How are you?"
  ];

  @override
  void initState() {
    super.initState();
    _messages = allMessages[widget.username] ?? [];
    allMessages[widget.username] = _messages;
    if (widget.triggerAiReply) _triggerAiResponse();
  }

  void _triggerAiResponse() {
    setState(() => _isTyping = true);
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          final randomReply = (_aiReplies..shuffle()).first;
          final timeStr = DateFormat('hh:mm a').format(DateTime.now());
          _messages.add({'text': randomReply, 'isMe': false, 'time': timeStr});
          lastMessages[widget.username] = randomReply;
          chatTimestamps[widget.username] = DateTime.now().millisecondsSinceEpoch;
        });
      }
    });
  }

  void _handleSendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    final now = DateTime.now();
    final timeStr = DateFormat('hh:mm a').format(now);
    setState(() {
      _messages.add({'text': _messageController.text, 'isMe': true, 'time': timeStr});
      lastMessages[widget.username] = "You: ${_messageController.text}";
      chatTimestamps[widget.username] = now.millisecondsSinceEpoch;
      _messageController.clear();
    });
    _triggerAiResponse();
  }

  void _simulateCall(bool isVideo) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${isVideo ? "Video calling" : "Calling"} ${widget.username}...")));
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: Row(
          children: [
            CircleAvatar(radius: 18, backgroundImage: NetworkImage(widget.imageUrl)),
            const SizedBox(width: 10),
            Text(widget.username, style: const TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.phone, color: Colors.white), onPressed: () => _simulateCall(false)),
          IconButton(icon: const Icon(Icons.videocam, color: Colors.white), onPressed: () => _simulateCall(true)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                bool isMe = msg['isMe'];
                String? replyToNote = msg['replyToNote'];

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      if (replyToNote != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: isDarkMode ? Colors.grey[800] : Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                          child: Text("Replied to note: \"$replyToNote\"", style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
                        ),
                      Container(
                        margin: const EdgeInsets.only(bottom: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.deepPurple : (isDarkMode ? Colors.grey[900] : Colors.grey[300]),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(msg['text'], style: TextStyle(color: (isMe || isDarkMode) ? Colors.white : Colors.black)),
                      ),
                      Text(msg['time'] ?? "", style: const TextStyle(fontSize: 9, color: Colors.grey)),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_isTyping) Container(padding: const EdgeInsets.only(left: 16, bottom: 8), child: const Align(alignment: Alignment.centerLeft, child: Text("typing...", style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic)))),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: isDarkMode ? Colors.black : Colors.white, border: Border(top: BorderSide(color: isDarkMode ? Colors.grey[900]! : Colors.grey[200]!))),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _messageController, decoration: InputDecoration(hintText: "Message...", filled: true, fillColor: isDarkMode ? Colors.grey[900] : Colors.grey[100], border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none)))),
                IconButton(icon: const Icon(Icons.send, color: Colors.deepPurple), onPressed: _handleSendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
