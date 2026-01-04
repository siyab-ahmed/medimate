import 'package:flutter/material.dart';
import 'package:medimate/widgets/appLogoHeader.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000080), // Navy blue background
      appBar: AppBar(
        title: const Text('About App'),
        backgroundColor: Colors.amber,
        foregroundColor: Color(0xFF000080),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            AppLogoHeader(title: 'About MediMate'),
            SizedBox(height: 16),
            Text(
              'MediMate helps you keep track of your medication schedules and reminds you to take them on time.\n\n'
                  'Version: 1.0.0\n'
                  'Developed by: Siyab Ahmed Khan - 55051',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white, // Ensure readability on dark background
              ),
            ),
          ],
        ),
      ),
    );
  }
}
