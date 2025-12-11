import 'package:get_it/get_it.dart';
import 'package:streaming_app/src/core/services/secure_storage_service.dart';
import 'package:streaming_app/src/core/services/hive_service.dart';
import 'package:streaming_app/src/core/services/network_service.dart';
import 'package:streaming_app/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:streaming_app/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:streaming_app/src/features/auth/domain/usecases/login_usecase.dart';
import 'package:streaming_app/src/features/auth/domain/usecases/register_usecase.dart';
import 'package:streaming_app/src/features/auth/domain/usecases/logout_usecase.dart';
import 'package:streaming_app/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:streaming_app/src/features/obs_remote/data/repositories/obs_repository_impl.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/connect_to_obs_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/get_scenes_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/switch_scene_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/start_streaming_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/stop_streaming_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/presentation/controllers/obs_controller.dart';
import 'package:streaming_app/src/features/streaming/data/repositories/streaming_repository_impl.dart';
import 'package:streaming_app/src/features/streaming/domain/repositories/streaming_repository.dart';
import 'package:streaming_app/src/features/streaming/domain/usecases/start_mobile_stream_usecase.dart';
import 'package:streaming_app/src/features/streaming/domain/usecases/stop_mobile_stream_usecase.dart';
import 'package:streaming_app/src/features/streaming/presentation/controllers/streaming_controller.dart';

final GetIt getIt = GetIt.instance;

class DependencyInjection {
  static Future<void> init() async {
    // Initialize core services
    await _initCoreServices();
    
    // Initialize repositories
    _initRepositories();
    
    // Initialize use cases
    _initUseCases();
    
    // Initialize controllers
    _initControllers();
  }

  static Future<void> _initCoreServices() async {
    // Storage services
    getIt.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
    getIt.registerLazySingleton<HiveService>(() => HiveService());
    
    // Network services
    getIt.registerLazySingleton<NetworkService>(() => NetworkService());
    
    // Initialize Hive
    await getIt<HiveService>().init();
  }

  static void _initRepositories() {
    // Auth repository
    getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        networkService: getIt(),
        secureStorage: getIt(),
        hiveService: getIt(),
      ),
    );
    
    // OBS repository
    getIt.registerLazySingleton<OBSRepository>(
      () => OBSRepositoryImpl(),
    );
    
    // Streaming repository
    getIt.registerLazySingleton<StreamingRepository>(
      () => StreamingRepositoryImpl(),
    );
  }

  static void _initUseCases() {
    // Auth use cases
    getIt.registerLazySingleton(() => LoginUseCase(getIt()));
    getIt.registerLazySingleton(() => RegisterUseCase(getIt()));
    getIt.registerLazySingleton(() => LogoutUseCase(getIt()));
    
    // OBS use cases
    getIt.registerLazySingleton(() => ConnectToOBSUseCase(getIt()));
    getIt.registerLazySingleton(() => GetScenesUseCase(getIt()));
    getIt.registerLazySingleton(() => SwitchSceneUseCase(getIt()));
    getIt.registerLazySingleton(() => StartStreamingUseCase(getIt()));
    getIt.registerLazySingleton(() => StopStreamingUseCase(getIt()));
    
    // Streaming use cases
    getIt.registerLazySingleton(() => StartMobileStreamUseCase(getIt()));
    getIt.registerLazySingleton(() => StopMobileStreamUseCase(getIt()));
  }

  static void _initControllers() {
    // Auth controller
    getIt.registerFactory<AuthController>(
      () => AuthController(
        loginUseCase: getIt(),
        registerUseCase: getIt(),
        logoutUseCase: getIt(),
      ),
    );
    
    // OBS controller
    getIt.registerFactory<OBSController>(
      () => OBSController(
        connectToOBSUseCase: getIt(),
        getScenesUseCase: getIt(),
        switchSceneUseCase: getIt(),
        startStreamingUseCase: getIt(),
        stopStreamingUseCase: getIt(),
      ),
    );
    
    // Streaming controller
    getIt.registerFactory<StreamingController>(
      () => StreamingController(
        startMobileStreamUseCase: getIt(),
        stopMobileStreamUseCase: getIt(),
      ),
    );
  }
}