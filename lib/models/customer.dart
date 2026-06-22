import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/status_chip.dart';
import 'payment_record.dart';

class Customer {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String subscriptionType;
  final StatusType status;
  final double monthlyRate;
  final double balancePending;
  final DateTime joiningDate;
  final int numberOfTiffins;
  final String address;
  final String notes;
  final List<PaymentRecord> paymentHistory;

  Customer({
    required this.id,
    this.userId = '',
    required this.name,
    required this.phone,
    required this.subscriptionType,
    required this.status,
    required this.monthlyRate,
    required this.balancePending,
    required this.joiningDate,
    required this.numberOfTiffins,
    this.address = '',
    this.notes = '',
    this.paymentHistory = const [],
  });

  Customer copyWith({
    String? id,
    String? userId,
    String? name,
    String? phone,
    String? subscriptionType,
    StatusType? status,
    double? monthlyRate,
    double? balancePending,
    DateTime? joiningDate,
    int? numberOfTiffins,
    String? address,
    String? notes,
    List<PaymentRecord>? paymentHistory,
  }) {
    return Customer(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      status: status ?? this.status,
      monthlyRate: monthlyRate ?? this.monthlyRate,
      balancePending: balancePending ?? this.balancePending,
      joiningDate: joiningDate ?? this.joiningDate,
      numberOfTiffins: numberOfTiffins ?? this.numberOfTiffins,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      paymentHistory: paymentHistory ?? this.paymentHistory,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'phone': phone,
      'subscriptionType': subscriptionType,
      'status': status.name,
      'monthlyRate': monthlyRate,
      'balancePending': balancePending,
      'joiningDate': Timestamp.fromDate(joiningDate),
      'numberOfTiffins': numberOfTiffins,
      'address': address,
      'notes': notes,
      'paymentHistory': paymentHistory.map((p) => p.toMap()).toList(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map, String id) {
    return Customer(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      subscriptionType: map['subscriptionType'] ?? '',
      status: StatusType.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => StatusType.active,
      ),
      monthlyRate: (map['monthlyRate'] ?? 0.0).toDouble(),
      balancePending: (map['balancePending'] ?? 0.0).toDouble(),
      joiningDate: (map['joiningDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      numberOfTiffins: map['numberOfTiffins'] ?? 0,
      address: map['address'] ?? '',
      notes: map['notes'] ?? '',
      paymentHistory: map['paymentHistory'] != null 
          ? (map['paymentHistory'] as List).map((p) => PaymentRecord.fromMap(p as Map<String, dynamic>)).toList()
          : [],
    );
  }
}
