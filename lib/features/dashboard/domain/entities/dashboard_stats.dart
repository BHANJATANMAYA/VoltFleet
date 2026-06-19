import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int totalFleet;
  final int available;
  final int inUse;
  final int charging;
  final int offline;
  final List<FleetActivityPoint> weeklyActivity;
  final Map<String, int> batteryDistribution;

  const DashboardStats({
    required this.totalFleet,
    required this.available,
    required this.inUse,
    required this.charging,
    required this.offline,
    required this.weeklyActivity,
    required this.batteryDistribution,
  });

  @override
  List<Object?> get props => [
        totalFleet,
        available,
        inUse,
        charging,
        offline,
        weeklyActivity,
        batteryDistribution,
      ];
}

class FleetActivityPoint extends Equatable {
  final String day;
  final int trips;
  final int chargingSessions;

  const FleetActivityPoint({
    required this.day,
    required this.trips,
    required this.chargingSessions,
  });

  @override
  List<Object?> get props => [day, trips, chargingSessions];
}
