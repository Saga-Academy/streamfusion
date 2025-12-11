import 'dart:async';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/core/services/network_service.dart';
import 'package:streaming_app/src/features/streaming/domain/entities/stream.dart';
import 'package:streaming_app/src/features/streaming/domain/repositories/streaming_repository.dart';

class StreamingRepositoryImpl implements StreamingRepository {
  final NetworkService _networkService;
  CameraController? _cameraController;
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  bool _isStreaming = false;
  final StreamController<dynamic> _chatController = StreamController<dynamic>.broadcast();

  StreamingRepositoryImpl({
    required NetworkService networkService,
  }) : _networkService = networkService;

  @override
  Future<Either<Failure, Stream>> createStream({
    required String title,
    String? description,
    StreamSettings? settings,
  }) async {
    try {
      final response = await _networkService.post(
        '/streams',
        data: {
          'title': title,
          'description': description,
          'settings': settings?.toJson(),
        },
      );

      if (response.statusCode == 201) {
        final stream = Stream.fromJson(response.data);
        return Right(stream);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to create stream',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(UnknownFailure('Failed to create stream: $e'));
    }
  }

  @override
  Future<Either<Failure, Stream>> getStream(String streamId) async {
    try {
      final response = await _networkService.get('/streams/$streamId');
      
      if (response.statusCode == 200) {
        final stream = Stream.fromJson(response.data);
        return Right(stream);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Stream not found',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(UnknownFailure('Failed to get stream: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Stream>>> getUserStreams() async {
    try {
      final response = await _networkService.get('/streams/user');
      
      if (response.statusCode == 200) {
        final streams = (response.data as List)
            .map((json) => Stream.fromJson(json))
            .toList();
        return Right(streams);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to get user streams',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(UnknownFailure('Failed to get user streams: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateStream({
    required String streamId,
    String? title,
    String? description,
    StreamSettings? settings,
  }) async {
    try {
      final response = await _networkService.put(
        '/streams/$streamId',
        data: {
          if (title != null) 'title': title,
          if (description != null) 'description': description,
          if (settings != null) 'settings': settings.toJson(),
        },
      );

      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to update stream',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(UnknownFailure('Failed to update stream: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteStream(String streamId) async {
    try {
      final response = await _networkService.delete('/streams/$streamId');
      
      if (response.statusCode == 200) {
        return const Right(null);
      } else {
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to delete stream',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      return Left(UnknownFailure('Failed to delete stream: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> startMobileStream({
    required String streamKey,
    required String serverUrl,
    VideoSettings? videoSettings,
    AudioSettings? audioSettings,
  }) async {
    try {
      if (_isStreaming) {
        return Left(StreamingFailure('Already streaming'));
      }

      // Initialize camera
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        return Left(CameraFailure('No camera available'));
      }

      final camera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: true,
      );

      await _cameraController!.initialize();

      // Create peer connection
      final configuration = {
        'iceServers': [],
        'sdpSemantics': 'unified-plan',
      };

      _peerConnection = await createPeerConnection(configuration);

      // Get user media
      final mediaConstraints = {
        'audio': true,
        'video': {
          'mandatory': {
            'minWidth': videoSettings?.width ?? 1280,
            'minHeight': videoSettings?.height ?? 720,
            'minFrameRate': videoSettings?.fps ?? 30,
          },
          'facingMode': 'environment',
          'optional': [],
        }
      };

      _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
      
      // Add tracks to peer connection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Create offer
      final offer = await _peerConnection!.createOffer({
        'mandatory': {
          'OfferToReceiveAudio': false,
          'OfferToReceiveVideo': false,
        },
        'optional': [],
      });

      await _peerConnection!.setLocalDescription(offer);

      // Send offer to streaming server
      final response = await _networkService.post(
        '/streams/start-mobile',
        data: {
          'stream_key': streamKey,
          'server_url': serverUrl,
          'sdp_offer': offer.sdp,
          'video_settings': videoSettings?.toJson(),
          'audio_settings': audioSettings?.toJson(),
        },
      );

      if (response.statusCode == 200) {
        final answer = RTCSessionDescription(
          response.data['sdp_answer'],
          'answer',
        );
        await _peerConnection!.setRemoteDescription(answer);
        
        _isStreaming = true;
        return const Right(null);
      } else {
        await _cleanup();
        return Left(ServerFailure(
          response.data['message'] ?? 'Failed to start stream',
          code: response.statusCode,
        ));
      }
    } catch (e) {
      await _cleanup();
      return Left(StreamingFailure('Failed to start mobile stream: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> stopMobileStream() async {
    try {
      if (!_isStreaming) {
        return const Right(null);
      }

      await _cleanup();
      _isStreaming = false;
      return const Right(null);
    } catch (e) {
      return Left(StreamingFailure('Failed to stop mobile stream: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isStreaming() async {
    return Right(_isStreaming);
  }

  @override
  Future<Either<Failure, void>> switchCamera() async {
    try {
      if (_cameraController == null || !_isStreaming) {
        return Left(StreamingFailure('Not streaming'));
      }

      final cameras = await availableCameras();
      final currentCamera = _cameraController!.description;
      
      CameraDescription? newCamera;
      if (currentCamera.lensDirection == CameraLensDirection.back) {
        newCamera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        );
      } else {
        newCamera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        );
      }

      await _cameraController!.dispose();
      
      _cameraController = CameraController(
        newCamera,
        ResolutionPreset.high,
        enableAudio: true,
      );

      await _cameraController!.initialize();
      
      return const Right(null);
    } catch (e) {
      return Left(CameraFailure('Failed to switch camera: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleFlashlight() async {
    try {
      if (_cameraController == null || !_cameraController!.value.isInitialized) {
        return Left(CameraFailure('Camera not initialized'));
      }

      if (_cameraController!.description.lensDirection != CameraLensDirection.back) {
        return Left(CameraFailure('Flash not available on front camera'));
      }

      final isFlashOn = _cameraController!.value.flashMode == FlashMode.torch;
      await _cameraController!.setFlashMode(
        isFlashOn ? FlashMode.off : FlashMode.torch,
      );
      
      return const Right(null);
    } catch (e) {
      return Left(CameraFailure('Failed to toggle flashlight: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> setZoom(double zoom) async {
    try {
      if (_cameraController == null || !_cameraController!.value.isInitialized) {
        return Left(CameraFailure('Camera not initialized'));
      }

      final maxZoom = _cameraController!.value.maxZoomLevel;
      final minZoom = _cameraController!.value.minZoomLevel;
      final clampedZoom = zoom.clamp(minZoom, maxZoom);
      
      await _cameraController!.setZoomLevel(clampedZoom);
      return const Right(null);
    } catch (e) {
      return Left(CameraFailure('Failed to set zoom: $e'));
    }
  }

  Future<void> _cleanup() async {
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
    }

    if (_localStream != null) {
      await _localStream!.dispose();
      _localStream = null;
    }

    if (_peerConnection != null) {
      await _peerConnection!.close();
      _peerConnection = null;
    }
  }

  // Rest of the methods would be implemented similarly...
  @override
  Future<Either<Failure, void>> startStream(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> stopStream(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> pauseStream(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> resumeStream(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, List<Stream>>> getLiveStreams({
    int limit = 20,
    int offset = 0,
    String? category,
    String? searchQuery,
  }) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, List<Stream>>> getTrendingStreams() async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, List<Stream>>> getFollowedStreams() async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> joinStream(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> leaveStream(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, StreamStats>> getStreamStats(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> sendChatMessage({
    required String streamId,
    required String message,
  }) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Stream<dynamic> get chatMessagesStream {
    return _chatController.stream;
  }

  @override
  Future<Either<Failure, StreamSettings>> getDefaultStreamSettings() async {
    return Right(StreamSettings());
  }

  @override
  Future<Either<Failure, void>> saveStreamSettings(StreamSettings settings) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, String>> generateStreamKey(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> regenerateStreamKey(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }

  @override
  Future<Either<Failure, void>> invalidateStreamKey(String streamId) async {
    return Left(UnknownFailure('Not implemented'));
  }
}