import 'package:equatable/equatable.dart';
import '../../domain/entities/vehicle.dart';

abstract class FleetState extends Equatable {
  const FleetState();

  @override
  List<Object?> get props => [];
}

class FleetInitial extends FleetState {
  const FleetInitial();
}

class FleetLoading extends FleetState {
  const FleetLoading();
}

class FleetLoaded extends FleetState {
  final List<Vehicle> allVehicles;
  final List<Vehicle> filteredVehicles;
  final String activeFilter; // 'all', 'available', etc.
  final String searchQuery;

  const FleetLoaded({
    required this.allVehicles,
    required this.filteredVehicles,
    required this.activeFilter,
    required this.searchQuery,
  });

  FleetLoaded copyWith({
    List<Vehicle>? allVehicles,
    List<Vehicle>? filteredVehicles,
    String? activeFilter,
    String? searchQuery,
  }) {
    return FleetLoaded(
      allVehicles: allVehicles ?? this.allVehicles,
      filteredVehicles: filteredVehicles ?? this.filteredVehicles,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        allVehicles,
        filteredVehicles,
        activeFilter,
        searchQuery,
      ];
}

class FleetError extends FleetState {
  final String message;

  const FleetError({required this.message});

  @override
  List<Object?> get props => [message];
}
