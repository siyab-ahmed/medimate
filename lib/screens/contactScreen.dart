import 'package:flutter/material.dart';
import 'package:medimate/widgets/appLogoHeader.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000080), // Navy blue background
      appBar: AppBar(
        title: const Text('Contact Us'),
        backgroundColor: Colors.amber,
        foregroundColor: Color(0xFF000080),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min, // wrap content vertically
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              AppLogoHeader(title: 'Contact Us'),
              SizedBox(height: 16),
              Text(
                'For support or feedback, please contact us at:\n\nEmail: 55051@students.riphah.edu.pk',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white, // white text for contrast
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
