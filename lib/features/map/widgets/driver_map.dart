import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../ride/providers/ride_simulation_provider.dart';
import '../../ride/providers/ride_state_provider.dart';
import '../../ride/models/ride_model.dart';
import '../providers/location_provider.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';

class DriverMap extends ConsumerStatefulWidget {
  const DriverMap({super.key});

  @override
  ConsumerState<DriverMap> createState() => _DriverMapState();
}

class _DriverMapState extends ConsumerState<DriverMap> {
  final MapController _mapController = MapController();
  double _currentZoom = 14.0;
  bool _isMapReady = false;

  void _zoomIn() {
    if (!_isMapReady) return;
    setState(() {
      _currentZoom = (_currentZoom + 1).clamp(3.0, 18.0);
      _mapController.move(_mapController.camera.center, _currentZoom);
    });
  }

  void _zoomOut() {
    if (!_isMapReady) return;
    setState(() {
      _currentZoom = (_currentZoom - 1).clamp(3.0, 18.0);
      _mapController.move(_mapController.camera.center, _currentZoom);
    });
  }

  @override
  Widget build(BuildContext context) {
    final simState = ref.watch(rideSimulationProvider);
    final isSimulating = simState.routePoints.isNotEmpty;

    final realLocationAsync = ref.watch(locationProvider);
    final ride = ref.watch(rideProvider);
    final isNavigatingToPickup = ride?.status == RideStatus.accepted;

    final LatLng centerPos = isSimulating
        ? simState.currentPosition
        : realLocationAsync.value ?? const LatLng(9.9252, 78.1198);

    ref.listen(rideSimulationProvider, (previous, next) {
      if (_isMapReady && next.routePoints.isNotEmpty) {
        _mapController.move(next.currentPosition, _currentZoom);
      }
    });

    ref.listen(locationProvider, (previous, next) {
      final simState = ref.read(rideSimulationProvider);
      if (_isMapReady && simState.routePoints.isEmpty && next.value != null) {
        _mapController.move(next.value!, _currentZoom);
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final btnBg = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final btnFg = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: centerPos,
            initialZoom: _currentZoom,
            onMapReady: () {
              if (mounted) {
                setState(() {
                  _isMapReady = true;
                });
              }
            },
          ),
          children: [
            if (isDark)
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.trego.trego_driver',
                evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                errorTileCallback: (tile, error, stackTrace) {
                  debugPrint('Tile error (dark mode): $error');
                },
                tileProvider: CancellableNetworkTileProvider(),
                keepBuffer: 8,
                maxNativeZoom: 19,
                maxZoom: 20,
              )
            else
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.trego.trego_driver',
                evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                errorTileCallback: (tile, error, stackTrace) {
                  debugPrint('Tile error (light mode): $error');
                },
                tileProvider: CancellableNetworkTileProvider(),
                keepBuffer: 8,
                maxNativeZoom: 19,
                maxZoom: 20,
              ),
            if (isSimulating)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: simState.routePoints.isNotEmpty && simState.currentStep < simState.routePoints.length
                        ? simState.routePoints.sublist(simState.currentStep)
                        : simState.routePoints,
                    color: AppColors.primary.withValues(alpha: 0.3),
                    strokeWidth: 8.0,
                  ),
                  Polyline(
                    points: simState.routePoints.isNotEmpty && simState.currentStep < simState.routePoints.length
                        ? simState.routePoints.sublist(simState.currentStep)
                        : simState.routePoints,
                    color: AppColors.primary,
                    strokeWidth: 4.0,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: centerPos,
                  width: 50,
                  height: 50,
                  child: Transform.rotate(
                    angle:
                        (isSimulating ? simState.rotation : 0) * math.pi / 180,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Image.asset(
                        'assets/car_top_view.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                if (isSimulating)
                  Marker(
                    point: simState.routePoints.last,
                    width: 40,
                    height: 40,
                    child: isNavigatingToPickup
                        ? const Icon(
                                Icons.person_pin_circle,
                                color: AppColors.warning,
                                size: 45,
                              )
                              .animate(
                                onPlay: (controller) =>
                                    controller.repeat(reverse: true),
                              )
                              .scale(
                                begin: const Offset(1, 1),
                                end: const Offset(1.2, 1.2),
                                duration: 800.ms,
                                curve: Curves.easeInOut,
                              )
                        : const Icon(
                            Icons.location_on,
                            color: AppColors.error,
                            size: 45,
                          ),
                  ),
              ],
            ),
          ],
        ),

        // Zoom Controls
        Positioned(
          right: 16,
          bottom: 250, // Above bottom sheets
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                heroTag: 'zoomInBtn',
                mini: true,
                backgroundColor: btnBg,
                onPressed: _zoomIn,
                child: Icon(Icons.add, color: btnFg),
              ),
              const SizedBox(height: 8),
              FloatingActionButton(
                heroTag: 'zoomOutBtn',
                mini: true,
                backgroundColor: btnBg,
                onPressed: _zoomOut,
                child: Icon(Icons.remove, color: btnFg),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
