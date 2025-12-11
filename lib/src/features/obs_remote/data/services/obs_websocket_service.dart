import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:streaming_app/src/core/config/app_config.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_scene.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_stats.dart';

class OBSWebSocketService {
  WebSocketChannel? _channel;
  Timer? _heartbeatTimer;
  int _messageId = 0;
  final Map<int, Completer<dynamic>> _pendingRequests = {};
  final StreamController<dynamic> _eventController = StreamController<dynamic>.broadcast();

  bool get isConnected => _channel != null;
  Stream<dynamic> get eventStream => _eventController.stream;

  Future<void> connect({
    required String host,
    required int port,
    String? password,
  }) async {
    try {
      // Close existing connection
      await disconnect();

      // Create WebSocket connection
      final uri = Uri.parse('ws://$host:$port');
      _channel = WebSocketChannel.connect(uri);

      // Wait for connection
      await _channel!.ready.timeout(AppConfig.obsConnectionTimeout);

      // Listen for messages
      _channel!.stream.listen(
        _handleMessage,
        onError: (error) {
          _eventController.addError(error);
        },
        onDone: () {
          _handleDisconnection();
        },
      );

      // Authenticate if password is provided
      if (password != null && password.isNotEmpty) {
        await _authenticate(password);
      }

      // Start heartbeat
      _startHeartbeat();

      // Subscribe to events
      await _subscribeToEvents();

    } catch (e) {
      throw OBSConnectionFailure('Failed to connect to OBS: $e');
    }
  }

  Future<void> disconnect() async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    
    if (_channel != null) {
      await _channel!.sink.close();
      _channel = null;
    }
    
    // Complete pending requests with error
    for (final completer in _pendingRequests.values) {
      completer.completeError(OBSConnectionFailure('Connection closed'));
    }
    _pendingRequests.clear();
  }

  Future<dynamic> sendRequest(String requestType, [Map<String, dynamic>? requestData]) async {
    if (!isConnected) {
      throw OBSConnectionFailure('Not connected to OBS');
    }

    final messageId = ++_messageId;
    final request = {
      'op': 6, // Request
      'd': {
        'requestType': requestType,
        'requestId': messageId.toString(),
        if (requestData != null) 'requestData': requestData,
      },
    };

    final completer = Completer<dynamic>();
    _pendingRequests[messageId] = completer;

    try {
      _channel!.sink.add(jsonEncode(request));
      return await completer.future.timeout(AppConfig.obsRequestTimeout);
    } finally {
      _pendingRequests.remove(messageId);
    }
  }

  Future<void> _authenticate(String password) async {
    try {
      final response = await sendRequest('Identify', {
        'rpcVersion': 1,
        'authentication': password,
        'eventSubscriptions': 33, // All events
      });

      if (response['op'] != 2) { // Identified
        throw OBSAuthenticationFailure('Authentication failed');
      }
    } catch (e) {
      throw OBSAuthenticationFailure('Authentication error: $e');
    }
  }

  Future<void> _subscribeToEvents() async {
    try {
      await sendRequest('SetEventSubscriptions', {
        'eventSubscriptions': 33, // All events
      });
    } catch (e) {
      print('Failed to subscribe to events: $e');
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (isConnected) {
        try {
          sendRequest('GetStats');
        } catch (e) {
          print('Heartbeat failed: $e');
        }
      }
    });
  }

  void _handleMessage(dynamic message) {
    try {
      final data = jsonDecode(message as String);
      final op = data['op'] as int;
      final d = data['d'] as Map<String, dynamic>;

      switch (op) {
        case 7: // RequestResponse
          final requestId = int.tryParse(d['requestId'] as String? ?? '');
          if (requestId != null && _pendingRequests.containsKey(requestId)) {
            _pendingRequests[requestId]!.complete(d);
          }
          break;
        case 5: // Event
          _eventController.add(d);
          break;
        case 3: // Reidentify
          // Handle reidentification if needed
          break;
      }
    } catch (e) {
      print('Failed to handle message: $e');
    }
  }

  void _handleDisconnection() {
    _eventController.add({'eventType': 'ConnectionClosed'});
  }

  // Scene management methods
  Future<List<OBSScene>> getScenes() async {
    final response = await sendRequest('GetSceneList');
    final scenes = response['sceneList'] as List<dynamic>;
    
    return scenes.map((scene) => OBSScene(
      sceneName: scene['sceneName'] as String,
      sceneIndex: scene['sceneIndex'] as int,
      sources: (scene['sources'] as List<dynamic>? ?? [])
          .map((source) => OBSSource(
            sourceName: source['sourceName'] as String,
            sourceType: source['sourceType'] as String,
            visible: source['visible'] as bool,
            settings: Map<String, dynamic>.from(source['settings'] as Map? ?? {}),
          ))
          .toList(),
    )).toList();
  }

  Future<void> switchScene(String sceneName) async {
    await sendRequest('SetCurrentProgramScene', {
      'sceneName': sceneName,
    });
  }

  Future<OBSScene> getCurrentScene() async {
    final response = await sendRequest('GetCurrentProgramScene');
    return OBSScene(
      sceneName: response['currentProgramSceneName'] as String,
      sceneIndex: 0, // Not provided in response
    );
  }

  Future<void> createScene(String sceneName) async {
    await sendRequest('CreateScene', {
      'sceneName': sceneName,
    });
  }

  Future<void> deleteScene(String sceneName) async {
    await sendRequest('RemoveScene', {
      'sceneName': sceneName,
    });
  }

  // Source management methods
  Future<void> toggleSource(String sourceName) async {
    final response = await sendRequest('GetSceneItemId', {
      'sceneName': await _getCurrentSceneName(),
      'sourceName': sourceName,
    });

    final sceneItemId = response['sceneItemId'] as int;
    final enabled = response['sceneItemEnabled'] as bool;

    await sendRequest('SetSceneItemEnabled', {
      'sceneName': await _getCurrentSceneName(),
      'sceneItemId': sceneItemId,
      'sceneItemEnabled': !enabled,
    });
  }

  Future<void> setSourceVisibility(String sourceName, bool visible) async {
    final response = await sendRequest('GetSceneItemId', {
      'sceneName': await _getCurrentSceneName(),
      'sourceName': sourceName,
    });

    final sceneItemId = response['sceneItemId'] as int;

    await sendRequest('SetSceneItemEnabled', {
      'sceneName': await _getCurrentSceneName(),
      'sceneItemId': sceneItemId,
      'sceneItemEnabled': visible,
    });
  }

  Future<List<OBSSource>> getSources(String sceneName) async {
    final response = await sendRequest('GetSceneItemList', {
      'sceneName': sceneName,
    });

    final sources = response['sceneItems'] as List<dynamic>;
    return sources.map((source) => OBSSource(
      sourceName: source['sourceName'] as String,
      sourceType: source['sourceType'] as String,
      visible: source['sceneItemEnabled'] as bool,
      settings: Map<String, dynamic>.from(source['settings'] as Map? ?? {}),
    )).toList();
  }

  // Streaming control methods
  Future<void> startStreaming() async {
    await sendRequest('StartStream');
  }

  Future<void> stopStreaming() async {
    await sendRequest('StopStream');
  }

  Future<bool> isStreaming() async {
    final response = await sendRequest('GetStreamStatus');
    return response['outputActive'] as bool;
  }

  Future<void> startRecording() async {
    await sendRequest('StartRecord');
  }

  Future<void> stopRecording() async {
    await sendRequest('StopRecord');
  }

  Future<bool> isRecording() async {
    final response = await sendRequest('GetRecordStatus');
    return response['outputActive'] as bool;
  }

  // Audio control methods
  Future<void> setVolume(String sourceName, double volume) async {
    await sendRequest('SetInputVolume', {
      'inputName': sourceName,
      'inputVolumeMul': volume,
    });
  }

  Future<double> getVolume(String sourceName) async {
    final response = await sendRequest('GetInputVolume', {
      'inputName': sourceName,
    });
    return response['inputVolumeMul'] as double;
  }

  Future<void> muteSource(String sourceName) async {
    await sendRequest('SetInputMute', {
      'inputName': sourceName,
      'inputMuted': true,
    });
  }

  Future<void> unmuteSource(String sourceName) async {
    await sendRequest('SetInputMute', {
      'inputName': sourceName,
      'inputMuted': false,
    });
  }

  // Stats methods
  Future<OBSStats> getStats() async {
    final response = await sendRequest('GetStats');
    return OBSStats(
      cpuUsage: response['cpuUsage'] as double,
      memoryUsage: response['memoryUsage'] as double,
      availableDiskSpace: response['availableDiskSpace'] as double,
      activeFps: response['activeFps'] as double,
      renderTotalFrames: response['renderTotalFrames'] as int,
      renderSkippedFrames: response['renderSkippedFrames'] as int,
      outputTotalFrames: response['outputTotalFrames'] as int,
      outputSkippedFrames: response['outputSkippedFrames'] as int,
      averageFrameTime: response['averageFrameTime'] as double,
      averageRenderTime: response['averageRenderTime'] as double,
    );
  }

  Future<StreamStats> getStreamStats() async {
    final response = await sendRequest('GetStreamStatus');
    return StreamStats(
      service: response['service'] as String,
      url: response['url'] as String,
      key: response['key'] as String,
      protocol: response['protocol'] as String,
      peakBitrate: response['peakBitrate'] as int,
      averageBitrate: response['averageBitrate'] as int,
      bytesPerSec: response['bytesPerSec'] as int,
      bytesSent: response['bytesSent'] as int,
      connectTime: response['connectTime'] as int,
      streamTime: response['streamTime'] as int,
      streaming: response['outputActive'] as bool,
      recording: await isRecording(),
      previewOnly: response['previewOnly'] as bool,
      outputs: [], // Would need additional request for detailed outputs
    );
  }

  Future<String> _getCurrentSceneName() async {
    final scene = await getCurrentScene();
    return scene.sceneName;
  }
}