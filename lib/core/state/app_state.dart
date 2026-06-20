import 'dart:io';
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../widgets/status_chip.dart';
import '../../models/customer.dart';
import '../../models/event.dart';
import '../../models/payment_record.dart';
import '../../data/repositories/customer_repository.dart';
import '../../data/repositories/event_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/invoice_repository.dart';
import '../../data/repositories/profile_repository.dart';

import '../../models/app_notification.dart';
import '../../models/quotation.dart';
import '../../services/calendar_sync_service.dart';
import '../../services/local_notification_service.dart';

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


/// Pending Payment Model representing outstanding balances.
class PendingPayment {
  final String id;
  final String name;
  final String type;
  final double amount;
  final DateTime date;
  final String phone;
  final bool isEvent;

  PendingPayment({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.date,
    required this.phone,
    required this.isEvent,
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
  // --- Profile Fields ---
  String _profileName = "Madhuri Kulkarni";
  String _profileBusinessName = "Madhuri's Kitchen";
  String _profileEmail = "madhuri@kitchen.com";
  String _profilePhone = "+91 98765 43210";
  String _profileAddress = "123, Food Street, Pune, Maharashtra";
  String? _profileImagePath;
  String? _profileBase64Image;

  String get profileName => _profileName;
  String get profileBusinessName => _profileBusinessName;
  String get profileEmail => _profileEmail;
  String get profilePhone => _profilePhone;
  String get profileAddress => _profileAddress;
  String? get profileImagePath => _profileImagePath;
  String? get profileBase64Image => _profileBase64Image;

  Future<void> _loadProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _profileName = prefs.getString('profile_name') ?? "Madhuri Kulkarni";
      _profileBusinessName = prefs.getString('profile_business_name') ?? "Madhuri's Kitchen";
      _profileEmail = prefs.getString('profile_email') ?? "madhuri@kitchen.com";
      _profilePhone = prefs.getString('profile_phone') ?? "+91 98765 43210";
      _profileAddress = prefs.getString('profile_address') ?? "123, Food Street, Pune, Maharashtra";
      _profileImagePath = prefs.getString('profile_image_path');
      _profileBase64Image = prefs.getString('profile_image_base64');
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading profile: $e");
    }
  }

  Future<void> updateProfile({
    required String name,
    required String businessName,
    required String email,
    required String phone,
    required String address,
  }) async {
    _profileName = name;
    _profileBusinessName = businessName;
    _profileEmail = email;
    _profilePhone = phone;
    _profileAddress = address;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_name', name);
      await prefs.setString('profile_business_name', businessName);
      await prefs.setString('profile_email', email);
      await prefs.setString('profile_phone', phone);
      await prefs.setString('profile_address', address);

      await _profileRepo.updateProfile({
        'name': name,
        'businessName': businessName,
        'email': email,
        'phone': phone,
        'address': address,
      });
    } catch (e) {
      debugPrint("Error saving profile: $e");
    }
  }

  Future<void> updateProfileImage(String path) async {
    _profileImagePath = path;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', path);

      final bytes = await File(path).readAsBytes();
      final base64Image = base64Encode(bytes);
      _profileBase64Image = base64Image;
      await prefs.setString('profile_image_base64', base64Image);
      await _profileRepo.updateProfile({'imageBase64': base64Image});
      notifyListeners();
    } catch (e) {
      debugPrint("Error saving profile image path: $e");
    }
  }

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
  final ProfileRepository _profileRepo = ProfileRepository();
  
  StreamSubscription? _customerSub;
  StreamSubscription? _eventSub;
  StreamSubscription? _notificationSub;
  StreamSubscription? _invoiceSub;
  StreamSubscription? _profileSub;

  AppState() {
    _loadProfileData();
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
    _profileSub = _profileRepo.getProfileStream().listen((data) {
      if (data != null) {
        _profileName = data['name'] ?? _profileName;
        _profileBusinessName = data['businessName'] ?? _profileBusinessName;
        _profileEmail = data['email'] ?? _profileEmail;
        _profilePhone = data['phone'] ?? _profilePhone;
        _profileAddress = data['address'] ?? _profileAddress;
        _profileBase64Image = data['imageBase64'] ?? _profileBase64Image;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _customerSub?.cancel();
    _eventSub?.cancel();
    _notificationSub?.cancel();
    _invoiceSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }

  // --- Reminder Database ---
  final Set<String> _completedReminderIds = {};

  // --- Getters ---
  List<Customer> get customers => List.unmodifiable(_customers);
  List<Event> get events => List.unmodifiable(_events);

  List<PendingPayment> get pendingPayments {
    final List<PendingPayment> list = [];

    // Customer subscriptions pending
    for (final customer in _customers) {
      if (customer.status == StatusType.active && customer.balancePending > 0) {
        list.add(
          PendingPayment(
            id: 'cust_${customer.id}',
            name: customer.name,
            type: '${customer.subscriptionType} Subscription',
            amount: customer.balancePending,
            date: customer.joiningDate,
            phone: customer.phone,
            isEvent: false,
          ),
        );
      }
    }

    // Event balance pending
    for (final event in _events) {
      if (event.status != StatusType.cancelled && event.status != StatusType.completed && event.balancePending > 0) {
        list.add(
          PendingPayment(
            id: 'evt_${event.id}',
            name: event.eventName,
            type: '${event.eventType} Event',
            amount: event.balancePending,
            date: event.eventDate,
            phone: event.mobileNumber,
            isEvent: true,
          ),
        );
      }
    }

    list.sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }
  
  List<Reminder> get reminders {
    final List<Reminder> dynamicReminders = [];

    // 1. Pending Customer Payments
    for (final customer in _customers) {
      if (customer.status == StatusType.active && customer.balancePending > 0) {
        final id = 'cust_pay_${customer.id}';
        dynamicReminders.add(
          Reminder(
            id: id,
            title: 'Collect payment from ${customer.name}',
            subtitle: 'Tiffin subscription — ₹${customer.balancePending.toStringAsFixed(0)} due',
            time: 'Due now',
            icon: Icons.payments_outlined,
            iconColor: const Color(0xFFF59E0B),
            iconBackgroundColor: const Color(0xFFFEF3C7),
          ),
        );
      }
    }

    // 2. Event Preparation (for events in next 3 days)
    for (final event in _events) {
      if (event.status != StatusType.cancelled && event.status != StatusType.completed) {
        final days = event.daysRemaining;
        if (days >= 0 && days <= 3) {
          final id = 'evt_prep_${event.id}';
          final timeStr = days == 0 ? 'Today' : days == 1 ? 'Tomorrow' : 'In $days days';
          dynamicReminders.add(
            Reminder(
              id: id,
              title: 'Prepare for ${event.eventName}',
              subtitle: 'Confirm menu & logistics for ${event.guestCount} guests',
              time: timeStr,
              icon: Icons.restaurant_menu_rounded,
              iconColor: const Color(0xFFEF4444),
              iconBackgroundColor: const Color(0xFFFEE2E2),
            ),
          );
        }
      }
    }

    // 3. Pending Event Payments
    for (final event in _events) {
      if (event.status != StatusType.cancelled && event.status != StatusType.completed && event.balancePending > 0) {
        final id = 'evt_pay_${event.id}';
        dynamicReminders.add(
          Reminder(
            id: id,
            title: 'Collect payment from ${event.clientName}',
            subtitle: 'Event: ${event.eventName} — ₹${event.balancePending.toStringAsFixed(0)} pending',
            time: 'Due',
            icon: Icons.payments_outlined,
            iconColor: const Color(0xFFF59E0B),
            iconBackgroundColor: const Color(0xFFFEF3C7),
          ),
        );
      }
    }

    // 4. Stock / Purchase list based on active tiffins count
    final count = lunchTiffinCount;
    if (count > 0) {
      final id = 'stock_purchase';
      dynamicReminders.add(
        Reminder(
          id: id,
          title: 'Purchase stock for tomorrow',
          subtitle: 'Vegetables & grocery for $count active tiffins',
          time: '6:00 PM',
          icon: Icons.shopping_cart_outlined,
          iconColor: const Color(0xFF22C55E),
          iconBackgroundColor: const Color(0xFFDCFCE7),
        ),
      );
    }

    return dynamicReminders.where((r) => !_completedReminderIds.contains(r.id)).toList();
  }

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

  // --- Trends (New in last 7 days) ---
  int get recentLunchTrend {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return _customers.where((c) =>
        c.status == StatusType.active &&
        c.joiningDate.isAfter(sevenDaysAgo) &&
        (c.subscriptionType == 'Lunch Only' || c.subscriptionType == 'Full Day Tiffin')
    ).length;
  }

  int get recentDinnerTrend {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return _customers.where((c) =>
        c.status == StatusType.active &&
        c.joiningDate.isAfter(sevenDaysAgo) &&
        (c.subscriptionType == 'Dinner Only' || c.subscriptionType == 'Full Day Tiffin')
    ).length;
  }

  int get recentTotalTrend {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return _customers.where((c) =>
        c.status == StatusType.active &&
        c.joiningDate.isAfter(sevenDaysAgo)
    ).length;
  }

  int get totalActiveTiffins {
    return _customers.where((c) => c.status == StatusType.active).length;
  }

  int get pausedTiffinCount {
    return _customers.where((c) => c.status == StatusType.paused).length;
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

  Future<void> addEvent(Event event) async {
    String? deviceEventId;
    if (event.status == StatusType.active) {
      deviceEventId = await CalendarSyncService.syncEventToDevice(event);
    }
    final finalEvent = event.copyWith(deviceCalendarEventId: deviceEventId);
    if (finalEvent.status == StatusType.active) {
      LocalNotificationService.scheduleEventReminders(finalEvent);
    }
    _eventRepo.addEvent(finalEvent);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.eventCreated,
      title: 'New Event Scheduled',
      description: '${finalEvent.eventName} was added to the calendar.',
      timestamp: DateTime.now(),
      relatedId: finalEvent.id,
    ));
  }

  Future<void> updateEvent(Event updatedEvent) async {
    String? deviceEventId = updatedEvent.deviceCalendarEventId;
    if (updatedEvent.status != StatusType.active) {
      await CalendarSyncService.deleteEventBySearch(updatedEvent);
      deviceEventId = null;
    } else {
      deviceEventId = await CalendarSyncService.syncEventToDevice(updatedEvent);
    }
    final finalEvent = updatedEvent.copyWith(deviceCalendarEventId: deviceEventId);
    if (finalEvent.status == StatusType.active) {
      LocalNotificationService.scheduleEventReminders(finalEvent);
    } else {
      LocalNotificationService.cancelEventReminders(finalEvent);
    }
    _eventRepo.updateEvent(finalEvent);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationType.eventEdited,
      title: 'Event Updated',
      description: '${finalEvent.eventName} details were updated.',
      timestamp: DateTime.now(),
      relatedId: finalEvent.id,
    ));
  }

  Future<void> updateEventStatus(String id, StatusType newStatus) async {
    final event = _events.firstWhere((e) => e.id == id);
    final updatedEvent = event.copyWith(status: newStatus);
    
    String? deviceEventId = updatedEvent.deviceCalendarEventId;
    if (newStatus != StatusType.active) {
      await CalendarSyncService.deleteEventBySearch(updatedEvent);
      deviceEventId = null;
    } else {
      deviceEventId = await CalendarSyncService.syncEventToDevice(updatedEvent);
    }
    
    final finalEvent = updatedEvent.copyWith(deviceCalendarEventId: deviceEventId);
    if (finalEvent.status == StatusType.active) {
      LocalNotificationService.scheduleEventReminders(finalEvent);
    } else {
      LocalNotificationService.cancelEventReminders(finalEvent);
    }
    _eventRepo.updateEvent(finalEvent);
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

  Future<void> deleteEvent(String id) async {
    final event = _events.firstWhere((e) => e.id == id, orElse: () => Event(
      id: '', eventName: '', eventDate: DateTime.now(), endTime: DateTime.now(),
      guestCount: 0, venue: '', eventType: '', status: StatusType.pending,
      budget: 0, advancePaid: 0,
    ));
    if (event.id.isNotEmpty) {
      await CalendarSyncService.deleteEventBySearch(event);
      LocalNotificationService.cancelEventReminders(event);
    }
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
    if (_completedReminderIds.contains(id)) {
      _completedReminderIds.remove(id);
    } else {
      _completedReminderIds.add(id);
    }
    notifyListeners();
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
