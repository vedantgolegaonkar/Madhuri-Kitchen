import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';

/// Screen to add or edit a customer subscription.
class AddCustomerScreen extends StatefulWidget {
  final Customer? customerToEdit;
  const AddCustomerScreen({super.key, this.customerToEdit});

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _tiffinsController = TextEditingController(text: '1');
  final _rateController = TextEditingController(text: '4500');
  final _notesController = TextEditingController();

  // Form State
  String _selectedTiffinType = 'Both'; // 'Lunch', 'Dinner', 'Both'
  DateTime _startDate = DateTime.now();

  // Focus Nodes for keyboard navigation
  final _nameFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _addressFocusNode = FocusNode();
  final _tiffinsFocusNode = FocusNode();
  final _rateFocusNode = FocusNode();
  final _notesFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.customerToEdit != null) {
      final cust = widget.customerToEdit!;
      _nameController.text = cust.name;
      _phoneController.text = cust.phone;
      _addressController.text = cust.address;
      _tiffinsController.text = cust.numberOfTiffins.toString();
      _rateController.text = cust.monthlyRate.toStringAsFixed(0);
      _notesController.text = cust.notes;
      _startDate = cust.joiningDate;
      _selectedTiffinType = _mapSubscriptionTypeToTiffinType(cust.subscriptionType);
    } else {
      _updateDynamicRate(); // Set initial dynamic rate for new customers
    }
  }

  String _mapSubscriptionTypeToTiffinType(String subType) {
    switch (subType) {
      case 'Lunch Only':
        return 'Lunch';
      case 'Dinner Only':
        return 'Dinner';
      case 'Full Day Tiffin':
      default:
        return 'Both';
    }
  }

  void _updateDynamicRate() {
    int mealsPerDay = 2; // 'Both'
    if (_selectedTiffinType == 'Lunch' || _selectedTiffinType == 'Dinner') {
      mealsPerDay = 1;
    }
    final tiffins = int.tryParse(_tiffinsController.text) ?? 1;
    
    // Per tiffin rate is 80rs, and we calculate for 30 days
    final rate = mealsPerDay * 80 * 30 * tiffins;
    _rateController.text = rate.toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _tiffinsController.dispose();
    _rateController.dispose();
    _notesController.dispose();

    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _addressFocusNode.dispose();
    _tiffinsFocusNode.dispose();
    _rateFocusNode.dispose();
    _notesFocusNode.dispose();
    super.dispose();
  }

  // Choose Tiffin Type options mapped to the AppState values
  String _mapTiffinTypeToSubscriptionType(String type) {
    switch (type) {
      case 'Lunch':
        return 'Lunch Only';
      case 'Dinner':
        return 'Dinner Only';
      case 'Both':
      default:
        return 'Full Day Tiffin';
    }
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.secondary,
              onPrimary: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  void _incrementTiffins() {
    final current = int.tryParse(_tiffinsController.text) ?? 1;
    setState(() {
      _tiffinsController.text = (current + 1).toString();
      _updateDynamicRate();
    });
  }

  void _decrementTiffins() {
    final current = int.tryParse(_tiffinsController.text) ?? 1;
    if (current > 1) {
      setState(() {
        _tiffinsController.text = (current - 1).toString();
        _updateDynamicRate();
      });
    }
  }

  void _saveCustomer() {
    if (_formKey.currentState!.validate()) {
      final appState = AppStateProvider.of(context);
      
      final isEdit = widget.customerToEdit != null;
      final customer = Customer(
        id: isEdit ? widget.customerToEdit!.id : 'cust_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        subscriptionType: _mapTiffinTypeToSubscriptionType(_selectedTiffinType),
        status: isEdit ? widget.customerToEdit!.status : StatusType.active,
        monthlyRate: double.tryParse(_rateController.text) ?? 4800.0,
        balancePending: isEdit ? widget.customerToEdit!.balancePending : (double.tryParse(_rateController.text) ?? 4800.0),
        joiningDate: _startDate,
        numberOfTiffins: int.tryParse(_tiffinsController.text) ?? 1,
        address: _addressController.text.trim(),
        notes: _notesController.text.trim(),
      );

      if (isEdit) {
        appState.updateCustomer(customer);
      } else {
        appState.addCustomer(customer);
      }
      
      Navigator.of(context).pop(customer);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Customer "${customer.name}" ${isEdit ? 'updated' : 'saved'} successfully'),
          backgroundColor: AppColors.successDark,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.customerToEdit != null ? 'Edit Customer' : 'Add Customer'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Section Header: Personal Info ──────────────────────
                      _buildSectionHeader('PERSONAL DETAILS'),
                      const SizedBox(height: 12),

                      // Name Field
                      _buildLabel('Full Name *'),
                      TextFormField(
                        controller: _nameController,
                        focusNode: _nameFocusNode,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        keyboardType: TextInputType.name,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Enter name (e.g. Sunita Kulkarni)',
                          prefixIcon: Icon(Icons.person_outline_rounded, size: 20, color: AppColors.textTertiary),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a name';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_phoneFocusNode),
                      ),
                      const SizedBox(height: 16),

                      // Mobile Field
                      _buildLabel('Mobile Number *'),
                      TextFormField(
                        controller: _phoneController,
                        focusNode: _phoneFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.phone,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Enter 10-digit mobile number',
                          prefixIcon: Icon(Icons.phone_iphone_rounded, size: 20, color: AppColors.textTertiary),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a phone number';
                          }
                          // Simple check for 10 digits
                          final phoneDigits = value.replaceAll(RegExp(r'\D'), '');
                          if (phoneDigits.length < 10) {
                            return 'Please enter a valid 10-digit number';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_addressFocusNode),
                      ),
                      const SizedBox(height: 16),

                      // Address Field
                      _buildLabel('Delivery Address *'),
                      TextFormField(
                        controller: _addressController,
                        focusNode: _addressFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.streetAddress,
                        maxLines: 3,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'Enter complete house number, society, street and landmark',
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 32.0),
                            child: Icon(Icons.location_on_outlined, size: 20, color: AppColors.textTertiary),
                          ),
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter delivery address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // ─── Section Header: Subscription Details ──────────────
                      _buildSectionHeader('SUBSCRIPTION DETAILS'),
                      const SizedBox(height: 12),

                      // Tiffin Type
                      _buildLabel('Tiffin Type (Options: Lunch, Dinner, Both)'),
                      const SizedBox(height: 4),
                      _buildTiffinSelector(),
                      const SizedBox(height: 16),

                      // Number of Tiffins (Optimized Counter Row)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('No. of Tiffins *'),
                                Row(
                                  children: [
                                    // Decrement Button
                                    _buildCounterIconButton(
                                      icon: Icons.remove_rounded,
                                      onPressed: _decrementTiffins,
                                    ),
                                    const SizedBox(width: 8),
                                    // Counter Text Field
                                    Expanded(
                                      child: TextFormField(
                                        controller: _tiffinsController,
                                        focusNode: _tiffinsFocusNode,
                                        keyboardType: TextInputType.number,
                                        textAlign: TextAlign.center,
                                        style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                        decoration: const InputDecoration(
                                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                                        ),
                                        validator: (value) {
                                          if (value == null || int.tryParse(value) == null || int.parse(value) <= 0) {
                                            return 'Min 1';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Increment Button
                                    _buildCounterIconButton(
                                      icon: Icons.add_rounded,
                                      onPressed: _incrementTiffins,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Monthly Rate (₹) *'),
                                TextFormField(
                                  controller: _rateController,
                                  focusNode: _rateFocusNode,
                                  readOnly: true, // Auto-calculated
                                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                                  decoration: const InputDecoration(
                                    hintText: 'Rate (e.g. 4800)',
                                    prefixText: '₹ ',
                                    prefixStyle: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                    fillColor: AppColors.secondaryBg,
                                    filled: true,
                                  ),
                                  validator: (value) {
                                    if (value == null || double.tryParse(value) == null || double.parse(value) < 0) {
                                      return 'Invalid rate';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Start Date Field (Optimized picker input)
                      _buildLabel('Start Date *'),
                      GestureDetector(
                        onTap: () => _selectStartDate(context),
                        child: AbsorbPointer(
                          child: TextFormField(
                            decoration: InputDecoration(
                              hintText: DateFormat('dd MMM, yyyy').format(_startDate),
                              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                              prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.textTertiary),
                              suffixIcon: const Icon(Icons.arrow_drop_down_rounded, size: 28, color: AppColors.textTertiary),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ─── Section Header: Additional Info ─────────────────────
                      _buildSectionHeader('ADDITIONAL DETAILS'),
                      const SizedBox(height: 12),

                      // Notes Field
                      _buildLabel('Special Instructions / Notes'),
                      TextFormField(
                        controller: _notesController,
                        focusNode: _notesFocusNode,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.multiline,
                        maxLines: 4,
                        style: AppTypography.bodyMedium,
                        decoration: const InputDecoration(
                          hintText: 'E.g. No spice, deliver to security guard, preferred delivery time, etc.',
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 60.0),
                            child: Icon(Icons.edit_note_rounded, size: 22, color: AppColors.textTertiary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),

            // ─── Bottom Action Bar ────────────────────────────────────
            Container(
              padding: EdgeInsets.only(
                left: AppSpacing.md,
                right: AppSpacing.md,
                top: AppSpacing.sm,
                bottom: AppSpacing.sm + MediaQuery.of(context).padding.bottom,
              ),
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border, width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Cancel',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: widget.customerToEdit != null ? 'Save Changes' : 'Save Customer',
                      onPressed: _saveCustomer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Section divider header
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
      child: Row(
        children: [
          Text(
            title,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }

  // Label text helper
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0, left: 2.0),
      child: Text(
        text,
        style: AppTypography.label.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Tiffin Selection Card Group
  Widget _buildTiffinSelector() {
    final options = [
      {'label': 'Lunch', 'subtitle': 'Mid-day meal', 'icon': Icons.light_mode_outlined},
      {'label': 'Dinner', 'subtitle': 'Evening meal', 'icon': Icons.dark_mode_outlined},
      {'label': 'Both', 'subtitle': 'Lunch & Dinner', 'icon': Icons.restaurant_menu_rounded},
    ];

    return Row(
      children: options.map((opt) {
        final label = opt['label'] as String;
        final subtitle = opt['subtitle'] as String;
        final icon = opt['icon'] as IconData;
        final isSelected = _selectedTiffinType == label;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedTiffinType = label;
                  _updateDynamicRate();
                });
              },
              borderRadius: AppSpacing.borderRadiusSm,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 4.0),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.secondaryBg : AppColors.card,
                  borderRadius: AppSpacing.borderRadiusSm,
                  border: Border.all(
                    color: isSelected ? AppColors.secondary : AppColors.border,
                    width: isSelected ? 2.0 : 1.0,
                  ),
                  boxShadow: isSelected ? AppShadows.sm : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                      size: 24,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? AppColors.secondary : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        fontSize: 10,
                        color: isSelected ? AppColors.secondary.withValues(alpha: 0.8) : AppColors.textTertiary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Helper to build large counter icons
  Widget _buildCounterIconButton({required IconData icon, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border.all(color: AppColors.border, width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 22,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
