import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../widgets/home_drawer.dart';
import '../widgets/driver_header.dart';
import '../../map/widgets/driver_map.dart';
import '../providers/driver_state_provider.dart';
import '../../ride/providers/ride_state_provider.dart';
import '../../ride/models/ride_model.dart';
import '../../ride/widgets/ride_request_sheet.dart';
import '../../ride/widgets/active_ride_sheet.dart';
import '../../ride/widgets/trip_completion_sheet.dart';
import '../../ride/screens/end_trip_screen.dart';
import '../../profile/providers/profile_provider.dart';
import '../../profile/screens/document_renewal_screen.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<RideModel?>(rideProvider, (previous, next) {
      if (previous?.status != RideStatus.reachedDestination && 
          next?.status == RideStatus.reachedDestination) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EndTripScreen(ride: next!)),
        );
      }
    });

    final isOnline = ref.watch(driverOnlineProvider);
    final ride = ref.watch(rideProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      drawer: const HomeDrawer(),
      body: Stack(
        children: [
          // 1. Full Screen Map
          const DriverMap(),

          // 2. Overlay UI (Header and Stats)
          SafeArea(
            child: Column(
              children: [
                const DriverHeader(),
                Consumer(
                  builder: (context, ref, child) {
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

                    if (isExpired) {
                      return GestureDetector(
                        onTap: () {
                           Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => DocumentRenewalScreen(documentType: expiredDoc)),
                            );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.errorDark.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                            border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                            boxShadow: [
                              BoxShadow(color: AppColors.error.withValues(alpha: 0.1), blurRadius: 4, offset: const Offset(0, 2))
                            ]
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: isDark ? AppColors.errorDark : AppColors.error),
                              AppSpacing.gapSM,
                              Expanded(
                                child: Text(
                                  'Your $expiredDoc has expired. Tap to renew.',
                                  style: AppTypography.labelLarge.copyWith(
                                    color: isDark ? AppColors.errorDark : AppColors.error,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: isDark ? AppColors.errorDark : AppColors.error),
                            ],
                          ),
                        ).animate().slideY(begin: -0.5, end: 0).fadeIn(),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                AppSpacing.gapXS,
                // 3. Quick Stats (Only show when online and idle)
                if (isOnline && ride == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            title: 'Today\'s Earnings',
                            value: '₹ 1,240',
                            icon: Icons.currency_rupee,
                            color: AppColors.success,
                          ).animate().fade().slideY(begin: -0.2, end: 0),
                        ),
                        AppSpacing.gapMD,
                        Expanded(
                          child: _buildStatCard(
                            context,
                            title: 'Trips Done',
                            value: '8',
                            icon: Icons.local_taxi,
                            color: AppColors.primary,
                          ).animate().fade(delay: 100.ms).slideY(begin: -0.2, end: 0),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // 4. Ride Bottom Sheets
          if (ride != null)
            ride.status == RideStatus.accepted ||
                    ride.status == RideStatus.arrived ||
                    ride.status == RideStatus.inTrip ||
                    ride.status == RideStatus.reachedDestination
                ? _buildRideSheet(ride)
                : Align(
                    alignment: Alignment.bottomCenter,
                    child: _buildRideSheet(ride)
                        .animate()
                        .slideY(begin: 1.0, end: 0.0, duration: 300.ms, curve: Curves.easeOutQuad),
                  ),
        ],
      ),
    );
  }

  Widget _buildRideSheet(RideModel ride) {
    switch (ride.status) {
      case RideStatus.requesting:
        return RideRequestSheet(ride: ride);
      case RideStatus.accepted:
      case RideStatus.arrived:
      case RideStatus.inTrip:
      case RideStatus.reachedDestination:
        return ActiveRideSheet(ride: ride);
      case RideStatus.completed:
        return TripCompletionSheet(ride: ride);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              AppSpacing.gapXS,
              Text(
                title,
                style: AppTypography.labelMedium.copyWith(color: subtitleColor),
              ),
            ],
          ),
          AppSpacing.gapXS,
          Text(
            value,
            style: AppTypography.headlineSmall.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
