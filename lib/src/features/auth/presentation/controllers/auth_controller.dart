import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streaming_app/src/features/auth/domain/entities/user.dart';
import 'package:streaming_app/src/features/auth/domain/usecases/login_usecase.dart';
import 'package:streaming_app/src/features/auth/domain/usecases/register_usecase.dart';
import 'package:streaming_app/src/features/auth/domain/usecases/logout_usecase.dart';
import 'package:streaming_app/src/features/auth/presentation/controllers/auth_state.dart';

class AuthController extends StateNotifier<AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;

  AuthController({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
  }) : super(const AuthState.initial());

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    
    final result = await loginUseCase(LoginParams(email: email, password: password));
    
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AuthState.loading();
    
    final result = await registerUseCase(RegisterParams(
      email: email,
      password: password,
      name: name,
    ));
    
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> logout() async {
    state = const AuthState.loading();
    
    final result = await logoutUseCase(const NoParams());
    
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (_) => state = const AuthState.unauthenticated(),
    );
  }

  void checkAuthStatus() {
    // This would typically check secure storage for existing tokens
    // For now, we'll keep the initial state
  }
}

// Provider
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final loginUseCase = ref.watch(loginUseCaseProvider);
  final registerUseCase = ref.watch(registerUseCaseProvider);
  final logoutUseCase = ref.watch(logoutUseCaseProvider);
  
  return AuthController(
    loginUseCase: loginUseCase,
    registerUseCase: registerUseCase,
    logoutUseCase: logoutUseCase,
  );
});

// Use case providers
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginUseCase(repository);
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return RegisterUseCase(repository);
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LogoutUseCase(repository);
});

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final networkService = ref.watch(networkServiceProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  final hiveService = ref.watch(hiveServiceProvider);
  
  return AuthRepositoryImpl(
    networkService: networkService,
    secureStorage: secureStorage,
    hiveService: hiveService,
  );
});

// Service providers
final networkServiceProvider = Provider<NetworkService>((ref) {
  return NetworkService();
});

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService();
});