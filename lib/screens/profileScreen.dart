import 'package:flutter/material.dart';
import 'package:medimate/widgets/appLogoHeader.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000080), // Navy blue background
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.amber,
        foregroundColor: const Color(0xFF000080),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              AppLogoHeader(title: 'Your Profile'),
              SizedBox(height: 16),
              Text(
                'Profile information is stored locally on this device.',
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Text(
                'You can extend this screen later with preferences or app settings.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
