import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import '../core/state/app_state_provider.dart';
import '../widgets/reminder_card.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFFFEF3C7),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              size: 64,
              color: Color(0xFFF59E0B),
            ),
          ),
          AppSpacing.vLg,
          Text(
            'All caught up!',
            style: AppTypography.h3.copyWith(fontWeight: FontWeight.bold),
          ),
          AppSpacing.vSm,
          Text(
            'You have no active reminders right now.',
            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final reminders = appState.reminders;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Reminders'),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
      ),
      body: reminders.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: reminders.length,
              itemBuilder: (context, index) {
                final reminder = reminders[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ReminderCard(
                    title: reminder.title,
                    subtitle: reminder.subtitle,
                    time: reminder.time,
                    icon: reminder.icon,
                    iconColor: reminder.iconColor,
                    iconBackgroundColor: reminder.iconBackgroundColor,
                    onDismiss: () {
                      appState.toggleReminder(reminder.id);
                    },
                  ),
                );
              },
            ),
    );
  }
}
