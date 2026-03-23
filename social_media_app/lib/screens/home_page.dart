import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/post_widget.dart';
import '../widgets/app_drawer.dart';
import '../widgets/stories_bar.dart';
import '../data/mock_data.dart';
import 'search_page.dart';
import 'ai_chat_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Threvia", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SearchPage()));
            },
          ),
        ],
      ),
      drawer: AppDrawer(key: ValueKey(currentUserData["email"])),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AiChatScreen()),
          );
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {}); 
        },
        child: ListView(
          children: [
            const StoriesBar(),
            const Divider(height: 1),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(), 
              itemCount: posts.length,
              itemBuilder: (context, index) {
                return PostWidget(
                  post: posts[index], 
                  showOptions: false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
