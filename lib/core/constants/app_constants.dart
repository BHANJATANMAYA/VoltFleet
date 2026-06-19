class AppConstants {
  AppConstants._();

  // Supabase tables
  static const String vehiclesTable = 'vehicles';
  static const String tripsTable = 'trips';
  static const String feedbackTable = 'feedback';

  // Routes
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeDashboard = '/dashboard';
  static const String routeFleet = '/fleet';
  static const String routeVehicleDetail = '/fleet/:vehicleId';
  static const String routeMap = '/map';
  static const String routeFeedback = '/feedback';

  // Vehicle Statuses
  static const String statusAvailable = 'available';
  static const String statusInUse = 'in_use';
  static const String statusCharging = 'charging';
  static const String statusOffline = 'offline';

  // Animation & Loading Durations
  static const int shimmerDurationMs = 1500;
  static const int animationDurationMs = 600;
  static const int mapSimulationIntervalSec = 5;

  // Assets
  static const String logoHeroTag = 'voltfleet-logo';
}
