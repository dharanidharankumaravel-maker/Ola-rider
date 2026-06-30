import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ride_model.dart';
import '../providers/ride_state_provider.dart';
import '../providers/ride_simulation_provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class RideRequestSheet extends ConsumerStatefulWidget {
  final RideModel ride;

  const RideRequestSheet({super.key, required this.ride});

  @override
  ConsumerState<RideRequestSheet> createState() => _RideRequestSheetState();
}

class _RideRequestSheetState extends ConsumerState<RideRequestSheet> with SingleTickerProviderStateMixin {
  late AnimationController _countdownController;

  @override
  void initState() {
    super.initState();
    // Simulate haptic ringing
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 500), () => HapticFeedback.heavyImpact());
    Future.delayed(const Duration(milliseconds: 1000), () => HapticFeedback.heavyImpact());

    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..forward().then((_) {
        // Auto reject if time runs out
        if (mounted) ref.read(rideProvider.notifier).rejectRide();
      });
  }

  @override
  void dispose() {
    _countdownController.dispose();
    super.dispose();
  }

  void _acceptRide() {
    _countdownController.stop();
    HapticFeedback.lightImpact();
    ref.read(rideProvider.notifier).acceptRide();
    ref.read(rideSimulationProvider.notifier).startDrivingToPickup(widget.ride);
  }

  void _rejectRide() {
    _countdownController.stop();
    ref.read(rideProvider.notifier).rejectRide();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AppSpacing.gapXL,
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    'PS',
                    style: AppTypography.headlineSmall.copyWith(color: Colors.white),
                  ),
                ),
                AppSpacing.gapMD,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Priya Sharma', // Hardcoded per mockup to show exact UI
                        style: AppTypography.titleLarge.copyWith(color: textColor),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: AppColors.warning, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '4.6',
                            style: AppTypography.labelMedium.copyWith(color: subtitleColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.phone, color: AppColors.success),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
            AppSpacing.gapXL,
            _buildLocationColumn(textColor),
            AppSpacing.gapXL,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '₹120',
                          style: AppTypography.headlineLarge.copyWith(color: textColor),
                        ),
                        AppSpacing.gapSM,
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '1.2x SURGE',
                            style: AppTypography.labelSmall.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapXXS,
                    Text(
                      '3.2 km • 8 mins',
                      style: AppTypography.labelLarge.copyWith(color: subtitleColor),
                    ),
                  ],
                ),
                AnimatedBuilder(
                  animation: _countdownController,
                  builder: (context, child) {
                    final remaining = (30 - (_countdownController.value * 30)).ceil();
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: CircularProgressIndicator(
                            value: 1.0 - _countdownController.value,
                            strokeWidth: 4,
                            backgroundColor: isDark ? AppColors.skeletonDark : AppColors.skeletonLight,
                            color: AppColors.success,
                          ),
                        ),
                        Text(
                          remaining.toString(),
                          style: AppTypography.titleLarge.copyWith(color: textColor),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            AppSpacing.gapXXL,
            Row(
              children: [
                Container(
                  height: 56,
                  width: 100,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                  ),
                  child: InkWell(
                    onTap: _rejectRide,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                    child: Center(
                      child: Text(
                        'Decline',
                        style: AppTypography.titleMedium.copyWith(color: AppColors.error),
                      ),
                    ),
                  ),
                ),
                AppSpacing.gapMD,
                Expanded(
                  child: _CustomSlider(
                    onAccept: _acceptRide,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationColumn(Color textColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              const Icon(Icons.location_on, color: AppColors.success, size: 20),
              Expanded(
                child: Container(
                  width: 2,
                  color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                ),
              ),
              const Icon(Icons.location_on, color: AppColors.error, size: 20),
            ],
          ),
          AppSpacing.gapMD,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.ride.pickupLocation,
                  style: AppTypography.bodyLarge.copyWith(color: textColor),
                ),
                AppSpacing.gapXL,
                Text(
                  widget.ride.destinationLocation,
                  style: AppTypography.bodyLarge.copyWith(color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomSlider extends StatefulWidget {
  final VoidCallback onAccept;
  const _CustomSlider({required this.onAccept});

  @override
  State<_CustomSlider> createState() => _CustomSliderState();
}

class _CustomSliderState extends State<_CustomSlider> {
  double _dragPosition = 0.0;
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        const sliderWidth = 56.0;
        final maxDrag = math.max(0.1, maxWidth - sliderWidth);

        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Center(
                child: Opacity(
                  opacity: (1.0 - (_dragPosition / maxDrag)).clamp(0.0, 1.0),
                  child: Text(
                    'Slide to Accept >>',
                    style: AppTypography.titleMedium.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Positioned(
                left: _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_accepted) return;
                    setState(() {
                      _dragPosition += details.delta.dx;
                      if (_dragPosition < 0) _dragPosition = 0;
                      if (_dragPosition > maxDrag) _dragPosition = maxDrag;
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_accepted) return;
                    if (_dragPosition > maxDrag * 0.8) {
                      setState(() {
                        _dragPosition = maxDrag;
                        _accepted = true;
                      });
                      widget.onAccept();
                    } else {
                      setState(() {
                        _dragPosition = 0;
                      });
                    }
                  },
                  child: Container(
                    width: sliderWidth,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
                    ),
                    child: const Icon(Icons.arrow_forward_ios, color: AppColors.success, size: 20),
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
