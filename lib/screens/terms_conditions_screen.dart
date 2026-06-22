import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Terms & Conditions'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Madhuri's Kitchen\nTerms of Service",
              style: AppTypography.h2.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Last updated: June 2026",
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _buildSection(
              "1. Acceptance of Terms",
              "By accessing and using Madhuri's Kitchen services (including daily tiffins and event catering), you agree to be bound by these Terms and Conditions. We reserve the right to update these terms at any time.",
            ),
            _buildSection(
              "2. Daily Tiffin Services",
              "• Subscription & Billing: Tiffin services are billed in advance on a monthly or weekly basis.\n"
              "• Delivery: We strive to deliver within our designated time windows. However, delivery times may occasionally vary due to unforeseen circumstances like weather or traffic.\n"
              "• Pausing Subscription: You must pause your subscription at least 12 hours in advance (e.g., by 8 PM for the following day's lunch). Failure to do so will result in the meal being charged.\n"
              "• Cancellation & Refunds: No refunds are provided for mid-month subscription cancellations. Remaining balances can be adjusted against future orders.",
            ),
            _buildSection(
              "3. Event Catering Services",
              "• Booking & Advance: A 50% non-refundable advance payment is required to confirm an event booking.\n"
              "• Headcount Confirmation: Final guest counts must be confirmed at least 48 hours prior to the event. The final bill will be based on this confirmed count or the actual number of attendees, whichever is higher.\n"
              "• Cancellations: Event cancellations made within 7 days of the event date will result in the forfeiture of the 50% advance payment.",
            ),
            _buildSection(
              "4. Payments",
              "All outstanding balances must be cleared by their respective due dates. Late payments may result in the temporary suspension of services until dues are cleared.",
            ),
            _buildSection(
              "5. Food Safety & Allergies",
              "• Madhuri's Kitchen prepares food in a kitchen that handles nuts, dairy, wheat, and other common allergens.\n"
              "• While we maintain strict hygiene standards, we cannot guarantee zero cross-contamination.\n"
              "• Customers with severe allergies must inform us prior to ordering, but consume our food at their own risk.",
            ),
            _buildSection(
              "6. Liability",
              "Madhuri's Kitchen is not liable for any health issues arising from undisclosed allergies or improper food storage once the meal has been successfully delivered.",
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                "Thank you for choosing Madhuri's Kitchen!",
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
