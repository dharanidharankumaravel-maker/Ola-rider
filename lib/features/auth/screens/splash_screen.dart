import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      final authState = ref.read(authProvider);
      if (authState.isLoggedIn) {
        context.go('/home');
      } else {
        context.go('/onboarding');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.primary;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage('assets/images/alo_logo.png'),
                  fit: BoxFit.contain,
                ),
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 24,
                    spreadRadius: 8,
                  )
                ],
              ),
            ).animate().fade(duration: 800.ms).scale(curve: Curves.easeOutBack),
            AppSpacing.gapXXL,
            Text(
              'Dotcom',
              style: AppTypography.displayLarge.copyWith(
                fontWeight: FontWeight.w900,
                color: textColor,
                letterSpacing: 1.5,
              ),
            ).animate().fade(delay: 400.ms).slideY(begin: 0.5, end: 0),
            AppSpacing.gapXS,
            Text(
              'DRIVER APP',
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: subtitleColor,
                letterSpacing: 4,
              ),
            ).animate().fade(delay: 600.ms).slideY(begin: 0.5, end: 0),
          ],
        ),
      ),
    );
  }
}
