import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state_provider.dart';
import '../models/quotation.dart';
import '../widgets/widgets.dart';
import 'quotation_generator_screen.dart';

/// More tab screen — settings, profile, and administrative features.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('More', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        children: [
          // ─── Profile Header ─────────────────────────────────────
          Padding(
            padding: AppSpacing.pagePadding,
            child: Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: AppSpacing.borderRadiusMd,
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.sm,
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: const Center(
                      child: Text(
                        'MK',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  AppSpacing.hMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Madhuri's Kitchen", style: AppTypography.title),
                        const SizedBox(height: 2),
                        Text(
                          'madhuri@kitchen.com',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          AppSpacing.vXl,

          // ─── Menu Items ─────────────────────────────────────────
          _buildMenuItem(
            context: context,
            icon: Icons.receipt_long_rounded,
            label: 'Orders & Invoices',
            onTap: () => _showSheet(context, const _InvoicesSheet()),
          ),
          /*
          _buildMenuItem(
            context: context,
            icon: Icons.restaurant_menu_rounded,
            label: 'Menu Management',
            onTap: () => _showSheet(context, const _MenuManagementSheet()),
          ),
          _buildMenuItem(
            context: context,
            icon: Icons.delivery_dining_rounded,
            label: 'Delivery Routes',
            onTap: () => _showSheet(context, const _DeliveryRoutesSheet()),
          ),
          */
          const Divider(height: 32, indent: 16, endIndent: 16),
          _buildMenuItem(
            context: context,
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () => _showSheet(context, const _SettingsSheet()),
          ),
          _buildMenuItem(
            context: context,
            icon: Icons.help_outline_rounded,
            label: 'Help & Support',
            onTap: () => _showSheet(context, const _HelpSheet()),
          ),
        ],
      ),
    );
  }

  void _showSheet(BuildContext context, Widget sheet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => sheet,
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppSpacing.borderRadiusSm,
        ),
        child: Icon(icon, size: 18, color: AppColors.primarySubtle),
      ),
      title: Text(label, style: AppTypography.bodyMedium),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textTertiary,
        size: 20,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 2,
      ),
      onTap: onTap,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════
// ─── PRIVATE DETAIL SHEETS ────────────────────────────────────────────
// ═══════════════════════════════════════════════════════════════════════

class _InvoicesSheet extends StatelessWidget {
  const _InvoicesSheet();

  @override
  Widget build(BuildContext context) {
    final invoices = AppStateProvider.of(context).invoices;
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
              Text('Orders & Invoices', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          if (invoices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('No invoices found.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
              ),
            )
          else
            SizedBox(
              height: 300,
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: invoices.length,
                itemBuilder: (context, index) {
                  final invoice = invoices[index];
                  return _buildInvoiceTile(
                    invoice.id,
                    invoice.clientName,
                    currencyFormat.format(invoice.totalAmount),
                    invoice.status,
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Generate New Invoice',
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(context, MaterialPageRoute(builder: (_) => const QuotationGeneratorScreen()));
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildInvoiceTile(String id, String client, String amount, InvoiceStatus status) {
    Color statusColor;
    String statusStr;
    switch (status) {
      case InvoiceStatus.paid:
        statusColor = AppColors.success;
        statusStr = 'PAID';
        break;
      case InvoiceStatus.unpaid:
        statusColor = AppColors.warning;
        statusStr = 'UNPAID';
        break;
      case InvoiceStatus.overdue:
        statusColor = AppColors.danger;
        statusStr = 'OVERDUE';
        break;
    }

    // Extracting the last 8 chars of ID for a cleaner display
    final shortId = id.length > 8 ? id.substring(id.length - 8).toUpperCase() : id.toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(client, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('INV-$shortId', style: AppTypography.caption.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Row(
            children: [
              Text(amount, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: AppSpacing.borderRadiusFull),
                child: Text(
                  statusStr,
                  style: AppTypography.caption.copyWith(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



class _MenuManagementSheet extends StatelessWidget {
  const _MenuManagementSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
              Text('Weekly Tiffin Menu', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          SizedBox(
            height: 300,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                _buildMenuRow('Mon', 'Lunch: Dal Tadka, Jeera Rice, Roti\nDinner: Mix Vegetable Kurma, Paratha'),
                _buildMenuRow('Tue', 'Lunch: Paneer Butter Masala, Roti, Salad\nDinner: Aloo Gobhi Dry, Phulka, Dal Fry'),
                _buildMenuRow('Wed', 'Lunch: Choole Masala, Bhatura/Roti, Rice\nDinner: Bhindi Masala, Roti, Moong Dal'),
                _buildMenuRow('Thu', 'Lunch: Rajma Chawal, Roti, Raita\nDinner: Lauki Kofta Curry, Phulka, Rice'),
                _buildMenuRow('Fri', 'Lunch: Veg Biryani, Mirchi ka Salan, Roti\nDinner: Paneer Bhurji, Roti, Dal Tadka'),
                _buildMenuRow('Sat', 'Lunch: Kadhi Pakora, Steamed Rice, Roti\nDinner: Baingan Bharta, Chapati, Khichdi'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Edit Menu Schedule',
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildMenuRow(String day, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(color: AppColors.secondaryBg, borderRadius: AppSpacing.borderRadiusSm),
            child: Text(day, textAlign: TextAlign.center, style: AppTypography.caption.copyWith(color: AppColors.secondary, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(description, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}

class _DeliveryRoutesSheet extends StatelessWidget {
  const _DeliveryRoutesSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
              Text('Tiffin Delivery Routes', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          _buildRouteRow('Route A: Downtown Area', 'Rider: Sanjay Dutt', '48 Customers', '10:30 AM - 12:30 PM'),
          _buildRouteRow('Route B: Tech Park Colony', 'Rider: Anil Kumar', '62 Customers', '11:00 AM - 1:00 PM'),
          _buildRouteRow('Route C: West-End Apartments', 'Rider: Rohit Sharma', '38 Customers', '10:45 AM - 12:45 PM'),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Optimize Routes (GPS)',
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildRouteRow(String route, String rider, String customerCount, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppColors.secondarySurface, borderRadius: AppSpacing.borderRadiusSm),
            child: const Icon(Icons.route_rounded, color: AppColors.secondary, size: 20),
          ),
          AppSpacing.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                Text('$rider · $time', style: AppTypography.caption.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppSpacing.borderRadiusSm, border: Border.all(color: AppColors.border)),
            child: Text(customerCount, style: AppTypography.caption.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet();

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  bool _notiEnabled = true;
  bool _autoBilling = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
              Text('Business Settings', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          SwitchListTile.adaptive(
            title: Text('Push Notifications', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('Receive alerts for new event bookings & delivery issues', style: AppTypography.caption),
            value: _notiEnabled,
            activeColor: AppColors.secondary,
            onChanged: (val) => setState(() => _notiEnabled = val),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile.adaptive(
            title: Text('Automatic Billing', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('Auto-generate and send monthly invoices on 1st of month', style: AppTypography.caption),
            value: _autoBilling,
            activeColor: AppColors.secondary,
            onChanged: (val) => setState(() => _autoBilling = val),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          ListTile(
            title: Text('Backup Data', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('Export local database to Google Drive', style: AppTypography.caption),
            trailing: const Icon(Icons.backup_rounded, color: AppColors.primarySubtle),
            contentPadding: EdgeInsets.zero,
            onTap: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup successful!')));
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
              Text('Help & Support', style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(height: 16),
          Text('Frequently Asked Questions', style: AppTypography.label),
          const SizedBox(height: 10),
          _buildFaqItem('How do I add a pause schedule for a tiffin customer?', 'Tap on the customer in the "Customers" list, and choose the "Paused" status button under their details. They will instantly stop showing in active counts.'),
          _buildFaqItem('Can I generate receipts directly?', 'Yes, go to More -> Orders & Invoices, select an invoice, and tap print/share to generate a PDF copy.'),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.support_agent_rounded, color: AppColors.secondary, size: 20),
              const SizedBox(width: 8),
              Text('Contact Support', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text('Support available 9 AM - 6 PM: +91 1800 123 4567', style: AppTypography.caption),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 2),
          Text(answer, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

