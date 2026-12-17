import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: Icon(Icons.notifications_outlined, color: Color(0xFF1265E8)),
              title: Text('Workout reminders'),
              subtitle: Text('Reminder settings will be available here.'),
            ),
          ),
          SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 0,
            child: ListTile(
              leading: Icon(Icons.info_outline, color: Color(0xFF1265E8)),
              title: Text('About'),
              subtitle: Text('Gym Workout'),
            ),
          ),
        ],
      ),
    );
  }
}
