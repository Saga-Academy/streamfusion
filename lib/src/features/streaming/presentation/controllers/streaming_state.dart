import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:streaming_app/src/features/streaming/domain/entities/stream.dart';

part 'streaming_state.freezed.dart';

@freezed
class StreamingState with _$StreamingState {
  const factory StreamingState.initial() = _Initial;
  const factory StreamingState.loading() = _Loading;
  const factory StreamingState.streaming() = _Streaming;
  const factory StreamingState.stopped() = _Stopped;
  const factory StreamingState.error(String message) = _Error;
}

extension StreamingStateExtension on StreamingState {
  bool get isLoading => this is _Loading;
  bool get isStreaming => this is _Streaming;
  bool get isStopped => this is _Stopped;
  bool get hasError => this is _Error;
  
  String? get errorMessage => maybeWhen(
    error: (message) => message,
    orElse: () => null,
  );
}