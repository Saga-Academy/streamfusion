import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/streaming/domain/repositories/streaming_repository.dart';

class StopMobileStreamUseCase implements UseCase<void, NoParams> {
  final StreamingRepository repository;

  StopMobileStreamUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.stopMobileStream();
  }
}