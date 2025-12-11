import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';

class ConnectToOBSUseCase implements UseCase<void, ConnectToOBSParams> {
  final OBSRepository repository;

  ConnectToOBSUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ConnectToOBSParams params) async {
    return await repository.connectToOBS(
      host: params.host,
      port: params.port,
      password: params.password,
    );
  }
}

class ConnectToOBSParams {
  final String host;
  final int port;
  final String? password;

  ConnectToOBSParams({
    required this.host,
    required this.port,
    this.password,
  });
}