import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/mock_data.dart';

// ⭐ MARK'S NOTE: ETO YUNG SCREEN KUNG SAAN GUMAGAWA NG BAGONG POST.
// 💡 IMPORTANT: DITO NANGYAYARI YUNG "INPUT" NG DATA GALING SA USER.
class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  // ⭐ MARK'S NOTE: TEXT-EDITING-CONTROLLER yung gamit ko para "makuha" yung text 
  // na tinatype sa screen para ma-save natin sa listahan.
  final TextEditingController _contentController = TextEditingController();
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  bool _postAsStory = false;
  String _postType = 'post'; // 'post' or 'story'

  // Function to pick image from gallery
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    }
  }

  // 🚀 MARK'S NOTE [IMPORTANT]: ETO YUNG FUNCTION NA NAG-SA-SAVE NG POST.
  void _submitPost() {
    // Check muna kung may laman yung text field or image para hindi empty post.
    if (_contentController.text.trim().isEmpty && _selectedImage == null) return;

    if (_postType == 'story' && _selectedImage == null) {
      // Story requires image
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Story requires an image")));
      return;
    }

    // ⭐ MARK'S NOTE: GUMAGAWA AKO NG 'MAP' OBJECT PARA SA BAGONG POST. 
    final String imageContent;
    if (_selectedImage != null) {
      if (kIsWeb && _selectedImageBytes != null) {
        final mime = _selectedImage?.mimeType ?? 'image/jpeg';
        imageContent = 'data:$mime;base64,${base64Encode(_selectedImageBytes!)}';
      } else {
        imageContent = _selectedImage!.path;
      }
    } else {
      imageContent = '';
    }

    if (_postType == 'story' && _selectedImage != null) {
      // Story only
      final String storyImageContent = imageContent;
      final String username = 'You';

      final existingIndex = stories.indexWhere((s) => s['username'] == username);
      if (existingIndex >= 0) {
        stories[existingIndex]['imageUrl'] = storyImageContent;
      } else {
        stories.insert(0, {'username': username, 'imageUrl': storyImageContent});
      }
      // For story, don't navigate back with post, just close
      Navigator.pop(context);
    } else if (_postType == 'post') {
      // Post (and optionally story)
      final newPost = _selectedImage != null ? {
        "type": "image",
        "username": currentUserData["name"], // 👈 ETO YUNG PANGALAN MO NA LILITAW SA POST.
        "avatarUrl": myAvatarUrl,
        "content": imageContent,
        "caption": _contentController.text.trim().isNotEmpty ? _contentController.text : null,
        "timestamp": "Just now",
        "replies": [],
        "likes": 0,
        "isLiked": false
      } : {
        "type": "text",
        "username": currentUserData["name"], // 👈 ETO YUNG PANGALAN MO NA LILITAW SA POST.
        "avatarUrl": myAvatarUrl,
        "content": _contentController.text,
        "timestamp": "Just now",
        "replies": [],
        "likes": 0,
        "isLiked": false
      };

      // If user wants to post as story, update or add to story list.
      if (_postAsStory && _selectedImage != null) {
        final String storyImageContent = imageContent;
        final String username = 'You';

        final existingIndex = stories.indexWhere((s) => s['username'] == username);
        if (existingIndex >= 0) {
          stories[existingIndex]['imageUrl'] = storyImageContent;
        } else {
          stories.insert(0, {'username': username, 'imageUrl': storyImageContent});
        }
      }

      // 🚀 MARK'S NOTE [DATA PASSING]: GINAGAMIT KO ANG "Navigator.pop(context, newPost)"
      // PARA IBALIK YUNG DATA SA HOME PAGE. ETO YUNG PINAKA-IMPORTANTENG LOGIC DITO.
      Navigator.pop(context, newPost);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // ⭐ MARK'S NOTE: GINAWA KONG BLACK ANG BACKGROUND PARA STAND OUT YUNG WHITE TEXT.
        backgroundColor: Colors.black,
        // ⭐ MARK'S NOTE: GINAWA KONG WHITE AT BOLD YUNG "Create Post" TITLE.
        title: Text(
          _postType == 'story' ? "Create Story" : "Create Post", 
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
        ),
        // ⭐ MARK'S NOTE: GINAWA KONG WHITE YUNG BACK BUTTON LOGO.
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // ⭐ MARK'S NOTE: ETO YUNG "POST" BUTTON. GINAWA KONG WHITE PARA VISIBLE SA TABI NG TITLE.
          TextButton(
            onPressed: _submitPost,
            child: Text(
              _postType == 'story' ? "Add Story" : "Post", 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Avatar mo.
                      CircleAvatar(backgroundImage: NetworkImage(myAvatarUrl)),
                      const SizedBox(width: 15),
                      // ⭐ MARK'S NOTE: NILAGAY KO YUNG PANGALAN MO DITO PARA VISIBLE SA SCREEN.
                      Text(
                        currentUserData["name"], 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: TextField(
                      controller: _contentController,
                      maxLines: null,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: "What's on your mind?",
                        border: InputBorder.none, 
                      ),
                    ),
                  ),
                  if (_selectedImage != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: kIsWeb
                        ? Image.memory(
                            _selectedImageBytes!,
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(_selectedImage!.path),
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                    ),
                  ],
                  if (_selectedImage != null) ...[
                    const SizedBox(height: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Post Type:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<String>(
                                title: const Text('Post'),
                                value: 'post',
                                groupValue: _postType,
                                onChanged: (value) {
                                  setState(() {
                                    _postType = value!;
                                  });
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<String>(
                                title: const Text('Story'),
                                value: 'story',
                                groupValue: _postType,
                                onChanged: (value) {
                                  setState(() {
                                    _postType = value!;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        if (_postType == 'post')
                          SwitchListTile(
                            value: _postAsStory,
                            onChanged: (value) {
                              setState(() {
                                _postAsStory = value;
                              });
                            },
                            title: const Text('Also add as Story'),
                            secondary: const Icon(Icons.add_photo_alternate),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          // ⭐ MARK'S NOTE: DITO KO NILAGAY YUNG MGA ICONS PARA SA PHOTO AT VIDEO.
          const Divider(height: 1),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              children: [
                const Text("Add to your post", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                const Spacer(),
                // 📸 Photo Icon (only)
                IconButton(
                  icon: const Icon(Icons.photo_library, color: Colors.green, size: 28),
                  onPressed: _pickImage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
