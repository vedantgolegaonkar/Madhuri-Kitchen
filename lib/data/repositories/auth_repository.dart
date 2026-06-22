import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  Future<Map<String, dynamic>?> getUser(String emailOrPhone) async {
    try {
      final querySnapshot = await _firestore.collection(_collection).get();
      final target = emailOrPhone.trim().toLowerCase();
      
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        if (data != null && data['emailOrPhone'] == target) {
          data['id'] = doc.id;
          return data;
        }
      }
    } catch (e) {
      debugPrint("Error fetching user: $e");
    }
    return null;
  }

  Future<void> createUser({
    required String id,
    required String emailOrPhone,
    required String pinHash,
  }) async {
    await _firestore.collection(_collection).doc(id).set({
      'emailOrPhone': emailOrPhone.trim().toLowerCase(),
      'pinHash': pinHash,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
