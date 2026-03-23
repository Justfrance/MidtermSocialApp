import 'package:flutter/material.dart';
import 'screens/home_page.dart';
import 'screens/reels_page.dart';
import 'screens/chat_page.dart';
import 'screens/notifications_page.dart';
import 'screens/create_post_page.dart';
import 'screens/login_page.dart';
import 'data/mock_data.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Threvia',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
          ),
          themeMode: currentMode,
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginPage(),
            '/home': (context) => const MainScreen(),
          },
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) async {
    if (index == 2) {
      final newPost = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreatePostPage()),
      );

      // Always refresh to update stories or posts
      setState(() {
        if (newPost != null) {
          posts.insert(0, newPost); // Add to global list
        }
        _selectedIndex = 0; // Go back to Home immediately to see it
      });
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ⭐ GINAMIT KO ANG UniqueKey DITO PARA MAG-REFRESH ANG FEED PAGBALIK GALING SA POST.
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomePage(key: UniqueKey()), 
          const ReelsPage(),
          const SizedBox.shrink(),
          const NotificationsPage(),
          const ChatPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.video_collection_outlined), activeIcon: Icon(Icons.video_collection_rounded), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined, size: 30), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), activeIcon: Icon(Icons.favorite), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), activeIcon: Icon(Icons.chat_bubble_rounded), label: ''),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        onTap: _onItemTapped,
      ),
    );
  }
}
