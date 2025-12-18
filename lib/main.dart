import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';

import 'package:traveller_diary/app.dart';
import 'package:traveller_diary/firebase_options.dart';
import 'package:traveller_diary/features/trips/trips_provider.dart';
import 'package:traveller_diary/features/auth/user_provider.dart';

// URL та ключ Supabase, які раніше були у .env.prod
// Це пряме підключення, яке гарантовано працює
const String SUPABASE_URL = 'https://vmlpvdyteirobydcnkpx.supabase.co';
const String SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZtbHB2ZHl0ZWlyb2J5ZGNua3B4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU0OTM4MjYsImV4cCI6MjA4MTA2OTgyNn0.dDTlrahG-sIEnVXF3onuYGRnisz8ykb6UkZM9Wd6B8M';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Ініціалізація Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Ініціалізація Supabase
  await Supabase.initialize(
    url: SUPABASE_URL,
    anonKey: SUPABASE_ANON_KEY,
  );

  // 3. Запуск додатка
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripsProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const App(),
    ),
  );
}