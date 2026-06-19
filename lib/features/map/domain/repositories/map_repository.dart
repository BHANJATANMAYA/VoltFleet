import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../fleet/domain/entities/vehicle.dart';

abstract class MapRepository {
  Stream<List<Vehicle>> watchVehicleLocations();
  Future<Either<Failure, List<Vehicle>>> getVehicleLocations();
}
