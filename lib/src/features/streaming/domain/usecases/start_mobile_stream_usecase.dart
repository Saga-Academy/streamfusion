import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/usecases/usecase.dart';
import 'package:streaming_app/src/features/streaming/domain/entities/stream.dart';
import 'package:streaming_app/src/features/streaming/domain/repositories/streaming_repository.dart';

class StartMobileStreamUseCase implements UseCase<void, StartMobileStreamParams> {
  final StreamingRepository repository;

  StartMobileStreamUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(StartMobileStreamParams params) async {
    return await repository.startMobileStream(
      streamKey: params.streamKey,
      serverUrl: params.serverUrl,
      videoSettings: params.videoSettings,
      audioSettings: params.audioSettings,
    );
  }
}

class StartMobileStreamParams {
  final String streamKey;
  final String serverUrl;
  final VideoSettings? videoSettings;
  final AudioSettings? audioSettings;

  StartMobileStreamParams({
    required this.streamKey,
    required this.serverUrl,
    this.videoSettings,
    this.audioSettings,
  });
}