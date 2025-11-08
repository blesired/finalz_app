import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'package:flutter/material.dart';
import 'homepage_wrapper.dart';

void main() async {
  try {
    print('Starting app initialization...');
    WidgetsFlutterBinding.ensureInitialized();
    print('Flutter binding initialized');

    print('Initializing Firebase with options:');
    print('Project ID: ${DefaultFirebaseOptions.currentPlatform.projectId}');
    print('API Key: ${DefaultFirebaseOptions.currentPlatform.apiKey}');

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');

    runApp(const BorrowedItemsTrackerApp());
  } catch (e) {
    print('Error during initialization: $e');
  }
}

class BorrowedItemsTrackerApp extends StatelessWidget {
  const BorrowedItemsTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Borrowed Items Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1E4BA9),
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomepageWrapper(),
      },
    );
  }
}
