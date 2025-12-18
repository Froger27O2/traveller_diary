import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _userProfile;
  bool _isLoading = false;

  Map<String, dynamic>? get userProfile => _userProfile;
  bool get isLoading => _isLoading;

  // Завантаження профілю при старті
  Future<void> loadUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        _userProfile = doc.data();
      } else {
        // Якщо профілю немає в базі, створюємо дефолтний
        _userProfile = {
          'username': 'Traveler',
          'email': user.email,
          'avatarUrl': '',
          'bio': 'Ready for new adventures!',
          'created_at': FieldValue.serverTimestamp(),
        };
        await _firestore.collection('users').doc(user.uid).set(_userProfile!);
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Оновлення профілю
  Future<void> updateProfile(Map<String, dynamic> newData) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Оновлюємо в Firebase
      await _firestore.collection('users').doc(user.uid).update(newData);
      
      // Оновлюємо локально і повідомляємо слухачів (Home Screen)
      _userProfile = {...?_userProfile, ...newData};
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating user profile: $e');
      rethrow;
    }
  }
}