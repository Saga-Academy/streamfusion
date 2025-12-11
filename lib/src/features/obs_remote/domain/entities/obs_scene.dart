import 'package:equatable/equatable.dart';

class OBSScene extends Equatable {
  final String sceneName;
  final int sceneIndex;
  final List<OBSSource> sources;

  const OBSScene({
    required this.sceneName,
    required this.sceneIndex,
    this.sources = const [],
  });

  @override
  List<Object> get props => [sceneName, sceneIndex, sources];
}

class OBSSource extends Equatable {
  final String sourceName;
  final String sourceType;
  final bool visible;
  final Map<String, dynamic> settings;

  const OBSSource({
    required this.sourceName,
    required this.sourceType,
    this.visible = true,
    this.settings = const {},
  });

  @override
  List<Object> get props => [sourceName, sourceType, visible, settings];
}