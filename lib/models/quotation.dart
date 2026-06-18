import 'package:cloud_firestore/cloud_firestore.dart';

enum InvoiceStatus {
  paid,
  unpaid,
  overdue,
}

class Quotation {
  final String id;
  final String clientName;
  final String eventId;
  final String pdfStorageUrl;
  final double totalAmount;
  final DateTime createdAt;
  final InvoiceStatus status;

  Quotation({
    required this.id,
    required this.clientName,
    required this.eventId,
    required this.pdfStorageUrl,
    required this.totalAmount,
    required this.createdAt,
    this.status = InvoiceStatus.unpaid,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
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
