import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/fleet_repository.dart';
import 'fleet_event.dart';
import 'fleet_state.dart';

class FleetBloc extends Bloc<FleetEvent, FleetState> {
  final FleetRepository repository;
  StreamSubscription<List<Vehicle>>? _streamSubscription;

  FleetBloc({required this.repository}) : super(const FleetInitial()) {
    on<LoadFleet>(_onLoadFleet);
    on<RefreshFleet>(_onRefreshFleet);
    on<WatchFleet>(_onWatchFleet);
    on<FilterFleet>(_onFilterFleet);
    on<SearchFleet>(_onSearchFleet);
    on<UpdateVehicleStatus>(_onUpdateVehicleStatus);
  }

  Future<void> _onLoadFleet(LoadFleet event, Emitter<FleetState> emit) async {
    emit(const FleetLoading());
    final result = await repository.getVehicles();
    result.fold(
      (failure) => emit(FleetError(message: failure.message)),
      (vehicles) => emit(FleetLoaded(
        allVehicles: vehicles,
        filteredVehicles: vehicles,
        activeFilter: 'all',
        searchQuery: '',
      )),
    );
  }

  Future<void> _onRefreshFleet(RefreshFleet event, Emitter<FleetState> emit) async {
    final result = await repository.getVehicles();
    result.fold(
      (failure) => emit(FleetError(message: failure.message)),
      (vehicles) {
        if (state is FleetLoaded) {
          final s = state as FleetLoaded;
          emit(_filterAndSearch(
            vehicles: vehicles,
            filter: s.activeFilter,
            query: s.searchQuery,
          ));
        } else {
          emit(FleetLoaded(
            allVehicles: vehicles,
            filteredVehicles: vehicles,
            activeFilter: 'all',
            searchQuery: '',
          ));
        }
      },
    );
  }

  void _onWatchFleet(WatchFleet event, Emitter<FleetState> emit) {
    emit(const FleetLoading());
    _streamSubscription?.cancel();
    _streamSubscription = repository.watchVehicles().listen((vehicles) {
      add(_UpdateVehiclesReceived(vehicles: vehicles));
    });
    
    // Register private handler for streams
    on<_UpdateVehiclesReceived>((e, em) {
      if (state is FleetLoaded) {
        final s = state as FleetLoaded;
        em(_filterAndSearch(
          vehicles: e.vehicles,
          filter: s.activeFilter,
          query: s.searchQuery,
        ));
      } else {
        em(FleetLoaded(
          allVehicles: e.vehicles,
          filteredVehicles: e.vehicles,
          activeFilter: 'all',
          searchQuery: '',
        ));
      }
    });
  }

  void _onFilterFleet(FilterFleet event, Emitter<FleetState> emit) {
    if (state is FleetLoaded) {
      final s = state as FleetLoaded;
      emit(_filterAndSearch(
        vehicles: s.allVehicles,
        filter: event.statusFilter,
        query: s.searchQuery,
      ));
    }
  }

  void _onSearchFleet(SearchFleet event, Emitter<FleetState> emit) {
    if (state is FleetLoaded) {
      final s = state as FleetLoaded;
      emit(_filterAndSearch(
        vehicles: s.allVehicles,
        filter: s.activeFilter,
        query: event.query,
      ));
    }
  }

  Future<void> _onUpdateVehicleStatus(
    UpdateVehicleStatus event,
    Emitter<FleetState> emit,
  ) async {
    if (state is FleetLoaded) {
      final s = state as FleetLoaded;
      
      // OPTIMISTIC UPDATE: Update status locally for snappy UI feedback
      final updatedList = s.allVehicles.map((v) {
        if (v.id == event.vehicleUuid) {
          return v.copyWith(status: event.status, lastUpdated: DateTime.now());
        }
        return v;
      }).toList();

      final previousState = s;
      
      emit(_filterAndSearch(
        vehicles: updatedList,
        filter: s.activeFilter,
        query: s.searchQuery,
      ));

      // Execute actual remote update
      final result = await repository.updateVehicleStatus(
        event.vehicleUuid,
        event.status,
      );

      result.fold(
        (failure) {
          // ROLLBACK on failure
          emit(_filterAndSearch(
            vehicles: previousState.allVehicles,
            filter: previousState.activeFilter,
            query: previousState.searchQuery,
          ));
        },
        (_) {
          // Success. The stream or subscription will eventually feed the updated state,
          // but we are already in the correct state anyway.
        },
      );
    }
  }

  // Helper function to handle in-memory query and status filtering
  FleetLoaded _filterAndSearch({
    required List<Vehicle> vehicles,
    required String filter,
    required String query,
  }) {
    List<Vehicle> filtered = vehicles;

    // 1. Status Filter
    if (filter != 'all') {
      filtered = filtered.where((v) => v.status == filter).toList();
    }

    // 2. Search Query Filter
    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      filtered = filtered.where((v) {
        return v.vehicleId.toLowerCase().contains(q) ||
            v.model.toLowerCase().contains(q);
      }).toList();
    }

    return FleetLoaded(
      allVehicles: vehicles,
      filteredVehicles: filtered,
      activeFilter: filter,
      searchQuery: query,
    );
  }

  @override
  Future<void> close() {
    _streamSubscription?.cancel();
    return super.close();
  }
}

// Private event to handle inbound realtime records
class _UpdateVehiclesReceived extends FleetEvent {
  final List<Vehicle> vehicles;

  const _UpdateVehiclesReceived({required this.vehicles});

  @override
  List<Object?> get props => [vehicles];
}
