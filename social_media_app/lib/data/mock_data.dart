// Mark's Note: Ito yung "temporary database" ko. Dito ko nilagay lahat ng info 
// para kahit mag-lipat-lipat ako ng screen, hindi nawawala yung mga in-update ko.

const String myAvatarUrl = "https://images.unsplash.com/photo-1574158622682-e40e69881006?q=80&w=500&auto=format&fit=crop";
const String sejeongAvatarUrl = "https://images.unsplash.com/photo-1511044568932-338cba0ad803?q=80&w=500&auto=format&fit=crop";

// ⭐ DITO KO SINE-SAVE YUNG PROFILE INFO KO. 
// GINAWA KONG EMPTY ANG BIO AT INTERESTS PARA IKAW NA MAG-ADD SA APP.
Map<String, dynamic> currentUserData = {
  "name": "",
  "email": "",
  "bio": "", 
  "interests": [], 
  "isPrivate": false,
  "avatarUrl": myAvatarUrl,
  "isRegistered": false, // Flag to track if user has registered
};

// Store registered credentials for validation
Map<String, String> registeredCredentials = {
  "username": "",
  "email": "",
  "password": "",
};

// List ito ng mga lilitaw sa stories bar.
List<Map<String, String>> stories = [
  {'username': 'You', 'imageUrl': myAvatarUrl}, 
  {'username': 'kim se-jeong', 'imageUrl': 'https://plus.unsplash.com/premium_photo-1677159325329-4691ee959a02?q=80&w=735&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D'},
  {'username': 'kim min-ju', 'imageUrl': 'https://images.unsplash.com/photo-1771607068123-732a746b2edd?q=80&w=500&fit=crop'},
  {'username': 'seol in-ah', 'imageUrl': 'https://images.unsplash.com/photo-1771580425735-7d7ce2419745?q=80&w=500&fit=crop'},
  {'username': 'shin eun-soo', 'imageUrl': 'https://images.unsplash.com/photo-1771749141621-cf9a4d91c14e?q=80&w=500&fit=crop'},
  {'username': 'go min-si', 'imageUrl': 'https://images.unsplash.com/photo-1771693763810-7122840a20dc?q=80&w=500&fit=crop'},
  {'username': 'jo yu-ri', 'imageUrl': 'https://plus.unsplash.com/premium_photo-1771532721737-bed1548caeb4?q=80&w=500&fit=crop'},
];

// Ito yung pinaka-main na list ng posts.
final List<Map<String, dynamic>> posts = [
  {
    "type": "text", 
    "username": "kim se-jeong", 
    "avatarUrl": "https://plus.unsplash.com/premium_photo-1677159325329-4691ee959a02?q=80&w=735&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D", 
    "content": "Annyeong! I just joined this app. Hope you all have a great day! 🐱✨", 
    "timestamp": "Feb 28 · 10:30 AM",
    "replies": [
      {
        "username": "Mark Evangelista", 
        "avatarUrl": myAvatarUrl, 
        "text": "Welcome to the app, Se-jeong!",
        "likes": 5,
        "isLiked": false,
        "replies": [] 
      }
    ], 
    "likes": 256,
    "isLiked": false
  },
  {
    "type": "image", 
    "username": "kim min-ju", 
    "avatarUrl": "https://images.unsplash.com/photo-1771607068123-732a746b2edd?q=80&w=500&fit=crop", 
    "content": "https://images.unsplash.com/photo-1533776992670-a72f4c28235e?q=80&w=765&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D", 
    "caption": "Coffee date with who?", 
    "timestamp": "Feb 20 · 9:00 AM",
    "replies": [], 
    "likes": 89,
    "isLiked": false
  },
];

// Storage para sa story reactions
Map<String, List<Map<String, dynamic>>> storyReactions = {};

// Random video links para sa Reels page.
final List<Map<String, dynamic>> reels = [
  {
    "username": "seol in-ah",
    "avatarUrl": "https://images.unsplash.com/photo-1771580425735-7d7ce2419745?q=80&w=500&fit=crop",
    "videoUrl": "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",
    "caption": "Beautiful butterfly 🦋",
    "likes": "1.2k",
    "comments": "45",
  },
  {
    "username": "kim min-ju",
    "avatarUrl": "https://images.unsplash.com/photo-1771607068123-732a746b2edd?q=80&w=500&fit=crop",
    "videoUrl": "https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4",
    "caption": "Busy bee 🐝",
    "likes": "2.5k",
    "comments": "120",
  },
];
