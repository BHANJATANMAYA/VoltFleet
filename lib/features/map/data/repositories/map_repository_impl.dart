import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/repositories/map_repository.dart';
import '../datasources/map_remote_datasource.dart';

class MapRepositoryImpl implements MapRepository {
  final MapRemoteDataSource remoteDataSource;

  MapRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<Vehicle>>> getVehicleLocations() async {
    try {
      final locations = await remoteDataSource.getVehicleLocations();
      return Right(locations);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(ServerFailure());
    }
  }

  @override
  Stream<List<Vehicle>> watchVehicleLocations() {
    return remoteDataSource.watchVehicleLocations().map((models) => models.cast<Vehicle>());
  }
}
