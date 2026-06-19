import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Auth Imports
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Dashboard Imports
import '../../features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';

// Fleet Imports
import '../../features/fleet/data/datasources/fleet_remote_datasource.dart';
import '../../features/fleet/data/repositories/fleet_repository_impl.dart';
import '../../features/fleet/domain/repositories/fleet_repository.dart';
import '../../features/fleet/presentation/bloc/fleet_bloc.dart';

// Map Imports
import '../../features/map/data/datasources/map_remote_datasource.dart';
import '../../features/map/data/repositories/map_repository_impl.dart';
import '../../features/map/domain/repositories/map_repository.dart';
import '../../features/map/presentation/bloc/map_bloc.dart';

// Feedback Imports
import '../../features/feedback/data/datasources/feedback_remote_datasource.dart';
import '../../features/feedback/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback/domain/repositories/feedback_repository.dart';
import '../../features/feedback/presentation/bloc/feedback_bloc.dart';

void initGetIt(GetIt getIt) {
  // Supabase Client
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

  // --- Auth Feature ---
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(client: getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt<AuthRemoteDataSource>()),
  );
  getIt.registerFactory<SignInUseCase>(
    () => SignInUseCase(repository: getIt<AuthRepository>()),
  );
  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      signInUseCase: getIt<SignInUseCase>(),
      authRepository: getIt<AuthRepository>(),
    ),
  );

  // --- Dashboard Feature ---
  getIt.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(client: getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(remoteDataSource: getIt<DashboardRemoteDataSource>()),
  );
  getIt.registerFactory<DashboardBloc>(
    () => DashboardBloc(repository: getIt<DashboardRepository>()),
  );

  // --- Fleet Feature ---
  getIt.registerLazySingleton<FleetRemoteDataSource>(
    () => FleetRemoteDataSourceImpl(client: getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<FleetRepository>(
    () => FleetRepositoryImpl(remoteDataSource: getIt<FleetRemoteDataSource>()),
  );
  getIt.registerFactory<FleetBloc>(
    () => FleetBloc(repository: getIt<FleetRepository>()),
  );

  // --- Map Feature ---
  getIt.registerLazySingleton<MapRemoteDataSource>(
    () => MapRemoteDataSourceImpl(client: getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<MapRepository>(
    () => MapRepositoryImpl(remoteDataSource: getIt<MapRemoteDataSource>()),
  );
  getIt.registerFactory<MapBloc>(
    () => MapBloc(repository: getIt<MapRepository>()),
  );

  // --- Feedback Feature ---
  getIt.registerLazySingleton<FeedbackRemoteDataSource>(
    () => FeedbackRemoteDataSourceImpl(client: getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(remoteDataSource: getIt<FeedbackRemoteDataSource>()),
  );
  getIt.registerFactory<FeedbackBloc>(
    () => FeedbackBloc(repository: getIt<FeedbackRepository>()),
  );
}
