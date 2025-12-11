import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/features/streaming/domain/entities/stream.dart';

abstract class StreamingRepository {
  // Stream management
  Future<Either<Failure, Stream>> createStream({
    required String title,
    String? description,
    StreamSettings? settings,
  });

  Future<Either<Failure, Stream>> getStream(String streamId);

  Future<Either<Failure, List<Stream>>> getUserStreams();

  Future<Either<Failure, void>> updateStream({
    required String streamId,
    String? title,
    String? description,
    StreamSettings? settings,
  });

  Future<Either<Failure, void>> deleteStream(String streamId);

  // Mobile streaming
  Future<Either<Failure, void>> startMobileStream({
    required String streamKey,
    required String serverUrl,
    VideoSettings? videoSettings,
    AudioSettings? audioSettings,
  });

  Future<Either<Failure, void>> stopMobileStream();

  Future<Either<Failure, bool>> isStreaming();

  Future<Either<Failure, void>> switchCamera();

  Future<Either<Failure, void>> toggleFlashlight();

  Future<Either<Failure, void>> setZoom(double zoom);

  // Stream control
  Future<Either<Failure, void>> startStream(String streamId);

  Future<Either<Failure, void>> stopStream(String streamId);

  Future<Either<Failure, void>> pauseStream(String streamId);

  Future<Either<Failure, void>> resumeStream(String streamId);

  // Stream discovery
  Future<Either<Failure, List<Stream>>> getLiveStreams({
    int limit = 20,
    int offset = 0,
    String? category,
    String? searchQuery,
  });

  Future<Either<Failure, List<Stream>>> getTrendingStreams();

  Future<Either<Failure, List<Stream>>> getFollowedStreams();

  // Stream interaction
  Future<Either<Failure, void>> joinStream(String streamId);

  Future<Either<Failure, void>> leaveStream(String streamId);

  Future<Either<Failure, StreamStats>> getStreamStats(String streamId);

  // Chat management
  Future<Either<Failure, void>> sendChatMessage({
    required String streamId,
    required String message,
  });

  Stream<dynamic> get chatMessagesStream;

  // Stream settings
  Future<Either<Failure, StreamSettings>> getDefaultStreamSettings();

  Future<Either<Failure, void>> saveStreamSettings(StreamSettings settings);

  // Stream key management
  Future<Either<Failure, String>> generateStreamKey(String streamId);

  Future<Either<Failure, void>> regenerateStreamKey(String streamId);

  Future<Either<Failure, void>> invalidateStreamKey(String streamId);
}