import 'package:flutter/material.dart';
import '../data/mock_data.dart';

// Mark's Note: Eto yung Search page ko. Pwede mag-search ng users dito.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = ""; // String tracker para sa real-time search.

  @override
  Widget build(BuildContext context) {
    // Search Filter logic: 
    // Ginigamit ang '.where' para salain yung stories list base sa 'username'.
    // Ginigamit ang '.contains' para lilitaw yung user kahit part lang ng pangalan itype.
    final filteredUsers = stories.where((user) {
      final username = user['username']!.toLowerCase();
      return username.contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(hintText: "Search users...", border: InputBorder.none),
          onChanged: (val) => setState(() => _searchQuery = val), // Refresh screen habang nag-t-type.
        ),
      ),
      body: ListView.builder(
        itemCount: filteredUsers.length,
        itemBuilder: (context, index) {
          final user = filteredUsers[index];
          return ListTile(
            leading: CircleAvatar(backgroundImage: NetworkImage(user['imageUrl']!)),
            title: Text(user['username']!),
            onTap: () {},
          );
        },
      ),
    );
  }
}
