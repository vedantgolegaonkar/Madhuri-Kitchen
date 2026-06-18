import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';
import '../widgets/add_event_sheet.dart';
import 'event_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  Color _getEventColor(String eventType) {
    switch (eventType.toLowerCase()) {
      case 'birthday':
        return AppColors.eventBirthday;
      case 'marriage':
        return AppColors.eventMarriage;
      case 'corporate':
        return AppColors.eventCorporate;
      case 'housewarming':
        return AppColors.eventHousewarming;
      case 'religious':
        return AppColors.eventReligious;
      default:
        return AppColors.eventCustom;
    }
  }

  Widget _buildSummaryCard(Map<String, dynamic> metrics) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: AppSpacing.borderRadiusLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${DateFormat('MMMM yyyy').format(_focusedDay)} Summary',
            style: AppTypography.title.copyWith(color: AppColors.textOnPrimary),
          ),
          AppSpacing.vMd,
          Row(
            children: [
              _buildMetric('Total Events', '${metrics['totalEvents']}', AppColors.secondaryLighter),
              _buildMetric('Completed', '${metrics['completedEvents']}', AppColors.successLight),
            ],
          ),
          AppSpacing.vMd,
          Row(
            children: [
              _buildMetric('Exp. Revenue', currencyFormat.format(metrics['expectedRevenue']), AppColors.textOnPrimary),
              _buildMetric('Pending', currencyFormat.format(metrics['pendingCollection']), AppColors.dangerLight),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value, Color valueColor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h3.copyWith(color: valueColor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final eventsByDate = appState.eventsByDate;
    final metrics = appState.getCalendarMetrics(_focusedDay);

    final selectedDateNormalized = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
    );

    final selectedDayEvents = eventsByDate[selectedDateNormalized] ?? [];
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildSummaryCard(metrics),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.card,
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TableCalendar<Event>(
                firstDay: DateTime.now().subtract(const Duration(days: 365 * 2)),
                lastDay: DateTime.now().add(const Duration(days: 365 * 2)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  }
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  setState(() {
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: (day) {
                  final date = DateTime(day.year, day.month, day.day);
                  return eventsByDate[date] ?? <Event>[];
                },
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Month',
                  CalendarFormat.twoWeeks: '2 Weeks',
                  CalendarFormat.week: 'Week',
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppColors.secondaryLight.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(color: AppColors.secondaryDark, fontWeight: FontWeight.bold),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: Colors.transparent, // Handled custom
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonTextStyle: TextStyle(color: AppColors.secondary),
                  formatButtonDecoration: BoxDecoration(
                    border: Border.fromBorderSide(BorderSide(color: AppColors.secondary)),
                    borderRadius: BorderRadius.all(Radius.circular(12.0)),
                  ),
                ),
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    if (events.isEmpty) return const SizedBox();
                    
                    return Positioned(
                      bottom: 1,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: events.take(4).map((event) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _getEventColor(event.eventType),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (selectedDayEvents.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32.0),
                      child: Center(
                        child: Text(
                          'No events scheduled for this day.',
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
                        ),
                      ),
                    );
                  }

                  final event = selectedDayEvents[index];
                  String statusStr = 'Pending';
                  if (event.status == StatusType.active) statusStr = 'Confirmed';
                  if (event.status == StatusType.inquiry) statusStr = 'Inquiry';
                  if (event.status == StatusType.completed) statusStr = 'Completed';
                  if (event.status == StatusType.cancelled) statusStr = 'Cancelled';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: EventCard(
                      eventName: event.eventName,
                      dateTime: DateFormat('h:mm a').format(event.eventDate),
                      guestCount: event.guestCount,
                      venue: event.venue,
                      eventType: event.eventType.toUpperCase(),
                      statusLabel: statusStr,
                      statusType: event.status,
                      accentColor: _getEventColor(event.eventType),
                      totalAmount: currencyFormat.format(event.budget),
                      pendingAmount: currencyFormat.format(event.balancePending),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EventDetailsScreen(event: event),
                          ),
                        );
                      },
                    ),
                  );
                },
                childCount: selectedDayEvents.isEmpty ? 1 : selectedDayEvents.length,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // If we wanted to pre-select date, we could pass it to AddEventSheet
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AddEventSheet(),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Event'),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
