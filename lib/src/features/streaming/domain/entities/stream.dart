import 'package:equatable/equatable.dart';
import 'package:streaming_app/src/features/auth/domain/entities/user.dart';

class Stream extends Equatable {
  final String id;
  final String title;
  final String? description;
  final User streamer;
  final StreamStatus status;
  final StreamType type;
  final String? thumbnailUrl;
  final String? streamKey;
  final String? serverUrl;
  final StreamSettings settings;
  final StreamStats stats;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final List<StreamViewer> viewers;

  const Stream({
    required this.id,
    required this.title,
    this.description,
    required this.streamer,
    this.status = StreamStatus.offline,
    this.type = StreamType.live,
    this.thumbnailUrl,
    this.streamKey,
    this.serverUrl,
    this.settings = const StreamSettings(),
    this.stats = const StreamStats(),
    required this.createdAt,
    this.startedAt,
    this.endedAt,
    this.viewers = const [],
  });

  Stream copyWith({
    String? id,
    String? title,
    String? description,
    User? streamer,
    StreamStatus? status,
    StreamType? type,
    String? thumbnailUrl,
    String? streamKey,
    String? serverUrl,
    StreamSettings? settings,
    StreamStats? stats,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? endedAt,
    List<StreamViewer>? viewers,
  }) {
    return Stream(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      streamer: streamer ?? this.streamer,
      status: status ?? this.status,
      type: type ?? this.type,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      streamKey: streamKey ?? this.streamKey,
      serverUrl: serverUrl ?? this.serverUrl,
      settings: settings ?? this.settings,
      stats: stats ?? this.stats,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      viewers: viewers ?? this.viewers,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        streamer,
        status,
        type,
        thumbnailUrl,
        streamKey,
        serverUrl,
        settings,
        stats,
        createdAt,
        startedAt,
        endedAt,
        viewers,
      ];
}

enum StreamStatus {
  offline,
  live,
  recording,
  paused,
  error,
}

enum StreamType {
  live,
  vod,
  premiere,
}

class StreamSettings extends Equatable {
  final VideoSettings video;
  final AudioSettings audio;
  final bool enableChat;
  final bool enableDvr;
  final int maxViewers;
  final List<String> tags;
  final String category;

  const StreamSettings({
    this.video = const VideoSettings(),
    this.audio = const AudioSettings(),
    this.enableChat = true,
    this.enableDvr = true,
    this.maxViewers = 1000,
    this.tags = const [],
    this.category = 'General',
  });

  @override
  List<Object> get props => [
        video,
        audio,
        enableChat,
        enableDvr,
        maxViewers,
        tags,
        category,
      ];
}

class VideoSettings extends Equatable {
  final int width;
  final int height;
  final int fps;
  final int bitrate;
  final String encoder;
  final String preset;

  const VideoSettings({
    this.width = 1920,
    this.height = 1080,
    this.fps = 30,
    this.bitrate = 6000,
    this.encoder = 'H.264',
    this.preset = 'fast',
  });

  @override
  List<Object> get props => [width, height, fps, bitrate, encoder, preset];
}

class AudioSettings extends Equatable {
  final int sampleRate;
  final int channels;
  final int bitrate;
  final String encoder;

  const AudioSettings({
    this.sampleRate = 48000,
    this.channels = 2,
    this.bitrate = 160,
    this.encoder = 'AAC',
  });

  @override
  List<Object> get props => [sampleRate, channels, bitrate, encoder];
}

class StreamStats extends Equatable {
  final int viewerCount;
  final int maxViewerCount;
  final int chatMessageCount;
  final Duration duration;
  final double bitrate;
  final double fps;
  final int droppedFrames;
  final double cpuUsage;

  const StreamStats({
    this.viewerCount = 0,
    this.maxViewerCount = 0,
    this.chatMessageCount = 0,
    this.duration = Duration.zero,
    this.bitrate = 0,
    this.fps = 0,
    this.droppedFrames = 0,
    this.cpuUsage = 0,
  });

  StreamStats copyWith({
    int? viewerCount,
    int? maxViewerCount,
    int? chatMessageCount,
    Duration? duration,
    double? bitrate,
    double? fps,
    int? droppedFrames,
    double? cpuUsage,
  }) {
    return StreamStats(
      viewerCount: viewerCount ?? this.viewerCount,
      maxViewerCount: maxViewerCount ?? this.maxViewerCount,
      chatMessageCount: chatMessageCount ?? this.chatMessageCount,
      duration: duration ?? this.duration,
      bitrate: bitrate ?? this.bitrate,
      fps: fps ?? this.fps,
      droppedFrames: droppedFrames ?? this.droppedFrames,
      cpuUsage: cpuUsage ?? this.cpuUsage,
    );
  }

  @override
  List<Object> get props => [
        viewerCount,
        maxViewerCount,
        chatMessageCount,
        duration,
        bitrate,
        fps,
        droppedFrames,
        cpuUsage,
      ];
}

class StreamViewer extends Equatable {
  final String id;
  final String? username;
  final String? avatarUrl;
  final DateTime joinedAt;
  final bool isModerator;

  const StreamViewer({
    required this.id,
    this.username,
    this.avatarUrl,
    required this.joinedAt,
    this.isModerator = false,
  });

  @override
  List<Object?> get props => [
        id,
        username,
        avatarUrl,
        joinedAt,
        isModerator,
      ];
}