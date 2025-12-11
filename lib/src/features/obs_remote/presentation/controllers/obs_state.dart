import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_scene.dart';
import 'package:streaming_app/src/features/obs_remote/domain/entities/obs_stats.dart';

part 'obs_state.freezed.dart';

@freezed
class OBSState with _$OBSState {
  const factory OBSState.initial() = OBSStateInitial;
  const factory OBSState.connecting() = OBSStateConnecting;
  const factory OBSState.connected({
    @Default([]) List<OBSScene> scenes,
    String? currentScene,
    @Default(false) bool isStreaming,
    @Default(false) bool isRecording,
    OBSStats? stats,
    StreamStats? streamStats,
    @Default(false) bool isLoadingScenes,
  }) = OBSStateConnected;
  const factory OBSState.disconnected() = OBSStateDisconnected;
  const factory OBSState.error(String message) = OBSStateError;
}

extension OBSStateExtension on OBSState {
  bool get isConnected => this is OBSStateConnected;
  bool get isConnecting => this is OBSStateConnecting;
  bool get isDisconnected => this is OBSStateDisconnected;
  bool get hasError => this is OBSStateError;
  
  OBSStateConnected? get asConnected => this is OBSStateConnected 
      ? this as OBSStateConnected 
      : null;
  
  String? get errorMessage => maybeWhen(
    error: (message) => message,
    orElse: () => null,
  );
}