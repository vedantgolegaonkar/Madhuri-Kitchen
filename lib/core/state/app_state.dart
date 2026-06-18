import 'package:flutter/material.dart';
import '../../widgets/status_chip.dart';

/// Type of Notification
enum NotificationType {
  paymentDue,
  paymentOverdue,
  eventReminder,
  eventConflict,
  calendarSyncFailure,
}

/// Notification Model
class AppNotification {
  final String id;
  final NotificationType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final bool isRead;
  final String? relatedId; // Event ID or Customer ID

  AppNotification({
    required this.id,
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
      type: type,
      title: title,
      description: description,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId,
    );
  }
}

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

/// Customer Model representing tiffin subscribers.
class Customer {
  final String id;
  final String name;
  final String phone;
  final String subscriptionType; // 'Lunch Only', 'Dinner Only', 'Full Day Tiffin', 'None'
  final StatusType status;
  final double monthlyRate;
  final double balancePending;
  final DateTime joiningDate;
  final int numberOfTiffins;
  final String address;
  final String notes;

  Customer({
    required this.id,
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
  });

  Customer copyWith({
    String? id,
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
  }) {
    return Customer(
      id: id ?? this.id,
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
    );
  }
}

/// Event Model representing catering events.
class Event {
  final String id;
  final String eventName;
  final String clientName;
  final String mobileNumber;
  final DateTime eventDate;
  final DateTime endTime;
  final String notes;
  final int guestCount;
  final String venue;
  final String eventType; // 'Wedding', 'Birthday', 'Corporate', 'Anniversary', 'Other'
  final StatusType status;
  final double budget;
  final double advancePaid;

  Event({
    required this.id,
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
  });

  double get balancePending => budget - advancePaid;

  int get daysRemaining {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final evDate = DateTime(eventDate.year, eventDate.month, eventDate.day);
    return evDate.difference(today).inDays;
  }

  Event copyWith({
    String? id,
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
  }) {
    return Event(
      id: id ?? this.id,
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
    );
  }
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
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      type: NotificationType.paymentOverdue,
      title: 'Payment Overdue',
      description: 'Rajesh Mehta has an overdue balance of ₹4,500.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      relatedId: 'c1',
    ),
    AppNotification(
      id: 'n2',
      type: NotificationType.eventReminder,
      title: 'Upcoming Event',
      description: 'Corporate Lunch at TechCorp starts in 24 hours.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      relatedId: 'e1',
    ),
    AppNotification(
      id: 'n3',
      type: NotificationType.eventConflict,
      title: 'Schedule Conflict',
      description: 'Patel Birthday Party overlaps with another tentative booking.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      relatedId: 'e2',
      isRead: true,
    ),
    AppNotification(
      id: 'n4',
      type: NotificationType.calendarSyncFailure,
      title: 'Sync Failed',
      description: 'Could not sync events with Google Calendar.',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  // --- Customer Database ---
  final List<Customer> _customers = [
    Customer(
      id: 'c1',
      name: 'Rajesh Mehta',
      phone: '+91 98765 43210',
      subscriptionType: 'Full Day Tiffin',
      status: StatusType.active,
      monthlyRate: 4500.0,
      balancePending: 4500.0,
      joiningDate: DateTime.now().subtract(const Duration(days: 45)),
      numberOfTiffins: 2,
      address: '402, Shiv Towers, J.B. Nagar, Andheri East, Mumbai',
      notes: 'Deliver lunch before 1 PM. Spicy food preferred.',
    ),
    Customer(
      id: 'c2',
      name: 'Priya Sharma',
      phone: '+91 87654 32109',
      subscriptionType: 'Lunch Only',
      status: StatusType.active,
      monthlyRate: 2500.0,
      balancePending: 0.0,
      joiningDate: DateTime.now().subtract(const Duration(days: 30)),
      numberOfTiffins: 1,
      address: '12A, Sunnyside Apartments, Linking Road, Bandra West, Mumbai',
      notes: 'Needs disposable cutlery.',
    ),
    Customer(
      id: 'c3',
      name: 'Amit Patel',
      phone: '+91 76543 21098',
      subscriptionType: 'Dinner Only',
      status: StatusType.paused,
      monthlyRate: 2500.0,
      balancePending: 1500.0,
      joiningDate: DateTime.now().subtract(const Duration(days: 60)),
      numberOfTiffins: 1,
      address: 'Flat 5, Gokul Residency, Kothrud, Pune',
      notes: 'Prefers mild spice, separate dal container.',
    ),
    Customer(
      id: 'c4',
      name: 'Sunita Verma',
      phone: '+91 65432 10987',
      subscriptionType: 'Full Day Tiffin',
      status: StatusType.stopped,
      monthlyRate: 4500.0,
      balancePending: 4500.0,
      joiningDate: DateTime.now().subtract(const Duration(days: 5)),
      numberOfTiffins: 1,
      address: 'B-804, Harmony Heights, Shivajinagar, Pune',
      notes: 'Temporarily stopped due to out-of-town travel.',
    ),
  ];

  // --- Event Database ---
  final List<Event> _events = [
    Event(
      id: 'e1',
      eventName: 'Corporate Lunch – TechCorp',
      clientName: 'Rahul Singh',
      mobileNumber: '+91 98765 43210',
      eventDate: DateTime.now().add(const Duration(days: 1)),
      endTime: DateTime.now().add(const Duration(days: 1, hours: 4)),
      guestCount: 150,
      venue: 'TechCorp HQ',
      eventType: 'Corporate',
      status: StatusType.pending,
      budget: 45000.0,
      advancePaid: 15000.0,
      notes: 'Need projector setup nearby.',
    ),
    Event(
      id: 'e2',
      eventName: 'Patel Birthday Party',
      clientName: 'Suresh Patel',
      mobileNumber: '+91 87654 32109',
      eventDate: DateTime.now().add(const Duration(days: 3)),
      endTime: DateTime.now().add(const Duration(days: 3, hours: 5)),
      guestCount: 80,
      venue: 'Patel Residence',
      eventType: 'Birthday',
      status: StatusType.pending,
      budget: 22000.0,
      advancePaid: 5000.0,
    ),
    Event(
      id: 'e3',
      eventName: 'Sharma Wedding Reception',
      clientName: 'Priya Sharma',
      mobileNumber: '+91 76543 21098',
      eventDate: DateTime.now().add(const Duration(days: 8)),
      endTime: DateTime.now().add(const Duration(days: 8, hours: 8)),
      guestCount: 350,
      venue: 'Grand Palace Hall',
      eventType: 'Wedding',
      status: StatusType.active,
      budget: 150000.0,
      advancePaid: 50000.0,
    ),
    Event(
      id: 'e4',
      eventName: 'Gupta Anniversary',
      clientName: 'Rahul Gupta',
      mobileNumber: '+91 98765 43210',
      eventDate: DateTime.now().add(const Duration(days: 23)),
      endTime: DateTime.now().add(const Duration(days: 23, hours: 6)),
      guestCount: 200,
      venue: 'Lakeview Resort',
      eventType: 'Anniversary',
      status: StatusType.active,
      budget: 90000.0,
      advancePaid: 60000.0,
      notes: 'Anniversary decorations',
    ),
  ];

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
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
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
    _customers.add(customer);
    notifyListeners();
  }

  void updateCustomer(Customer updatedCustomer) {
    final index = _customers.indexWhere((c) => c.id == updatedCustomer.id);
    if (index != -1) {
      _customers[index] = updatedCustomer;
      notifyListeners();
    }
  }

  void recordCustomerPayment(String id, double amount) {
    final index = _customers.indexWhere((c) => c.id == id);
    if (index != -1) {
      final customer = _customers[index];
      final newBalance = (customer.balancePending - amount).clamp(0.0, double.infinity);
      _customers[index] = customer.copyWith(balancePending: newBalance);
      notifyListeners();
    }
  }

  void updateCustomerStatus(String id, StatusType newStatus) {
    final index = _customers.indexWhere((c) => c.id == id);
    if (index != -1) {
      _customers[index] = _customers[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  void clearCustomerBalance(String id) {
    final index = _customers.indexWhere((c) => c.id == id);
    if (index != -1) {
      _customers[index] = _customers[index].copyWith(balancePending: 0.0);
      notifyListeners();
    }
  }

  void addEvent(Event event) {
    _events.add(event);
    notifyListeners();
  }

  void updateEventStatus(String id, StatusType newStatus) {
    final index = _events.indexWhere((e) => e.id == id);
    if (index != -1) {
      _events[index] = _events[index].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  void recordEventPayment(String id, double amount) {
    final index = _events.indexWhere((e) => e.id == id);
    if (index != -1) {
      final evt = _events[index];
      _events[index] = evt.copyWith(advancePaid: evt.advancePaid + amount);
      notifyListeners();
    }
  }

  void deleteEvent(String id) {
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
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
