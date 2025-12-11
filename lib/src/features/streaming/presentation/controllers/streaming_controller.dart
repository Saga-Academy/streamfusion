import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streaming_app/src/features/streaming/domain/usecases/start_mobile_stream_usecase.dart';
import 'package:streaming_app/src/features/streaming/domain/usecases/stop_mobile_stream_usecase.dart';
import 'package:streaming_app/src/features/streaming/presentation/controllers/streaming_state.dart';

class StreamingController extends StateNotifier<StreamingState> {
  final StartMobileStreamUseCase startMobileStreamUseCase;
  final StopMobileStreamUseCase stopMobileStreamUseCase;

  StreamingController({
    required this.startMobileStreamUseCase,
    required this.stopMobileStreamUseCase,
  }) : super(const StreamingState.initial());

  Future<void> startMobileStream({
    required String streamKey,
    required String serverUrl,
    VideoSettings? videoSettings,
    AudioSettings? audioSettings,
  }) async {
    state = const StreamingState.loading();
    
    final result = await startMobileStreamUseCase(StartMobileStreamParams(
      streamKey: streamKey,
      serverUrl: serverUrl,
      videoSettings: videoSettings,
      audioSettings: audioSettings,
    ));
    
    result.fold(
      (failure) => state = StreamingState.error(failure.message),
      (_) => state = const StreamingState.streaming(),
    );
  }

  Future<void> stopMobileStream() async {
    final result = await stopMobileStreamUseCase(const NoParams());
    
    result.fold(
      (failure) => state = StreamingState.error(failure.message),
      (_) => state = const StreamingState.stopped(),
    );
  }

  Future<void> switchCamera() async {
    final repository = ref.read(streamingRepositoryProvider);
    final result = await repository.switchCamera();
    
    result.fold(
      (failure) => state = StreamingState.error(failure.message),
      (_) {},
    );
  }

  Future<void> toggleFlashlight() async {
    final repository = ref.read(streamingRepositoryProvider);
    final result = await repository.toggleFlashlight();
    
    result.fold(
      (failure) => state = StreamingState.error(failure.message),
      (_) {},
    );
  }

  Future<void> setZoom(double zoom) async {
    final repository = ref.read(streamingRepositoryProvider);
    final result = await repository.setZoom(zoom);
    
    result.fold(
      (failure) => state = StreamingState.error(failure.message),
      (_) {},
    );
  }
}

// Provider
final streamingControllerProvider = StateNotifierProvider<StreamingController, StreamingState>((ref) {
  final startUseCase = ref.watch(startMobileStreamUseCaseProvider);
  final stopUseCase = ref.watch(stopMobileStreamUseCaseProvider);
  
  return StreamingController(
    startMobileStreamUseCase: startUseCase,
    stopMobileStreamUseCase: stopUseCase,
  );
});

// Use case providers
final startMobileStreamUseCaseProvider = Provider<StartMobileStreamUseCase>((ref) {
  final repository = ref.watch(streamingRepositoryProvider);
  return StartMobileStreamUseCase(repository);
});

final stopMobileStreamUseCaseProvider = Provider<StopMobileStreamUseCase>((ref) {
  final repository = ref.watch(streamingRepositoryProvider);
  return StopMobileStreamUseCase(repository);
});

// Repository provider
final streamingRepositoryProvider = Provider<StreamingRepository>((ref) {
  final networkService = ref.watch(networkServiceProvider);
  return StreamingRepositoryImpl(networkService: networkService);
});

// Stream data providers
final liveStreamsProvider = FutureProvider<List<Stream>>((ref) async {
  final repository = ref.watch(streamingRepositoryProvider);
  final result = await repository.getLiveStreams();
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (streams) => streams,
  );
});