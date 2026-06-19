import '../../domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel({
    required super.id,
    required super.vehicleId,
    required super.model,
    required super.batteryPct,
    required super.status,
    required super.latitude,
    required super.longitude,
    required super.lastUpdated,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as String,
      vehicleId: json['vehicle_id'] as String,
      model: json['model'] as String,
      batteryPct: (json['battery_pct'] as num).toInt(),
      status: json['status'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      lastUpdated: DateTime.parse(json['last_updated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicle_id': vehicleId,
      'model': model,
      'battery_pct': batteryPct,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  factory VehicleModel.fromEntity(Vehicle vehicle) {
    return VehicleModel(
      id: vehicle.id,
      vehicleId: vehicle.vehicleId,
      model: vehicle.model,
      batteryPct: vehicle.batteryPct,
      status: vehicle.status,
      latitude: vehicle.latitude,
      longitude: vehicle.longitude,
      lastUpdated: vehicle.lastUpdated,
    );
  }
}
