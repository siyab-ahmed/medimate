import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:medimate/providers/theme_provider.dart';
import 'package:medimate/screens/reminder_list_screen.dart';
import 'package:medimate/services/notificationService.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local notifications only
  await NotificationService().init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MediMateApp(),
    ),
  );
}

class MediMateApp extends StatelessWidget {
  const MediMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'MediMate',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const ReminderListScreen(),
    );
  }
}
