import 'package:equatable/equatable.dart';
import '../../../fleet/domain/entities/vehicle.dart';

abstract class MapState extends Equatable {
  const MapState();

  @override
  List<Object?> get props => [];
}

class MapInitial extends MapState {
  const MapInitial();
}

class MapLoading extends MapState {
  const MapLoading();
}

class MapLoaded extends MapState {
  final List<Vehicle> vehicles;
  final Vehicle? selectedVehicle;

  const MapLoaded({
    required this.vehicles,
    this.selectedVehicle,
  });

  MapLoaded copyWith({
    List<Vehicle>? vehicles,
    Vehicle? selectedVehicle,
    bool clearSelection = false,
  }) {
    return MapLoaded(
      vehicles: vehicles ?? this.vehicles,
      selectedVehicle: clearSelection ? null : (selectedVehicle ?? this.selectedVehicle),
    );
  }

  @override
  List<Object?> get props => [vehicles, selectedVehicle];
}

class MapError extends MapState {
  final String message;

  const MapError({required this.message});

  @override
  List<Object?> get props => [message];
}
