import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        Text(
          "Notification Scheduler",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),

        // YEARLY NOTIFICATIONS
        ElevatedButton(
          onPressed: () =>
              NotificationService.scheduleYearlyAlert(id: 1, month: 4, day: 5),
          child: Text("Schedule April 5 Alert"),
        ),
        ElevatedButton(
          onPressed: () =>
              NotificationService.scheduleYearlyAlert(id: 2, month: 10, day: 12),
          child: Text("Schedule October 12 Alert"),
        ),

        SizedBox(height: 20),

        // WEEKLY FRIDAY NOTIFICATION
        ElevatedButton(
          onPressed: () =>
              NotificationService.scheduleWeeklyFriday(id: 3),
          child: Text("Schedule Weekly Friday Alert (15:00)"),
        ),

        SizedBox(height: 40),

        // TEST BUTTON
        ElevatedButton(
          onPressed: () async {
            await NotificationService.showTestNotification();
          },
          child: Text("Test Notification"),
        ),
      ],
    );
  }
}
