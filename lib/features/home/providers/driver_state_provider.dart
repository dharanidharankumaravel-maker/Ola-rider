import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../ride/providers/ride_state_provider.dart';

class DriverOnlineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggleStatus(bool isOnline) {
    state = isOnline;
    if (isOnline) {
      // Simulate an incoming ride after 3 seconds of going online
      Future.delayed(const Duration(seconds: 3), () {
        if (state) {
          ref.read(rideProvider.notifier).triggerRandomRide();
        }
      });
    } else {
      ref.read(rideProvider.notifier).clearRide();
    }
  }
}

final driverOnlineProvider = NotifierProvider<DriverOnlineNotifier, bool>(() {
  return DriverOnlineNotifier();
});
