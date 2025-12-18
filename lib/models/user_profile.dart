class UserProfile {
  final String id;
  final String username;
  final String email;
  final String about;
  final String? photoUrl;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.about,
    this.photoUrl,
  });

  // Перетворення даних з Firestore (Map) у наш об'єкт
  factory UserProfile.fromMap(Map<String, dynamic> data, String documentId) {
    return UserProfile(
      id: documentId,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      about: data['about'] ?? '',
      photoUrl: data['photoUrl'],
    );
  }

  // Перетворення нашого об'єкта в JSON для збереження
  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'about': about,
      'photoUrl': photoUrl,
    };
  }
}