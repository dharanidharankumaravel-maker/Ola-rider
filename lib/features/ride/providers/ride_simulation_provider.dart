import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'ride_state_provider.dart';
import '../models/ride_model.dart';

class RideSimulationState {
  final LatLng currentPosition;
  final double rotation;
  final List<LatLng> routePoints;
  final int currentStep;
  final double currentDistance;
  final double remainingDistance;
  final int currentFare;
  final int etaMinutes;

  RideSimulationState({
    required this.currentPosition,
    required this.rotation,
    required this.routePoints,
    required this.currentStep,
    required this.currentDistance,
    required this.remainingDistance,
    required this.currentFare,
    required this.etaMinutes,
  });

  RideSimulationState copyWith({
    LatLng? currentPosition,
    double? rotation,
    List<LatLng>? routePoints,
    int? currentStep,
    double? currentDistance,
    double? remainingDistance,
    int? currentFare,
    int? etaMinutes,
  }) {
    return RideSimulationState(
      currentPosition: currentPosition ?? this.currentPosition,
      rotation: rotation ?? this.rotation,
      routePoints: routePoints ?? this.routePoints,
      currentStep: currentStep ?? this.currentStep,
      currentDistance: currentDistance ?? this.currentDistance,
      remainingDistance: remainingDistance ?? this.remainingDistance,
      currentFare: currentFare ?? this.currentFare,
      etaMinutes: etaMinutes ?? this.etaMinutes,
    );
  }
}

class RideSimulationNotifier extends Notifier<RideSimulationState> {
  Timer? _timer;
  int _currentStep = 0;
  final Distance _distanceCalc = const Distance();
  bool _drivingToPickup = false;
  RideModel? _currentRide;
  
  @override
  RideSimulationState build() {
    return RideSimulationState(
      currentPosition: const LatLng(9.9252, 78.1198),
      rotation: 0,
      routePoints: [],
      currentStep: 0,
      currentDistance: 0,
      remainingDistance: 0,
      currentFare: 0,
      etaMinutes: 0,
    );
  }

  Future<void> startDrivingToPickup(RideModel ride) async {
    _currentRide = ride;
    _timer?.cancel();
    _drivingToPickup = true;
    _currentStep = 0;
    
    state = state.copyWith(routePoints: _generateStraightLine(state.currentPosition, ride.pickupCoords));

    final points = await _fetchRoute(state.currentPosition, ride.pickupCoords);
    final totalDist = _distanceCalc(state.currentPosition, ride.pickupCoords) / 1000;
    
    state = state.copyWith(
      routePoints: points,
      currentStep: 0,
      remainingDistance: totalDist,
      etaMinutes: (totalDist * 3).ceil(),
      currentFare: 0,
      currentDistance: 0,
    );

    _timer = Timer.periodic(const Duration(milliseconds: 50), _onTick);
  }

  Future<void> previewRouteToDestination(RideModel ride) async {
    _currentRide = ride;
    _timer?.cancel();
    _drivingToPickup = false;
    _currentStep = 0;
    
    state = state.copyWith(routePoints: _generateStraightLine(ride.pickupCoords, ride.destinationCoords));

    final points = await _fetchRoute(ride.pickupCoords, ride.destinationCoords);
    final totalDist = _distanceCalc(ride.pickupCoords, ride.destinationCoords) / 1000;

    state = state.copyWith(
      routePoints: points,
      currentStep: 0,
      currentDistance: 0,
      remainingDistance: totalDist,
      currentFare: 50, // Base fare
      etaMinutes: (totalDist * 3).ceil(),
      currentPosition: ride.pickupCoords,
    );
  }

  void startTripToDestination(RideModel ride) {
    _currentRide = ride;
    _timer?.cancel();
    _drivingToPickup = false;
    
    if (state.routePoints.isEmpty || state.routePoints.last != ride.destinationCoords) {
      previewRouteToDestination(ride);
    }

    _timer = Timer.periodic(const Duration(milliseconds: 50), _onTick);
  }

  void stopSimulation() {
    _timer?.cancel();
    state = state.copyWith(routePoints: []);
  }

  void _onTick(Timer timer) {
    if (state.routePoints.isEmpty || _currentStep >= state.routePoints.length - 1) {
      timer.cancel();
      if (_drivingToPickup) {
        ref.read(rideProvider.notifier).arriveAtPickup();
        if (_currentRide != null) {
          previewRouteToDestination(_currentRide!);
        }
      } else {
        ref.read(rideProvider.notifier).arriveAtDestination();
        stopSimulation();
      }
      return;
    }

    _currentStep++;
    final nextPos = state.routePoints[_currentStep];
    final prevPos = state.routePoints[_currentStep - 1];
    
    final bearing = _calculateBearing(prevPos, nextPos);
    final remainingPts = state.routePoints.length - _currentStep;
    final totalPts = state.routePoints.length;
    final progress = _currentStep / totalPts;

    int newFare = state.currentFare;
    if (!_drivingToPickup) {
       final fareString = _currentRide?.fare.replaceAll(RegExp(r'[^0-9.]'), '') ?? '150';
       final targetFare = double.tryParse(fareString)?.toInt() ?? 150;
       newFare = (progress * targetFare).toInt(); 
    }

    state = state.copyWith(
      currentPosition: nextPos,
      rotation: bearing,
      currentStep: _currentStep,
      currentFare: newFare,
      etaMinutes: math.max(1, (remainingPts * 0.1 / 60).ceil()),
      currentDistance: progress * 5.0, 
      remainingDistance: (1 - progress) * 5.0,
    );
  }

  Future<List<LatLng>> _fetchRoute(LatLng start, LatLng end) async {
    try {
      final url = Uri.parse(
          'http://router.project-osrm.org/route/v1/driving/${start.longitude},${start.latitude};${end.longitude},${end.latitude}?geometries=geojson&overview=full');
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
      final request = await client.getUrl(url).timeout(const Duration(seconds: 5));
      final response = await request.close().timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 5));
        final json = jsonDecode(responseBody);
        final coordinates = json['routes'][0]['geometry']['coordinates'] as List;
        return coordinates.map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble())).toList();
      }
    } catch (e) {
      debugPrint('OSRM Error: $e');
    }
    return _generateStraightLine(start, end);
  }

  List<LatLng> _generateStraightLine(LatLng start, LatLng end) {
    const steps = 300;
    final List<LatLng> points = [];
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final lat = start.latitude + (end.latitude - start.latitude) * t;
      final lng = start.longitude + (end.longitude - start.longitude) * t;
      points.add(LatLng(lat, lng));
    }
    return points;
  }

  double _calculateBearing(LatLng start, LatLng end) {
    final lat1 = start.latitude * math.pi / 180;
    final lng1 = start.longitude * math.pi / 180;
    final lat2 = end.latitude * math.pi / 180;
    final lng2 = end.longitude * math.pi / 180;

    final dLon = lng2 - lng1;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    
    var brng = math.atan2(y, x);
    return (brng * 180 / math.pi + 360) % 360;
  }
}

final rideSimulationProvider = NotifierProvider<RideSimulationNotifier, RideSimulationState>(() {
  return RideSimulationNotifier();
});
