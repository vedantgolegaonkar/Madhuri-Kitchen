import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';
import 'add_customer_screen.dart';
import '../widgets/add_event_sheet.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'quotation_generator_screen.dart';
import 'events_screen.dart';
import 'reminders_screen.dart';
import 'pending_payments_screen.dart';
import 'customer_details_screen.dart';
import 'event_details_screen.dart';

/// Production-ready Dashboard Screen.
///
/// Sections:
///   1. Header — Greeting, Business Name, Notification + Profile
///   2. Today's Tiffins — Lunch / Dinner / Both / Total stat cards
///   3. Upcoming Events — Next 3 events with days remaining
///   4. Pending Payments — Customer / Event / Total outstanding
///   5. Upcoming Reminders — Reminder cards
///   6. Quick Actions — Add Customer, Add Event, Quotation, Reports
// Riverpod import removed

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String get _todayDate {
    return DateFormat('EEEE, d MMMM').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // ─── Header ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _buildHeader(context),
            ),

            // ─── Section 1: Today's Tiffins ─────────────────────────
            SliverToBoxAdapter(
              child: _buildTodaysTiffins(appState),
            ),

            // ─── Section 2: Upcoming Events ─────────────────────────
            SliverToBoxAdapter(
              child: _buildUpcomingEvents(context, appState),
            ),

            // ─── Section 3: Pending Payments ────────────────────────
            SliverToBoxAdapter(
              child: _buildPendingPayments(context, appState, currencyFormat),
            ),

            // ─── Section 4: Upcoming Reminders ──────────────────────
            SliverToBoxAdapter(
              child: _buildUpcomingReminders(context, appState),
            ),

            // ─── Section 5: Quick Actions ───────────────────────────
            SliverToBoxAdapter(
              child: _buildQuickActions(context),
            ),

            // ─── Bottom padding for navigation bar ──────────────────
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ─── HEADER ────────────────────────────────────────────────────────
  // ═══════════════════════════════════════════════════════════════════

  String _getInitials(String name) {
    if (name.isEmpty) return 'MK';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildHeader(BuildContext context) {
    final appState = AppStateProvider.of(context);
    return Container(
      color: AppColors.card,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.md,
      ),
      child: Row(
        children: [
          // ─── Profile Avatar ──────────────────────────────────────
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: appState.profileBase64Image != null && appState.profileBase64Image!.isNotEmpty
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.secondary, AppColors.secondaryDark],
                    ),
              borderRadius: AppSpacing.borderRadiusSm,
              boxShadow: AppShadows.primaryGlow,
              image: appState.profileBase64Image != null && appState.profileBase64Image!.isNotEmpty
                  ? DecorationImage(
                      image: MemoryImage(base64Decode(appState.profileBase64Image!)),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: appState.profileBase64Image != null && appState.profileBase64Image!.isNotEmpty
                ? null
                : Center(
                    child: Text(
                      _getInitials(appState.profileName),
                      style: AppTypography.label.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
          ),
          AppSpacing.hSm,

          // ─── Greeting ────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_greeting 👋',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textTertiary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  appState.profileName,
                  style: AppTypography.title.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // ─── Notification ────────────────────────────────────────
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const NotificationsScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    const begin = Offset(1.0, 0.0);
                    const end = Offset.zero;
                    const curve = Curves.fastOutSlowIn;
                    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                    var offsetAnimation = animation.drive(tween);
                    return SlideTransition(
                      position: offsetAnimation,
                      child: child,
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 300),
                ),
              );
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.notifications_outlined,
                      size: 22,
                      color: AppColors.primarySubtle,
                    ),
                  ),
                  if (AppStateProvider.of(context).unreadNotificationsCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.card,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ─── SECTION 1: TODAY'S TIFFINS ────────────────────────────────────
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildTodaysTiffins(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Date pill ──────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondaryBg,
              borderRadius: AppSpacing.borderRadiusFull,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 12,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  _todayDate,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),

        SectionHeader(
          title: "Today's Tiffins",
        ),
        AppSpacing.vXs,

        // ─── Stat Cards Grid ────────────────────────────────────────
        Padding(
          padding: AppSpacing.pagePadding,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.15,
            children: [
              DashboardStatCard(
                label: 'Lunch',
                value: appState.lunchTiffinCount.toString(),
                icon: Icons.wb_sunny_rounded,
                iconColor: AppColors.warningDark,
                iconBackgroundColor: AppColors.warningSurface,
                trend: appState.recentLunchTrend > 0 ? '+${appState.recentLunchTrend}' : null,
                trendIsPositive: true,
              ),
              DashboardStatCard(
                label: 'Dinner',
                value: appState.dinnerTiffinCount.toString(),
                icon: Icons.nightlight_round,
                iconColor: AppColors.secondaryDark,
                iconBackgroundColor: AppColors.secondarySurface,
                trend: appState.recentDinnerTrend > 0 ? '+${appState.recentDinnerTrend}' : null,
                trendIsPositive: true,
              ),
              DashboardStatCard(
                label: 'On Leave',
                value: appState.pausedTiffinCount.toString(),
                icon: Icons.pause_circle_outline_rounded,
                iconColor: AppColors.danger,
                iconBackgroundColor: const Color(0xFFFEE2E2),
              ),
              DashboardStatCard(
                label: 'Total Active',
                value: appState.totalActiveTiffins.toString(),
                icon: Icons.groups_rounded,
                iconColor: AppColors.secondary,
                iconBackgroundColor: AppColors.secondaryBg,
                trend: appState.recentTotalTrend > 0 ? '+${appState.recentTotalTrend}' : null,
                trendIsPositive: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ─── SECTION 2: UPCOMING EVENTS ───────────────────────────────────
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildUpcomingEvents(BuildContext context, AppState appState) {
    final upcoming = appState.events
        .where((e) => e.status == StatusType.active && e.daysRemaining >= 0)
        .toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

    final nextThree = upcoming.take(3).toList();

    return Column(
      children: [
        AppSpacing.vXl,
        SectionHeader(
          title: 'Upcoming Events',
          actionLabel: 'View All',
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const EventsScreen()),
            );
          },
        ),
        AppSpacing.vXs,
        Padding(
          padding: AppSpacing.pagePadding,
          child: nextThree.isEmpty
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: AppSpacing.borderRadiusMd,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'No upcoming events scheduled',
                      style: TextStyle(color: AppColors.textTertiary),
                    ),
                  ),
                )
              : Column(
                  children: nextThree.map((event) {
                    Color accent;
                    if (event.daysRemaining <= 2) {
                      accent = AppColors.danger;
                    } else if (event.daysRemaining <= 5) {
                      accent = AppColors.warning;
                    } else {
                      accent = AppColors.secondary;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: UpcomingEventCard(
                        eventName: event.eventName,
                        eventDate: DateFormat('MMM dd, yyyy · h:mm a').format(event.eventDate),
                        daysRemaining: event.daysRemaining,
                        eventType: event.eventType,
                        accentColor: accent,
                        onTap: () {
                          _showEventDetails(context, event);
                        },
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ─── SECTION 3: PENDING PAYMENTS ──────────────────────────────────
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildPendingPayments(BuildContext context, AppState appState, NumberFormat currencyFormat) {
    final payments = appState.pendingPayments;
    final dashboardPayments = payments.take(3).toList();

    return Column(
      children: [
        AppSpacing.vXl,
        SectionHeader(
          title: 'Pending Payments',
          actionLabel: 'Collect',
          onAction: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const PendingPaymentsScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;
                  const curve = Curves.fastOutSlowIn;
                  var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                  var offsetAnimation = animation.drive(tween);
                  return SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  );
                },
              ),
            );
          },
        ),
        AppSpacing.vXs,
        Padding(
          padding: AppSpacing.pagePadding,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: AppSpacing.borderRadiusMd,
              border: Border.all(color: AppColors.border, width: 1),
              boxShadow: AppShadows.sm,
            ),
            child: Column(
              children: [
                // ─── Total Outstanding (highlight) ──────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(AppSpacing.radiusMd),
                      topRight: Radius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Outstanding',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currencyFormat.format(appState.totalOutstanding),
                            style: AppTypography.h2.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: const Icon(
                           Icons.account_balance_wallet_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Individual Pending Payments (up to 3) ──────────
                if (dashboardPayments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: Center(
                      child: Text(
                        'No pending payments outstanding',
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                    ),
                  )
                else
                  ...dashboardPayments.asMap().entries.map((entry) {
                    final index = entry.key;
                    final payment = entry.value;
                    final isLast = index == dashboardPayments.length - 1;

                    return Column(
                      children: [
                        _PaymentRow(
                          icon: payment.isEvent ? Icons.celebration_outlined : Icons.person_outline_rounded,
                          label: payment.name,
                          subtitle: payment.type,
                          amount: currencyFormat.format(payment.amount),
                          iconColor: payment.isEvent ? AppColors.secondaryDark : AppColors.warningDark,
                          iconBgColor: payment.isEvent ? AppColors.secondarySurface : AppColors.warningSurface,
                          onTap: () {
                            if (payment.isEvent) {
                              final eventId = payment.id.replaceFirst('evt_', '');
                              final event = appState.events.firstWhere((e) => e.id == eventId);
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => EventDetailsScreen(event: event)),
                              );
                            } else {
                              final customerId = payment.id.replaceFirst('cust_', '');
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => CustomerDetailsScreen(customerId: customerId)),
                              );
                            }
                          },
                          isLast: isLast,
                        ),
                        if (!isLast) const Divider(height: 0, indent: 56, endIndent: 16),
                      ],
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ─── SECTION 4: UPCOMING REMINDERS ────────────────────────────────
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildUpcomingReminders(BuildContext context, AppState appState) {
    final reminders = appState.reminders;

    if (reminders.isEmpty) return const SizedBox.shrink();

    // Show maximum of 3 reminders on dashboard
    final dashboardReminders = reminders.take(3).toList();

    return Column(
      children: [
        AppSpacing.vXl,
        SectionHeader(
          title: 'Upcoming Reminders',
          actionLabel: 'All',
          onAction: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const RemindersScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;
                  const curve = Curves.fastOutSlowIn;
                  var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                  var offsetAnimation = animation.drive(tween);
                  return SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  );
                },
              ),
            );
          },
        ),
        AppSpacing.vXs,
        Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            children: dashboardReminders.map((reminder) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: ReminderCard(
                  title: reminder.title,
                  subtitle: reminder.subtitle,
                  time: reminder.time,
                  icon: reminder.icon,
                  iconColor: reminder.iconColor,
                  iconBackgroundColor: reminder.iconBackgroundColor,
                  onTap: () {},
                  onDismiss: () {
                    appState.toggleReminder(reminder.id);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ─── SECTION 5: QUICK ACTIONS ─────────────────────────────────────
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      children: [
        AppSpacing.vXl,
        SectionHeader(
          title: 'Quick Actions',
        ),
        AppSpacing.vXs,
        Padding(
          padding: AppSpacing.pagePadding,
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 0.70,
            children: [
              QuickActionButton(
                label: 'Add\nCustomer',
                icon: Icons.person_add_rounded,
                iconColor: AppColors.secondary,
                iconBackgroundColor: AppColors.secondaryBg,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AddCustomerScreen(),
                    ),
                  );
                },
              ),
              QuickActionButton(
                label: 'Add\nEvent',
                icon: Icons.event_rounded,
                iconColor: AppColors.successDark,
                iconBackgroundColor: AppColors.successBg,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const AddEventSheet(),
                  );
                },
              ),
              QuickActionButton(
                label: 'Generate\nQuotation',
                icon: Icons.request_quote_rounded,
                iconColor: AppColors.warningDark,
                iconBackgroundColor: AppColors.warningBg,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const QuotationGeneratorScreen(),
                    ),
                  );
                },
              ),
              QuickActionButton(
                label: 'View\nReports',
                icon: Icons.bar_chart_rounded,
                iconColor: AppColors.primarySubtle,
                iconBackgroundColor: AppColors.surface,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ReportsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showEventDetails(BuildContext context, Event event) {
    final format = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusMd),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                event.eventName,
                style: AppTypography.title.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            StatusChip(
              label: event.status == StatusType.active ? 'Confirmed' : 'Pending',
              statusType: event.status,
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.calendar_today_rounded, 'Date & Time', DateFormat('MMM dd, yyyy · h:mm a').format(event.eventDate)),
            _buildDetailRow(Icons.people_rounded, 'Guests', '${event.guestCount} Pax'),
            _buildDetailRow(Icons.location_on_rounded, 'Venue', event.venue),
            _buildDetailRow(Icons.category_rounded, 'Type', event.eventType),
            const Divider(height: 24),
            _buildDetailRow(Icons.payments_rounded, 'Total Budget', format.format(event.budget)),
            _buildDetailRow(Icons.check_circle_rounded, 'Advance Paid', format.format(event.advancePaid), color: AppColors.successDark),
            _buildDetailRow(Icons.pending_actions_rounded, 'Balance Due', format.format(event.balancePending), color: AppColors.dangerDark, isBold: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close', style: AppTypography.label.copyWith(color: AppColors.secondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {Color? color, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textTertiary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: color ?? AppColors.textPrimary,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// ─── PRIVATE HELPER WIDGETS ──────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.icon,
    required this.label,
    this.subtitle,
    required this.amount,
    required this.iconColor,
    required this.iconBgColor,
    this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final String amount;
  final Color iconColor;
  final Color iconBgColor;
  final VoidCallback? onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: isLast
          ? const BorderRadius.only(
              bottomLeft: Radius.circular(AppSpacing.radiusMd),
              bottomRight: Radius.circular(AppSpacing.radiusMd),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            AppSpacing.hSm,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              amount,
              style: AppTypography.title.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

/// A premium quotation calculator sheet.
class _QuotationSheet extends StatefulWidget {
  const _QuotationSheet();

  @override
  State<_QuotationSheet> createState() => _QuotationSheetState();
}

class _QuotationSheetState extends State<_QuotationSheet> {
  double _guests = 150;
  double _costPerPlate = 350;
  String _menuType = 'Standard Veg';

  double get _subtotal => _guests * _costPerPlate;
  double get _gst => _subtotal * 0.18;
  double get _total => _subtotal + _gst;

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + bottomInset,
      ),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.radiusLg),
          topRight: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Generate Quotation', style: AppTypography.h3.copyWith(fontWeight: FontWeight.w700)),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColors.textTertiary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          AppSpacing.vSm,
          Text('Menu Category', style: AppTypography.label),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: AppSpacing.borderRadiusSm,
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _menuType,
                isExpanded: true,
                dropdownColor: AppColors.card,
                items: ['Standard Veg', 'Premium Veg', 'Standard Non-Veg', 'Deluxe Buffet'].map((t) {
                  return DropdownMenuItem(value: t, child: Text(t));
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _menuType = val;
                      if (val == 'Standard Veg') _costPerPlate = 350;
                      if (val == 'Premium Veg') _costPerPlate = 450;
                      if (val == 'Standard Non-Veg') _costPerPlate = 550;
                      if (val == 'Deluxe Buffet') _costPerPlate = 750;
                    });
                  }
                },
              ),
            ),
          ),
          AppSpacing.vSm,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Number of Guests: ${_guests.toInt()}', style: AppTypography.label),
            ],
          ),
          Slider(
            value: _guests,
            min: 10,
            max: 1000,
            divisions: 99,
            activeColor: AppColors.secondary,
            inactiveColor: AppColors.border,
            onChanged: (val) => setState(() => _guests = val),
          ),
          AppSpacing.vSm,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cost per Plate: ${format.format(_costPerPlate)}', style: AppTypography.label),
            ],
          ),
          Slider(
            value: _costPerPlate,
            min: 150,
            max: 2000,
            divisions: 185,
            activeColor: AppColors.secondary,
            inactiveColor: AppColors.border,
            onChanged: (val) => setState(() => _costPerPlate = val),
          ),
          const Divider(height: 24),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppSpacing.borderRadiusSm,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildCalcRow('Subtotal (${_guests.toInt()} × ${format.format(_costPerPlate)})', format.format(_subtotal)),
                const SizedBox(height: 6),
                _buildCalcRow('GST (18% Catering Service)', format.format(_gst)),
                const Divider(height: 16),
                _buildCalcRow('Estimated Total Quote', format.format(_total), isTotal: true),
              ],
            ),
          ),
          AppSpacing.vLg,
          PrimaryButton(
            label: 'Save & Share Quotation',
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Quotation of ${format.format(_total)} generated and saved!'),
                  backgroundColor: AppColors.successDark,
                ),
              );
            },
          ),
          AppSpacing.vSm,
        ],
      ),
    );
  }

  Widget _buildCalcRow(String label, String val, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary)
              : AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          val,
          style: isTotal
              ? AppTypography.title.copyWith(fontWeight: FontWeight.w800, color: AppColors.secondary)
              : AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}


