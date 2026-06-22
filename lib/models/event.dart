import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/status_chip.dart';

class Event {
  final String id;
  final String userId;
  final String eventName;
  final String clientName;
  final String mobileNumber;
  final DateTime eventDate;
  final DateTime endTime;
  final String notes;
  final int guestCount;
  final String venue;
  final String eventType;
  final StatusType status;
  final double budget;
  final double advancePaid;

  final String? deviceCalendarEventId;

  Event({
    required this.id,
    this.userId = '',
    required this.eventName,
    this.clientName = 'Unknown',
    this.mobileNumber = '',
    required this.eventDate,
    required this.endTime,
    this.notes = '',
    required this.guestCount,
    required this.venue,
    required this.eventType,
    required this.status,
    required this.budget,
    required this.advancePaid,
    this.deviceCalendarEventId,
  });

  double get balancePending => budget - advancePaid;

  int get daysRemaining {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final evDate = DateTime(eventDate.year, eventDate.month, eventDate.day);
    return evDate.difference(today).inDays;
  }

  Event copyWith({
    String? id,
    String? userId,
    String? eventName,
    String? clientName,
    String? mobileNumber,
    DateTime? eventDate,
    DateTime? endTime,
    String? notes,
    int? guestCount,
    String? venue,
    String? eventType,
    StatusType? status,
    double? budget,
    double? advancePaid,
    String? deviceCalendarEventId,
  }) {
    return Event(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      eventName: eventName ?? this.eventName,
      clientName: clientName ?? this.clientName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      eventDate: eventDate ?? this.eventDate,
      endTime: endTime ?? this.endTime,
      notes: notes ?? this.notes,
      guestCount: guestCount ?? this.guestCount,
      venue: venue ?? this.venue,
      eventType: eventType ?? this.eventType,
      status: status ?? this.status,
      budget: budget ?? this.budget,
      advancePaid: advancePaid ?? this.advancePaid,
      deviceCalendarEventId: deviceCalendarEventId ?? this.deviceCalendarEventId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'eventName': eventName,
      'clientName': clientName,
      'mobileNumber': mobileNumber,
      'eventDate': Timestamp.fromDate(eventDate),
      'endTime': Timestamp.fromDate(endTime),
      'notes': notes,
      'guestCount': guestCount,
      'venue': venue,
      'eventType': eventType,
      'status': status.name,
      'budget': budget,
      'advancePaid': advancePaid,
      'deviceCalendarEventId': deviceCalendarEventId,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map, String id) {
    return Event(
      id: id,
      userId: map['userId'] ?? '',
      eventName: map['eventName'] ?? '',
      clientName: map['clientName'] ?? '',
      mobileNumber: map['mobileNumber'] ?? '',
      eventDate: (map['eventDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (map['endTime'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 4)),
      notes: map['notes'] ?? '',
      guestCount: map['guestCount'] ?? 0,
      venue: map['venue'] ?? '',
      eventType: map['eventType'] ?? '',
      status: StatusType.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => StatusType.pending,
      ),
      budget: (map['budget'] ?? 0.0).toDouble(),
      advancePaid: (map['advancePaid'] ?? 0.0).toDouble(),
      deviceCalendarEventId: map['deviceCalendarEventId'],
    );
  }
}
