import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Приймаємо байти (Uint8List), бо це працює і на Web, і на Mobile
  Future<String?> uploadImage(Uint8List fileBytes, String path) async {
    try {
      // Використовуємо uploadBinary для завантаження байтів
      await _supabase.storage.from('images').uploadBinary(
        path,
        fileBytes,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
      );

      final imageUrl = _supabase.storage.from('images').getPublicUrl(path);
      return imageUrl;
    } catch (e) {
      print('Storage Upload Error: $e');
      // Якщо файл вже існує, просто повертаємо посилання
      try {
         return _supabase.storage.from('images').getPublicUrl(path);
      } catch (_) {
        return null;
      }
    }
  }
}