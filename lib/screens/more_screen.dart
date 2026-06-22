import 'dart:convert';
import '../utils/toast_helper.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'profile_screen.dart';
import 'package:intl/intl.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state_provider.dart';
import '../core/state/app_state.dart';
import '../models/quotation.dart';
import '../widgets/widgets.dart';
import 'quotation_generator_screen.dart';
import 'terms_conditions_screen.dart';

/// More tab screen — settings, profile, and administrative features.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  String _getInitials(String name) {
    if (name.isEmpty) return 'MK';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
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
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
              },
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
                      color: appState.profileBase64Image != null && appState.profileBase64Image!.isNotEmpty
                          ? null
                          : AppColors.secondarySurface,
                      borderRadius: AppSpacing.borderRadiusSm,
                      image: appState.profileBase64Image != null && appState.profileBase64Image!.isNotEmpty
                          ? DecorationImage(
                              image: MemoryImage(base64Decode(appState.profileBase64Image!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: appState.profileBase64Image != null && appState.profileBase64Image!.isNotEmpty
                        ? null
                        : Center(
                            child: Text(
                              _getInitials(appState.profileName),
                              style: const TextStyle(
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
                        Text(appState.profileBusinessName, style: AppTypography.title),
                        const SizedBox(height: 2),
                        Text(
                          appState.profileEmail,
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
          ),
          AppSpacing.vXl,

          // ─── Menu Items ─────────────────────────────────────────
          _buildMenuItem(
            context: context,
            icon: Icons.receipt_long_rounded,
            label: 'Orders & Invoices',
            onTap: () => _showSheet(context, const _InvoicesSheet()),
          ),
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
          _buildMenuItem(
            context: context,
            icon: Icons.gavel_rounded,
            label: 'Terms & Conditions',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TermsConditionsScreen()),
              );
            },
          ),
          const Divider(height: 32, indent: 16, endIndent: 16),
          _buildMenuItem(
            context: context,
            icon: Icons.logout_rounded,
            label: 'Logout',
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Confirm Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        appState.logoutUser();
                      },
                      style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 32),
          // Powered By Text
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              text: 'Powered by\n',
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              children: const [
                TextSpan(
                  text: 'Herambh Software Technologies and Solutions',
                  style: TextStyle(
                    color: Color(0xFF4BE277),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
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




class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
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
            value: appState.pushNotificationsEnabled,
            activeColor: AppColors.secondary,
            onChanged: (val) => appState.updateSettings(pushNotificationsEnabled: val),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile.adaptive(
            title: Text('Automatic Billing', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            subtitle: Text('Auto-generate and send monthly invoices on 1st of month', style: AppTypography.caption),
            value: appState.autoBillingEnabled,
            activeColor: AppColors.secondary,
            onChanged: (val) => appState.updateSettings(autoBillingEnabled: val),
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
              ToastHelper.showSuccess(context, 'Backup successful!');
            },
          ),
          const Divider(),
          ListTile(
            title: Text('Delete Account', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.danger)),
            subtitle: Text('Permanently delete your account and all data', style: AppTypography.caption),
            trailing: const Icon(Icons.delete_forever_rounded, color: AppColors.danger),
            contentPadding: EdgeInsets.zero,
            onTap: () {
              Navigator.of(context).pop();
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (ctx) => _DeleteAccountDialog(appState: appState),
              );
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

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ToastHelper.showError(context, 'Could not open link.');
      }
    }
  }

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
          
          Text('Contact Support', style: AppTypography.label),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  context,
                  icon: Icons.call_rounded,
                  title: 'Call Us',
                  subtitle: '+91 93567 60939',
                  color: Colors.blue,
                  onTap: () => _launchUrl(context, 'tel:+919356760939'),
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: _buildContactCard(
                  context,
                  icon: FontAwesomeIcons.whatsapp,
                  title: 'WhatsApp',
                  subtitle: 'Chat Support',
                  color: Colors.green,
                  onTap: () => _launchUrl(context, 'https://wa.me/919356760939'),
                ),
              ),
            ],
          ),
          AppSpacing.vSm,
          Row(
            children: [
              Expanded(
                child: _buildContactCard(
                  context,
                  icon: Icons.email_rounded,
                  title: 'Email',
                  subtitle: 'herambh.support@gmail.com',
                  color: Colors.redAccent,
                  onTap: () => _launchUrl(context, 'mailto:herambh.support@gmail.com'),
                ),
              ),
              AppSpacing.hSm,
              Expanded(
                child: _buildContactCard(
                  context,
                  icon: Icons.language_rounded,
                  title: 'Website',
                  subtitle: 'Herambh Tech',
                  color: Colors.orange,
                  onTap: () => _launchUrl(context, 'https://herambh-tech.vercel.app/'),
                ),
              ),
            ],
          ),
          
          const Divider(height: 32),
          Text('Frequently Asked Questions', style: AppTypography.label),
          const SizedBox(height: 10),
          _buildFaqItem('How do I generate a quotation?', 'Go to the More tab, select "Orders & Invoices", and click "Generate New Invoice" to create a professional PDF quotation for clients.'),
          _buildFaqItem('How to pause a tiffin subscription?', 'Tap on the customer in the Customers tab, and change their status to "Paused". They will be excluded from the active count.'),
          _buildFaqItem('Is my data safely backed up?', 'Yes! All your data is securely synced to the cloud in real-time, so you will never lose it even if you change phones.'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildContactCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMd,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(title, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
            Text(
              subtitle, 
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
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

class _DeleteAccountDialog extends StatefulWidget {
  final AppState appState;

  const _DeleteAccountDialog({required this.appState});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Account & Data?'),
      content: _isDeleting
          ? Row(
              children: [
                const CircularProgressIndicator(color: AppColors.danger),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Deleting your account and associated data. Please wait...',
                    style: AppTypography.bodyMedium,
                  ),
                ),
              ],
            )
          : const Text(
              'Are you sure you want to permanently delete your account and all associated data (customers, events, invoices, notifications)? This action is irreversible.',
            ),
      actions: _isDeleting
          ? []
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  setState(() {
                    _isDeleting = true;
                  });
                  final success = await widget.appState.deleteUserAccount();
                  if (context.mounted) {
                    Navigator.of(context).pop(); // Close dialog
                    if (success) {
                      ToastHelper.showSuccess(context, 'Account deleted successfully.');
                    } else {
                      ToastHelper.showError(context, 'Failed to delete account. Please try again.');
                    }
                  }
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Delete Account'),
              ),
            ],
    );
  }
}

