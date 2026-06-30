import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/providers/profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class HomeDrawer extends ConsumerWidget {
  const HomeDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final headerColor = AppColors.primary;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Drawer(
      backgroundColor: bgColor,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 48, AppSpacing.md, AppSpacing.md),
            decoration: BoxDecoration(
              gradient: isDark ? AppColors.darkGradient : AppColors.primaryGradient,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                profile.profileImagePath != null
                    ? CircleAvatar(
                        radius: 32,
                        backgroundImage: profile.profileImagePath!.startsWith('assets/')
                            ? AssetImage(profile.profileImagePath!) as ImageProvider
                            : FileImage(File(profile.profileImagePath!)),
                      )
                    : CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white,
                        child: Text(
                          profile.initials,
                          style: AppTypography.headlineSmall.copyWith(color: headerColor),
                        ),
                      ),
                AppSpacing.gapMD,
                Text(
                  profile.fullName,
                  style: AppTypography.titleLarge.copyWith(color: Colors.white),
                ),
                AppSpacing.gapXXS,
                Text(
                  '+91 ${profile.phoneNumber}',
                  style: AppTypography.bodyMedium.copyWith(color: Colors.white),
                ),
                AppSpacing.gapXXS,
                Row(
                  children: [
                    Text(
                      '4.9',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.warning, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.star, color: AppColors.warning, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Rating',
                      style: AppTypography.bodyMedium.copyWith(color: AppColors.warning),
                    ),
                  ],
                ),
                if (profile.vehicleModel != null && profile.vehicleNumber != null) ...[
                  AppSpacing.gapXXS,
                  Text(
                    '${profile.vehicleModel} • ${profile.vehicleNumber}',
                    style: AppTypography.labelMedium.copyWith(color: Colors.white70),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(context, icon: Icons.dashboard, title: 'Dashboard', textColor: textColor, onTap: () => context.pop()),
                _buildDrawerItem(context, icon: Icons.history, title: 'Trip History', textColor: textColor, onTap: () { context.pop(); context.push('/trip_history'); }),
                _buildDrawerItem(context, icon: Icons.account_balance_wallet, title: 'Wallet', textColor: textColor, onTap: () { context.pop(); context.push('/wallet'); }),
                Divider(color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
                _buildDrawerItem(context, icon: Icons.person, title: 'Profile', textColor: textColor, onTap: () { context.pop(); context.go('/profile'); }),
                _buildDrawerItem(context, icon: Icons.settings, title: 'Settings', textColor: textColor, onTap: () { context.pop(); context.push('/settings'); }),
                _buildDrawerItem(context, icon: Icons.help_outline, title: 'Help & Support', textColor: textColor, onTap: () { context.pop(); context.push('/support'); }),
              ],
            ),
          ),
          AppSpacing.gapLG,
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, {required IconData icon, required String title, required Color textColor, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: AppTypography.titleMedium.copyWith(color: textColor),
      ),
      onTap: onTap,
    );
  }
}
