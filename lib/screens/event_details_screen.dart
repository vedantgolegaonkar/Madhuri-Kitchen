import '../utils/toast_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/status_chip.dart';
import '../widgets/add_event_sheet.dart';
import '../models/quotation.dart';
import '../utils/pdf_generator.dart';
import '../utils/share_helper.dart';

class EventDetailsScreen extends StatelessWidget {
  final Event event;

  const EventDetailsScreen({super.key, required this.event});

  Future<void> _callClient(BuildContext context, Event currentEvent) async {
    if (currentEvent.mobileNumber.isEmpty) {
      ToastHelper.showInfo(context, 'No mobile number provided for this client.');
      return;
    }
    final url = Uri.parse('tel:${currentEvent.mobileNumber}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (context.mounted) {
        ToastHelper.showInfo(context, 'Could not launch dialer for ${currentEvent.mobileNumber}.');
      }
    }
  }

  Future<void> _generateQuote(BuildContext context, Event currentEvent) async {
    try {
      final quotationId = 'quot_${DateTime.now().millisecondsSinceEpoch}';
      final quotation = Quotation(
        id: quotationId,
        clientName: currentEvent.clientName,
        eventId: currentEvent.id,
        pdfStorageUrl: '',
        totalAmount: currentEvent.budget,
        createdAt: DateTime.now(),
        status: InvoiceStatus.unpaid,
      );

      final appState = AppStateProvider.of(context);
      final bytes = await PdfGenerator.generateQuotationPdf(
        event: currentEvent,
        quotation: quotation,
        businessName: appState.profileBusinessName,
        businessAddress: appState.profileAddress,
        businessPhone: appState.profilePhone,
      );

      if (context.mounted) {
        AppStateProvider.of(context).addInvoice(quotation);
        ToastHelper.showSuccess(context, 'Quotation generated and saved successfully!');
      }

      await ShareHelper.sharePdfBytes(bytes: bytes, filename: 'Quotation_${currentEvent.clientName}');

    } catch (e) {
      if (context.mounted) {
        ToastHelper.showError(context, 'Error generating quotation: $e');
      }
    }
  }

  void _editEvent(BuildContext context, Event currentEvent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEventSheet(eventToEdit: currentEvent),
    );
  }

  void _deleteEvent(BuildContext context, Event currentEvent) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text('Are you sure you want to delete "${currentEvent.eventName}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              AppStateProvider.of(context).deleteEvent(currentEvent.id);
              Navigator.of(ctx).pop(); // pop dialog
              Navigator.of(context).pop(); // pop screen
              ToastHelper.showError(context, 'Event "${currentEvent.eventName}" deleted.');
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
    final appState = AppStateProvider.of(context);
    final currentEvent = appState.events.firstWhere((e) => e.id == event.id, orElse: () => event);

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
          StatusChip(label: currentEvent.status.name.toUpperCase(), statusType: currentEvent.status),
          AppSpacing.hMd,
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentEvent.eventName,
              style: AppTypography.h2.copyWith(fontWeight: FontWeight.bold),
            ),
            AppSpacing.vMd,

            // ─── Client Information ───
            _buildSectionHeader('Client Information', Icons.person_outline),
            _buildCard(
              child: Column(
                children: [
                  _buildInfoRow('Client Name', currentEvent.clientName),
                  _buildInfoRow('Mobile Number', currentEvent.mobileNumber),
                ],
              ),
            ),

            // ─── Event Information ───
            _buildSectionHeader('Event Information', Icons.event_outlined),
            _buildCard(
              child: Column(
                children: [
                  _buildInfoRow('Date', dateFormat.format(currentEvent.eventDate)),
                  _buildInfoRow('Start Time', timeFormat.format(currentEvent.eventDate)),
                  _buildInfoRow('End Time', timeFormat.format(currentEvent.endTime)),
                  _buildInfoRow('Location', currentEvent.venue),
                  _buildInfoRow('Guest Count', '${currentEvent.guestCount} Pax'),
                  _buildInfoRow('Type', currentEvent.eventType),
                ],
              ),
            ),

            // ─── Payment Information ───
            _buildSectionHeader('Payment Information', Icons.payments_outlined),
            _buildCard(
              child: Column(
                children: [
                  _buildInfoRow('Total Amount', currencyFormat.format(currentEvent.budget), isHighlighted: true),
                  _buildInfoRow('Advance Paid', currencyFormat.format(currentEvent.advancePaid), valueColor: AppColors.successDark),
                  const Divider(height: 16),
                  _buildInfoRow('Pending Amount', currencyFormat.format(currentEvent.balancePending), isHighlighted: true, valueColor: currentEvent.balancePending > 0 ? AppColors.dangerDark : null),
                ],
              ),
            ),

            // ─── Notes ───
            if (currentEvent.notes.isNotEmpty) ...[
              _buildSectionHeader('Notes', Icons.notes_outlined),
              _buildCard(
                child: Text(
                  currentEvent.notes,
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
                    onPressed: () => _callClient(context, currentEvent),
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
                    onPressed: () => _generateQuote(context, currentEvent),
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
                    onPressed: () => _editEvent(context, currentEvent),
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
                    onPressed: () => _deleteEvent(context, currentEvent),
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
