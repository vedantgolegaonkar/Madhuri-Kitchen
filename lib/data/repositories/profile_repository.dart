import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'settings';
  final String _document = 'profile';

  Stream<Map<String, dynamic>?> getProfileStream() {
    return _firestore.collection(_collection).doc(_document).snapshots().map((doc) => doc.data());
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    await _firestore.collection(_collection).doc(_document).set(data, SetOptions(merge: true));
  }
}
