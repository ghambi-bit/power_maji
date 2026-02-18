import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/main/main_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async  {
  WidgetsFlutterBinding.ensureInitialized();

    await Supabase.initialize(
    url: 'https://zjuokqfdaxtlvvbqkphf.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpqdW9rcWZkYXh0bHZ2YnFrcGhmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTgwOTU2NTksImV4cCI6MjA3MzY3MTY1OX0.xAE4l3EfPR6EpW-INj6VPEbOIc2FML-SUmLncch7QHw',
  );
  runApp(  const PowerMajiApp());
}

class PowerMajiApp extends StatelessWidget {
  const PowerMajiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PowerMaji',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignupScreen(),
        '/main': (context) => MainScreen(),
      },
    );
  }
}