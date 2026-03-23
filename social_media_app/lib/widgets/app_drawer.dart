import 'package:flutter/material.dart';
import '../main.dart';
import '../screens/profile_page.dart';
import '../data/mock_data.dart';

// ⭐ ETO YUNG MENU NA LUMALABAS SA GILID (BURGER MENU).
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // ⭐ CUSTOM DRAWER HEADER PARA SA PANGALAN AT EMAIL MO.
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.black),
            currentAccountPicture: CircleAvatar(
              backgroundImage: NetworkImage(currentUserData["avatarUrl"] ?? myAvatarUrl),
            ),
            accountName: Text(
              currentUserData["name"] ?? "User", 
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)
            ),
            accountEmail: Text(currentUserData["email"] ?? "user@gmail.com"),
          ),

          // ⭐ MGA MENU ITEMS (MAGKAKASAMA NA SILA DITO).
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text("My Profile"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
            },
          ),
          
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Settings opened")));
            },
          ),

          // ⭐ DARK MODE SWITCH NA KASAMA SA LISTAHAN.
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeNotifier,
            builder: (_, currentMode, __) {
              return ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(currentMode == ThemeMode.dark ? "Light Mode" : "Dark Mode"),
                trailing: Switch(
                  value: currentMode == ThemeMode.dark,
                  onChanged: (val) {
                    themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                  },
                ),
              );
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
