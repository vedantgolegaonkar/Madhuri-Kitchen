import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/widgets.dart';
import 'add_customer_screen.dart';

/// Screen showing full details of a customer, payment card, timeline, and quick actions.
class CustomerDetailsScreen extends StatefulWidget {
  final String customerId;

  const CustomerDetailsScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  // Triggered when clicking Call Customer
  void _callCustomer(BuildContext context, String name, String phone) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.phone_in_talk_rounded, color: AppColors.secondary),
            SizedBox(width: 10),
            Text('Call Customer'),
          ],
        ),
        content: Text('Would you like to place a call to $name at $phone?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Simulating call to $phone...'),
                  backgroundColor: AppColors.secondary,
                ),
              );
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  // Triggered when clicking Record Payment
  void _showRecordPaymentDialog(BuildContext context, Customer customer, AppState appState) {
    final controller = TextEditingController(text: customer.balancePending.toStringAsFixed(0));
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.account_balance_wallet_rounded, color: AppColors.successDark),
            SizedBox(width: 10),
            Text('Record Payment'),
          ],
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the amount collected from ${customer.name}. Pending balance is ${currencyFormat.format(customer.balancePending)}.',
                style: AppTypography.caption,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: false,
                style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  prefixText: '₹ ',
                  labelText: 'Amount Paid',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || double.tryParse(value) == null || double.parse(value) <= 0) {
                    return 'Please enter a valid amount';
                  }
                  if (double.parse(value) > customer.balancePending) {
                    return 'Amount exceeds pending balance';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final amount = double.parse(controller.text);
                appState.recordCustomerPayment(customer.id, amount);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Successfully recorded payment of ${currencyFormat.format(amount)}'),
                    backgroundColor: AppColors.successDark,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.successDark),
            child: const Text('Record'),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(StatusType type) {
    switch (type) {
      case StatusType.active:
        return 'Active';
      case StatusType.paused:
        return 'Paused';
      case StatusType.stopped:
        return 'Stopped';
      default:
        return 'Inactive';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final customerIndex = appState.customers.indexWhere((c) => c.id == widget.customerId);
    if (customerIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.danger),
              const SizedBox(height: 12),
              Text('Customer not found', style: AppTypography.title),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      );
    }
    
    final customer = appState.customers[customerIndex];
    final expectedAmount = customer.monthlyRate;
    final pendingAmount = customer.balancePending;
    final paidAmount = (expectedAmount - pendingAmount).clamp(0.0, double.infinity);

    // Dynamic payment status for the current month
    String paymentStatus;
    StatusType paymentStatusType;
    if (pendingAmount == 0) {
      paymentStatus = 'Fully Paid';
      paymentStatusType = StatusType.active;
    } else if (paidAmount > 0) {
      paymentStatus = 'Partially Paid';
      paymentStatusType = StatusType.pending;
    } else {
      paymentStatus = 'Unpaid';
      paymentStatusType = StatusType.cancelled;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Customer Details'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 26),
            tooltip: 'Edit Customer',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AddCustomerScreen(customerToEdit: customer),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header Info Card ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              color: AppColors.card,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.secondarySurface,
                    child: Text(
                      customer.name.trim().split(' ').take(2).map((w) => w[0].toUpperCase()).join(),
                      style: AppTypography.h2.copyWith(color: AppColors.secondary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer.name, style: AppTypography.h2.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            StatusChip(label: _getStatusLabel(customer.status), statusType: customer.status),
                            const SizedBox(width: 8),
                            Text(
                              'Joined ${DateFormat('MMM yyyy').format(customer.joiningDate)}',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),

            // ─── Actions Bar ───────────────────────────────────────────
            _buildActionsBar(context, customer, appState),
            const SizedBox(height: 8),

            // ─── Customer Information Card ────────────────────────────
            _buildInfoCard(
              title: 'Customer Information',
              icon: Icons.person_outline_rounded,
              children: [
                _buildInfoDetail(Icons.badge_outlined, 'Full Name', customer.name),
                _buildInfoDetail(
                  Icons.phone_iphone_rounded, 
                  'Mobile Number', 
                  customer.phone,
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 16, color: AppColors.textSecondary),
                    onPressed: () {
                      // Copy to clipboard simulation
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Phone number copied to clipboard')),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                _buildInfoDetail(
                  Icons.location_on_outlined, 
                  'Delivery Address', 
                  customer.address.isEmpty ? 'No address provided' : customer.address,
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ─── Tiffin Information Card ──────────────────────────────
            _buildInfoCard(
              title: 'Tiffin Information',
              icon: Icons.restaurant_menu_outlined,
              children: [
                _buildInfoDetail(Icons.restaurant_outlined, 'Tiffin Type', customer.subscriptionType),
                _buildInfoDetail(Icons.layers_outlined, 'Number of Tiffins', '${customer.numberOfTiffins} Tiffin(s)'),
                _buildInfoDetail(Icons.payments_outlined, 'Monthly Rate', currencyFormat.format(customer.monthlyRate)),
              ],
            ),
            const SizedBox(height: 8),

            // ─── Current Month Payment Card ───────────────────────────
            _buildPaymentCard(expectedAmount, paidAmount, pendingAmount, paymentStatus, paymentStatusType),
            const SizedBox(height: 8),

            // ─── Payment History Timeline ─────────────────────────────
            _buildPaymentTimeline(customer),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Quick Action Buttons bar
  Widget _buildActionsBar(BuildContext context, Customer customer, AppState appState) {
    final isPaused = customer.status == StatusType.paused;
    final isStopped = customer.status == StatusType.stopped;

    return Container(
      color: AppColors.card,
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Action: Call
          _buildActionBarButton(
            icon: Icons.phone_rounded,
            label: 'Call',
            iconColor: AppColors.secondary,
            backgroundColor: AppColors.secondaryBg,
            onTap: () => _callCustomer(context, customer.name, customer.phone),
          ),
          // Action: Record Payment
          _buildActionBarButton(
            icon: Icons.add_card_rounded,
            label: 'Collect',
            iconColor: AppColors.successDark,
            backgroundColor: AppColors.successBg,
            onTap: customer.balancePending > 0
                ? () => _showRecordPaymentDialog(context, customer, appState)
                : null, // Disabled if no pending balance
          ),
          // Action: Edit
          _buildActionBarButton(
            icon: Icons.edit_outlined,
            label: 'Edit',
            iconColor: AppColors.primaryMuted,
            backgroundColor: AppColors.surface,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AddCustomerScreen(customerToEdit: customer),
                ),
              );
            },
          ),
          // Action: Pause / Resume
          _buildActionBarButton(
            icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            label: isPaused ? 'Resume' : 'Pause',
            iconColor: AppColors.warningDark,
            backgroundColor: AppColors.warningBg,
            onTap: () {
              final newStatus = isPaused ? StatusType.active : StatusType.paused;
              appState.updateCustomerStatus(customer.id, newStatus);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Customer subscription ${isPaused ? 'resumed' : 'paused'} successfully'),
                  backgroundColor: AppColors.warningDark,
                ),
              );
            },
          ),
          // Action: Stop / Start
          _buildActionBarButton(
            icon: isStopped ? Icons.restore_rounded : Icons.block_rounded,
            label: isStopped ? 'Restart' : 'Stop',
            iconColor: AppColors.dangerDark,
            backgroundColor: AppColors.dangerBg,
            onTap: () {
              final newStatus = isStopped ? StatusType.active : StatusType.stopped;
              appState.updateCustomerStatus(customer.id, newStatus);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Customer subscription ${isStopped ? 'restarted' : 'stopped'} successfully'),
                  backgroundColor: AppColors.dangerDark,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper widget for action bar button
  Widget _buildActionBarButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback? onTap,
  }) {
    final isDisabled = onTap == null;
    return Opacity(
      opacity: isDisabled ? 0.4 : 1.0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 68,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Base card wrapper for info sections
  Widget _buildInfoCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      color: AppColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.secondary),
              const SizedBox(width: 8),
              Text(title, style: AppTypography.title.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  // Row showing details inside sections
  Widget _buildInfoDetail(IconData icon, String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2.0),
            child: Icon(icon, size: 16, color: AppColors.textTertiary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // Monthly Payment Card details
  Widget _buildPaymentCard(
    double expected,
    double paid,
    double pending,
    String status,
    StatusType statusType,
  ) {
    Color statusColor;
    Color statusBg;
    if (statusType == StatusType.active) {
      statusColor = AppColors.successDark;
      statusBg = AppColors.successSurface;
    } else if (statusType == StatusType.pending) {
      statusColor = AppColors.warningDark;
      statusBg = AppColors.warningSurface;
    } else {
      statusColor = AppColors.dangerDark;
      statusBg = AppColors.dangerSurface;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      color: AppColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.payment_rounded, size: 20, color: AppColors.secondary),
                  SizedBox(width: 8),
                  Text('Current Month Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPaymentStatColumn('Expected', currencyFormat.format(expected), AppColors.textPrimary),
              _buildPaymentStatColumn('Collected', currencyFormat.format(paid), AppColors.successDark),
              _buildPaymentStatColumn('Pending', currencyFormat.format(pending), pending > 0 ? AppColors.dangerDark : AppColors.textTertiary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStatColumn(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold, color: valueColor),
        ),
      ],
    );
  }

  // Payment History Timeline section
  Widget _buildPaymentTimeline(Customer customer) {
    // Generate events based on current balance
    final events = <Map<String, dynamic>>[];
    
    // Add current month (June)
    if (customer.balancePending > 0) {
      final paid = (customer.monthlyRate - customer.balancePending).clamp(0.0, double.infinity);
      if (paid > 0) {
        events.add({
          'title': 'Collected partial payment for Jun 2026',
          'subtitle': 'Received ${currencyFormat.format(paid)} (Pending balance: ${currencyFormat.format(customer.balancePending)})',
          'date': 'Jun 10, 2026',
          'icon': Icons.payment_rounded,
          'color': AppColors.warningDark,
        });
      }
      events.add({
        'title': 'Jun 2026 Invoice Generated',
        'subtitle': 'Expected amount: ${currencyFormat.format(customer.monthlyRate)}',
        'date': 'Jun 01, 2026',
        'icon': Icons.receipt_long_rounded,
        'color': AppColors.primarySubtle,
      });
    } else {
      events.add({
        'title': 'Collected full payment for Jun 2026',
        'subtitle': 'Received ${currencyFormat.format(customer.monthlyRate)}',
        'date': 'Jun 04, 2026',
        'icon': Icons.check_circle_rounded,
        'color': AppColors.successDark,
      });
      events.add({
        'title': 'Jun 2026 Invoice Generated',
        'subtitle': 'Expected amount: ${currencyFormat.format(customer.monthlyRate)}',
        'date': 'Jun 01, 2026',
        'icon': Icons.receipt_long_rounded,
        'color': AppColors.primarySubtle,
      });
    }

    // Add past months
    events.add({
      'title': 'Collected full payment for May 2026',
      'subtitle': 'Received ${currencyFormat.format(customer.monthlyRate)}',
      'date': 'May 03, 2026',
      'icon': Icons.check_circle_rounded,
      'color': AppColors.successDark,
    });
    events.add({
      'title': 'Collected full payment for Apr 2026',
      'subtitle': 'Received ${currencyFormat.format(customer.monthlyRate)}',
      'date': 'Apr 05, 2026',
      'icon': Icons.check_circle_rounded,
      'color': AppColors.successDark,
    });

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: AppColors.card,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.history_rounded, size: 20, color: AppColors.secondary),
              SizedBox(width: 8),
              Text('Payment History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final ev = events[index];
              final isLast = index == events.length - 1;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline line and circle
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: (ev['color'] as Color).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(ev['icon'] as IconData, size: 16, color: ev['color'] as Color),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 48,
                          color: AppColors.border,
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // Timeline details
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  ev['title'] as String,
                                  style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              Text(
                                ev['date'] as String,
                                style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ev['subtitle'] as String,
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
