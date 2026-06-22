import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  Future<Map<String, dynamic>?> getUser(String emailOrPhone) async {
    final querySnapshot = await _firestore
        .collection(_collection)
        .where('emailOrPhone', isEqualTo: emailOrPhone.trim().toLowerCase())
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final doc = querySnapshot.docs.first;
      final data = doc.data();
      data['id'] = doc.id;
      return data;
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
