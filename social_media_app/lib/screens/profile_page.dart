import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../widgets/post_widget.dart';

//DITO LUMALABAS YUNG SARILI KONG INFO AT YUNG MGA POSTS NA GINAWA KO LANG.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  //PARA MAG-EDIT NG PROFILE.
  void _editProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          currentName: currentUserData["name"],
          currentBio: currentUserData["bio"],
          currentInterests: List<String>.from(currentUserData["interests"]),
          currentPrivacy: currentUserData["isPrivate"],
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        currentUserData["name"] = result['name'];
        currentUserData["bio"] = result['bio'];
        currentUserData["interests"] = List<String>.from(result['interests']);
        currentUserData["isPrivate"] = result['isPrivate'];
      });
    }
  }

  //Function to remove post and at the same time is make it refresh the ui.
  void _deletePost(Map<String, dynamic> post) {
    setState(() {
      posts.remove(post);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Post removed successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userPosts = posts.where((p) => p["username"] == currentUserData["name"] || p["username"] == "You").toList();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(currentUserData["name"], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(
                      currentUserData["bio"].isEmpty ? "No bio yet." : currentUserData["bio"],
                      style: TextStyle(fontSize: 14, color: isDarkMode ? Colors.white70 : Colors.black87),
                    ),
                    const SizedBox(height: 10),
                    if (currentUserData["interests"].isNotEmpty)
                      Wrap(
                        spacing: 8,
                        children: (currentUserData["interests"] as List)
                            .map((interest) => Chip(
                                  label: Text(interest, style: const TextStyle(fontSize: 12)),
                                  backgroundColor: Colors.deepPurple.withOpacity(0.1),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ))
                            .toList(),
                      ),
                  ],
                ),
              ),
              CircleAvatar(radius: 40, backgroundImage: NetworkImage(currentUserData["avatarUrl"])),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ProfileStat(label: "Posts", count: userPosts.length.toString()),
              const ProfileStat(label: "Followers", count: "1.2k"),
              const ProfileStat(label: "Following", count: "348"),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _editProfile,
                  child: Text("Edit Profile", style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  child: Text("Share Profile", style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Text("My Posts", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (userPosts.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Text("No posts yet.")))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: userPosts.length,
              itemBuilder: (context, index) {
                final post = userPosts[index];
                return PostWidget(
                  post: post,
                  showOptions: true, 
                  onDelete: () => _deletePost(post),
                );
              },
            ),
        ],
      ),
    );
  }
}

class ProfileStat extends StatelessWidget {
  final String label;
  final String count;
  const ProfileStat({super.key, required this.label, required this.count});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final String currentName;
  final String currentBio;
  final List<String> currentInterests;
  final bool currentPrivacy;

  const EditProfileScreen({super.key, required this.currentName, required this.currentBio, required this.currentInterests, required this.currentPrivacy});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _interestController; 
  late List<String> _interests;
  late bool _isPrivate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _bioController = TextEditingController(text: widget.currentBio);
    _interestController = TextEditingController();
    _interests = List<String>.from(widget.currentInterests);
    _isPrivate = widget.currentPrivacy;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _interestController.dispose();
    super.dispose();
  }

  void _addInterest() {
    final text = _interestController.text.trim();
    if (text.isNotEmpty && !_interests.contains(text)) {
      setState(() {
        _interests.add(text);
        _interestController.clear();
      });
    }
  }

  void _saveProfile() {
    Navigator.pop(context, {
      'name': _nameController.text,
      'bio': _bioController.text,
      'interests': _interests,
      'isPrivate': _isPrivate,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        actions: [IconButton(icon: const Icon(Icons.check), onPressed: _saveProfile)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController, 
            decoration: const InputDecoration(labelText: "Name", border: UnderlineInputBorder())
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _bioController, 
            decoration: const InputDecoration(labelText: "Bio", border: UnderlineInputBorder()), 
            maxLines: 3
          ),
          const SizedBox(height: 30),
          
          // ⭐ INTERESTS SECTION (CLEAN UI)
          const Text("Interests", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _interestController,
            decoration: InputDecoration(
              hintText: "Add an interest...",
              suffixIcon: IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.deepPurple),
                onPressed: _addInterest,
              ),
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15),
            ),
            onSubmitted: (_) => _addInterest(),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ..._interests.map((interest) => Chip(
                    label: Text(interest, style: const TextStyle(fontSize: 13)),
                    onDeleted: () => setState(() => _interests.remove(interest)),
                    deleteIconColor: Colors.redAccent,
                    backgroundColor: Colors.grey[200],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  )),
            ],
          ),
          
          const Divider(height: 50),
          SwitchListTile(
            title: const Text("Private Profile"),
            subtitle: const Text("Only followers can see your posts."),
            value: _isPrivate,
            onChanged: (v) => setState(() => _isPrivate = v),
          ),
        ],
      ),
    );
  }
}
