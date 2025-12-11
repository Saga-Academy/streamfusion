import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase implements UseCase<void, NoParams> {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.logout();
  }
}