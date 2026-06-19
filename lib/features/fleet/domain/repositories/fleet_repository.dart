import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/vehicle.dart';

abstract class FleetRepository {
  Future<Either<Failure, List<Vehicle>>> getVehicles();
  Stream<List<Vehicle>> watchVehicles();
  Future<Either<Failure, Vehicle>> getVehicle(String id);
  Future<Either<Failure, void>> updateVehicleStatus(String id, String status);
}
