import 'package:equatable/equatable.dart';

class Vehicle extends Equatable {
  final String id;
  final String vehicleId;
  final String model;
  final int batteryPct;
  final String status;
  final double latitude;
  final double longitude;
  final DateTime lastUpdated;

  const Vehicle({
    required this.id,
    required this.vehicleId,
    required this.model,
    required this.batteryPct,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.lastUpdated,
  });

  Vehicle copyWith({
    String? id,
    String? vehicleId,
    String? model,
    int? batteryPct,
    String? status,
    double? latitude,
    double? longitude,
    DateTime? lastUpdated,
  }) {
    return Vehicle(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      model: model ?? this.model,
      batteryPct: batteryPct ?? this.batteryPct,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        model,
        batteryPct,
        status,
        latitude,
        longitude,
        lastUpdated,
      ];
}
