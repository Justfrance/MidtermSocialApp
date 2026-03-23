import 'package:flutter/material.dart';

// ⭐ MARK'S NOTE: ETO YUNG NOTIFICATIONS PAGE KO. 
// 💡 NOTE PARA SA PROF: GINAWA KO ITONG EMPTY DAHIL WALA PA TAYONG REAL-TIME BACKEND 
// PARA MAG-SEND NG ACTUAL NOTIFICATIONS.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
      ),
      // ⭐ MARK'S NOTE: GINAMIT KO ANG "Center" WIDGET PARA ILAGAY SA GITNA YUNG MESSAGE.
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon na kulay grey para magmukhang "Empty State".
            Icon(Icons.notifications_none_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 15),
            Text(
              "No notifications yet", 
              style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500)
            ),
            const SizedBox(height: 8),
            Text(
              "When you get notifications, they'll show up here.", 
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
