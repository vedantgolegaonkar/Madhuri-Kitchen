import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/app_notification.dart';

class NotificationRepository {
  final CollectionReference _notificationsCollection =
      FirebaseFirestore.instance.collection('notifications');

  /// Fetches real-time notifications created within the last 24 hours.
  Stream<List<AppNotification>> getRecentNotifications(String userId) {
    final oneDayAgo = DateTime.now().subtract(const Duration(days: 1));
    return _notificationsCollection
        .where('userId', isEqualTo: userId)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(oneDayAgo))
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) {
        return AppNotification.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return list;
    });
  }

  /// Adds a new notification to Firestore.
  Future<void> addNotification(AppNotification notification) async {
    // Generate a unique ID if not provided, though typically we might let Firestore generate it
    // For now we use the ID generated from AppState
    await _notificationsCollection.doc(notification.id).set(notification.toMap());
  }

  /// Updates an existing notification (e.g., to mark as read).
  Future<void> updateNotification(AppNotification notification) async {
    await _notificationsCollection.doc(notification.id).update(notification.toMap());
  }

  /// Marks all notifications as read for a user.
  Future<void> markAllAsRead(String userId) async {
    final snapshot = await _notificationsCollection
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    
    await batch.commit();
  }
}
