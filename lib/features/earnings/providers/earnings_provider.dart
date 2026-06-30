import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

enum EarningsPeriod { today, thisWeek, thisMonth }

class EarningsSummary {
  final double totalEarnings;
  final int totalTrips;
  final String onlineTime;
  final List<FlSpot> chartSpots;
  final double chartInterval;

  const EarningsSummary({
    required this.totalEarnings,
    required this.totalTrips,
    required this.onlineTime,
    required this.chartSpots,
    required this.chartInterval,
  });
}

class EarningsState {
  final EarningsPeriod selectedPeriod;
  final EarningsSummary summary;

  const EarningsState({
    required this.selectedPeriod,
    required this.summary,
  });
}

class EarningsNotifier extends Notifier<EarningsState> {
  @override
  EarningsState build() {
    return EarningsState(
      selectedPeriod: EarningsPeriod.today,
      summary: _getSummaryForPeriod(EarningsPeriod.today),
    );
  }

  void setPeriod(EarningsPeriod period) {
    state = EarningsState(
      selectedPeriod: period,
      summary: _getSummaryForPeriod(period),
    );
  }

  EarningsSummary _getSummaryForPeriod(EarningsPeriod period) {
    // Return mock data based on the period
    switch (period) {
      case EarningsPeriod.today:
        return const EarningsSummary(
          totalEarnings: 1240.0,
          totalTrips: 8,
          onlineTime: '5h 30m',
          chartSpots: [
            FlSpot(8, 100), FlSpot(10, 300), FlSpot(12, 150),
            FlSpot(14, 400), FlSpot(16, 250), FlSpot(18, 500),
          ],
          chartInterval: 2.0,
        );
      case EarningsPeriod.thisWeek:
        return const EarningsSummary(
          totalEarnings: 8450.0,
          totalTrips: 52,
          onlineTime: '38h 15m',
          chartSpots: [
            FlSpot(1, 1200), FlSpot(2, 900), FlSpot(3, 1500),
            FlSpot(4, 1100), FlSpot(5, 1800), FlSpot(6, 2000), FlSpot(7, 1600),
          ],
          chartInterval: 1.0,
        );
      case EarningsPeriod.thisMonth:
        return const EarningsSummary(
          totalEarnings: 32100.0,
          totalTrips: 215,
          onlineTime: '160h 40m',
          chartSpots: [
            FlSpot(1, 8000), FlSpot(2, 7500), FlSpot(3, 9000), FlSpot(4, 8500),
          ],
          chartInterval: 1.0,
        );
    }
  }
}

final earningsProvider = NotifierProvider<EarningsNotifier, EarningsState>(() {
  return EarningsNotifier();
});
