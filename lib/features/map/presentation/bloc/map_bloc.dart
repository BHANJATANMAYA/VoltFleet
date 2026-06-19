import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/repositories/map_repository.dart';
import 'map_event.dart';
import 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final MapRepository repository;
  StreamSubscription<List<Vehicle>>? _streamSubscription;
  final math.Random _random = math.Random();

  MapBloc({required this.repository}) : super(const MapInitial()) {
    on<WatchMapVehicles>(_onWatchMapVehicles);
    on<UpdateVehiclesReceived>(_onUpdateVehiclesReceived);
    on<SelectVehicle>(_onSelectVehicle);
    on<DeselectVehicle>(_onDeselectVehicle);
    on<SimulateMovement>(_onSimulateMovement);
  }

  void _onWatchMapVehicles(
    WatchMapVehicles event,
    Emitter<MapState> emit,
  ) {
    emit(const MapLoading());
    _streamSubscription?.cancel();
    _streamSubscription = repository.watchVehicleLocations().listen((vehicles) {
      add(UpdateVehiclesReceived(vehicles: vehicles));
    });
  }

  void _onUpdateVehiclesReceived(
    UpdateVehiclesReceived event,
    Emitter<MapState> emit,
  ) {
    if (state is MapLoaded) {
      final s = state as MapLoaded;
      
      // Update selected vehicle coordinates if it exists in updated list
      Vehicle? selected = s.selectedVehicle;
      if (selected != null) {
        final idx = event.vehicles.indexWhere((v) => v.id == selected!.id);
        if (idx != -1) {
          selected = event.vehicles[idx];
        }
      }
      emit(MapLoaded(vehicles: event.vehicles, selectedVehicle: selected));
    } else {
      emit(MapLoaded(vehicles: event.vehicles));
    }
  }

  void _onSelectVehicle(
    SelectVehicle event,
    Emitter<MapState> emit,
  ) {
    if (state is MapLoaded) {
      final s = state as MapLoaded;
      final vehicleIndex = s.vehicles.indexWhere((v) => v.id == event.vehicleId);
      if (vehicleIndex != -1) {
        emit(s.copyWith(selectedVehicle: s.vehicles[vehicleIndex]));
      }
    }
  }

  void _onDeselectVehicle(
    DeselectVehicle event,
    Emitter<MapState> emit,
  ) {
    if (state is MapLoaded) {
      final s = state as MapLoaded;
      emit(s.copyWith(clearSelection: true));
    }
  }

  void _onSimulateMovement(
    SimulateMovement event,
    Emitter<MapState> emit,
  ) {
    if (state is MapLoaded) {
      final s = state as MapLoaded;
      
      // Randomly shift coordinates by ±0.0005 for active vehicles to simulate live driving
      final List<Vehicle> movedVehicles = s.vehicles.map((v) {
        if (v.status == 'in_use' || v.status == 'available') {
          // shift slightly
          final double deltaLat = (_random.nextDouble() * 0.001) - 0.0005;
          final double deltaLng = (_random.nextDouble() * 0.001) - 0.0005;
          return v.copyWith(
            latitude: v.latitude + deltaLat,
            longitude: v.longitude + deltaLng,
            lastUpdated: DateTime.now(),
          );
        }
        return v;
      }).toList();

      // Maintain selection
      Vehicle? selected = s.selectedVehicle;
      if (selected != null) {
        final idx = movedVehicles.indexWhere((v) => v.id == selected!.id);
        if (idx != -1) {
          selected = movedVehicles[idx];
        }
      }

      emit(MapLoaded(vehicles: movedVehicles, selectedVehicle: selected));
    }
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}
