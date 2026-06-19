import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/fleet_repository.dart';
import '../datasources/fleet_remote_datasource.dart';

class FleetRepositoryImpl implements FleetRepository {
  final FleetRemoteDataSource remoteDataSource;

  FleetRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Vehicle>>> getVehicles() async {
    try {
      final vehicles = await remoteDataSource.getVehicles();
      return Right(vehicles);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure());
    }
  }

  @override
  Stream<List<Vehicle>> watchVehicles() {
    return remoteDataSource.watchVehicles().map((models) => models.cast<Vehicle>());
  }

  @override
  Future<Either<Failure, Vehicle>> getVehicle(String id) async {
    try {
      final vehicle = await remoteDataSource.getVehicle(id);
      return Right(vehicle);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateVehicleStatus(String id, String status) async {
    try {
      await remoteDataSource.updateVehicleStatus(id, status);
      return const Right(null);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure());
    }
  }
}
