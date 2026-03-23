import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import 'full_screen_image_view.dart';

// Mark's Note: Eto yung horizontal bar sa itaas ng Home page. 
// Dito lilitaw yung mga stories ng users.
class StoriesBar extends StatelessWidget {
  const StoriesBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120, // Kinuha ko lang yung saktong height para hindi malaki ang space.
      // ListView.builder: Efficient na paraan para mag-loop ng mga stories.
      child: ListView.builder(
        scrollDirection: Axis.horizontal, // Mark's Note: Ginawa kong horizontal yung scroll.
        itemCount: stories.length,
        itemBuilder: (context, index) {
          final story = stories[index];
          // StoryAvatar: Isang separate widget para sa bawat story item.
          return GestureDetector(
            onTap: () {
              // Open full screen image view for story
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FullScreenImageView(
                    post: {
                      "type": "image",
                      "username": story['username'],
                      "content": story['imageUrl'],
                      "avatarUrl": story['imageUrl'],
                      "caption": "Story",
                      "isStory": true,
                    },
                  ),
                ),
              );
            },
            child: StoryAvatar(
              username: story['username']!,
              imageUrl: story['imageUrl']!,
            ),
          );
        },
      ),
    );
  }
}

class StoryAvatar extends StatelessWidget {
  final String username;
  final String imageUrl;

  const StoryAvatar({
    super.key,
    required this.username,
    required this.imageUrl,
  });

  ImageProvider _buildStoryImageProvider(String imageUrl) {
    if (imageUrl.startsWith('http')) {
      return NetworkImage(imageUrl);
    }
    if (imageUrl.startsWith('data:')) {
      final uri = Uri.parse(imageUrl);
      final bytes = uri.data?.contentAsBytes();
      if (bytes != null) {
        return MemoryImage(bytes);
      }
    }

    if (kIsWeb) {
      return NetworkImage('https://via.placeholder.com/150');
    }

    return FileImage(File(imageUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // CircleAvatar: Pinaka-madaling gamitin para sa bilog na profile picture.
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.pink, // Border effect ng story.
            child: CircleAvatar(
              radius: 32,
              backgroundImage: _buildStoryImageProvider(imageUrl),
            ),
          ),
          const SizedBox(height: 5),
          // Username sa baba ng avatar.
          Text(username, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
