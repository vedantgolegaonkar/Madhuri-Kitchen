import 'package:cloud_firestore/cloud_firestore.dart';

/// Type of Notification
enum NotificationType {
  paymentDue,
  paymentOverdue,
  eventReminder,
  eventConflict,
  calendarSyncFailure,
  customerCreated,
  customerEdited,
  eventCreated,
  eventEdited,
}

/// Notification Model for Firestore
class AppNotification {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final bool isRead;
  final String? relatedId; // Event ID or Customer ID

  AppNotification({
    required this.id,
    this.userId = '',
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    this.isRead = false,
    this.relatedId,
  });

  AppNotification copyWith({
    bool? isRead,
  }) {
    return AppNotification(
      id: id,
      userId: userId,
      type: type,
      title: title,
      description: description,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'title': title,
      'description': description,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'relatedId': relatedId,
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map, String id) {
    return AppNotification(
      id: id,
      userId: map['userId'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => NotificationType.eventReminder,
      ),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      isRead: map['isRead'] ?? false,
      relatedId: map['relatedId'],
    );
  }
}
