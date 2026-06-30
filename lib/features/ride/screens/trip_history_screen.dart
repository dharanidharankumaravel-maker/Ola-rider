import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/history_provider.dart';
import '../models/ride_model.dart';
import 'trip_details_screen.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    // Filter categories
    final completedTrips = history.where((r) => r.status == RideStatus.completed).toList();
    final cancelledTrips = history.where((r) => r.status == RideStatus.cancelled).toList();
    final rejectedTrips = history.where((r) => r.status == RideStatus.declined).toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          title: Text(
            'Trip History', 
            style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: textColor),
          bottom: TabBar(
            isScrollable: false,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: AppColors.primary,
            unselectedLabelColor: subtitleColor,
            labelStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold),
            unselectedLabelStyle: AppTypography.labelLarge,
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _buildHistoryList(context, history, 'No trips recorded yet', cardBg, textColor, subtitleColor),
              _buildHistoryList(context, completedTrips, 'No completed trips found', cardBg, textColor, subtitleColor),
              _buildHistoryList(context, cancelledTrips, 'No cancelled trips found', cardBg, textColor, subtitleColor),
              _buildHistoryList(context, rejectedTrips, 'No rejected trips found', cardBg, textColor, subtitleColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList(
    BuildContext context, 
    List<RideModel> trips, 
    String emptyMessage,
    Color cardBg,
    Color textColor,
    Color subtitleColor,
  ) {
    if (trips.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.history_toggle_off,
                size: 64,
                color: subtitleColor.withValues(alpha: 0.4),
              ),
              AppSpacing.gapMD,
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: AppTypography.titleMedium.copyWith(color: subtitleColor, fontWeight: FontWeight.bold),
              ),
              AppSpacing.gapXXS,
              Text(
                'New ride requests and trip history logs will display here.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(color: subtitleColor.withValues(alpha: 0.8)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      itemCount: trips.length,
      itemBuilder: (context, index) {
        return _buildTripHistoryCard(context, trips[index], cardBg, textColor, subtitleColor);
      },
    );
  }

  Widget _buildTripHistoryCard(
    BuildContext context, 
    RideModel ride,
    Color cardBg,
    Color textColor,
    Color subtitleColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    String statusText;
    Color statusColor;
    IconData statusIcon;

    switch (ride.status) {
      case RideStatus.completed:
        statusText = 'Completed';
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle_outline;
        break;
      case RideStatus.cancelled:
        statusText = 'Cancelled';
        statusColor = subtitleColor;
        statusIcon = Icons.cancel_outlined;
        break;
      case RideStatus.declined:
        statusText = 'Rejected';
        statusColor = AppColors.error;
        statusIcon = Icons.block_outlined;
        break;
      default:
        statusText = 'Active';
        statusColor = AppColors.primary;
        statusIcon = Icons.local_taxi_outlined;
    }

    final isClickable = ride.status == RideStatus.completed || 
                        ride.status == RideStatus.cancelled || 
                        ride.status == RideStatus.declined;

    return GestureDetector(
      onTap: () {
        if (isClickable) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TripDetailsScreen(ride: ride)),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header: Ride ID & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.qr_code, size: 18, color: AppColors.primary.withValues(alpha: 0.8)),
                    const SizedBox(width: 6),
                    Text(
                      'Ride ID: ${ride.id}', 
                      style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold, color: textColor),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: statusColor, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        statusText, 
                        style: AppTypography.labelSmall.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapMD,

            // Card Body: Route Details with Dotted Line Connectors
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Visual Timeline Pins
                Column(
                  children: [
                    const Icon(Icons.circle, size: 12, color: AppColors.primary),
                    Container(
                      width: 2,
                      height: 24,
                      decoration: BoxDecoration(
                        color: dividerColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const Icon(Icons.location_on, size: 12, color: AppColors.error),
                  ],
                ),
                AppSpacing.gapSM,
                // Location Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ride.pickupLocation,
                        style: AppTypography.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        ride.destinationLocation,
                        style: AppTypography.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            AppSpacing.gapMD,
            Divider(color: dividerColor, height: 1),
            AppSpacing.gapSM,

            // Card Footer: Timestamps, Distance, and Fare
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Date & Time
                Text(
                  '${ride.date ?? "Today"} • ${ride.time ?? "00:00"}',
                  style: AppTypography.bodySmall.copyWith(color: subtitleColor),
                ),
                // Distance & Duration
                Text(
                  '${ride.distance} • ${ride.duration ?? "N/A"}',
                  style: AppTypography.bodySmall.copyWith(color: subtitleColor),
                ),
                // Fare Display
                Row(
                  children: [
                    if (ride.status == RideStatus.completed) ...[
                      Text(
                        '₹ ${ride.fare}',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold, 
                          color: isDark ? AppColors.success : AppColors.primaryVariantLight,
                        ),
                      ),
                    ] else ...[
                      Text(
                        '₹ ${ride.fare}',
                        style: AppTypography.bodyMedium.copyWith(
                          color: subtitleColor.withValues(alpha: 0.6),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '₹ 0',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.bold, 
                          color: subtitleColor,
                        ),
                      ),
                    ],
                    if (isClickable) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 16, color: subtitleColor.withValues(alpha: 0.6)),
                    ]
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
