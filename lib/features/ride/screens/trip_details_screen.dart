import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';

import '../models/ride_model.dart';
import '../../profile/providers/profile_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/custom_button.dart';

class TripDetailsScreen extends ConsumerWidget {
  final RideModel ride;

  const TripDetailsScreen({super.key, required this.ride});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final cardBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    // Status details
    String statusText;
    Color statusColor;
    IconData statusIcon;

    switch (ride.status) {
      case RideStatus.completed:
        statusText = 'Completed';
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle;
        break;
      case RideStatus.cancelled:
        statusText = 'Cancelled';
        statusColor = subtitleColor;
        statusIcon = Icons.cancel;
        break;
      case RideStatus.declined:
        statusText = 'Rejected';
        statusColor = AppColors.error;
        statusIcon = Icons.block;
        break;
      default:
        statusText = 'Active';
        statusColor = AppColors.primary;
        statusIcon = Icons.local_taxi;
    }

    // Centered map coordinates
    final LatLng centerPos = LatLng(
      (ride.pickupCoords.latitude + ride.destinationCoords.latitude) / 2,
      (ride.pickupCoords.longitude + ride.destinationCoords.longitude) / 2,
    );

    // Dynamic Fare invoice calculation
    final fareString = ride.fare.replaceAll(RegExp(r'[^0-9.]'), '');
    final double totalFareVal = double.tryParse(fareString) ?? 0.0;
    
    final double baseFare = totalFareVal > 0 ? (totalFareVal * 0.25) : 0.0;
    final double distanceFare = totalFareVal > 0 ? (totalFareVal * 0.55) : 0.0;
    final double taxesFees = totalFareVal > 0 ? (totalFareVal * 0.20) : 0.0;
    final double tip = double.tryParse(ride.tipAmount ?? '') ?? 0.0;
    final double finalGrossAmount = totalFareVal + tip;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Trip Summary',
          style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Inline Route Map Segment
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: centerPos,
                      initialZoom: 13.0,
                      interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: isDark
                            ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
                            : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.trego.trego_driver',
                        tileProvider: CancellableNetworkTileProvider(),
                      ),
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [ride.pickupCoords, ride.destinationCoords],
                            color: AppColors.primary,
                            strokeWidth: 4.0,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: ride.pickupCoords,
                            width: 32,
                            height: 32,
                            child: Container(
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.circle, color: AppColors.primary, size: 16),
                            ),
                          ),
                          Marker(
                            point: ride.destinationCoords,
                            width: 32,
                            height: 32,
                            child: const Icon(Icons.location_on, color: AppColors.error, size: 28),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AppSpacing.gapLG,

              // 2. Status & Overview Info Card
              _buildSectionCard(
                cardBg,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trip ID: ${ride.id}',
                              style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold),
                            ),
                            AppSpacing.gapXXS,
                            Text(
                              '${ride.date ?? "Yesterday"} • ${ride.time ?? "00:00"}',
                              style: AppTypography.bodySmall.copyWith(color: subtitleColor),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, color: statusColor, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                statusText.toUpperCase(),
                                style: AppTypography.labelLarge.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapMD,
                    Divider(color: dividerColor, height: 1),
                    AppSpacing.gapMD,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCol('Distance', ride.distance, Icons.swap_calls, textColor, subtitleColor),
                        _buildStatCol('Duration', ride.duration ?? 'N/A', Icons.timer, textColor, subtitleColor),
                        _buildStatCol('Earnings', ride.status == RideStatus.completed ? '₹ ${ride.fare}' : '₹ 0', Icons.currency_rupee, textColor, subtitleColor),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.gapMD,

              // 3. Pickup & Destination Stepper Details
              _buildSectionCard(
                cardBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ROUTE DETAILS',
                      style: AppTypography.labelLarge.copyWith(color: subtitleColor, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    AppSpacing.gapMD,
                    _buildRouteRow(Icons.circle, AppColors.primary, 'Pickup Location', ride.pickupLocation, textColor, subtitleColor),
                    Padding(
                      padding: const EdgeInsets.only(left: 11.0, top: 4, bottom: 4),
                      child: Container(width: 2, height: 20, color: dividerColor),
                    ),
                    _buildRouteRow(Icons.location_on, AppColors.error, 'Destination Location', ride.destinationLocation, textColor, subtitleColor),
                  ],
                ),
              ),
              AppSpacing.gapMD,

              // 4. Customer Info & Quick Action Cards
              _buildSectionCard(
                cardBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PASSENGER DETAILS',
                      style: AppTypography.labelLarge.copyWith(color: subtitleColor, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    AppSpacing.gapMD,
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.person, color: AppColors.primary, size: 28),
                        ),
                        AppSpacing.gapMD,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ride.passengerName,
                                style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold),
                              ),
                              AppSpacing.gapXXS,
                              Row(
                                children: [
                                  const Icon(Icons.star, color: AppColors.warning, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${ride.rating.toString()} Rating',
                                    style: AppTypography.labelMedium.copyWith(color: subtitleColor),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapMD,
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Mock message sent to ${ride.passengerName}')),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline),
                            label: const Text('MESSAGE'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMD)),
                            ),
                          ),
                        ),
                        AppSpacing.gapMD,
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Calling passenger ${ride.passengerName}...')),
                              );
                            },
                            icon: const Icon(Icons.phone_enabled),
                            label: const Text('CALL'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMD)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.gapMD,

              // 5. Driver & Vehicle Details Card
              _buildSectionCard(
                cardBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DRIVER & VEHICLE DETAILS',
                      style: AppTypography.labelLarge.copyWith(color: subtitleColor, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    AppSpacing.gapMD,
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.drive_eta, color: AppColors.primary, size: 28),
                        ),
                        AppSpacing.gapMD,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.fullName.isNotEmpty ? profile.fullName : 'ALO Partner',
                                style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold),
                              ),
                              AppSpacing.gapXXS,
                              Text(
                                '${profile.vehicleModel ?? "Suzuki Tour S"} • ${profile.vehicleNumber ?? "TN-58-AB-1234"}',
                                style: AppTypography.bodySmall.copyWith(color: subtitleColor, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.gapMD,

              // 6. Fare Invoice Table breakdown
              _buildSectionCard(
                cardBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FARE INVOICE BREAKDOWN',
                      style: AppTypography.labelLarge.copyWith(color: subtitleColor, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    AppSpacing.gapMD,
                    _buildInvoiceRow('Base Fare', '₹ ${baseFare.toStringAsFixed(2)}', textColor),
                    _buildInvoiceRow('Distance Ride Fee', '₹ ${distanceFare.toStringAsFixed(2)}', textColor),
                    _buildInvoiceRow('Taxes & Platform Fees', '₹ ${taxesFees.toStringAsFixed(2)}', textColor),
                    if (tip > 0)
                      _buildInvoiceRow('Tip Paid by Customer', '₹ ${tip.toStringAsFixed(2)}', textColor),
                    AppSpacing.gapSM,
                    Divider(color: dividerColor, height: 1),
                    AppSpacing.gapSM,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gross Total Amount',
                              style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              ride.paymentMethod != null ? 'Paid via ${ride.paymentMethod}' : 'Cash Payment',
                              style: AppTypography.bodySmall.copyWith(color: subtitleColor),
                            ),
                          ],
                        ),
                        Text(
                          ride.status == RideStatus.completed 
                              ? '₹ ${finalGrossAmount.toStringAsFixed(2)}' 
                              : '₹ 0.00',
                          style: AppTypography.headlineSmall.copyWith(
                            color: ride.status == RideStatus.completed ? AppColors.success : subtitleColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSpacing.gapMD,

              // 7. Chronological timeline stepper
              _buildSectionCard(
                cardBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TRIP TIMELINE & TIMESTAMP',
                      style: AppTypography.labelLarge.copyWith(color: subtitleColor, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                    ),
                    AppSpacing.gapMD,
                    _buildTimelineStep(
                      context,
                      title: 'Ride Request Broadcasted',
                      time: ride.requestTime ?? ride.time ?? '10:00',
                      isFirst: true,
                      isLast: ride.status == RideStatus.declined,
                      color: AppColors.primary,
                      icon: Icons.notifications_active_outlined,
                      textColor: textColor,
                      subtitleColor: subtitleColor,
                      dividerColor: dividerColor,
                    ),
                    if (ride.status != RideStatus.declined) ...[
                      _buildTimelineStep(
                        context,
                        title: 'Request Accepted by Driver',
                        time: ride.acceptTime ?? '10:01',
                        isFirst: false,
                        isLast: false,
                        color: AppColors.primary,
                        icon: Icons.thumb_up_alt_outlined,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        dividerColor: dividerColor,
                      ),
                      _buildTimelineStep(
                        context,
                        title: 'Arrived at Pickup Point',
                        time: ride.arrivalTime ?? '10:04',
                        isFirst: false,
                        isLast: ride.status == RideStatus.cancelled,
                        color: ride.status == RideStatus.cancelled ? AppColors.error : AppColors.primary,
                        icon: ride.status == RideStatus.cancelled ? Icons.cancel_outlined : Icons.location_on_outlined,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        dividerColor: dividerColor,
                      ),
                    ],
                    if (ride.status == RideStatus.completed) ...[
                      _buildTimelineStep(
                        context,
                        title: 'Trip Started (PIN Verified)',
                        time: ride.startTime ?? '10:06',
                        isFirst: false,
                        isLast: false,
                        color: AppColors.primary,
                        icon: Icons.play_circle_outline,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        dividerColor: dividerColor,
                      ),
                      _buildTimelineStep(
                        context,
                        title: 'Trip Completed Successfully',
                        time: ride.endTime ?? '10:20',
                        isFirst: false,
                        isLast: true,
                        color: AppColors.success,
                        icon: Icons.check_circle_outline,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        dividerColor: dividerColor,
                      ),
                    ],
                    if (ride.status == RideStatus.cancelled) ...[
                      _buildTimelineStep(
                        context,
                        title: 'Trip Cancelled',
                        time: ride.endTime ?? '10:05',
                        isFirst: false,
                        isLast: true,
                        color: AppColors.error,
                        icon: Icons.error_outline,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        dividerColor: dividerColor,
                      ),
                    ],
                    if (ride.status == RideStatus.declined) ...[
                      _buildTimelineStep(
                        context,
                        title: 'Trip Rejected',
                        time: ride.endTime ?? '10:01',
                        isFirst: false,
                        isLast: true,
                        color: AppColors.error,
                        icon: Icons.block_outlined,
                        textColor: textColor,
                        subtitleColor: subtitleColor,
                        dividerColor: dividerColor,
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.gapLG,

              // 8. Help / Call Support bottom links
              CustomButton.primary(
                text: 'NEED HELP WITH THIS TRIP?',
                onPressed: () {
                  context.push('/support');
                },
              ),
              AppSpacing.gapXXL,
            ],
          ),
        ),
      ),
    );
  }

  // Section card wrapper
  Widget _buildSectionCard(Color bg, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // Row stat columns
  Widget _buildStatCol(String label, String value, IconData icon, Color textColor, Color subtitleColor) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 6),
        Text(value, style: AppTypography.titleMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
        Text(label, style: AppTypography.bodySmall.copyWith(color: subtitleColor)),
      ],
    );
  }

  // Route row representation
  Widget _buildRouteRow(IconData icon, Color iconColor, String label, String address, Color textColor, Color subtitleColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 24),
        AppSpacing.gapMD,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.bodySmall.copyWith(color: subtitleColor)),
              const SizedBox(height: 2),
              Text(
                address,
                style: AppTypography.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Invoice detailed row
  Widget _buildInvoiceRow(String label, String val, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: textColor)),
          Text(val, style: AppTypography.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // Timeline step builder
  Widget _buildTimelineStep(
    BuildContext context, {
    required String title,
    required String? time,
    required bool isFirst,
    required bool isLast,
    required Color color,
    required IconData icon,
    required Color subtitleColor,
    required Color textColor,
    required Color dividerColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stepper Visual
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 14),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: dividerColor,
              ),
          ],
        ),
        const SizedBox(width: 12),
        // Step Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.bodyMedium.copyWith(color: textColor, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                time != null ? 'At $time' : 'Skipped/Not applicable',
                style: AppTypography.bodySmall.copyWith(color: subtitleColor),
              ),
              if (!isLast) const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}
