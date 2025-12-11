import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/services/hive_service.dart';
import 'package:streaming_app/src/core/services/network_service.dart';
import 'package:streaming_app/src/core/services/secure_storage_service.dart';
import 'package:streaming_app/src/features/auth/data/models/user_model.dart';
import 'package:streaming_app/src/features/auth/domain/entities/user.dart';
import 'package:streaming_app/src/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final NetworkService networkService;
  final SecureStorageService secureStorage;
  final HiveService hiveService;

  AuthRepositoryImpl({
    required this.networkService,
    required this.secureStorage,
    required this.hiveService,
  });

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await networkService.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final user = UserModel.fromJson(data['user']).toEntity();
        
        // Store tokens
        await secureStorage.storeAuthToken(data['access_token']);
        await secureStorage.storeRefreshToken(data['refresh_token']);
        
        // Store user info
        await secureStorage.storeUserInfo(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
        
        // Cache user profile
        await hiveService.saveUserProfile(user.toJson());
        
        return Right(user);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Login failed',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await networkService.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'name': name,
        },
      );

      if (response.statusCode == 201) {
        final data = response.data;
        final user = UserModel.fromJson(data['user']).toEntity();
        
        // Store tokens
        await secureStorage.storeAuthToken(data['access_token']);
        await secureStorage.storeRefreshToken(data['refresh_token']);
        
        // Store user info
        await secureStorage.storeUserInfo(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
        
        return Right(user);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Registration failed',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await networkService.post('/auth/logout');
      
      // Clear all stored data
      await secureStorage.clearAuthTokens();
      await secureStorage.clearUserInfo();
      await hiveService.clearAuthData();
      
      return const Right(null);
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword(String email) async {
    try {
      final response = await networkService.post(
        '/auth/forgot-password',
        data: {'email': email},
      );

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to send reset email',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await networkService.post(
        '/auth/reset-password',
        data: {
          'token': token,
          'password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to reset password',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      // Try to get from secure storage first
      final userInfo = await secureStorage.getUserInfo();
      if (userInfo['userId'] != null) {
        // Try to get from cache
        final cachedProfile = hiveService.getUserProfile();
        if (cachedProfile != null) {
          return Right(UserModel.fromJson(cachedProfile).toEntity());
        }

        // Fetch from server
        final response = await networkService.get('/auth/me');
        if (response.statusCode == 200) {
          final user = UserModel.fromJson(response.data).toEntity();
          await hiveService.saveUserProfile(user.toJson());
          return Right(user);
        }
      }
      return const Right(null);
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    try {
      final response = await networkService.put(
        '/auth/profile',
        data: {
          if (name != null) 'name': name,
          if (avatarUrl != null) 'avatar_url': avatarUrl,
        },
      );

      if (response.statusCode == 200) {
        final user = UserModel.fromJson(response.data).toEntity();
        await hiveService.saveUserProfile(user.toJson());
        await secureStorage.storeUserInfo(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to update profile',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await networkService.put(
        '/auth/password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to change password',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> verifyEmail(String token) async {
    try {
      final response = await networkService.post(
        '/auth/verify-email',
        data: {'token': token},
      );

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to verify email',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, void>> resendVerificationEmail() async {
    try {
      final response = await networkService.post('/auth/resend-verification');

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to resend verification email',
          code: response.statusCode,
        ));
      }
    } on DioException catch (e) {
      return Left(NetworkFailure(e.message ?? 'Network error'));
    } catch (e) {
      return Left(UnknownFailure('An unexpected error occurred'));
    }
  }
}

extension UserToJson on User {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'avatar_url': avatarUrl,
      'role': role.name,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }
}