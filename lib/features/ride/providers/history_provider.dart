import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import '../models/ride_model.dart';
import '../../auth/providers/auth_provider.dart';

class TripHistoryNotifier extends Notifier<List<RideModel>> {
  @override
  List<RideModel> build() {
    final authState = ref.watch(authProvider);
    final phone = authState.currentUserPhone;
    if (phone != null) {
      _loadHistoryForUser(phone);
    } else {
      return [];
    }
    return [];
  }

  Future<void> _loadHistoryForUser(String phone) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString('trip_history_$phone');
      if (jsonString != null) {
        final List<dynamic> decoded = jsonDecode(jsonString);
        final loadedHistory = decoded.map((e) => RideModel.fromJson(e)).toList();
        state = loadedHistory;
      } else {
        // Prepopulate realistic sample history for this user
        final samples = [
          RideModel(
            id: 'RIDE-8421',
            passengerName: 'Aarav Sharma',
            rating: 4.8,
            pickupLocation: 'Anna Nagar, Madurai',
            destinationLocation: 'K.K. Nagar, Madurai',
            pickupCoords: const LatLng(9.9252, 78.1198),
            destinationCoords: const LatLng(9.9320, 78.1350),
            distance: '6.2 km',
            fare: '180',
            status: RideStatus.completed,
            date: 'Yesterday',
            time: '18:45',
            duration: '18 mins',
            paymentMethod: 'UPI',
            paymentStatus: 'Paid',
            requestTime: '18:40',
            acceptTime: '18:41',
            arrivalTime: '18:43',
            startTime: '18:45',
            endTime: '19:03',
            customerReview: 'Very professional driver, smooth ride!',
          ),
          RideModel(
            id: 'RIDE-4902',
            passengerName: 'Priya Patel',
            rating: 4.6,
            pickupLocation: 'Mattuthavani Bus Stand, Madurai',
            destinationLocation: 'Goripalayam, Madurai',
            pickupCoords: const LatLng(9.9400, 78.1500),
            destinationCoords: const LatLng(9.9290, 78.1250),
            distance: '4.5 km',
            fare: '140',
            status: RideStatus.cancelled,
            date: 'Yesterday',
            time: '14:20',
            duration: '12 mins',
            paymentMethod: 'Wallet',
            paymentStatus: 'Refunded',
            requestTime: '14:15',
            acceptTime: '14:16',
            arrivalTime: '14:20',
            startTime: null,
            endTime: null,
            customerReview: null,
          ),
          RideModel(
            id: 'RIDE-3104',
            passengerName: 'Rohan Verma',
            rating: 4.2,
            pickupLocation: 'Periyar Bus Stand, Madurai',
            destinationLocation: 'Railway Station, Madurai',
            pickupCoords: const LatLng(9.9160, 78.1120),
            destinationCoords: const LatLng(9.9170, 78.1150),
            distance: '1.2 km',
            fare: '60',
            status: RideStatus.declined,
            date: 'Yesterday',
            time: '11:05',
            duration: '5 mins',
            paymentMethod: 'Cash',
            paymentStatus: 'Pending',
            requestTime: '11:04',
            acceptTime: null,
            arrivalTime: null,
            startTime: null,
            endTime: null,
            customerReview: null,
          ),
        ];
        state = samples;
        await _saveHistoryForUser(phone, samples);
      }
    } catch (e) {
      state = [];
    }
  }

  Future<void> _saveHistoryForUser(String phone, List<RideModel> history) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = history.map((e) => e.toJson()).toList();
    await prefs.setString('trip_history_$phone', jsonEncode(jsonList));
  }

  void addTrip(RideModel ride, RideStatus finalStatus) {
    final phone = ref.read(authProvider).currentUserPhone;
    var newList = [ride.copyWith(status: finalStatus), ...state];
    
    // Keep a maximum of 20 trip records
    if (newList.length > 20) {
      newList = newList.sublist(0, 20);
    }
    
    state = newList;
    if (phone != null) {
      _saveHistoryForUser(phone, newList);
    }
  }
}

final historyProvider = NotifierProvider<TripHistoryNotifier, List<RideModel>>(() {
  return TripHistoryNotifier();
});
