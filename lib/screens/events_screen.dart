import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';
import '../widgets/add_event_sheet.dart';
import 'event_details_screen.dart';

/// Events tab screen showing all catering events.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'Inquiry'; // 'Inquiry', 'Confirmed', 'Completed', 'Cancelled'
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _simulateLoading();
  }

  void _simulateLoading() {
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    // Filter events
    final filteredEvents = appState.events.where((event) {
      // 1. Search Query Filter
      final matchesSearch = event.eventName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          event.venue.toLowerCase().contains(_searchQuery.toLowerCase());

      // 2. Status Filter
      bool matchesFilter = false;
      if (_selectedFilter == 'Inquiry') {
        matchesFilter = event.status == StatusType.inquiry || event.status == StatusType.pending;
      } else if (_selectedFilter == 'Confirmed') {
        matchesFilter = event.status == StatusType.active;
      } else if (_selectedFilter == 'Completed') {
        matchesFilter = event.status == StatusType.completed;
      } else if (_selectedFilter == 'Cancelled') {
        matchesFilter = event.status == StatusType.cancelled;
      }

      return matchesSearch && matchesFilter;
    }).toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Events', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ─── Search ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs,
            ),
            child: AppSearchBar(
              hint: 'Search events...',
              onChanged: (query) {
                setState(() => _searchQuery = query);
              },
            ),
          ),

          // ─── Filters ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Inquiry', 'Confirmed', 'Completed', 'Cancelled'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: ChoiceChip(
                    label: Text(
                      filter,
                      style: AppTypography.caption.copyWith(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.secondary,
                    backgroundColor: AppColors.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.borderRadiusFull,
                      side: BorderSide(
                        color: isSelected ? Colors.transparent : AppColors.border,
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedFilter = filter);
                      }
                    },
                  ),
                );
                }).toList(),
              ),
            ),
          ),
          AppSpacing.vXs,

          // ─── Events List ──────────────────────────────────────
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.secondary),
                  )
                : filteredEvents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _searchQuery.isNotEmpty ? Icons.search_off_rounded : Icons.event_busy_outlined,
                              size: 48,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No results found for "$_searchQuery"'
                                  : 'No $_selectedFilter events found',
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        itemCount: filteredEvents.length,
                        itemBuilder: (context, index) {
                          final event = filteredEvents[index];

                          Color accent;
                          if (event.status == StatusType.completed) {
                            accent = AppColors.success;
                          } else if (event.status == StatusType.cancelled) {
                            accent = AppColors.danger;
                          } else if (event.daysRemaining <= 2) {
                            accent = AppColors.danger;
                          } else if (event.daysRemaining <= 5) {
                            accent = AppColors.warning;
                          } else {
                            accent = AppColors.secondary;
                          }
                          
                          String statusStr = 'Pending';
                          if (event.status == StatusType.active) statusStr = 'Confirmed';
                          if (event.status == StatusType.inquiry) statusStr = 'Inquiry';
                          if (event.status == StatusType.completed) statusStr = 'Completed';
                          if (event.status == StatusType.cancelled) statusStr = 'Cancelled';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: EventCard(
                              eventName: event.eventName,
                              dateTime: DateFormat('MMM dd, yyyy · h:mm a').format(event.eventDate),
                              guestCount: event.guestCount,
                              venue: event.venue,
                              eventType: event.eventType.toUpperCase(),
                              statusLabel: statusStr,
                              statusType: event.status,
                              accentColor: accent,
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
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AddEventSheet(),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Event'),
      ),
    );
  }

}

