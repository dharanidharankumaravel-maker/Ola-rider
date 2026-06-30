import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../models/ride_model.dart';
import '../providers/ride_state_provider.dart';
import '../providers/ride_simulation_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class EndTripScreen extends ConsumerWidget {
  final RideModel ride;

  const EndTripScreen({super.key, required this.ride});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simState = ref.watch(rideSimulationProvider);
    final finalFare = simState.currentFare > 0 ? simState.currentFare : ride.fare;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Trip Summary', style: AppTypography.titleLarge.copyWith(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Fare Info
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Total Fare',
                              style: AppTypography.titleMedium.copyWith(color: subtitleColor),
                            ),
                            AppSpacing.gapSM,
                            Text(
                              '₹ $finalFare',
                              style: AppTypography.displayMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                            ).animate().scale(delay: 200.ms, duration: 300.ms, curve: Curves.easeOutBack),
                            AppSpacing.gapMD,
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.payment, color: AppColors.success, size: 20),
                                  AppSpacing.gapSM,
                                  Text(
                                    ride.paymentMethod ?? '',
                                    style: AppTypography.labelLarge.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().slideY(begin: 0.2, end: 0).fadeIn(),
                      
                      AppSpacing.gapXL,
                      
                      // Route Details
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Route Details', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                            AppSpacing.gapMD,
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.circle, size: 14, color: AppColors.primary),
                                AppSpacing.gapSM,
                                Expanded(child: Text(ride.pickupLocation, style: AppTypography.bodyLarge.copyWith(color: textColor))),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 6.0, top: 4.0, bottom: 4.0),
                              child: Container(width: 2, height: 24, color: dividerColor),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on, size: 14, color: AppColors.error),
                                AppSpacing.gapSM,
                                Expanded(child: Text(ride.destinationLocation, style: AppTypography.bodyLarge.copyWith(color: textColor))),
                              ],
                            ),
                            AppSpacing.gapLG,
                            Divider(color: dividerColor),
                            AppSpacing.gapMD,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    Text('Distance', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
                                    AppSpacing.gapXS,
                                    Text(ride.distance, style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                Container(width: 1, height: 30, color: dividerColor),
                                Column(
                                  children: [
                                    Text('Duration', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
                                    AppSpacing.gapXS,
                                    Text(ride.duration ?? '', style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 100.ms),
                      
                      AppSpacing.gapXL,

                      // Passenger Info
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: isDark ? AppColors.skeletonDark : AppColors.skeletonLight,
                              child: const Icon(Icons.person, color: Colors.white, size: 30),
                            ),
                            AppSpacing.gapLG,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ride.passengerName,
                                    style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold),
                                  ),
                                  AppSpacing.gapXS,
                                  Row(
                                    children: [
                                      const Icon(Icons.star, color: AppColors.warning, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        ride.rating.toString(),
                                        style: AppTypography.labelMedium.copyWith(color: subtitleColor),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ).animate().slideY(begin: 0.2, end: 0).fadeIn(delay: 200.ms),
                    ],
                  ),
                ),
              ),
              
              // End Trip Button
              AppSpacing.gapMD,
              CustomButton.primary(
                text: 'End Trip',
                onPressed: () {
                  ref.read(rideProvider.notifier).completeTrip();
                  ref.read(rideSimulationProvider.notifier).stopSimulation();
                  Navigator.of(context).pop();
                },
              ).animate().fadeIn(delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
