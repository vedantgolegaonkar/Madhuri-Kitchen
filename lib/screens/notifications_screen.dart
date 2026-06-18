import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';

import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/status_chip.dart';
import 'customers_screen.dart';
import 'event_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  IconData _getIconForType(NotificationType type) {
    switch (type) {
      case NotificationType.paymentDue:
        return Icons.payment_rounded;
      case NotificationType.paymentOverdue:
        return Icons.money_off_rounded;
      case NotificationType.eventReminder:
        return Icons.event_available_rounded;
      case NotificationType.eventConflict:
        return Icons.event_busy_rounded;
      case NotificationType.calendarSyncFailure:
        return Icons.sync_problem_rounded;
      case NotificationType.customerCreated:
        return Icons.person_add_rounded;
      case NotificationType.customerEdited:
        return Icons.manage_accounts_rounded;
      case NotificationType.eventCreated:
        return Icons.event_available_rounded;
      case NotificationType.eventEdited:
        return Icons.edit_calendar_rounded;
    }
  }

  Color _getColorForType(NotificationType type) {
    switch (type) {
      case NotificationType.paymentOverdue:
      case NotificationType.eventConflict:
      case NotificationType.calendarSyncFailure:
        return AppColors.danger;
      case NotificationType.paymentDue:
        return AppColors.warning;
      case NotificationType.eventReminder:
      case NotificationType.eventCreated:
      case NotificationType.eventEdited:
        return AppColors.secondary;
      case NotificationType.customerCreated:
      case NotificationType.customerEdited:
        return AppColors.success;
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      if (difference.inMinutes <= 0) return 'Just now';
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}hr ago';
    } else if (difference.inDays == 1) {
      return '1 day ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  Future<void> _callClient(String phoneNumber) async {
    final url = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch dialer.')),
        );
      }
    }
  }

  void _handleAction(AppNotification notification, String actionLabel) {
    final appState = AppStateProvider.of(context);
    
    if (actionLabel == 'Mark Read') {
      appState.markNotificationRead(notification.id);
      return;
    }

    if (actionLabel == 'Open Event') {
      if (notification.relatedId != null) {
        final event = appState.events.firstWhere(
          (e) => e.id == notification.relatedId,
          orElse: () => Event(
            id: '', eventName: '', eventDate: DateTime.now(), endTime: DateTime.now(),
            guestCount: 0, venue: '', eventType: '', status: StatusType.pending,
            budget: 0, advancePaid: 0,
          ),
        );
        if (event.id.isNotEmpty) {
          appState.markNotificationRead(notification.id);
          Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailsScreen(event: event)));
        }
      }
    } else if (actionLabel == 'Open Customer') {
      appState.markNotificationRead(notification.id);
      // For now, navigating to CustomersScreen (User approved this fallback)
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomersScreen()));
    } else if (actionLabel == 'Call Client') {
      if (notification.relatedId != null) {
        if (notification.relatedId!.startsWith('c')) {
          final cust = appState.customers.firstWhere((c) => c.id == notification.relatedId);
          _callClient(cust.phone);
        } else if (notification.relatedId!.startsWith('e')) {
          final event = appState.events.firstWhere((e) => e.id == notification.relatedId);
          _callClient(event.mobileNumber);
        }
      }
    }
  }

  List<String> _getActionsForType(NotificationType type) {
    switch (type) {
      case NotificationType.paymentDue:
      case NotificationType.paymentOverdue:
        return ['Call Client', 'Open Customer', 'Mark Read'];
      case NotificationType.eventReminder:
      case NotificationType.eventConflict:
      case NotificationType.eventCreated:
      case NotificationType.eventEdited:
        return ['Open Event', 'Mark Read'];
      case NotificationType.customerCreated:
      case NotificationType.customerEdited:
        return ['Open Customer', 'Mark Read'];
      case NotificationType.calendarSyncFailure:
        return ['Mark Read'];
    }
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      key: const ValueKey('shimmer_loading'),
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: AppSpacing.borderRadiusMd,
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Shimmer.fromColors(
                baseColor: AppColors.shimmerBase,
                highlightColor: AppColors.shimmerHighlight,
                child: Container(width: 40, height: 40, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
              ),
              AppSpacing.hMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Shimmer.fromColors(
                      baseColor: AppColors.shimmerBase,
                      highlightColor: AppColors.shimmerHighlight,
                      child: Container(width: 150, height: 16, color: Colors.white),
                    ),
                    AppSpacing.vSm,
                    Shimmer.fromColors(
                      baseColor: AppColors.shimmerBase,
                      highlightColor: AppColors.shimmerHighlight,
                      child: Container(width: double.infinity, height: 14, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Shimmer.fromColors(
                      baseColor: AppColors.shimmerBase,
                      highlightColor: AppColors.shimmerHighlight,
                      child: Container(width: 100, height: 14, color: Colors.white),
                    ),
                    AppSpacing.vMd,
                    Row(
                      children: [
                        Shimmer.fromColors(
                          baseColor: AppColors.shimmerBase,
                          highlightColor: AppColors.shimmerHighlight,
                          child: Container(
                            width: 80, 
                            height: 24, 
                            decoration: BoxDecoration(
                              borderRadius: AppSpacing.borderRadiusSm, 
                              color: Colors.white,
                            ),
                          ),
                        ),
                        AppSpacing.hSm,
                        Shimmer.fromColors(
                          baseColor: AppColors.shimmerBase,
                          highlightColor: AppColors.shimmerHighlight,
                          child: Container(
                            width: 80, 
                            height: 24, 
                            decoration: BoxDecoration(
                              borderRadius: AppSpacing.borderRadiusSm, 
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      key: const ValueKey('empty_state'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: AppColors.primarySubtle,
            ),
          ),
          AppSpacing.vLg,
          Text(
            'All caught up!',
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
          ),
          AppSpacing.vSm,
          Text(
            'You have no new notifications.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final notifications = appState.notifications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                appState.markAllNotificationsRead();
              },
              child: const Text('Mark all as read'),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _isLoading
            ? _buildShimmerLoading()
            : notifications.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    key: const ValueKey('notifications_list'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                    final notification = notifications[index];
                    final color = _getColorForType(notification.type);
                    final icon = _getIconForType(notification.type);
                    final actions = _getActionsForType(notification.type);

                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: notification.isRead ? AppColors.card : AppColors.secondarySurface.withOpacity(0.3),
                        borderRadius: AppSpacing.borderRadiusMd,
                        border: Border.all(
                          color: notification.isRead ? AppColors.border : AppColors.secondaryLighter,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, color: color, size: 24),
                          ),
                          AppSpacing.hMd,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notification.title,
                                        style: AppTypography.title.copyWith(
                                          fontWeight: notification.isRead ? FontWeight.w600 : FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _formatTimestamp(notification.timestamp),
                                      style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                                    ),
                                  ],
                                ),
                                AppSpacing.vXs,
                                Text(
                                  notification.description,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: notification.isRead ? AppColors.textSecondary : AppColors.textPrimary,
                                  ),
                                ),
                                AppSpacing.vMd,
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: actions.where((a) => !(a == 'Mark Read' && notification.isRead)).map((action) {
                                    return OutlinedButton(
                                      onPressed: () => _handleAction(notification, action),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                        minimumSize: const Size(0, 32),
                                        shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
                                        side: BorderSide(color: AppColors.border),
                                      ),
                                      child: Text(
                                        action,
                                        style: AppTypography.label.copyWith(color: AppColors.textSecondary),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      ),
    );
  }
}
