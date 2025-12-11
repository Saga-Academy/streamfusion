import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_scene.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_stats.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/connect_to_obs_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/get_scenes_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/switch_scene_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/start_streaming_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/domain/usecases/stop_streaming_usecase.dart';
import 'package:streaming_app/src/features/obs_remote/presentation/controllers/obs_state.dart';

class OBSController extends StateNotifier<OBSState> {
  final ConnectToOBSUseCase connectToOBSUseCase;
  final GetScenesUseCase getScenesUseCase;
  final SwitchSceneUseCase switchSceneUseCase;
  final StartStreamingUseCase startStreamingUseCase;
  final StopStreamingUseCase stopStreamingUseCase;
  
  StreamSubscription? _eventSubscription;
  Timer? _statsTimer;

  OBSController({
    required this.connectToOBSUseCase,
    required this.getScenesUseCase,
    required this.switchSceneUseCase,
    required this.startStreamingUseCase,
    required this.stopStreamingUseCase,
  }) : super(const OBSState.initial());

  Future<void> connectToOBS({
    required String host,
    required int port,
    String? password,
  }) async {
    state = const OBSState.connecting();
    
    final result = await connectToOBSUseCase(ConnectToOBSParams(
      host: host,
      port: port,
      password: password,
    ));
    
    result.fold(
      (failure) => state = OBSState.error(failure.message),
      (_) {
        state = const OBSState.connected();
        _startEventListening();
        _startStatsUpdates();
        loadScenes();
      },
    );
  }

  Future<void> disconnectFromOBS() async {
    _eventSubscription?.cancel();
    _statsTimer?.cancel();
    
    final repository = ref.read(obsRepositoryProvider);
    final result = await repository.disconnectFromOBS();
    
    result.fold(
      (failure) => state = OBSState.error(failure.message),
      (_) => state = const OBSState.disconnected(),
    );
  }

  Future<void> loadScenes() async {
    final currentState = state;
    if (currentState is! OBSStateConnected) return;
    
    state = currentState.copyWith(isLoadingScenes: true);
    
    final result = await getScenesUseCase(const NoParams());
    
    result.fold(
      (failure) => state = OBSState.error(failure.message),
      (scenes) {
        if (state is OBSStateConnected) {
          state = (state as OBSStateConnected).copyWith(
            scenes: scenes,
            isLoadingScenes: false,
          );
        }
      },
    );
  }

  Future<void> switchScene(String sceneName) async {
    final result = await switchSceneUseCase(SwitchSceneParams(sceneName: sceneName));
    
    result.fold(
      (failure) {
        // Show error but don't change state
        print('Failed to switch scene: ${failure.message}');
      },
      (_) {
        final currentState = state;
        if (currentState is OBSStateConnected) {
          state = currentState.copyWith(currentScene: sceneName);
        }
      },
    );
  }

  Future<void> startStreaming() async {
    final result = await startStreamingUseCase(const NoParams());
    
    result.fold(
      (failure) => print('Failed to start streaming: ${failure.message}'),
      (_) {
        final currentState = state;
        if (currentState is OBSStateConnected) {
          state = currentState.copyWith(isStreaming: true);
        }
      },
    );
  }

  Future<void> stopStreaming() async {
    final result = await stopStreamingUseCase(const NoParams());
    
    result.fold(
      (failure) => print('Failed to stop streaming: ${failure.message}'),
      (_) {
        final currentState = state;
        if (currentState is OBSStateConnected) {
          state = currentState.copyWith(isStreaming: false);
        }
      },
    );
  }

  void _startEventListening() {
    final repository = ref.read(obsRepositoryProvider);
    _eventSubscription = repository.eventStream.listen(
      (event) {
        _handleOBSEvent(event);
      },
      onError: (error) {
        print('OBS Event error: $error');
      },
    );
  }

  void _startStatsUpdates() {
    _statsTimer?.cancel();
    _statsTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _updateStats();
    });
  }

  Future<void> _updateStats() async {
    final repository = ref.read(obsRepositoryProvider);
    final statsResult = await repository.getStats();
    final streamStatsResult = await repository.getStreamStats();
    
    final currentState = state;
    if (currentState is OBSStateConnected) {
      statsResult.fold(
        (failure) => print('Failed to get stats: ${failure.message}'),
        (stats) {
          state = currentState.copyWith(stats: stats);
        },
      );
      
      streamStatsResult.fold(
        (failure) => print('Failed to get stream stats: ${failure.message}'),
        (streamStats) {
          if (state is OBSStateConnected) {
            state = (state as OBSStateConnected).copyWith(streamStats: streamStats);
          }
        },
      );
    }
  }

  void _handleOBSEvent(dynamic event) {
    final eventType = event['eventType'] as String?;
    final eventData = event['eventData'] as Map<String, dynamic>?;
    
    switch (eventType) {
      case 'CurrentProgramSceneChanged':
        final sceneName = eventData?['sceneName'] as String?;
        if (sceneName != null) {
          final currentState = state;
          if (currentState is OBSStateConnected) {
            state = currentState.copyWith(currentScene: sceneName);
          }
        }
        break;
      case 'StreamStateChanged':
        final isActive = eventData?['outputActive'] as bool?;
        if (isActive != null) {
          final currentState = state;
          if (currentState is OBSStateConnected) {
            state = currentState.copyWith(isStreaming: isActive);
          }
        }
        break;
      case 'RecordStateChanged':
        final isActive = eventData?['outputActive'] as bool?;
        if (isActive != null) {
          final currentState = state;
          if (currentState is OBSStateConnected) {
            state = currentState.copyWith(isRecording: isActive);
          }
        }
        break;
    }
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _statsTimer?.cancel();
    super.dispose();
  }
}

// Provider
final obsControllerProvider = StateNotifierProvider<OBSController, OBSState>((ref) {
  final connectUseCase = ref.watch(connectToOBSUseCaseProvider);
  final getScenesUseCase = ref.watch(getScenesUseCaseProvider);
  final switchSceneUseCase = ref.watch(switchSceneUseCaseProvider);
  final startStreamingUseCase = ref.watch(startStreamingUseCaseProvider);
  final stopStreamingUseCase = ref.watch(stopStreamingUseCaseProvider);
  
  return OBSController(
    connectToOBSUseCase: connectUseCase,
    getScenesUseCase: getScenesUseCase,
    switchSceneUseCase: switchSceneUseCase,
    startStreamingUseCase: startStreamingUseCase,
    stopStreamingUseCase: stopStreamingUseCase,
  );
});

// Use case providers (similar to auth)
final connectToOBSUseCaseProvider = Provider<ConnectToOBSUseCase>((ref) {
  final repository = ref.watch(obsRepositoryProvider);
  return ConnectToOBSUseCase(repository);
});

final getScenesUseCaseProvider = Provider<GetScenesUseCase>((ref) {
  final repository = ref.watch(obsRepositoryProvider);
  return GetScenesUseCase(repository);
});

final switchSceneUseCaseProvider = Provider<SwitchSceneUseCase>((ref) {
  final repository = ref.watch(obsRepositoryProvider);
  return SwitchSceneUseCase(repository);
});

final startStreamingUseCaseProvider = Provider<StartStreamingUseCase>((ref) {
  final repository = ref.watch(obsRepositoryProvider);
  return StartStreamingUseCase(repository);
});

final stopStreamingUseCaseProvider = Provider<StopStreamingUseCase>((ref) {
  final repository = ref.watch(obsRepositoryProvider);
  return StopStreamingUseCase(repository);
});

// Repository provider
final obsRepositoryProvider = Provider<OBSRepository>((ref) {
  return OBSRepositoryImpl();
});