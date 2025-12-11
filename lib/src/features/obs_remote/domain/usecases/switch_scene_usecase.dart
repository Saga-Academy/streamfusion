import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';

class SwitchSceneUseCase implements UseCase<void, SwitchSceneParams> {
  final OBSRepository repository;

  SwitchSceneUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(SwitchSceneParams params) async {
    return await repository.switchScene(params.sceneName);
  }
}

class SwitchSceneParams {
  final String sceneName;

  SwitchSceneParams({
    required this.sceneName,
  });
}