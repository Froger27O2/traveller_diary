import 'package:flutter/material.dart';
import 'package:traveller_diary/features/auth/login_screen.dart';
import 'package:traveller_diary/features/auth/registration_screen.dart';
import 'package:traveller_diary/features/trips/home_screen.dart';

import 'package:firebase_analytics/firebase_analytics.dart';
class AppColors {
  static const Color background = Color(0xFF1A1A2E);
  static const Color sidebar = Color(0xFF10101D);
  static const Color card = Color(0xFF2C2C4E);
  static const Color primary = Color(0xFFFF8C00);
  static const Color text = Colors.white;
}

class AppRoutes {
  static const String login = '/';
  static const String registration = '/register';
  static const String home = '/home';
}

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);
  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      
      title: 'Traveller Diary',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),

      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: analytics),
      ],

      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.registration: (context) => const RegistrationScreen(),
        AppRoutes.home: (context) => const HomeScreen(),
      },
    );
  }
}