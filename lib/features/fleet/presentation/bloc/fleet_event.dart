import 'package:equatable/equatable.dart';

abstract class FleetEvent extends Equatable {
  const FleetEvent();

  @override
  List<Object?> get props => [];
}

class LoadFleet extends FleetEvent {
  const LoadFleet();
}

class RefreshFleet extends FleetEvent {
  const RefreshFleet();
}

class WatchFleet extends FleetEvent {
  const WatchFleet();
}

class FilterFleet extends FleetEvent {
  final String statusFilter; // 'all', 'available', 'in_use', 'charging', 'offline'

  const FilterFleet({required this.statusFilter});

  @override
  List<Object?> get props => [statusFilter];
}

class SearchFleet extends FleetEvent {
  final String query;

  const SearchFleet({required this.query});

  @override
  List<Object?> get props => [query];
}

class UpdateVehicleStatus extends FleetEvent {
  final String vehicleUuid;
  final String status;

  const UpdateVehicleStatus({
    required this.vehicleUuid,
    required this.status,
  });

  @override
  List<Object?> get props => [vehicleUuid, status];
}
