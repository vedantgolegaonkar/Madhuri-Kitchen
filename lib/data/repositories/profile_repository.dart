import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<Map<String, dynamic>?> getProfileStream(String userId) {
    return _firestore.collection('users').doc(userId).collection('settings').doc('profile').snapshots().map((doc) => doc.data());
  }

  Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(userId).collection('settings').doc('profile').set(data, SetOptions(merge: true));
  }
}
