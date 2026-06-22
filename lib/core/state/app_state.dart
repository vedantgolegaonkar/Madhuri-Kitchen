import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/email_service.dart';
import '../../widgets/status_chip.dart';
import '../../models/customer.dart';
import '../../models/event.dart';
import '../../models/payment_record.dart';
import '../../data/repositories/customer_repository.dart';
import '../../data/repositories/event_repository.dart';
import '../../data/repositories/notification_repository.dart';
import '../../data/repositories/invoice_repository.dart';
import 'package:crypto/crypto.dart';
import '../../data/repositories/auth_repository.dart';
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
  // --- Auth Fields ---
  bool _isAuthenticated = false;
  String? _currentUserId;
  String? _currentUserEmailOrPhone;

  bool get isAuthenticated => _isAuthenticated;
  String? get currentUserId => _currentUserId;
  String? get currentUserEmailOrPhone => _currentUserEmailOrPhone;

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  Future<void> checkAuthSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString('auth_user_id');
      final savedEmailOrPhone = prefs.getString('auth_email_or_phone');
      final savedIsAuthenticated = prefs.getBool('auth_is_authenticated') ?? false;

      if (savedIsAuthenticated && savedId != null && savedEmailOrPhone != null) {
        _currentUserId = savedId;
        _currentUserEmailOrPhone = savedEmailOrPhone;
        _isAuthenticated = true;
        _setupStreams();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error checking auth session: $e");
    }
  }

  Future<String> sendRegistrationOtp(String emailOrPhone) async {
    final random = Random();
    final otp = (100000 + random.nextInt(900000)).toString();

    final isEmail = emailOrPhone.contains('@');
    if (isEmail) {
      // Send email via SMTP EmailService
      await EmailService.sendOtpEmail(emailOrPhone, otp);
    } else {
      // Send local push notification for mobile OTP
      await LocalNotificationService.showInstantNotification(
        id: 999,
        title: "Madhuri's Kitchen Verification",
        body: "Your registration OTP code is: $otp",
      );
    }

    return otp;
  }

  Future<bool> registerUser({required String emailOrPhone, required String pin}) async {
    try {
      final existingUser = await _authRepo.getUser(emailOrPhone);
      if (existingUser != null) {
        return false;
      }

      final id = 'usr_${DateTime.now().millisecondsSinceEpoch}';
      final pinHash = _hashPin(pin);
      await _authRepo.createUser(id: id, emailOrPhone: emailOrPhone, pinHash: pinHash);

      _currentUserId = id;
      _currentUserEmailOrPhone = emailOrPhone;
      _isAuthenticated = true;
      _setupStreams();
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_user_id', id);
      await prefs.setString('auth_email_or_phone', emailOrPhone);
      await prefs.setBool('auth_is_authenticated', true);
      return true;
    } catch (e) {
      debugPrint("Error registering user: $e");
      return false;
    }
  }

  Future<bool> loginUser({required String emailOrPhone, required String pin}) async {
    try {
      debugPrint("LOGIN ATTEMPT for: $emailOrPhone");
      
      // DEBUG: Fetch ALL users to see what's actually in the database!
      try {
        final allDocs = await FirebaseFirestore.instance.collection('users').get();
        debugPrint("DEBUG: Total users in collection: ${allDocs.docs.length}");
        for (var doc in allDocs.docs) {
          debugPrint("DEBUG DOC ${doc.id}: ${doc.data()}");
        }
      } catch (e) {
        debugPrint("DEBUG ERROR fetching all users: $e");
      }

      final user = await _authRepo.getUser(emailOrPhone);
      if (user == null) {
        debugPrint("LOGIN FAILED: User not found in Firestore.");
        return false;
      }

      final pinHash = _hashPin(pin);
      if (user['pinHash'] == pinHash) {
        debugPrint("LOGIN SUCCESS");
        _currentUserId = user['id'];
        _currentUserEmailOrPhone = emailOrPhone;
        _isAuthenticated = true;
        _setupStreams();
        notifyListeners();

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_user_id', user['id']);
        await prefs.setString('auth_email_or_phone', emailOrPhone);
        await prefs.setBool('auth_is_authenticated', true);
        return true;
      }
      debugPrint("LOGIN FAILED: PIN mismatch. Expected ${user['pinHash']}, got $pinHash");
      return false;
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");
      return false;
    }
  }

  Future<void> logoutUser() async {
    _currentUserId = null;
    _currentUserEmailOrPhone = null;
    _isAuthenticated = false;
    _cancelStreams();
    _customers.clear();
    _events.clear();
    _notifications.clear();
    _invoices.clear();
    _profileName = "Your Name";
    _profileBusinessName = "Your Business";
    _profileEmail = "you@example.com";
    _profilePhone = "";
    _profileAddress = "Your Address";
    _profileImagePath = null;
    _profileBase64Image = null;
    _isOnboarded = false;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_user_id');
      await prefs.remove('auth_email_or_phone');
      await prefs.setBool('auth_is_authenticated', false);

      await prefs.remove('profile_name');
      await prefs.remove('profile_business_name');
      await prefs.remove('profile_email');
      await prefs.remove('profile_phone');
      await prefs.remove('profile_address');
      await prefs.remove('profile_image_path');
      await prefs.remove('profile_image_base64');
      await prefs.remove('profile_is_onboarded');
    } catch (e) {
      debugPrint("Error logging out: $e");
    }
  }

  Future<bool> deleteUserAccount() async {
    final userId = _currentUserId;
    if (userId == null) {
      debugPrint("DELETE ACCOUNT ERROR: No user logged in.");
      return false;
    }

    try {
      final firestore = FirebaseFirestore.instance;

      // 1. Delete all user-specific customers
      final customersSnapshot = await firestore
          .collection('customers')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in customersSnapshot.docs) {
        await doc.reference.delete();
      }

      // 2. Delete all user-specific events
      final eventsSnapshot = await firestore
          .collection('events')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in eventsSnapshot.docs) {
        await doc.reference.delete();
      }

      // 3. Delete all user-specific invoices
      final invoicesSnapshot = await firestore
          .collection('invoices')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in invoicesSnapshot.docs) {
        await doc.reference.delete();
      }

      // 4. Delete all user-specific quotations
      final quotationsSnapshot = await firestore
          .collection('quotations')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in quotationsSnapshot.docs) {
        await doc.reference.delete();
      }

      // 5. Delete all user-specific notifications
      final notificationsSnapshot = await firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .get();
      for (var doc in notificationsSnapshot.docs) {
        await doc.reference.delete();
      }

      // 6. Delete user settings profile sub-document
      try {
        await firestore
            .collection('users')
            .doc(userId)
            .collection('settings')
            .doc('profile')
            .delete();
      } catch (e) {
        debugPrint("Error deleting user profile document: $e");
      }

      // 7. Delete the user document itself
      await firestore.collection('users').doc(userId).delete();

      // 8. Clear local state and shared preferences by logging out
      await logoutUser();

      return true;
    } catch (e) {
      debugPrint("DELETE ACCOUNT ERROR: $e");
      return false;
    }
  }

  // --- Profile Fields ---
  String _profileName = "";
  String _profileBusinessName = "";
  String _profileEmail = "";
  String _profilePhone = "";
  String _profileAddress = "";
  String? _profileImagePath;
  String? _profileBase64Image;
  bool _isOnboarded = false;

  bool _pushNotificationsEnabled = true;
  bool _autoBillingEnabled = false;

  String get profileName => _profileName;
  String get profileBusinessName => _profileBusinessName;
  String get profileEmail => _profileEmail;
  String get profilePhone => _profilePhone;
  String get profileAddress => _profileAddress;
  String? get profileImagePath => _profileImagePath;
  String? get profileBase64Image => _profileBase64Image;
  bool get isOnboarded => _isOnboarded;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get autoBillingEnabled => _autoBillingEnabled;

  Future<void> _loadProfileData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _profileName = prefs.getString('profile_name') ?? "";
      _profileBusinessName = prefs.getString('profile_business_name') ?? "";
      _profileEmail = prefs.getString('profile_email') ?? "";
      _profilePhone = prefs.getString('profile_phone') ?? "";
      _profileAddress = prefs.getString('profile_address') ?? "";
      _profileImagePath = prefs.getString('profile_image_path');
      _profileBase64Image = prefs.getString('profile_image_base64');
      _isOnboarded = prefs.getBool('profile_is_onboarded') ?? false;
      _pushNotificationsEnabled = prefs.getBool('push_notifications_enabled') ?? true;
      _autoBillingEnabled = prefs.getBool('auto_billing_enabled') ?? false;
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

      if (_currentUserId != null) {
        await _profileRepo.updateProfile(_currentUserId!, {
          'name': name,
          'businessName': businessName,
          'email': email,
          'phone': phone,
          'address': address,
        });
      }
    } catch (e) {
      debugPrint("Error saving profile: $e");
    }
  }

  Future<void> completeOnboarding() async {
    _isOnboarded = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('profile_is_onboarded', true);

      if (_currentUserId != null) {
        await _profileRepo.updateProfile(_currentUserId!, {
          'isOnboarded': true,
        });
      }
    } catch (e) {
      debugPrint("Error saving onboarding state: $e");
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
      if (_currentUserId != null) {
        await _profileRepo.updateProfile(_currentUserId!, {'imageBase64': base64Image});
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error saving profile image path: $e");
    }
  }

  Future<void> updateSettings({bool? pushNotificationsEnabled, bool? autoBillingEnabled}) async {
    if (pushNotificationsEnabled != null) {
      _pushNotificationsEnabled = pushNotificationsEnabled;
      if (pushNotificationsEnabled) {
        await LocalNotificationService.initialize();
      }
    }
    if (autoBillingEnabled != null) {
      _autoBillingEnabled = autoBillingEnabled;
    }
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      if (pushNotificationsEnabled != null) {
        await prefs.setBool('push_notifications_enabled', pushNotificationsEnabled);
      }
      if (autoBillingEnabled != null) {
        await prefs.setBool('auto_billing_enabled', autoBillingEnabled);
      }
    } catch (e) {
      debugPrint("Error saving settings: $e");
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
  final AuthRepository _authRepo = AuthRepository();
  
  StreamSubscription? _customerSub;
  StreamSubscription? _eventSub;
  StreamSubscription? _notificationSub;
  StreamSubscription? _invoiceSub;
  StreamSubscription? _profileSub;

  AppState() {
    checkAuthSession();
    _loadProfileData();
  }

  void _setupStreams() {
    if (_currentUserId == null) return;
    final userId = _currentUserId!;
    _cancelStreams();

    _customerSub = _customerRepo.getCustomers(userId).listen((data) {
      _customers = data;
      notifyListeners();
    });
    _eventSub = _eventRepo.getEvents(userId).listen((data) {
      _events = data;
      notifyListeners();
    });
    _notificationSub = _notificationRepo.getRecentNotifications(userId).listen((data) {
      _notifications = data;
      notifyListeners();
    });
    _invoiceSub = _invoiceRepo.getInvoices(userId).listen((data) {
      _invoices = data;
      notifyListeners();
    });
    _profileSub = _profileRepo.getProfileStream(userId).listen((data) {
      if (data != null) {
        _profileName = data['name'] ?? _profileName;
        _profileBusinessName = data['businessName'] ?? _profileBusinessName;
        _profileEmail = data['email'] ?? _profileEmail;
        _profilePhone = data['phone'] ?? _profilePhone;
        _profileAddress = data['address'] ?? _profileAddress;
        _profileBase64Image = data['imageBase64'] ?? _profileBase64Image;
        _isOnboarded = data['isOnboarded'] ?? false;
        notifyListeners();
      } else {
        _isOnboarded = false;
        notifyListeners();
      }
    });
  }

  void _cancelStreams() {
    _customerSub?.cancel();
    _eventSub?.cancel();
    _notificationSub?.cancel();
    _invoiceSub?.cancel();
    _profileSub?.cancel();
  }

  @override
  void dispose() {
    _cancelStreams();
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
    if (_currentUserId != null) {
      _notificationRepo.markAllAsRead(_currentUserId!);
    }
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
    if (_currentUserId == null) return;
    final finalCustomer = customer.copyWith(userId: _currentUserId);
    _customerRepo.addCustomer(finalCustomer);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserId!,
      type: NotificationType.customerCreated,
      title: 'New Customer Added',
      description: '${finalCustomer.name} has been added as a customer.',
      timestamp: DateTime.now(),
      relatedId: finalCustomer.id,
    ));
  }

  void updateCustomer(Customer updatedCustomer) {
    if (_currentUserId == null) return;
    final finalCustomer = updatedCustomer.userId.isEmpty ? updatedCustomer.copyWith(userId: _currentUserId) : updatedCustomer;
    _customerRepo.updateCustomer(finalCustomer);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserId!,
      type: NotificationType.customerEdited,
      title: 'Customer Updated',
      description: 'Details for ${finalCustomer.name} were updated.',
      timestamp: DateTime.now(),
      relatedId: finalCustomer.id,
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
    if (_currentUserId == null) return;
    String? deviceEventId;
    if (event.status == StatusType.active) {
      deviceEventId = await CalendarSyncService.syncEventToDevice(event);
    }
    final finalEvent = event.copyWith(userId: _currentUserId, deviceCalendarEventId: deviceEventId);
    if (finalEvent.status == StatusType.active) {
      LocalNotificationService.scheduleEventReminders(finalEvent);
    }
    _eventRepo.addEvent(finalEvent);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserId!,
      type: NotificationType.eventCreated,
      title: 'New Event Scheduled',
      description: '${finalEvent.eventName} was added to the calendar.',
      timestamp: DateTime.now(),
      relatedId: finalEvent.id,
    ));
  }

  Future<void> updateEvent(Event updatedEvent) async {
    if (_currentUserId == null) return;
    String? deviceEventId = updatedEvent.deviceCalendarEventId;
    if (updatedEvent.status != StatusType.active) {
      await CalendarSyncService.deleteEventBySearch(updatedEvent);
      deviceEventId = null;
    } else {
      deviceEventId = await CalendarSyncService.syncEventToDevice(updatedEvent);
    }
    final finalEvent = updatedEvent.userId.isEmpty ? updatedEvent.copyWith(userId: _currentUserId, deviceCalendarEventId: deviceEventId) : updatedEvent.copyWith(deviceCalendarEventId: deviceEventId);
    if (finalEvent.status == StatusType.active) {
      LocalNotificationService.scheduleEventReminders(finalEvent);
    } else {
      LocalNotificationService.cancelEventReminders(finalEvent);
    }
    _eventRepo.updateEvent(finalEvent);
    _notificationRepo.addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUserId!,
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
      userId: _currentUserId!,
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
    if (_currentUserId == null) return;
    _invoiceRepo.addInvoice(invoice.copyWith(userId: _currentUserId));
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
