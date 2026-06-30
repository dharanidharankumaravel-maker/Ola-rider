import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../providers/driver_state_provider.dart';
import '../../ride/providers/ride_state_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../profile/screens/document_renewal_screen.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class DriverHeader extends ConsumerWidget {
  const DriverHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(driverOnlineProvider);
    final ride = ref.watch(rideProvider);
    final profile = ref.watch(profileProvider);

    final now = DateTime.now();
    bool isExpired = false;
    String expiredDoc = '';

    if (profile.dlExpiryDate != null && profile.dlExpiryDate!.isBefore(now)) {
      isExpired = true;
      expiredDoc = 'Driving License';
    } else if (profile.insuranceExpiryDate != null && profile.insuranceExpiryDate!.isBefore(now)) {
      isExpired = true;
      expiredDoc = 'Insurance';
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Builder(
              builder: (context) {
                return GestureDetector(
                  onTap: () => Scaffold.of(context).openDrawer(),
                  child: profile.profileImagePath != null 
                    ? CircleAvatar(
                        radius: 24,
                        backgroundImage: FileImage(File(profile.profileImagePath!)),
                      )
                    : CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          '${profile.firstName.isNotEmpty ? profile.firstName[0].toUpperCase() : ''}${profile.lastName.isNotEmpty ? profile.lastName[0].toUpperCase() : ''}',
                          style: AppTypography.headlineSmall.copyWith(color: Colors.white),
                        ),
                      ),
                );
              }
            ),
            AppSpacing.gapSM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isOnline && ride == null)
                    Text(
                      'Searching for ride...',
                      style: AppTypography.titleMedium.copyWith(color: AppColors.success),
                    ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(begin: 0.5, end: 1.0)
                  else ...[
                    Text(
                      'Welcome back,',
                      style: AppTypography.labelLarge.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight
                      ),
                    ),
                    Text(
                      profile.fullName,
                      style: AppTypography.titleMedium.copyWith(color: textColor),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: isDark ? AppColors.skeletonDark.withValues(alpha: 0.5) : AppColors.skeletonLight.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isOnline ? AppColors.success : AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ).animate(target: isOnline ? 1 : 0, onPlay: (controller) => controller.repeat()).scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2)),
                  AppSpacing.gapXS,
                  Text(
                    isOnline ? 'ONLINE' : 'OFFLINE',
                    style: AppTypography.labelLarge.copyWith(
                      color: isOnline ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  AppSpacing.gapXS,
                  Switch(
                    value: isOnline,
                    onChanged: (val) {
                      if (val && isExpired) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: cardColor,
                            title: Text('Action Required', style: AppTypography.titleLarge.copyWith(color: textColor)),
                            content: Text('Your $expiredDoc has expired. Please renew it to go online.', style: AppTypography.bodyMedium.copyWith(color: textColor)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text('Cancel', style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondaryLight)),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => DocumentRenewalScreen(documentType: expiredDoc)),
                                  );
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                child: Text('Renew', style: AppTypography.labelLarge.copyWith(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                        return;
                      }
                      ref.read(driverOnlineProvider.notifier).toggleStatus(val);
                    },
                    activeThumbColor: AppColors.primary,
                    activeTrackColor: AppColors.success,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: AppColors.error,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
