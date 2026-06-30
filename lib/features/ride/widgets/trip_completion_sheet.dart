import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';

import '../models/ride_model.dart';
import '../providers/ride_state_provider.dart';
import '../providers/ride_simulation_provider.dart';
import '../../home/providers/driver_state_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class TripCompletionSheet extends ConsumerStatefulWidget {
  final RideModel ride;

  const TripCompletionSheet({super.key, required this.ride});

  @override
  ConsumerState<TripCompletionSheet> createState() => _TripCompletionSheetState();
}

class _TripCompletionSheetState extends ConsumerState<TripCompletionSheet> {

  @override
  Widget build(BuildContext context) {
    final simState = ref.watch(rideSimulationProvider);
    final finalFare = simState.currentFare > 0 ? simState.currentFare : widget.ride.fare;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final boxBorderColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;
    final boxBgColor = isDark ? AppColors.skeletonDark : AppColors.inputBackgroundLight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXL)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: const Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 100,
              width: 100,
              child: Lottie.network(
                'https://assets9.lottiefiles.com/packages/lf20_rc5d0f61.json', // Checkmark animation
                repeat: false,
                errorBuilder: (context, error, stack) => const Icon(Icons.check_circle, color: AppColors.success, size: 64),
              ),
            ),
            AppSpacing.gapSM,
            Text(
              'Trip Completed!',
              style: AppTypography.headlineSmall.copyWith(color: textColor),
            ).animate().slideY(begin: 0.5, end: 0).fadeIn(),
            AppSpacing.gapSM,
            Text(
              'You collected ₹$finalFare',
              style: AppTypography.titleLarge.copyWith(color: AppColors.primary),
            ).animate(delay: 200.ms).slideY(begin: 0.5, end: 0).fadeIn(),
            AppSpacing.gapXL,
            Text(
              'Customer Review',
              style: AppTypography.titleMedium.copyWith(color: subtitleColor),
            ),
            AppSpacing.gapMD,
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: boxBgColor,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                border: Border.all(color: boxBorderColor),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.format_quote, color: AppColors.primary, size: 24),
                  AppSpacing.gapMD,
                  Expanded(
                    child: Text(
                      widget.ride.customerReview ?? 'Great driver, highly recommended!',
                      style: AppTypography.bodyLarge.copyWith(
                        color: textColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2, end: 0),
            AppSpacing.gapXXL,
            CustomButton.primary(
              text: 'Back to Dashboard',
              onPressed: () {
                ref.read(rideSimulationProvider.notifier).stopSimulation();
                ref.read(rideProvider.notifier).clearRide();
                // Re-trigger the search since they are still online
                ref.read(driverOnlineProvider.notifier).toggleStatus(true);
              },
            ),
          ],
        ),
      ),
    );
  }
}
