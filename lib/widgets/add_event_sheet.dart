import '../utils/toast_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import 'widgets.dart';

/// Bottom sheet form to add or edit a catering event.
class AddEventSheet extends StatefulWidget {
  final Event? eventToEdit;
  const AddEventSheet({super.key, this.eventToEdit});

  @override
  State<AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends State<AddEventSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _venueController = TextEditingController();
  final _guestsController = TextEditingController(text: '100');
  final _budgetController = TextEditingController(text: '50000');
  final _advanceController = TextEditingController(text: '10000');
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 16, minute: 0);
  String _eventType = 'Marriage';
  StatusType _status = StatusType.pending;

  final List<String> _eventTypes = [
    'Birthday',
    'Marriage',
    'Corporate',
    'Housewarming',
    'Religious',
    'Custom',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.eventToEdit != null) {
      final e = widget.eventToEdit!;
      _nameController.text = e.eventName;
      _clientNameController.text = e.clientName;
      _mobileController.text = e.mobileNumber;
      _venueController.text = e.venue;
      _guestsController.text = e.guestCount.toString();
      _budgetController.text = e.budget.toStringAsFixed(0);
      _advanceController.text = e.advancePaid.toStringAsFixed(0);
      _notesController.text = e.notes;
      _selectedDate = e.eventDate;
      _startTime = TimeOfDay.fromDateTime(e.eventDate);
      _endTime = TimeOfDay.fromDateTime(e.endTime);
      _eventType = e.eventType;
      _status = e.status;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _clientNameController.dispose();
    _mobileController.dispose();
    _venueController.dispose();
    _guestsController.dispose();
    _budgetController.dispose();
    _advanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  DateTime get _eventStartDateTime {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _startTime.hour,
      _startTime.minute,
    );
  }

  DateTime get _eventEndDateTime {
    var endDt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _endTime.hour,
      _endTime.minute,
    );
    // If end time is before start time, assume it ends the next day
    if (endDt.isBefore(_eventStartDateTime)) {
      endDt = endDt.add(const Duration(days: 1));
    }
    return endDt;
  }

  void _saveEvent() {
    if (_formKey.currentState!.validate()) {
      final appState = AppStateProvider.of(context);
      final isEdit = widget.eventToEdit != null;
      
      final budget = double.tryParse(_budgetController.text) ?? 50000.0;
      final advance = double.tryParse(_advanceController.text) ?? 10000.0;

      final newEvent = Event(
        id: isEdit ? widget.eventToEdit!.id : 'ev_${DateTime.now().millisecondsSinceEpoch}',
        eventName: _nameController.text.trim(),
        clientName: _clientNameController.text.trim(),
        mobileNumber: _mobileController.text.trim(),
        eventDate: _eventStartDateTime,
        endTime: _eventEndDateTime,
        venue: _venueController.text.trim(),
        guestCount: int.tryParse(_guestsController.text) ?? 100,
        budget: budget,
        advancePaid: advance,
        status: _status,
        eventType: _eventType,
        notes: _notesController.text.trim(),
      );

      if (isEdit) {
        appState.updateEvent(newEvent);
      } else {
        appState.addEvent(newEvent);
      }
      
      Navigator.pop(context);
      
      ToastHelper.showSuccess(context, 'Event "${newEvent.eventName}" ${isEdit ? 'updated' : 'saved'} successfully!');
    }
  }

  Widget _buildAvailabilitySection(bool isAvailable) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isAvailable ? AppColors.successSurface : AppColors.dangerSurface,
        borderRadius: AppSpacing.borderRadiusSm,
        border: Border.all(
          color: isAvailable ? AppColors.success : AppColors.danger,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isAvailable ? Icons.check_circle_rounded : Icons.warning_rounded,
            color: isAvailable ? AppColors.successDark : AppColors.dangerDark,
          ),
          AppSpacing.hSm,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAvailable ? 'Available' : 'Conflict Detected',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isAvailable ? AppColors.successDark : AppColors.dangerDark,
                  ),
                ),
                Text(
                  isAvailable
                      ? 'No scheduling conflicts for this time slot.'
                      : 'Another event is already scheduled during this time!',
                  style: AppTypography.caption.copyWith(
                    color: isAvailable ? AppColors.successDark : AppColors.dangerDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final appState = AppStateProvider.of(context);
    final isAvailable = appState.isEventTimeAvailable(
      _eventStartDateTime, 
      _eventEndDateTime,
      excludeEventId: widget.eventToEdit?.id,
    );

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
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ─── Header ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.eventToEdit != null ? 'Edit Event' : 'New Event',
                    style: AppTypography.h3.copyWith(fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textTertiary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 16),
              AppSpacing.vSm,

              // ─── Client Details ─────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mobile Number', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _mobileController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: 'e.g. +91 9876543210',
                            hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vSm,

              // ─── Event Name ─────────────────────────────────────────
              Text('Event Name', style: AppTypography.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'e.g. Sharma Anniversary',
                  hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter event name' : null,
              ),
              AppSpacing.vSm,

              // ─── Event Date & Time ──────────────────────────────────
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date', style: AppTypography.label),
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
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start Time', style: AppTypography.label),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _pickTime(true),
                          borderRadius: AppSpacing.borderRadiusSm,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: AppSpacing.borderRadiusSm,
                              border: Border.all(color: AppColors.border, width: 1.5),
                            ),
                            child: Center(
                              child: Text(_startTime.format(context), style: AppTypography.bodyMedium),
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
                        Text('End Time', style: AppTypography.label),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _pickTime(false),
                          borderRadius: AppSpacing.borderRadiusSm,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: AppSpacing.borderRadiusSm,
                              border: Border.all(color: AppColors.border, width: 1.5),
                            ),
                            child: Center(
                              child: Text(_endTime.format(context), style: AppTypography.bodyMedium),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vLg,

              // ─── Availability Section ───────────────────────────────
              _buildAvailabilitySection(isAvailable),
              AppSpacing.vLg,

              // ─── Venue ──────────────────────────────────────────────
              Text('Location / Venue', style: AppTypography.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _venueController,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Enter venue / address',
                  hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter venue' : null,
              ),
              AppSpacing.vSm,

              // ─── Event Type & Status ────────────────────────────────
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
                        Text('Status', style: AppTypography.label),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: AppSpacing.borderRadiusSm,
                            border: Border.all(color: AppColors.border, width: 1.5),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<StatusType>(
                              value: _status,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                              dropdownColor: AppColors.card,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                              items: [
                                DropdownMenuItem(
                                  value: StatusType.inquiry,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8, height: 8,
                                        decoration: const BoxDecoration(color: AppColors.secondary, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Inquiry'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: StatusType.pending,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8, height: 8,
                                        decoration: const BoxDecoration(color: AppColors.warning, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Pending'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: StatusType.active,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8, height: 8,
                                        decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Confirmed'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: StatusType.cancelled,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8, height: 8,
                                        decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Cancelled'),
                                    ],
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) setState(() => _status = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vSm,

              // ─── Guest Count, Budget & Advance ──────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Guest Count', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _guestsController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) => (value == null || int.tryParse(value) == null) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total Amount (₹)', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _budgetController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) => (value == null || double.tryParse(value) == null) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Advance (₹)', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _advanceController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) => (value == null || double.tryParse(value) == null) ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vSm,

              // ─── Notes ──────────────────────────────────────────────
              Text('Notes / Special Instructions', style: AppTypography.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _notesController,
                style: AppTypography.bodyMedium,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Any special requirements for the event?',
                  hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              AppSpacing.vLg,

              // ─── Actions ───────────────────────────────────────────
              Column(
                children: [
                  PrimaryButton(
                    label: widget.eventToEdit != null ? 'Save Changes' : 'Save Event',
                    onPressed: _saveEvent,
                  ),
                  AppSpacing.vSm,
                  OutlinedButton(
                    onPressed: () => _saveEvent(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      side: const BorderSide(color: AppColors.secondary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: AppSpacing.borderRadiusSm),
                    ),
                    child: Text('Save & Generate Quotation', style: AppTypography.label.copyWith(color: AppColors.secondaryDark)),
                  ),
                  AppSpacing.vSm,
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: Text('Cancel', style: AppTypography.label.copyWith(color: AppColors.textSecondary)),
                  ),
                ],
              ),
              AppSpacing.vSm,
            ],
          ),
        ),
      ),
    );
  }
}
