import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_scene.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';

class GetScenesUseCase implements UseCase<List<OBSScene>, NoParams> {
  final OBSRepository repository;

  GetScenesUseCase(this.repository);

  @override
  Future<Either<Failure, List<OBSScene>>> call(NoParams params) async {
    return await repository.getScenes();
  }
}