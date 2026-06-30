import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/earnings_provider.dart';
import '../../ride/providers/history_provider.dart';
import '../../ride/models/ride_model.dart';
import '../../ride/screens/trip_details_screen.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../../wallet/widgets/withdrawal_sheet.dart';
import '../../../shared/widgets/custom_button.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earningsState = ref.watch(earningsProvider);
    final history = ref.watch(historyProvider);
    
    // Filter for completed rides
    final completedTrips = history.where((ride) => ride.status == RideStatus.completed).toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Earnings', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 0. Withdraw Earnings Card
              _buildWithdrawEarningsCard(context, ref),
              AppSpacing.gapXL,

              // 1. Period Selector (Today, This Week, This Month)
              _buildPeriodSelector(context, ref, earningsState.selectedPeriod),
              AppSpacing.gapXL,

              // 2. Summary Stats Card (Earnings, Trips, Online Time)
              _buildSummaryCard(context, earningsState.summary),
              AppSpacing.gapXL,

              // 3. Earnings Trend Line Chart
              Text('Earnings Trend', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapMD,
              _buildChart(context, earningsState),
              AppSpacing.gapXL,

              // 4. Completed Trips List (Ola Driver App Experience)
              Text('Completed Trips', style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              AppSpacing.gapMD,
              if (completedTrips.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Text('No completed trips found', style: AppTypography.bodyLarge.copyWith(color: subtitleColor)),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: completedTrips.length,
                  itemBuilder: (context, index) {
                    return _buildTripHistoryItem(context, completedTrips[index]);
                  },
                ),
              AppSpacing.gapXL,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context, WidgetRef ref, EarningsPeriod selectedPeriod) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildChoiceChip(context, ref, selectedPeriod, EarningsPeriod.today, 'Today'),
        _buildChoiceChip(context, ref, selectedPeriod, EarningsPeriod.thisWeek, 'This Week'),
        _buildChoiceChip(context, ref, selectedPeriod, EarningsPeriod.thisMonth, 'This Month'),
      ],
    );
  }

  Widget _buildChoiceChip(BuildContext context, WidgetRef ref, EarningsPeriod currentSelected, EarningsPeriod target, String label) {
    final isSelected = currentSelected == target;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final unselectedBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return ChoiceChip(
      label: Text(label, style: AppTypography.labelLarge.copyWith(color: isSelected ? Colors.white : unselectedColor)),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: unselectedBg,
      showCheckmark: false,
      onSelected: (selected) {
        if (selected) {
          ref.read(earningsProvider.notifier).setPeriod(target);
        }
      },
    );
  }

  Widget _buildSummaryCard(BuildContext context, EarningsSummary summary) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(child: _buildStat(context, 'Earnings', '₹ ${summary.totalEarnings.toStringAsFixed(0)}', Icons.currency_rupee, AppColors.success)),
          Container(width: 1, height: 40, color: dividerColor),
          Expanded(child: _buildStat(context, 'Trips', summary.totalTrips.toString(), Icons.local_taxi, AppColors.warning)),
          Container(width: 1, height: 40, color: dividerColor),
          Expanded(child: _buildStat(context, 'Online Time', summary.onlineTime, Icons.timer, AppColors.primary)),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String title, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        AppSpacing.gapSM,
        Text(value, style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
        Text(title, style: AppTypography.labelSmall.copyWith(color: subtitleColor)),
      ],
    );
  }

  Widget _buildChart(BuildContext context, EarningsState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: state.summary.chartInterval,
                getTitlesWidget: (value, meta) {
                  String text = '';
                  if (state.selectedPeriod == EarningsPeriod.today) {
                    text = '${value.toInt()}h';
                  } else if (state.selectedPeriod == EarningsPeriod.thisWeek) {
                    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    final idx = value.toInt() - 1;
                    if (idx >= 0 && idx < days.length) text = days[idx];
                  } else if (state.selectedPeriod == EarningsPeriod.thisMonth) {
                    text = 'W${value.toInt()}';
                  }
                  final subtitleColor = Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textSecondaryDark 
                      : AppColors.textSecondaryLight;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(text, style: AppTypography.labelSmall.copyWith(color: subtitleColor)),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: state.summary.chartSpots,
              isCurved: true,
              color: AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripHistoryItem(BuildContext context, RideModel ride) {
    String statusText = 'Completed';
    Color statusColor = AppColors.success;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final dividerColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TripDetailsScreen(ride: ride)),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Ride ID: ${ride.id}', style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold, color: textColor)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                  ),
                  child: Text(statusText, 
                    style: AppTypography.labelSmall.copyWith(color: statusColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            AppSpacing.gapMD,
            Row(
              children: [
                const Icon(Icons.circle, size: 12, color: AppColors.primary),
                AppSpacing.gapSM,
                Expanded(child: Text(ride.pickupLocation, style: AppTypography.bodyMedium.copyWith(color: textColor), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 5.0),
              child: Container(width: 2, height: 20, color: dividerColor),
            ),
            Row(
              children: [
                const Icon(Icons.location_on, size: 12, color: AppColors.error),
                AppSpacing.gapSM,
                Expanded(child: Text(ride.destinationLocation, style: AppTypography.bodyMedium.copyWith(color: textColor), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
            AppSpacing.gapMD,
            Divider(color: dividerColor),
            AppSpacing.gapSM,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ride.date ?? 'Today', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
                Text('Distance: ${ride.distance}', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
                Text(ride.fare, style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold, color: textColor)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWithdrawEarningsCard(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark 
            ? [AppColors.surfaceDark, AppColors.backgroundDark] 
            : [AppColors.primary.withValues(alpha: 0.1), AppColors.surfaceLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLG),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Available Balance', style: AppTypography.titleMedium.copyWith(color: subtitleColor)),
              Icon(Icons.account_balance_wallet, color: AppColors.primary, size: 24),
            ],
          ),
          AppSpacing.gapSM,
          Text('₹ ${walletState.balance.toStringAsFixed(2)}', style: AppTypography.displayMedium.copyWith(color: textColor, fontWeight: FontWeight.bold)),
          AppSpacing.gapMD,
          Row(
            children: [
              Icon(Icons.account_balance, color: subtitleColor, size: 16),
              AppSpacing.gapSM,
              Text('HDFC Bank ending in 1234', style: AppTypography.labelMedium.copyWith(color: subtitleColor)),
            ],
          ),
          AppSpacing.gapLG,
          CustomButton.primary(
            text: 'Withdraw',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const WithdrawalSheet(),
              );
            },
          ),
        ],
      ),
    );
  }
}
