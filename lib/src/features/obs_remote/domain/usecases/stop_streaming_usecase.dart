import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';

class StopStreamingUseCase implements UseCase<void, NoParams> {
  final OBSRepository repository;

  StopStreamingUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.stopStreaming();
  }
}