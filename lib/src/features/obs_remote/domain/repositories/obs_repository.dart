import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_scene.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_stats.dart';

abstract class OBSRepository {
  // Connection management
  Future<Either<Failure, void>> connectToOBS({
    required String host,
    required int port,
    String? password,
  });

  Future<Either<Failure, void>> disconnectFromOBS();

  Future<Either<Failure, bool>> isConnected();

  // Scene management
  Future<Either<Failure, List<OBSScene>>> getScenes();

  Future<Either<Failure, void>> switchScene(String sceneName);

  Future<Either<Failure, OBSScene>> getCurrentScene();

  Future<Either<Failure, void>> createScene(String sceneName);

  Future<Either<Failure, void>> deleteScene(String sceneName);

  // Source management
  Future<Either<Failure, void>> toggleSource(String sourceName);

  Future<Either<Failure, void>> setSourceVisibility(String sourceName, bool visible);

  Future<Either<Failure, List<OBSSource>>> getSources(String sceneName);

  // Streaming control
  Future<Either<Failure, void>> startStreaming();

  Future<Either<Failure, void>> stopStreaming();

  Future<Either<Failure, bool>> isStreaming();

  Future<Either<Failure, void>> startRecording();

  Future<Either<Failure, void>> stopRecording();

  Future<Either<Failure, bool>> isRecording();

  // Audio control
  Future<Either<Failure, void>> setVolume(String sourceName, double volume);

  Future<Either<Failure, double>> getVolume(String sourceName);

  Future<Either<Failure, void>> muteSource(String sourceName);

  Future<Either<Failure, void>> unmuteSource(String sourceName);

  // Stats and monitoring
  Future<Either<Failure, OBSStats>> getStats();

  Future<Either<Failure, StreamStats>> getStreamStats();

  // Event subscriptions
  Stream<dynamic> get eventStream;

  Future<Either<Failure, void>> subscribeToEvents(List<String> events);

  // Configuration
  Future<Either<Failure, void>> saveConnectionConfig({
    required String host,
    required int port,
    String? password,
  });

  Future<Either<Failure, Map<String, dynamic>>> getConnectionConfig();
}