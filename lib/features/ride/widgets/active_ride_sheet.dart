import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';

import '../models/ride_model.dart';
import '../screens/end_trip_screen.dart';
import '../providers/ride_state_provider.dart';
import '../providers/ride_simulation_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class ActiveRideSheet extends ConsumerStatefulWidget {
  final RideModel ride;

  const ActiveRideSheet({super.key, required this.ride});

  @override
  ConsumerState<ActiveRideSheet> createState() => _ActiveRideSheetState();
}

class _ActiveRideSheetState extends ConsumerState<ActiveRideSheet> {
  void _showCancellationDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: dialogBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
          ),
          title: Text(
            'Cancel Ride?',
            style: AppTypography.titleLarge.copyWith(color: textColor, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Are you sure you want to cancel this trip? This will register as a cancelled trip in your history.',
            style: AppTypography.bodyMedium.copyWith(color: subtitleColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'NO, KEEP RIDE',
                style: AppTypography.labelLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(rideSimulationProvider.notifier).stopSimulation();
                ref.read(rideProvider.notifier).cancelRide();
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                'YES, CANCEL',
                style: AppTypography.labelLarge.copyWith(color: AppColors.error, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isNavigating = widget.ride.status == RideStatus.accepted;
    bool isArrived = widget.ride.status == RideStatus.arrived;
    bool isInTrip = widget.ride.status == RideStatus.inTrip || widget.ride.status == RideStatus.reachedDestination;
    bool isReachedDestination = widget.ride.status == RideStatus.reachedDestination;

    final simState = ref.watch(rideSimulationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return DraggableScrollableSheet(
      initialChildSize: isArrived ? 0.55 : 0.40,
      minChildSize: 0.18,
      maxChildSize: isArrived ? 0.75 : 0.60,
      snap: true,
      builder: (context, scrollController) {
        return Container(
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
          child: ListView(
            controller: scrollController,
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
            children: [
              // Grab Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              AppSpacing.gapXL,
              
              // Status and ETA (Always visible)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isNavigating ? 'Going to Pickup' : isReachedDestination ? 'Arrived at Destination' : isInTrip ? 'Going to Destination' : 'Arrived at Pickup',
                          style: AppTypography.headlineSmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                        AppSpacing.gapXXS,
                        Text(
                          isInTrip ? widget.ride.destinationLocation : widget.ride.pickupLocation,
                          style: AppTypography.titleSmall.copyWith(color: textColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                    ),
                    child: Text(
                      isArrived ? 'Arrived' : '${simState.etaMinutes} min',
                      style: AppTypography.labelLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              AppSpacing.gapMD,
              Divider(color: dividerColor),
              AppSpacing.gapMD,
              
              // Expanded details scroll into view
              if (isInTrip) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Live Fare',
                      style: AppTypography.titleMedium.copyWith(color: subtitleColor),
                    ),
                    Text(
                      '₹ ${simState.currentFare}',
                      style: AppTypography.headlineSmall.copyWith(color: AppColors.success),
                    ),
                  ],
                ),
                AppSpacing.gapMD,
                Divider(color: dividerColor),
                AppSpacing.gapMD,
              ],
              
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: isDark ? AppColors.skeletonDark : AppColors.skeletonLight,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  AppSpacing.gapMD,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.ride.passengerName,
                          style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppColors.warning, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              widget.ride.rating.toString(),
                              style: AppTypography.labelMedium.copyWith(color: subtitleColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.message),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark ? AppColors.skeletonDark : AppColors.skeletonLight,
                    ),
                  ),
                  AppSpacing.gapSM,
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.call),
                    color: Colors.white,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.success,
                    ),
                  ),
                ],
              ),
              AppSpacing.gapXL,
              if (isArrived) ...[
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Ask passenger for Start PIN',
                        style: AppTypography.titleMedium.copyWith(color: subtitleColor),
                      ),
                      AppSpacing.gapMD,
                      Pinput(
                        length: 4,
                        autofocus: true,
                        onCompleted: (pin) {
                          if (pin.length == 4) {
                            ref.read(rideProvider.notifier).startTrip();
                            ref.read(rideSimulationProvider.notifier).startTripToDestination(widget.ride);
                          }
                        },
                        defaultPinTheme: PinTheme(
                          width: 56,
                          height: 56,
                          textStyle: AppTypography.headlineSmall.copyWith(color: textColor),
                          decoration: BoxDecoration(
                            border: Border.all(color: dividerColor),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                            color: isDark ? AppColors.skeletonDark : AppColors.inputBackgroundLight,
                          ),
                        ),
                        focusedPinTheme: PinTheme(
                          width: 56,
                          height: 56,
                          textStyle: AppTypography.headlineSmall.copyWith(color: textColor),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.primary, width: 2),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                            color: cardColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                CustomButton.primary(
                  text: isNavigating ? 'Driver Arrived' : 'End Trip',
                  onPressed: () {
                    if (isNavigating) {
                      ref.read(rideProvider.notifier).arriveAtPickup();
                      ref.read(rideSimulationProvider.notifier).previewRouteToDestination(widget.ride);
                    } else if (isInTrip) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EndTripScreen(ride: widget.ride)),
                      );
                    }
                  },
                ),
              ],
              AppSpacing.gapMD,
              Center(
                child: TextButton(
                  onPressed: () => _showCancellationDialog(context),
                  child: Text(
                    'Cancel Ride',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
