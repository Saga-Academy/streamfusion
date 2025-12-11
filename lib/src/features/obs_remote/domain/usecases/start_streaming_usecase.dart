import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';

class StartStreamingUseCase implements UseCase<void, NoParams> {
  final OBSRepository repository;

  StartStreamingUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.startStreaming();
  }
}