import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:nail_it/core/appwrite/appwrite_dependency_container.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/logging/app_logger.dart';
import 'package:nail_it/core/network/network_info.dart';
import 'package:nail_it/core/services/analytics_service.dart';
import 'package:nail_it/core/services/appwrite/appwrite_analytics_service.dart';
import 'package:nail_it/core/services/appwrite/appwrite_auth_service.dart';
import 'package:nail_it/core/services/appwrite/appwrite_database_service.dart';
import 'package:nail_it/core/services/appwrite/appwrite_storage_service.dart';
import 'package:nail_it/core/services/auth_service.dart';
import 'package:nail_it/core/services/database_service.dart';
import 'package:nail_it/core/services/network_service.dart';
import 'package:nail_it/core/services/storage_service.dart';
import 'package:nail_it/core/services/subscription_service.dart';
import 'package:nail_it/core/services/unconfigured_appwrite_services.dart';
import 'package:nail_it/core/services/user_service.dart';
import 'package:nail_it/core/storage/secure_storage.dart';
import 'package:nail_it/core/theme/theme_cubit/theme_cubit.dart';
import 'package:nail_it/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:nail_it/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:nail_it/features/analytics/presentation/cubit/analytics_cubit.dart';
import 'package:nail_it/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:nail_it/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:nail_it/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:nail_it/features/auth/domain/repositories/auth_repo.dart';
import 'package:nail_it/features/auth/domain/usecases/get_current_user.dart';
import 'package:nail_it/features/auth/domain/usecases/logout_user.dart';
import 'package:nail_it/features/auth/domain/usecases/oauth_login.dart';
import 'package:nail_it/features/auth/domain/usecases/refresh_token.dart';
import 'package:nail_it/features/auth/domain/usecases/user_login.dart';
import 'package:nail_it/features/auth/domain/usecases/user_signup.dart';
import 'package:nail_it/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nail_it/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:nail_it/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:nail_it/features/tasks/domain/repositories/task_repository.dart';
import 'package:nail_it/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:nail_it/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:nail_it/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:nail_it/features/user/data/repositories/user_media_repository_impl.dart';
import 'package:nail_it/features/user/data/repositories/user_repository_impl.dart';
import 'package:nail_it/features/user/domain/repositories/user_media_repository.dart';
import 'package:nail_it/features/user/domain/repositories/user_repository.dart';
import 'package:nail_it/features/user/presentation/cubit/profile_upload_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> init() async {
  await _registerCore();
  await _registerAuth();
  await _registerUserAndSubscription();
  await _registerAnalytics();
  _registerPresentation();
}

void _registerPresentation() {
  sl.registerLazySingleton(() => AnalyticsCubit());
  sl.registerFactory(
    () => ProfileUploadCubit(userMediaRepository: sl()),
  );
}

Future<void> _registerCore() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);

  sl.registerLazySingleton(() => InternetConnection());
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  sl.registerLazySingleton<SecureStorage>(() => SecureStorage());

  sl.registerLazySingleton<AppLogger>(() => const DefaultAppLogger());

  if (AppConfig.isConfigured) {
    sl.registerLazySingleton<AppwriteDependencyContainer>(
      () => AppwriteDependencyContainer.fromConfig(),
    );
    sl.registerLazySingleton<AuthService>(
      () => AppwriteAuthService(account: sl<AppwriteDependencyContainer>().account),
    );
    sl.registerLazySingleton<DatabaseService>(
      () => AppwriteDatabaseService(databases: sl<AppwriteDependencyContainer>().databases),
    );
    sl.registerLazySingleton<StorageService>(
      () => AppwriteStorageService(storage: sl<AppwriteDependencyContainer>().storage),
    );
  } else {
    sl.registerLazySingleton<AuthService>(() => UnconfiguredAuthService());
    sl.registerLazySingleton<DatabaseService>(() => UnconfiguredDatabaseService());
    sl.registerLazySingleton<StorageService>(() => UnconfiguredStorageService());
  }

  sl.registerLazySingleton<NetworkService>(() => NetworkService());

  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(databaseService: sl()),
  );
  sl.registerLazySingleton<UserMediaRepository>(
    () => UserMediaRepositoryImpl(storage: sl()),
  );
  sl.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(databaseService: sl()),
  );

  sl.registerFactory(() => ThemeCubit());

  sl.registerLazySingleton<TaskLocalDataSource>(
    () => TaskLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(local: sl()),
  );
  sl.registerLazySingleton(
    () => TaskBloc(repository: sl())..add(const TaskLoadRequested()),
  );
}

Future<void> _registerAuth() async {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(authService: sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(preferences: sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
      secureStorage: sl(),
      userRepository: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoginUser(sl()));
  sl.registerLazySingleton(() => RegisterUser(sl()));
  sl.registerLazySingleton(() => LogoutUser(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(authRepository: sl()));
  sl.registerLazySingleton(() => RefreshToken(sl()));
  sl.registerLazySingleton(() => OAuthLogin(sl()));

  sl.registerLazySingleton(
    () => AuthBloc(
      userSignUp: sl(),
      userLogin: sl(),
      logoutUser: sl(),
      getCurrentUser: sl(),
      refreshToken: sl(),
      oauthLogin: sl(),
    ),
  );
}

Future<void> _registerUserAndSubscription() async {
  sl.registerLazySingleton<UserService>(
    () => UserServiceImpl(userRepository: sl()),
  );
  sl.registerLazySingleton<SubscriptionService>(
    () => SubscriptionServiceImpl(subscriptionRepository: sl()),
  );
}

Future<void> _registerAnalytics() async {
  sl.registerLazySingleton<AnalyticsRepository>(
    () => AnalyticsRepositoryImpl(
      databaseService: sl(),
      logger: sl(),
    ),
  );
  sl.registerLazySingleton<AnalyticsService>(
    () => AppwriteAnalyticsService(
      analyticsRepository: sl(),
      logger: sl(),
    ),
  );
}
