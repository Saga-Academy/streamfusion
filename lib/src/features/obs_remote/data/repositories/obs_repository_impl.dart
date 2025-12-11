import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/features/obs_remote/data/services/obs_websocket_service.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_scene.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_stats.dart';
import 'package:streaming_app/src/features/obs_remote/domain/repositories/obs_repository.dart';

class OBSRepositoryImpl implements OBSRepository {
  final OBSWebSocketService _webSocketService;

  OBSRepositoryImpl() : _webSocketService = OBSWebSocketService();

  @override
  Future<Either<Failure, void>> connectToOBS({
    required String host,
    required int port,
    String? password,
  }) async {
    try {
      await _webSocketService.connect(
        host: host,
        port: port,
        password: password,
      );
      
      // Save connection config
      await saveConnectionConfig(
        host: host,
        port: port,
        password: password,
      );
      
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> disconnectFromOBS() async {
    try {
      await _webSocketService.disconnect();
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isConnected() async {
    try {
      return Right(_webSocketService.isConnected);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OBSScene>>> getScenes() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final scenes = await _webSocketService.getScenes();
      return Right(scenes);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> switchScene(String sceneName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.switchScene(sceneName);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OBSScene>> getCurrentScene() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final scene = await _webSocketService.getCurrentScene();
      return Right(scene);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createScene(String sceneName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.createScene(sceneName);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteScene(String sceneName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.deleteScene(sceneName);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleSource(String sourceName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.toggleSource(sourceName);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setSourceVisibility(String sourceName, bool visible) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.setSourceVisibility(sourceName, visible);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OBSSource>>> getSources(String sceneName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final sources = await _webSocketService.getSources(sceneName);
      return Right(sources);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> startStreaming() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.startStreaming();
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> stopStreaming() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.stopStreaming();
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isStreaming() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final isStreaming = await _webSocketService.isStreaming();
      return Right(isStreaming);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> startRecording() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.startRecording();
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> stopRecording() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.stopRecording();
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isRecording() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final isRecording = await _webSocketService.isRecording();
      return Right(isRecording);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setVolume(String sourceName, double volume) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.setVolume(sourceName, volume);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, double>> getVolume(String sourceName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final volume = await _webSocketService.getVolume(sourceName);
      return Right(volume);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> muteSource(String sourceName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.muteSource(sourceName);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> unmuteSource(String sourceName) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      await _webSocketService.unmuteSource(sourceName);
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OBSStats>> getStats() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final stats = await _webSocketService.getStats();
      return Right(stats);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, StreamStats>> getStreamStats() async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      final stats = await _webSocketService.getStreamStats();
      return Right(stats);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Stream<dynamic> get eventStream {
    return _webSocketService.eventStream;
  }

  @override
  Future<Either<Failure, void>> subscribeToEvents(List<String> events) async {
    try {
      if (!_webSocketService.isConnected) {
        return Left(OBSConnectionFailure('Not connected to OBS'));
      }

      // Events are already subscribed to in the WebSocket service
      return const Right(null);
    } catch (e) {
      return Left(OBSConnectionFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveConnectionConfig({
    required String host,
    required int port,
    String? password,
  }) async {
    try {
      final config = {
        'host': host,
        'port': port,
        'password': password,
      };
      
      // In a real implementation, you might want to encrypt the password
      // For now, we'll just store it in secure storage
      await _secureStorage.storeOBSHost(host);
      await _secureStorage.storeOBSPort(port.toString());
      if (password != null) {
        await _secureStorage.storeOBSToken(password);
      }
      
      return const Right(null);
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getConnectionConfig() async {
    try {
      final host = await _secureStorage.getOBSHost();
      final port = await _secureStorage.getOBSPort();
      final password = await _secureStorage.getOBSToken();
      
      return Right({
        'host': host,
        'port': port != null ? int.tryParse(port) : null,
        'password': password,
      });
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}

// Add the missing import for secure storage
import 'package:streaming_app/src/core/services/secure_storage_service.dart';

class OBSRepositoryImpl implements OBSRepository {
  final OBSWebSocketService _webSocketService;
  final SecureStorageService _secureStorage;

  OBSRepositoryImpl({
    OBSWebSocketService? webSocketService,
    SecureStorageService? secureStorage,
  }) : _webSocketService = webSocketService ?? OBSWebSocketService(),
       _secureStorage = secureStorage ?? SecureStorageService();
}