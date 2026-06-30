import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/profile_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('My Profile', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppSpacing.gapMD,
            _buildProfileHeader(context, ref),
            AppSpacing.gapXL,
            _buildVehicleCard(context),
            AppSpacing.gapMD,
            _buildDocumentsCard(context),
            AppSpacing.gapXL,
            _buildDriverStats(context),
            AppSpacing.gapXL,
            _buildWalletLink(context),
            AppSpacing.gapMD,
            _buildLogoutButton(context, ref),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: CustomButton.outline(
        text: 'Logout',
        icon: const Icon(Icons.logout, color: AppColors.error),
        onPressed: () async {
          await ref.read(authProvider.notifier).logout();
          if (context.mounted) {
            context.go('/onboarding');
          }
        },
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    
    return Column(
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isDark ? AppColors.darkGradient : AppColors.primaryGradient,
          ),
          child: profile.profileImagePath != null
              ? ClipOval(
                  child: Image.asset(
                    profile.profileImagePath!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Text(profile.initials, style: AppTypography.headlineMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                )
              : Center(
                  child: Text(
                    profile.initials,
                    style: AppTypography.headlineMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        ),
        AppSpacing.gapMD,
        Text(profile.fullName, style: AppTypography.headlineSmall.copyWith(color: textColor, fontWeight: FontWeight.bold)),
        AppSpacing.gapXXS,
        Text('+91 ${profile.phoneNumber}', style: AppTypography.titleMedium.copyWith(color: subtitleColor)),
        AppSpacing.gapSM,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: isDark ? AppColors.skeletonDark : AppColors.skeletonLight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: AppColors.warning, size: 16),
                  AppSpacing.gapXXS,
                  Text('4.87', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                ],
              ),
            ),
            AppSpacing.gapMD,
            Text('1,243 trips', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
          ],
        ),
        AppSpacing.gapMD,
        CustomButton.secondary(
          text: 'Edit Profile',
          icon: Icon(Icons.edit, size: 18, color: textColor),
          isFullWidth: false,
          onPressed: () {
            context.push('/edit-profile');
          },
        ),
      ],
    );
  }

  Widget _buildVehicleCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              child: const Icon(Icons.directions_car, color: AppColors.success, size: 32),
            ),
            AppSpacing.gapSM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Maruti Suzuki Swift\nDzire — White',
                    style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold, color: textColor, height: 1.3),
                  ),
                  AppSpacing.gapXXS,
                  Text(
                    'TN 09 AB 1234',
                    style: AppTypography.labelLarge.copyWith(color: subtitleColor),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
              ),
              child: Text(
                'Verified',
                style: AppTypography.labelSmall.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            _buildDocItem(context, 'Driving Licence', 'Valid till 12 Mar 2027'),
            Divider(height: 1, color: borderColor),
            _buildDocItem(context, 'Vehicle RC', 'Valid till 08 Nov 2025'),
            Divider(height: 1, color: borderColor),
            _buildDocItem(context, 'PAN Card', 'Verified'),
            Divider(height: 1, color: borderColor),
            _buildDocItem(context, 'Aadhaar', 'Verified'),
          ],
        ),
      ),
    );
  }

  Widget _buildDocItem(BuildContext context, String title, String subtitle) {
    bool isGreenSubtitle = subtitle.contains('Valid till') || subtitle == 'Verified';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapXXS,
              Text(
                subtitle,
                style: AppTypography.labelMedium.copyWith(
                  color: isGreenSubtitle ? AppColors.success : subtitleColor,
                ),
              ),
            ],
          ),
          const Icon(Icons.check_circle, color: AppColors.success, size: 22),
        ],
      ),
    );
  }

  Widget _buildDriverStats(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    
    return Container(
      color: cardColor,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Driver Statistics', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
          AppSpacing.gapMD,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(context, 'Monthly Earnings', '₹ 45,200', Icons.currency_rupee, AppColors.success),
              _buildStatItem(context, 'Total Trips', '342', Icons.local_taxi, AppColors.primary),
              _buildStatItem(context, 'Rating', '4.8', Icons.star, AppColors.warning),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String title, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        AppSpacing.gapXXS,
        Text(value, style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
        Text(title, style: AppTypography.labelSmall.copyWith(color: subtitleColor)),
      ],
    );
  }

  Widget _buildWalletLink(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: CustomButton.primary(
        text: 'Go to Wallet / Withdrawals',
        icon: const Icon(Icons.account_balance_wallet, color: Colors.white),
        onPressed: () {
          context.push('/wallet');
        },
      ),
    );
  }
}
