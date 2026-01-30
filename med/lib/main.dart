
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:med/pages/home/home.dart';
import 'package:med/start.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Vérifie si Firebase n'est pas déjà initialisé
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Ignore l'erreur si l'app Firebase est déjà initialisée
    // Cela empêche le crash [core/duplicate-app]
    debugPrint('Firebase déjà initialisé : $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const StartPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}
