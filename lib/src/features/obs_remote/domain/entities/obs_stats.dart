import 'package:equatable/equatable.dart';

class OBSStats extends Equatable {
  final double cpuUsage;
  final double memoryUsage;
  final double availableDiskSpace;
  final double activeFps;
  final int renderTotalFrames;
  final int renderSkippedFrames;
  final int outputTotalFrames;
  final int outputSkippedFrames;
  final double averageFrameTime;
  final double averageRenderTime;

  const OBSStats({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.availableDiskSpace,
    required this.activeFps,
    required this.renderTotalFrames,
    required this.renderSkippedFrames,
    required this.outputTotalFrames,
    required this.outputSkippedFrames,
    required this.averageFrameTime,
    required this.averageRenderTime,
  });

  double get renderSkipPercentage {
    if (renderTotalFrames == 0) return 0;
    return (renderSkippedFrames / renderTotalFrames) * 100;
  }

  double get outputSkipPercentage {
    if (outputTotalFrames == 0) return 0;
    return (outputSkippedFrames / outputTotalFrames) * 100;
  }

  @override
  List<Object> get props => [
        cpuUsage,
        memoryUsage,
        availableDiskSpace,
        activeFps,
        renderTotalFrames,
        renderSkippedFrames,
        outputTotalFrames,
        outputSkippedFrames,
        averageFrameTime,
        averageRenderTime,
      ];
}

class StreamStats extends Equatable {
  final String service;
  final String url;
  final String key;
  final String protocol;
  final int peakBitrate;
  final int averageBitrate;
  final int bytesPerSec;
  final int bytesSent;
  final int connectTime;
  final int streamTime;
  final bool streaming;
  final bool recording;
  final bool previewOnly;
  final List<StreamOutput> outputs;

  const StreamStats({
    required this.service,
    required this.url,
    required this.key,
    required this.protocol,
    required this.peakBitrate,
    required this.averageBitrate,
    required this.bytesPerSec,
    required this.bytesSent,
    required this.connectTime,
    required this.streamTime,
    required this.streaming,
    required this.recording,
    required this.previewOnly,
    this.outputs = const [],
  });

  @override
  List<Object> get props => [
        service,
        url,
        key,
        protocol,
        peakBitrate,
        averageBitrate,
        bytesPerSec,
        bytesSent,
        connectTime,
        streamTime,
        streaming,
        recording,
        previewOnly,
        outputs,
      ];
}

class StreamOutput extends Equatable {
  final String name;
  final bool active;
  final int bytesSent;
  final int bytesPerSec;
  final int totalFrames;
  final int droppedFrames;

  const StreamOutput({
    required this.name,
    required this.active,
    required this.bytesSent,
    required this.bytesPerSec,
    required this.totalFrames,
    required this.droppedFrames,
  });

  double get droppedFramePercentage {
    if (totalFrames == 0) return 0;
    return (droppedFrames / totalFrames) * 100;
  }

  @override
  List<Object> get props => [
        name,
        active,
        bytesSent,
        bytesPerSec,
        totalFrames,
        droppedFrames,
      ];
}