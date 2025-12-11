import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, User>> register({
    required String email,
    required String password,
    required String name,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> forgotPassword(String email);

  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<Either<Failure, User?>> getCurrentUser();

  Future<Either<Failure, void>> updateProfile({
    String? name,
    String? avatarUrl,
  });

  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<Either<Failure, void>> verifyEmail(String token);

  Future<Either<Failure, void>> resendVerificationEmail();
}