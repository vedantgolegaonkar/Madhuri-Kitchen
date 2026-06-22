import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/customer.dart';

class CustomerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'customers';

  Stream<List<Customer>> getCustomers(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Customer.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> addCustomer(Customer customer) async {
    await _firestore.collection(_collection).doc(customer.id).set(customer.toMap());
  }

  Future<void> updateCustomer(Customer customer) async {
    await _firestore.collection(_collection).doc(customer.id).update(customer.toMap());
  }

  Future<void> deleteCustomer(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
