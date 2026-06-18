import 'package:flutter/material.dart';
import 'dart:async';
import '../../widgets/status_chip.dart';
import '../../models/customer.dart';
import '../../models/event.dart';
import '../../models/payment_record.dart';
import '../../data/repositories/customer_repository.dart';
import '../../data/repositories/event_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/invoice_repository.dart';

import '../../models/app_notification.dart';
import '../../models/quotation.dart';

export '../../models/customer.dart';
export '../../models/event.dart';
export '../../models/app_notification.dart';
export '../../models/quotation.dart';

/// Reports Metrics Container
class ReportsMetrics {
  final double expectedRevenue;
  final double collectedRevenue;
  final double pendingRevenue;
  final double tiffinRevenue;
  final double eventRevenue;
  final List<Customer> topCustomers;
  final List<Event> completedEvents;

  ReportsMetrics({
    required this.expectedRevenue,
    required this.collectedRevenue,
    required this.pendingRevenue,
    required this.tiffinRevenue,
    required this.eventRevenue,
    required this.topCustomers,
    required this.completedEvents,
  });
}


/// Reminder Model representing tasks/to-dos.
class Reminder {
  final String id;
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isCompleted;

  Reminder({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.isCompleted = false,
  });

  Reminder copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? time,
    IconData? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
    bool? isCompleted,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBackgroundColor: iconBackgroundColor ?? this.iconBackgroundColor,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Centralized state container for the application.
class AppState extends ChangeNotifier {
  // --- Notifications Database ---
  List<AppNotification> _notifications = [];

  // --- Customer Database ---
  List<Customer> _customers = [];

  // --- Event Database ---
  List<Event> _events = [];

  // --- Invoices Database ---
  List<Quotation> _invoices = [];
  List<Quotation> get invoices => List.unmodifiable(_invoices);

  final CustomerRepository _customerRepo = CustomerRepository();
  final EventRepository _eventRepo = EventRepository();
  final NotificationRepository _notificationRepo = NotificationRepository();
  final InvoiceRepository _invoiceRepo = InvoiceRepository();
  
  StreamSubscription? _customerSub;
  StreamSubscription? _eventSub;
  StreamSubscription? _notificationSub;
  StreamSubscription? _invoiceSub;

  AppState() {
    _customerSub = _customerRepo.getCustomers().listen((data) {
      _customers = data;
      notifyListeners();
    });
    _eventSub = _eventRepo.getEvents().listen((data) {
      _events = data;
      notifyListeners();
    });
    _notificationSub = _notificationRepo.getRecentNotifications().listen((data) {
      _notifications = data;
      notifyListeners();
    });
    _invoiceSub = _invoiceRepo.getInvoices().listen((data) {
      _invoices = data;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _customerSub?.cancel();
    _eventSub?.cancel();
    _notificationSub?.cancel();
    _invoiceSub?.cancel();
    super.dispose();
  }

  // --- Reminder Database ---
  final List<Reminder> _reminders = [
    Reminder(
      id: 'r1',
      title: 'Collect payment from Rajesh',
      subtitle: 'Tiffin subscription — ₹4,500 due',
      time: '10:00 AM',
      icon: Icons.payments_outlined,
      iconColor: const Color(0xFFF59E0B),
      iconBackgroundColor: const Color(0xFFFEF3C7),
    ),
    Reminder(
      id: 'r2',
      title: 'Sharma Wedding menu finalize',
      subtitle: 'Confirm menu with client before Jun 20',
      time: 'Jun 20',
      icon: Icons.restaurant_menu_rounded,
      iconColor: const Color(0xFFEF4444),
      iconBackgroundColor: const Color(0xFFFEE2E2),
    ),
    Reminder(
      id: 'r3',
      title: 'Purchase vegetables for tomorrow',
      subtitle: 'Sabzi Mandi — check stock list',
      time: '6:00 PM',
      icon: Icons.shopping_cart_outlined,
      iconColor: const Color(0xFF22C55E),
      iconBackgroundColor: const Color(0xFFDCFCE7),
    ),
  ];

  // --- Getters ---
  List<Customer> get customers => List.unmodifiable(_customers);
  List<Event> get events => List.unmodifiable(_events);
  List<Reminder> get reminders => _reminders.where((r) => !r.isCompleted).toList();

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      final notif = _notifications[index].copyWith(isRead: true);
      _notificationRepo.updateNotification(notif);
    }
  }

  void markAllNotificationsRead() {
    _notificationRepo.markAllAsRead();
  }

  // --- Today's Tiffins Count ---
  int get lunchTiffinCount {
    return _customers
        .where((c) =>
            c.status == StatusType.active &&
            (c.subscriptionType == 'Lunch Only' || c.subscriptionType == 'Full Day Tiffin'))
        .length;
  }

  int get dinnerTiffinCount {
    return _customers
        .where((c) =>
            c.status == StatusType.active &&
            (c.subscriptionType == 'Dinner Only' || c.subscriptionType == 'Full Day Tiffin'))
        .length;
  }

  int get bothTiffinCount {
    return _customers
        .where((c) =>
            c.status == StatusType.active &&
            c.subscriptionType == 'Full Day Tiffin')
        .length;
  }

  int get totalActiveTiffins {
    return _customers.where((c) => c.status == StatusType.active).length;
  }

  // --- Outstanding Payments ---
  double get customerPendingTotal {
    return _customers.fold(0.0, (sum, c) => sum + c.balancePending);
  }

  double get eventPendingTotal {
    return _events
        .where((e) => e.status != StatusType.cancelled)
        .fold(0.0, (sum, e) => sum + e.balancePending);
  }

  double get totalOutstanding => customerPendingTotal + eventPendingTotal;

  // --- Operations ---
  void addCustomer(Customer customer) {
    _customerRepo.addCustomer(customer);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.customerCreated,
      title: 'New Customer Added',
      description: '${customer.name} has been added as a customer.',
      timestamp: DateTime.now(),
      relatedId: customer.id,
    ));
  }

  void updateCustomer(Customer updatedCustomer) {
    _customerRepo.updateCustomer(updatedCustomer);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.customerEdited,
      title: 'Customer Updated',
      description: 'Details for ${updatedCustomer.name} were updated.',
      timestamp: DateTime.now(),
      relatedId: updatedCustomer.id,
    ));
  }

  void recordCustomerPayment(String id, double amount) {
    final customer = _customers.firstWhere((c) => c.id == id);
    final newBalance = (customer.balancePending - amount).clamp(0.0, double.infinity);
    
    final payment = PaymentRecord(
      id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      date: DateTime.now(),
      description: 'Collected partial/full payment',
    );
    
    final updatedHistory = List<PaymentRecord>.from(customer.paymentHistory)..add(payment);

    _customerRepo.updateCustomer(customer.copyWith(
      balancePending: newBalance,
      paymentHistory: updatedHistory,
    ));
  }

  void updateCustomerStatus(String id, StatusType newStatus) {
    final customer = _customers.firstWhere((c) => c.id == id);
    _customerRepo.updateCustomer(customer.copyWith(status: newStatus));
  }

  void clearCustomerBalance(String id) {
    final customer = _customers.firstWhere((c) => c.id == id);
    _customerRepo.updateCustomer(customer.copyWith(balancePending: 0.0));
  }

  void addEvent(Event event) {
    _eventRepo.addEvent(event);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.eventCreated,
      title: 'New Event Scheduled',
      description: '${event.eventName} was added to the calendar.',
      timestamp: DateTime.now(),
      relatedId: event.id,
    ));
  }

  void updateEvent(Event updatedEvent) {
    _eventRepo.updateEvent(updatedEvent);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.eventEdited,
      title: 'Event Updated',
      description: '${updatedEvent.eventName} details were updated.',
      timestamp: DateTime.now(),
      relatedId: updatedEvent.id,
    ));
  }

  void updateEventStatus(String id, StatusType newStatus) {
    final event = _events.firstWhere((e) => e.id == id);
    _eventRepo.updateEvent(event.copyWith(status: newStatus));
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.eventEdited,
      title: 'Event Status Changed',
      description: '${event.eventName} status changed to ${newStatus.name}.',
      timestamp: DateTime.now(),
      relatedId: event.id,
    ));
  }

  void recordEventPayment(String id, double amount) {
    final event = _events.firstWhere((e) => e.id == id);
    _eventRepo.updateEvent(event.copyWith(
      advancePaid: event.advancePaid + amount,
    ));
  }

  void addInvoice(Quotation invoice) {
    _invoiceRepo.addInvoice(invoice);
  }

  void deleteEvent(String id) {
    _eventRepo.deleteEvent(id);
  }

  /// Checks if the given time slot overlaps with any confirmed or pending events.
  bool isEventTimeAvailable(DateTime start, DateTime end, {String? excludeEventId}) {
    for (final evt in _events) {
      if (excludeEventId != null && evt.id == excludeEventId) continue;
      if (evt.status == StatusType.cancelled) continue;

      // Check overlap: Event A overlaps Event B if A.start < B.end AND A.end > B.start
      if (start.isBefore(evt.endTime) && end.isAfter(evt.eventDate)) {
        return false;
      }
    }
    return true;
  }

  /// Returns events mapped by their date (ignoring time) for calendar view.
  Map<DateTime, List<Event>> get eventsByDate {
    final Map<DateTime, List<Event>> map = {};
    for (final event in _events) {
      final date = DateTime(event.eventDate.year, event.eventDate.month, event.eventDate.day);
      if (map[date] == null) {
        map[date] = [];
      }
      map[date]!.add(event);
    }
    return map;
  }

  /// Returns metrics for a specific month for the calendar summary card.
  Map<String, dynamic> getCalendarMetrics(DateTime month) {
    int totalEvents = 0;
    int completedEvents = 0;
    double expectedRevenue = 0.0;
    double pendingCollection = 0.0;

    for (final event in _events) {
      if (event.eventDate.year == month.year && event.eventDate.month == month.month) {
        if (event.status != StatusType.cancelled) {
          totalEvents++;
          expectedRevenue += event.budget;
          pendingCollection += event.balancePending;
          if (event.status == StatusType.completed) {
            completedEvents++;
          }
        }
      }
    }

    return {
      'totalEvents': totalEvents,
      'expectedRevenue': expectedRevenue,
      'pendingCollection': pendingCollection,
      'completedEvents': completedEvents,
    };
  }

  void toggleReminder(String id) {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index != -1) {
      _reminders[index] = _reminders[index].copyWith(isCompleted: true);
      notifyListeners();
    }
  }

  List<Event> getEventsForDate(DateTime date) {
    return _events.where((e) {
      return e.eventDate.year == date.year &&
          e.eventDate.month == date.month &&
          e.eventDate.day == date.day &&
          e.status != StatusType.cancelled;
    }).toList();
  }

  ReportsMetrics getReportsMetrics(DateTime startDate, DateTime endDate) {
    double tiffinRev = 0;
    for (final c in _customers) {
      if (c.status == StatusType.active) {
        tiffinRev += c.monthlyRate;
      }
    }

    double eventRev = 0;
    double expectedRev = tiffinRev;
    double collectedRev = 0;
    double pendingRev = 0;

    List<Event> compEvents = [];

    for (final e in _events) {
      if (e.eventDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
          e.eventDate.isBefore(endDate.add(const Duration(days: 1)))) {
        if (e.status != StatusType.cancelled) {
          eventRev += e.budget;
          expectedRev += e.budget;
          collectedRev += e.advancePaid;
          pendingRev += e.balancePending;
          
          if (e.status == StatusType.completed) {
            compEvents.add(e);
          }
        }
      }
    }

    // For customers, add their balances to pending
    for (final c in _customers) {
      pendingRev += c.balancePending;
      collectedRev += (c.monthlyRate - c.balancePending).clamp(0.0, double.infinity);
    }

    // Sort top customers by rate
    final sortedCustomers = List<Customer>.from(_customers)
      ..sort((a, b) => b.monthlyRate.compareTo(a.monthlyRate));

    return ReportsMetrics(
      expectedRevenue: expectedRev,
      collectedRevenue: collectedRev,
      pendingRevenue: pendingRev,
      tiffinRevenue: tiffinRev,
      eventRevenue: eventRev,
      topCustomers: sortedCustomers.take(5).toList(),
      completedEvents: compEvents,
    );
  }
}
