import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return userCredential.user;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  static Future<void> createUserProfile(String userId, String name, String avatarId) async {
    final userProfile = UserProfile(
      id: userId,
      name: name,
      avatarId: avatarId,
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(userId).set(userProfile.toMap());
  }

  static Future<UserProfile?> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      return UserProfile.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  static Future<String?> saveQuiz(Map<String, dynamic> quizData, String userId) async {
    try {
      final docRef = await _firestore.collection('quizzes').add({
        ...quizData,
        'userId': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error saving quiz: $e');
      return null;
    }
  }
}
