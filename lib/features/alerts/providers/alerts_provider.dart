import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/alert_model.dart';

class AlertsNotifier extends Notifier<List<AlertModel>> {
  @override
  List<AlertModel> build() {
    // Return mock data initially
    return [
      AlertModel(
        id: '1',
        title: 'New Ride Request',
        description: 'Pickup at MG Road, 2.5 km away.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
        type: AlertType.request,
      ),
      AlertModel(
        id: '2',
        title: 'Payment Received',
        description: '₹ 450 received for Ride #TRX123',
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
        type: AlertType.payment,
      ),
      AlertModel(
        id: '3',
        title: 'Ride Cancelled',
        description: 'Customer cancelled Ride #TRX122',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        type: AlertType.update,
      ),
      AlertModel(
        id: '4',
        title: 'System Update',
        description: 'App maintenance scheduled for midnight.',
        timestamp: DateTime.now().subtract(const Duration(hours: 24)),
        type: AlertType.system,
        isRead: true,
      ),
    ];
  }

  void markAsRead(String id) {
    state = [
      for (final alert in state)
        if (alert.id == id) alert.copyWith(isRead: true) else alert
    ];
  }

  void clearAll() {
    state = [];
  }
}

final alertsProvider = NotifierProvider<AlertsNotifier, List<AlertModel>>(() {
  return AlertsNotifier();
});
