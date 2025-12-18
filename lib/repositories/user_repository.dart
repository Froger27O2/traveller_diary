import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class UserRepository {
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  // Отримати дані профілю
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return UserProfile.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Firestore Get Error: $e');
      rethrow;
    }
  }

  // Зберегти/Оновити дані
  Future<void> saveUserProfile(UserProfile user) async {
    try {
      await _usersCollection.doc(user.id).set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      print('Firestore Save Error: $e');
      rethrow;
    }
  }
}