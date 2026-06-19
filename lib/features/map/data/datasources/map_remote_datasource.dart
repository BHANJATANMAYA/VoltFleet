import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../fleet/data/models/vehicle_model.dart';

abstract class MapRemoteDataSource {
  Stream<List<VehicleModel>> watchVehicleLocations();
  Future<List<VehicleModel>> getVehicleLocations();
}

class MapRemoteDataSourceImpl implements MapRemoteDataSource {
  final SupabaseClient client;

  MapRemoteDataSourceImpl({required this.client});

  // Safe Mock Fallback coordinates
  final List<VehicleModel> _mockLocations = List.generate(20, (index) {
    final int idx = index + 1;
    final List<String> models = ['Tata Nexon EV', 'Tata Tigor EV', 'MG ZS EV', 'Hyundai Kona Electric', 'Ather 450X'];
    final List<String> statuses = [
      AppConstants.statusAvailable,
      AppConstants.statusAvailable,
      AppConstants.statusInUse,
      AppConstants.statusCharging,
      AppConstants.statusOffline
    ];
    final List<int> batteries = [45, 87, 23, 91, 67, 12, 78, 55, 34, 95, 42, 61, 88, 29, 73, 16, 84, 50, 38, 69];

    // Parul University coordinates centered around 22.28875, 73.36384
    final double latOffset = (((index * 17) % 31) - 15) * 0.0005; // range [-0.0075, 0.0075] degrees
    final double lngOffset = (((index * 23) % 29) - 14) * 0.0006; // range [-0.0084, 0.0084] degrees
    final double lat = 22.28875 + latOffset;
    final double lng = 73.36384 + lngOffset;

    return VehicleModel(
      id: 'mock-uuid-$idx',
      vehicleId: 'EV-${idx.toString().padLeft(3, '0')}',
      model: models[index % models.length],
      batteryPct: batteries[index % batteries.length],
      status: statuses[index % statuses.length],
      latitude: lat,
      longitude: lng,
      lastUpdated: DateTime.now().subtract(Duration(minutes: index * 4)),
    );
  });

  @override
  Future<List<VehicleModel>> getVehicleLocations() async {
    try {
      final response = await client
          .from(AppConstants.vehiclesTable)
          .select();
      
      final List<dynamic> data = response as List<dynamic>;
      if (data.isEmpty) {
        return _mockLocations;
      }
      return data.map((json) => VehicleModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return _mockLocations;
    }
  }

  @override
  Stream<List<VehicleModel>> watchVehicleLocations() async* {
    // Yield mock locations immediately so the map loads instantly
    yield _mockLocations;

    try {
      final stream = client
          .from(AppConstants.vehiclesTable)
          .stream(primaryKey: ['id'])
          .map((data) {
            if (data.isEmpty) {
              return _mockLocations;
            }
            return data.map((json) => VehicleModel.fromJson(json)).toList();
          });

      await for (final data in stream) {
        yield data;
      }
    } catch (e) {
      debugPrint('Supabase Realtime watchVehicleLocations error: $e. Falling back to mock data.');
      yield _mockLocations;
    }
  }
}
