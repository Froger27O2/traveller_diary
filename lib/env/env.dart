import 'package:envied/envied.dart';

part 'env.g.dart'; 

// Клас для Production
@Envied(path: '.env.prod', obfuscate: true)
abstract class Env {
  @EnviedField(varName: 'SUPABASE_URL')
  // Змінюємо const на final, бо використовується obfuscate: true
  static final String supabaseUrl = _Env.supabaseUrl;

  @EnviedField(varName: 'SUPABASE_ANON_KEY')
  static final String supabaseAnonKey = _Env.supabaseAnonKey;
  
  @EnviedField(varName: 'FIREBASE_API_KEY')
  static final String firebaseApiKey = _Env.firebaseApiKey;
}

// Клас для Development
@Envied(path: '.env.dev', obfuscate: true)
abstract class EnvDev {
  @EnviedField(varName: 'SUPABASE_URL')
  // Тут також змінюємо const на final
  static final String supabaseUrl = _EnvDev.supabaseUrl;

  @EnviedField(varName: 'SUPABASE_ANON_KEY')
  static final String supabaseAnonKey = _EnvDev.supabaseAnonKey;
  
  @EnviedField(varName: 'FIREBASE_API_KEY')
  static final String firebaseApiKey = _EnvDev.firebaseApiKey;
}