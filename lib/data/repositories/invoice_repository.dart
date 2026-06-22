import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/quotation.dart';

class InvoiceRepository {
  final CollectionReference _invoicesCollection =
      FirebaseFirestore.instance.collection('invoices');

  /// Fetches a real-time stream of all invoices/quotations.
  Stream<List<Quotation>> getInvoices(String userId) {
    return _invoicesCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) {
        return Quotation.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Adds a new invoice to Firestore.
  Future<void> addInvoice(Quotation invoice) async {
    await _invoicesCollection.doc(invoice.id).set(invoice.toMap());
  }

  /// Updates an existing invoice in Firestore.
  Future<void> updateInvoice(Quotation invoice) async {
    await _invoicesCollection.doc(invoice.id).update(invoice.toMap());
  }

  /// Deletes an invoice from Firestore.
  Future<void> deleteInvoice(String id) async {
    await _invoicesCollection.doc(id).delete();
  }
}
