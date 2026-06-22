import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/event.dart';

class EventRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'events';

  Stream<List<Event>> getEvents(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('eventDate')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Event.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addEvent(Event event) async {
    await _firestore.collection(_collection).doc(event.id).set(event.toMap());
  }

  Future<void> updateEvent(Event event) async {
    await _firestore.collection(_collection).doc(event.id).update(event.toMap());
  }

  Future<void> deleteEvent(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
