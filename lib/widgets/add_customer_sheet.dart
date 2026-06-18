import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import 'widgets.dart';

/// Bottom sheet form to add a new customer subscriber.
class AddCustomerSheet extends StatefulWidget {
  const AddCustomerSheet({super.key});

  @override
  State<AddCustomerSheet> createState() => _AddCustomerSheetState();
}

class _AddCustomerSheetState extends State<AddCustomerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _rateController = TextEditingController(text: '4500');
  final _tiffinsController = TextEditingController(text: '1');
  final _balanceController = TextEditingController(text: '0');

  String _subscriptionType = 'Full Day Tiffin';
  StatusType _status = StatusType.active;

  final List<String> _subTypes = [
    'Full Day Tiffin',
    'Lunch Only',
    'Dinner Only',
    'None',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _rateController.dispose();
    _tiffinsController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _saveForm(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      final appState = AppStateProvider.of(context);
      final newCustomer = Customer(
        id: 'cust_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        subscriptionType: _subscriptionType,
        status: _status,
        monthlyRate: double.tryParse(_rateController.text) ?? 0.0,
        balancePending: double.tryParse(_balanceController.text) ?? 0.0,
        joiningDate: DateTime.now(),
        numberOfTiffins: int.tryParse(_tiffinsController.text) ?? 1,
      );

      appState.addCustomer(newCustomer);
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Customer "${newCustomer.name}" added successfully'),
          backgroundColor: AppColors.successDark,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Media query to handle soft keyboard overlay on mobile devices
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
                    'Add New Customer',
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

              // ─── Customer Name ──────────────────────────────────────
              Text('Customer Name', style: AppTypography.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                style: AppTypography.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Enter name (e.g. Madhuri Patil)',
                  hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
              AppSpacing.vSm,

              // ─── Phone Number ───────────────────────────────────────
              Text('Phone Number', style: AppTypography.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _phoneController,
                style: AppTypography.bodyMedium,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter 10-digit mobile number',
                  hintStyle: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
              AppSpacing.vSm,

              // ─── Subscription & Status ─────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Subscription', style: AppTypography.label),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: AppSpacing.borderRadiusSm,
                            border: Border.all(color: AppColors.border, width: 1.5),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _subscriptionType,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                              dropdownColor: AppColors.card,
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                              items: _subTypes.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _subscriptionType = val);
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
                        Text('Initial Status', style: AppTypography.label),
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
                                  value: StatusType.active,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Active'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: StatusType.paused,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(color: AppColors.primaryMuted, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Paused'),
                                    ],
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: StatusType.stopped,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                                      ),
                                      const SizedBox(width: 8),
                                      const Text('Stopped'),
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

              // ─── Monthly Rate, Number of Tiffins, Pending Balance ───
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly Rate (₹)', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _rateController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) {
                            if (value == null || double.tryParse(value) == null) {
                              return 'Enter rate';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('No. of Tiffins', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _tiffinsController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) {
                            if (value == null || int.tryParse(value) == null || int.parse(value) <= 0) {
                              return 'Min 1';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pending Bal (₹)', style: AppTypography.label),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _balanceController,
                          style: AppTypography.bodyMedium,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          ),
                          validator: (value) {
                            if (value == null || double.tryParse(value) == null) {
                              return 'Enter balance';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vLg,

              // ─── Actions ───────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  AppSpacing.hSm,
                  Expanded(
                    child: PrimaryButton(
                      label: 'Save Customer',
                      onPressed: () => _saveForm(context),
                    ),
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
