import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../providers/alerts_provider.dart';
import '../models/alert_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(alertsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Alerts', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          if (notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                ref.read(alertsProvider.notifier).clearAll();
              },
              child: Text(
                'Clear All',
                style: AppTypography.labelLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                'No new alerts',
                style: AppTypography.titleMedium.copyWith(color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return _buildNotificationCard(context, notif, ref);
              },
            ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, AlertModel notif, WidgetRef ref) {
    IconData icon;
    Color iconColor;

    switch (notif.type) {
      case AlertType.request:
        icon = Icons.directions_car;
        iconColor = AppColors.primary;
        break;
      case AlertType.payment:
        icon = Icons.account_balance_wallet;
        iconColor = AppColors.success;
        break;
      case AlertType.update:
        icon = Icons.info_outline;
        iconColor = AppColors.warning;
        break;
      case AlertType.system:
        icon = Icons.settings;
        iconColor = AppColors.textSecondaryLight; // Use greyish color
        break;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final unreadColor = notif.isRead ? Colors.transparent : AppColors.primary.withValues(alpha: 0.05);

    return GestureDetector(
      onTap: () {
        if (!notif.isRead) {
          ref.read(alertsProvider.notifier).markAsRead(notif.id);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: notif.isRead ? cardColor : unreadColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: notif.isRead ? Colors.transparent : AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: iconColor.withValues(alpha: 0.1),
              child: Icon(icon, color: iconColor),
            ),
            AppSpacing.gapMD,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notif.title, 
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold, 
                            color: textColor
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppSpacing.gapSM,
                      Text(
                        timeago.format(notif.timestamp), 
                        style: AppTypography.labelSmall.copyWith(color: subtitleColor)
                      ),
                    ],
                  ),
                  AppSpacing.gapSM,
                  Text(notif.description, style: AppTypography.bodyMedium.copyWith(color: textColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
