import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/status_chip.dart';
import '../widgets/add_event_sheet.dart';

class EventDetailsScreen extends StatelessWidget {
  final Event event;

  const EventDetailsScreen({super.key, required this.event});

  Future<void> _callClient(BuildContext context) async {
    if (event.mobileNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mobile number provided for this client.')),
      );
      return;
    }
    final url = Uri.parse('tel:${event.mobileNumber}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch dialer for ${event.mobileNumber}.')),
        );
      }
    }
  }

  void _generateQuote(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Quotation generated successfully!'),
        backgroundColor: AppColors.successDark,
      ),
    );
  }

  void _editEvent(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEventSheet(eventToEdit: event),
    );
  }

  void _deleteEvent(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text('Are you sure you want to delete "${event.eventName}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              AppStateProvider.of(context).deleteEvent(event.id);
              Navigator.of(ctx).pop(); // pop dialog
              Navigator.of(context).pop(); // pop screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Event "${event.eventName}" deleted.'),
                  backgroundColor: AppColors.dangerDark,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.secondary),
          AppSpacing.hSm,
          Text(
            title,
            style: AppTypography.title.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlighted = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
                color: valueColor ?? AppColors.textPrimary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('hh:mm a');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Event Details'),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        actions: [
          StatusChip(label: event.status.name.toUpperCase(), statusType: event.status),
          AppSpacing.hMd,
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event.eventName,
              style: AppTypography.h2.copyWith(fontWeight: FontWeight.bold),
            ),
            AppSpacing.vMd,

            // ─── Client Information ───
            _buildSectionHeader('Client Information', Icons.person_outline),
            _buildCard(
              child: Column(
                children: [
                  _buildInfoRow('Client Name', event.clientName),
                  _buildInfoRow('Mobile Number', event.mobileNumber),
                ],
              ),
            ),

            // ─── Event Information ───
            _buildSectionHeader('Event Information', Icons.event_outlined),
            _buildCard(
              child: Column(
                children: [
                  _buildInfoRow('Date', dateFormat.format(event.eventDate)),
                  _buildInfoRow('Start Time', timeFormat.format(event.eventDate)),
                  _buildInfoRow('End Time', timeFormat.format(event.endTime)),
                  _buildInfoRow('Location', event.venue),
                  _buildInfoRow('Guest Count', '${event.guestCount} Pax'),
                  _buildInfoRow('Type', event.eventType),
                ],
              ),
            ),

            // ─── Payment Information ───
            _buildSectionHeader('Payment Information', Icons.payments_outlined),
            _buildCard(
              child: Column(
                children: [
                  _buildInfoRow('Total Amount', currencyFormat.format(event.budget), isHighlighted: true),
                  _buildInfoRow('Advance Paid', currencyFormat.format(event.advancePaid), valueColor: AppColors.successDark),
                  const Divider(height: 16),
                  _buildInfoRow('Pending Amount', currencyFormat.format(event.balancePending), isHighlighted: true, valueColor: event.balancePending > 0 ? AppColors.dangerDark : null),
                ],
              ),
            ),

            // ─── Notes ───
            if (event.notes.isNotEmpty) ...[
              _buildSectionHeader('Notes', Icons.notes_outlined),
              _buildCard(
                child: Text(
                  event.notes,
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],

            AppSpacing.vLg,

            // ─── Actions Grid ───
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callClient(context),
                    icon: const Icon(Icons.phone_outlined, size: 18),
                    label: const Text('Call Client'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.successDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
                    ),
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _generateQuote(context),
                    icon: const Icon(Icons.description_outlined, size: 18),
                    label: const Text('Generate Quote'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.vSm,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editEvent(context),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit Event'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
                    ),
                  ),
                ),
                AppSpacing.hSm,
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteEvent(context),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Delete Event'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.dangerLight, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.vXl,
          ],
        ),
      ),
    );
  }
}
