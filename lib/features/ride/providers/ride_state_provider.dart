import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../models/ride_model.dart';
import 'dart:math';
import 'history_provider.dart';
import '../../wallet/providers/wallet_provider.dart';

class RideStateNotifier extends Notifier<RideModel?> {
  @override
  RideModel? build() => null;

  void triggerRandomRide() {
    final id = 'RIDE-${Random().nextInt(9000) + 1000}';
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    
    final randomRide = RideModel(
      id: id,
      passengerName: 'Passenger ${Random().nextInt(100) + 1}',
      rating: double.parse((4.2 + (Random().nextDouble() * 0.8)).toStringAsFixed(1)),
      pickupLocation: 'Simulated Pickup Address, Madurai',
      destinationLocation: 'Simulated Dropoff Address, Madurai',
      pickupCoords: LatLng(9.92 + Random().nextDouble() * 0.02, 78.11 + Random().nextDouble() * 0.02),
      destinationCoords: LatLng(9.92 + Random().nextDouble() * 0.02, 78.11 + Random().nextDouble() * 0.02),
      distance: '${(Random().nextDouble() * 8 + 2).toStringAsFixed(1)} km',
      fare: '${Random().nextInt(150) + 80}',
      date: 'Today',
      time: timeStr,
      requestTime: timeStr,
      paymentMethod: Random().nextBool() ? 'UPI' : 'Cash',
      paymentStatus: 'Pending',
    );
    state = randomRide.copyWith(status: RideStatus.requesting);
  }

  void acceptRide() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      state = state!.copyWith(
        status: RideStatus.accepted,
        acceptTime: timeStr,
      );
    }
  }

  void arriveAtPickup() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      state = state!.copyWith(
        status: RideStatus.arrived,
        arrivalTime: timeStr,
      );
    }
  }

  void startTrip() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      state = state!.copyWith(
        status: RideStatus.inTrip,
        startTime: timeStr,
      );
    }
  }

  void arriveAtDestination() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      state = state!.copyWith(
        status: RideStatus.reachedDestination,
        endTime: timeStr,
      );
    }
  }

  void completeTrip() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      
      final distStr = state!.distance.replaceAll(RegExp(r'[^0-9.]'), '');
      final dist = double.tryParse(distStr) ?? 5.0;
      final durationMinutes = (dist * 2.5).round();

      final completedRide = state!.copyWith(
        status: RideStatus.completed,
        customerReview: 'Great driver, highly recommended!',
        date: 'Today',
        time: timeStr,
        endTime: timeStr,
        duration: '$durationMinutes mins',
        paymentStatus: 'Paid',
      );
      
      ref.read(historyProvider.notifier).addTrip(completedRide, RideStatus.completed);
      
      final fareString = state!.fare.replaceAll(RegExp(r'[^0-9.]'), '');
      final fareAmount = double.tryParse(fareString) ?? 0.0;
      ref.read(walletProvider.notifier).addEarnings(fareAmount, state!.id, state!.pickupLocation, state!.destinationLocation);
      
      state = completedRide;
    }
  }

  void rejectRide() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      
      final rejectedRide = state!.copyWith(
        status: RideStatus.declined,
        date: 'Today',
        time: timeStr,
        endTime: timeStr,
        paymentStatus: 'Failed',
      );
      ref.read(historyProvider.notifier).addTrip(rejectedRide, RideStatus.declined);
    }
    state = null; // Back to idle
  }

  void cancelRide() {
    if (state != null) {
      final now = DateTime.now();
      final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      
      final cancelledRide = state!.copyWith(
        status: RideStatus.cancelled,
        date: 'Today',
        time: timeStr,
        endTime: timeStr,
        paymentStatus: 'Refunded',
      );
      ref.read(historyProvider.notifier).addTrip(cancelledRide, RideStatus.cancelled);
    }
    state = null; // Back to idle
  }
  
  void clearRide() {
    state = null;
  }
}

final rideProvider = NotifierProvider<RideStateNotifier, RideModel?>(() {
  return RideStateNotifier();
});
