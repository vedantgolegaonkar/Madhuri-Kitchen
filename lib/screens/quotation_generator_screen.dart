import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../core/theme/theme.dart';
import '../widgets/widgets.dart';
import '../utils/pdf_generator.dart';
import '../utils/share_helper.dart';
import '../models/event.dart' as md;
import '../models/quotation.dart';
import '../widgets/status_chip.dart';
import '../core/state/app_state_provider.dart';

class QuotationGeneratorScreen extends StatefulWidget {
  const QuotationGeneratorScreen({super.key});

  @override
  State<QuotationGeneratorScreen> createState() => _QuotationGeneratorScreenState();
}

class _QuotationGeneratorScreenState extends State<QuotationGeneratorScreen> {
  final _clientNameController = TextEditingController();
  final _guestCountController = TextEditingController(text: '100');
  final _amountController = TextEditingController(text: '50000');
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  String _eventType = 'Marriage';

  final List<String> _eventTypes = [
    'Birthday',
    'Marriage',
    'Corporate',
    'Housewarming',
    'Religious',
    'Custom',
  ];

  @override
  void dispose() {
    _clientNameController.dispose();
    _guestCountController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveInvoice() {
    final clientName = _clientNameController.text.trim();
    if (clientName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Client Name first.')),
      );
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final eventId = 'evt_${DateTime.now().millisecondsSinceEpoch}';
    final quotationId = 'quot_${DateTime.now().millisecondsSinceEpoch}';

    final quotation = Quotation(
      id: quotationId,
      clientName: clientName,
      eventId: eventId,
      pdfStorageUrl: '',
      totalAmount: amount,
      createdAt: DateTime.now(),
      status: InvoiceStatus.unpaid,
    );

    AppStateProvider.of(context).addInvoice(quotation);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invoice saved successfully!')),
    );
    Navigator.of(context).pop();
  }

  Future<void> _sendOnWhatsApp() async {
    final clientName = _clientNameController.text.trim();
    if (clientName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Client Name first.')),
      );
      return;
    }

    final guestCount = int.tryParse(_guestCountController.text.trim()) ?? 0;
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    final notes = _notesController.text.trim();

    final eventId = 'evt_${DateTime.now().millisecondsSinceEpoch}';
    final quotationId = 'quot_${DateTime.now().millisecondsSinceEpoch}';

    final event = md.Event(
      id: eventId,
      eventName: '$_eventType for $clientName',
      clientName: clientName,
      mobileNumber: '',
      eventDate: _selectedDate,
      endTime: _selectedDate.add(const Duration(hours: 4)),
      guestCount: guestCount,
      venue: 'TBD',
      eventType: _eventType,
      status: StatusType.inquiry,
      budget: amount,
      advancePaid: 0,
      notes: notes,
    );

    final quotation = Quotation(
      id: quotationId,
      clientName: clientName,
      eventId: eventId,
      pdfStorageUrl: '',
      totalAmount: amount,
      createdAt: DateTime.now(),
      status: InvoiceStatus.unpaid,
    );

    try {
      final bytes = await PdfGenerator.generateQuotationPdf(
        event: event,
        quotation: quotation,
        businessName: "Madhuri's Kitchen",
        businessAddress: "Pune, Maharashtra",
        businessPhone: "+91 9876543210",
      );

      // Save to database
      if (mounted) {
        AppStateProvider.of(context).addInvoice(quotation);
      }

      // Share the PDF
      await ShareHelper.sharePdfBytes(bytes: bytes, filename: 'Quotation_$clientName');
      
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error generating PDF: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Generate Quotation'),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.pagePadding.copyWith(top: AppSpacing.md, bottom: AppSpacing.xxxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFormSection(),
            AppSpacing.vXl,
            _buildPreviewSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection() {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: AppShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quotation Details', style: AppTypography.h3),
          const Divider(height: 24),
          
          Text('Client Name', style: AppTypography.label),
          const SizedBox(height: 6),
          TextFormField(
            controller: _clientNameController,
            style: AppTypography.bodyMedium,
            decoration: InputDecoration(
              hintText: 'e.g. Rahul Singh',
              hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            onChanged: (_) => setState(() {}),
          ),
          AppSpacing.vSm,

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Event Type', style: AppTypography.label),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: AppSpacing.borderRadiusSm,
                        border: Border.all(color: AppColors.border, width: 1.5),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _eventType,
                          isExpanded: true,
                          icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                          dropdownColor: AppColors.card,
                          style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                          items: _eventTypes.map((type) {
                            return DropdownMenuItem(value: type, child: Text(type));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _eventType = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Event Date', style: AppTypography.label),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: AppSpacing.borderRadiusSm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: AppSpacing.borderRadiusSm,
                          border: Border.all(color: AppColors.border, width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('dd MMM, yyyy').format(_selectedDate),
                              style: AppTypography.bodyMedium,
                            ),
                            const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vSm,

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guest Count', style: AppTypography.label),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _guestCountController,
                      style: AppTypography.bodyMedium,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Amount (₹)', style: AppTypography.label),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _amountController,
                      style: AppTypography.bodyMedium,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vSm,

          Text('Notes / Special Requirements', style: AppTypography.label),
          const SizedBox(height: 6),
          TextFormField(
            controller: _notesController,
            style: AppTypography.bodyMedium,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Any special inclusions...',
              hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSection() {
    final clientName = _clientNameController.text.trim().isEmpty ? 'Client Name' : _clientNameController.text.trim();
    final guestCount = _guestCountController.text.trim().isEmpty ? '0' : _guestCountController.text.trim();
    final amountText = _amountController.text.trim().isEmpty ? '0' : _amountController.text.trim();
    final amount = double.tryParse(amountText) ?? 0.0;
    final formattedAmount = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(amount);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quotation Preview', style: AppTypography.h2),
        AppSpacing.vMd,
        Container(
          width: double.infinity,
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: AppSpacing.borderRadiusLg,
            boxShadow: AppShadows.md,
            border: Border.all(color: AppColors.borderLight, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('QUOTATION', style: AppTypography.overline.copyWith(color: AppColors.secondary, fontSize: 12)),
                      Text('Madhuri\'s Kitchen', style: AppTypography.h3.copyWith(color: AppColors.primary)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: AppSpacing.borderRadiusFull,
                    ),
                    child: Text('EST-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}', 
                      style: AppTypography.caption.copyWith(color: AppColors.secondaryDark, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const Divider(height: 32),
              
              // Client Info
              Text('Prepared For', style: AppTypography.caption),
              AppSpacing.vXxs,
              Text(clientName, style: AppTypography.title),
              AppSpacing.vLg,

              // Event Details Grid
              Row(
                children: [
                  Expanded(child: _buildPreviewDetail('Event Type', _eventType)),
                  Expanded(child: _buildPreviewDetail('Date', DateFormat('dd MMM, yyyy').format(_selectedDate))),
                  Expanded(child: _buildPreviewDetail('Guests', guestCount)),
                ],
              ),
              AppSpacing.vLg,

              // Notes
              if (_notesController.text.trim().isNotEmpty) ...[
                Text('Notes', style: AppTypography.caption),
                AppSpacing.vXxs,
                Text(_notesController.text.trim(), style: AppTypography.bodyMedium),
                AppSpacing.vLg,
              ],

              // Total Amount
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppSpacing.borderRadiusMd,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Estimated Amount', style: AppTypography.bodyMedium),
                    Text(formattedAmount, style: AppTypography.h2.copyWith(color: AppColors.secondaryDark)),
                  ],
                ),
              ),
              AppSpacing.vXl,

              // Actions
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  PrimaryButton(
                    label: 'Generate',
                    icon: Icons.save_rounded,
                    onPressed: _saveInvoice,
                  ),
                  SecondaryButton(
                    label: 'Send on Whatsapp',
                    icon: FontAwesomeIcons.whatsapp,
                    onPressed: _sendOnWhatsApp,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.caption),
        AppSpacing.vXxs,
        Text(value, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
