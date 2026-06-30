import 'package:latlong2/latlong.dart';

enum RideStatus { idle, requesting, accepted, arrived, inTrip, reachedDestination, completed, declined, cancelled }

class RideModel {
  final String id;
  final String passengerName;
  final double rating;
  final String pickupLocation;
  final String destinationLocation;
  final LatLng pickupCoords;
  final LatLng destinationCoords;
  final String distance;
  final String fare;
  final RideStatus status;
  final String? date;
  final String? time;
  final String? tipAmount;
  final String? customerReview;

  // Premium details fields
  final String? duration;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? requestTime;
  final String? acceptTime;
  final String? arrivalTime;
  final String? startTime;
  final String? endTime;

  RideModel({
    required this.id,
    required this.passengerName,
    required this.rating,
    required this.pickupLocation,
    required this.destinationLocation,
    required this.pickupCoords,
    required this.destinationCoords,
    required this.distance,
    required this.fare,
    this.status = RideStatus.idle,
    this.date,
    this.time,
    this.tipAmount,
    this.customerReview,
    this.duration,
    this.paymentMethod,
    this.paymentStatus,
    this.requestTime,
    this.acceptTime,
    this.arrivalTime,
    this.startTime,
    this.endTime,
  });

  RideModel copyWith({
    String? id,
    String? passengerName,
    double? rating,
    String? pickupLocation,
    String? destinationLocation,
    LatLng? pickupCoords,
    LatLng? destinationCoords,
    String? distance,
    String? fare,
    RideStatus? status,
    String? date,
    String? time,
    String? tipAmount,
    String? customerReview,
    String? duration,
    String? paymentMethod,
    String? paymentStatus,
    String? requestTime,
    String? acceptTime,
    String? arrivalTime,
    String? startTime,
    String? endTime,
  }) {
    return RideModel(
      id: id ?? this.id,
      passengerName: passengerName ?? this.passengerName,
      rating: rating ?? this.rating,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      pickupCoords: pickupCoords ?? this.pickupCoords,
      destinationCoords: destinationCoords ?? this.destinationCoords,
      distance: distance ?? this.distance,
      fare: fare ?? this.fare,
      status: status ?? this.status,
      date: date ?? this.date,
      time: time ?? this.time,
      tipAmount: tipAmount ?? this.tipAmount,
      customerReview: customerReview ?? this.customerReview,
      duration: duration ?? this.duration,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      requestTime: requestTime ?? this.requestTime,
      acceptTime: acceptTime ?? this.acceptTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'passengerName': passengerName,
      'rating': rating,
      'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation,
      'pickupLat': pickupCoords.latitude,
      'pickupLng': pickupCoords.longitude,
      'destinationLat': destinationCoords.latitude,
      'destinationLng': destinationCoords.longitude,
      'distance': distance,
      'fare': fare,
      'status': status.name,
      'date': date,
      'time': time,
      'tipAmount': tipAmount,
      'customerReview': customerReview,
      'duration': duration,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'requestTime': requestTime,
      'acceptTime': acceptTime,
      'arrivalTime': arrivalTime,
      'startTime': startTime,
      'endTime': endTime,
    };
  }

  factory RideModel.fromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['id'],
      passengerName: json['passengerName'],
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      pickupLocation: json['pickupLocation'],
      destinationLocation: json['destinationLocation'],
      pickupCoords: LatLng(
        (json['pickupLat'] as num?)?.toDouble() ?? 0.0,
        (json['pickupLng'] as num?)?.toDouble() ?? 0.0,
      ),
      destinationCoords: LatLng(
        (json['destinationLat'] as num?)?.toDouble() ?? 0.0,
        (json['destinationLng'] as num?)?.toDouble() ?? 0.0,
      ),
      distance: json['distance'],
      fare: json['fare'],
      status: RideStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RideStatus.idle,
      ),
      date: json['date'],
      time: json['time'],
      tipAmount: json['tipAmount'],
      customerReview: json['customerReview'],
      duration: json['duration'],
      paymentMethod: json['paymentMethod'],
      paymentStatus: json['paymentStatus'],
      requestTime: json['requestTime'],
      acceptTime: json['acceptTime'],
      arrivalTime: json['arrivalTime'],
      startTime: json['startTime'],
      endTime: json['endTime'],
    );
  }
}
