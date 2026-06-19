import 'package:equatable/equatable.dart';
import '../../../fleet/domain/entities/vehicle.dart';

abstract class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object?> get props => [];
}

class WatchMapVehicles extends MapEvent {
  const WatchMapVehicles();
}

class SelectVehicle extends MapEvent {
  final String vehicleId;

  const SelectVehicle({required this.vehicleId});

  @override
  List<Object?> get props => [vehicleId];
}

class DeselectVehicle extends MapEvent {
  const DeselectVehicle();
}

class SimulateMovement extends MapEvent {
  const SimulateMovement();
}

class UpdateVehiclesReceived extends MapEvent {
  final List<Vehicle> vehicles;

  const UpdateVehiclesReceived({required this.vehicles});

  @override
  List<Object?> get props => [vehicles];
}
