import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/quotation.dart';

class QuotationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'quotations';

  Stream<List<Quotation>> getQuotationsForEvent(String eventId) {
    return _firestore
        .collection(_collection)
        .where('eventId', isEqualTo: eventId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Quotation.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addQuotation(Quotation quotation) async {
    await _firestore.collection(_collection).doc(quotation.id).set(quotation.toMap());
  }

  Future<void> deleteQuotation(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
