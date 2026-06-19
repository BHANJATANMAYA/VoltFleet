import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/map_marker_painter.dart';
import '../../../../core/widgets/shimmer_card.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';
import '../widgets/vehicle_bottom_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final MapBloc _mapBloc;
  GoogleMapController? _mapController;
  final Map<MarkerId, Marker> _markers = {};
  Timer? _simulationTimer;
  bool _isMapStyleLoaded = false;

  // Google Maps Dark Mode Theme JSON
  static const String _darkMapStyle = '''
[
  { "elementType": "geometry", "stylers": [{ "color": "#1d2c4d" }] },
  { "elementType": "labels.text.fill", "stylers": [{ "color": "#8ec3b9" }] },
  { "elementType": "labels.text.stroke", "stylers": [{ "color": "#1a3646" }] },
  { "featureType": "administrative.country", "elementType": "geometry.stroke", "stylers": [{ "color": "#4b6878" }] },
  { "featureType": "administrative.land_parcel", "elementType": "labels.text.fill", "stylers": [{ "color": "#64779e" }] },
  { "featureType": "administrative.province", "elementType": "geometry.stroke", "stylers": [{ "color": "#4b6878" }] },
  { "featureType": "landscape.man_made", "elementType": "geometry.stroke", "stylers": [{ "color": "#334e87" }] },
  { "featureType": "landscape.natural", "elementType": "geometry", "stylers": [{ "color": "#023e58" }] },
  { "featureType": "poi", "elementType": "geometry", "stylers": [{ "color": "#283d6a" }] },
  { "featureType": "poi", "elementType": "labels.text.fill", "stylers": [{ "color": "#6f9ba5" }] },
  { "featureType": "poi", "elementType": "labels.text.stroke", "stylers": [{ "color": "#1d2c4d" }] },
  { "featureType": "poi.park", "elementType": "geometry.fill", "stylers": [{ "color": "#023e58" }] },
  { "featureType": "poi.park", "elementType": "labels.text.fill", "stylers": [{ "color": "#3C7680" }] },
  { "featureType": "road", "elementType": "geometry", "stylers": [{ "color": "#304a7d" }] },
  { "featureType": "road", "elementType": "labels.text.fill", "stylers": [{ "color": "#98a5be" }] },
  { "featureType": "road", "elementType": "labels.text.stroke", "stylers": [{ "color": "#1d2c4d" }] },
  { "featureType": "road.highway", "elementType": "geometry", "stylers": [{ "color": "#2c6675" }] },
  { "featureType": "road.highway", "elementType": "geometry.stroke", "stylers": [{ "color": "#255763" }] },
  { "featureType": "road.highway", "elementType": "labels.text.fill", "stylers": [{ "color": "#b0d5ce" }] },
  { "featureType": "road.highway", "elementType": "labels.text.stroke", "stylers": [{ "color": "#023968" }] },
  { "featureType": "transit", "elementType": "labels.text.fill", "stylers": [{ "color": "#98a5be" }] },
  { "featureType": "transit", "elementType": "labels.text.stroke", "stylers": [{ "color": "#1d2c4d" }] },
  { "featureType": "transit.line", "elementType": "geometry.fill", "stylers": [{ "color": "#283d6a" }] },
  { "featureType": "transit.station", "elementType": "geometry", "stylers": [{ "color": "#3a4762" }] },
  { "featureType": "water", "elementType": "geometry", "stylers": [{ "color": "#0e1626" }] },
  { "featureType": "water", "elementType": "labels.text.fill", "stylers": [{ "color": "#4e6d70" }] }
]
  ''';

  @override
  void initState() {
    super.initState();
    _mapBloc = getIt<MapBloc>()..add(const WatchMapVehicles());

    // Setup 5-second movements simulation timer
    _simulationTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _mapBloc.add(const SimulateMovement());
    });
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _updateMarkers(List<Vehicle> vehicles, Vehicle? selectedVehicle) async {
    final List<Future<MapEntry<MarkerId, Marker>>> markerFutures =
        vehicles.map((vehicle) async {
      final markerId = MarkerId(vehicle.id);

      // Paint custom label bitmap for the markers asynchronously
      final bitmap = await MapMarkerPainter.createMarkerBitmap(
        vehicle.vehicleId,
        vehicle.status,
        vehicle.batteryPct,
        isSelected: vehicle.id == selectedVehicle?.id,
      );

      final marker = Marker(
        markerId: markerId,
        position: LatLng(vehicle.latitude, vehicle.longitude),
        icon: bitmap,
        anchor: const Offset(0.5, 0.9),
        onTap: () {
          _mapBloc.add(SelectVehicle(vehicleId: vehicle.id));
          _showBottomSheet(context, vehicle);
        },
      );

      return MapEntry(markerId, marker);
    }).toList();

    final List<MapEntry<MarkerId, Marker>> markerEntries =
        await Future.wait(markerFutures);
    final Map<MarkerId, Marker> updatedMarkers = Map.fromEntries(markerEntries);

    if (mounted) {
      setState(() {
        _markers.clear();
        _markers.addAll(updatedMarkers);
      });
    }
  }

  void _showBottomSheet(BuildContext context, Vehicle vehicle) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return VehicleBottomSheet(
          vehicle: vehicle,
          onClose: () {
            _mapBloc.add(const DeselectVehicle());
            Navigator.pop(ctx);
          },
        );
      },
    ).whenComplete(() {
      _mapBloc.add(const DeselectVehicle());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MapBloc>(
      create: (_) => _mapBloc,
      child: BlocListener<MapBloc, MapState>(
        listener: (context, state) {
          if (state is MapLoaded) {
            _updateMarkers(state.vehicles, state.selectedVehicle);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBg,
          body: Stack(
            children: [
              // 1. Google Maps canvas
              GoogleMap(
                initialCameraPosition: const CameraPosition(
                  target: LatLng(22.28875, 73.36384), // Parul University center coordinates
                  zoom: 14.5,
                ),
                style: _darkMapStyle,
                mapType: MapType.normal,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                markers: _markers.values.toSet(),
                onMapCreated: (GoogleMapController controller) {
                  _mapController = controller;

                  setState(() {
                    _isMapStyleLoaded = true;
                  });

                  if (_mapBloc.state is MapLoaded) {
                    final loadedState = _mapBloc.state as MapLoaded;
                    _updateMarkers(loadedState.vehicles, loadedState.selectedVehicle);
                  }
                },
                onTap: (_) {
                  _mapBloc.add(const DeselectVehicle());
                },
              ),
              // 2. Floating Top Banner
              Positioned(
                top: 56.0,
                left: 16.0,
                right: 16.0,
                child: SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 14.0),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: AppColors.border, width: 1.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 10.0,
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6.0),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.gps_fixed,
                              color: AppColors.accent, size: 18.0),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Live Fleet Map',
                                style: AppTextStyles.headingMedium
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                'Real-time telemetry & positioning active',
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        BlocBuilder<MapBloc, MapState>(
                          builder: (context, state) {
                            int count = 0;
                            if (state is MapLoaded) {
                              count = state.vehicles.length;
                            }
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: AppColors.border,
                                borderRadius: BorderRadius.circular(6.0),
                              ),
                              child: Text(
                                '$count Units',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Loading Shimmer Overlay
              BlocBuilder<MapBloc, MapState>(
                builder: (context, state) {
                  if (state is MapLoading || !_isMapStyleLoaded) {
                    return const ShimmerMapScreen();
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
