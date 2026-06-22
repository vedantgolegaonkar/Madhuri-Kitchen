import 'package:cloud_firestore/cloud_firestore.dart';

enum InvoiceStatus {
  paid,
  unpaid,
  overdue,
}

class Quotation {
  final String id;
  final String userId;
  final String clientName;
  final String eventId;
  final String pdfStorageUrl;
  final double totalAmount;
  final DateTime createdAt;
  final InvoiceStatus status;

  Quotation({
    required this.id,
    this.userId = '',
    required this.clientName,
    required this.eventId,
    required this.pdfStorageUrl,
    required this.totalAmount,
    required this.createdAt,
    this.status = InvoiceStatus.unpaid,
  });

  Quotation copyWith({
    String? id,
    String? userId,
    String? clientName,
    String? eventId,
    String? pdfStorageUrl,
    double? totalAmount,
    DateTime? createdAt,
    InvoiceStatus? status,
  }) {
    return Quotation(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      clientName: clientName ?? this.clientName,
      eventId: eventId ?? this.eventId,
      pdfStorageUrl: pdfStorageUrl ?? this.pdfStorageUrl,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'clientName': clientName,
      'eventId': eventId,
      'pdfStorageUrl': pdfStorageUrl,
      'totalAmount': totalAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status.name,
    };
  }

  factory Quotation.fromMap(Map<String, dynamic> map, String id) {
    return Quotation(
      id: id,
      userId: map['userId'] ?? '',
      clientName: map['clientName'] ?? 'Unknown Client',
      eventId: map['eventId'] ?? '',
      pdfStorageUrl: map['pdfStorageUrl'] ?? '',
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: InvoiceStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => InvoiceStatus.unpaid,
      ),
    );
  }
}
