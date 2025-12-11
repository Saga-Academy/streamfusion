import 'package:equatable/equatable.dart';
import 'package:streaming_app/src/features/streaming/domain/entities/stream.dart';

class AdminStream extends Equatable {
  final Stream stream;
  final StreamModeration moderation;
  final StreamMetrics metrics;
  final List<StreamViolation> violations;

  const AdminStream({
    required this.stream,
    this.moderation = const StreamModeration(),
    this.metrics = const StreamMetrics(),
    this.violations = const [],
  });

  @override
  List<Object> get props => [
        stream,
        moderation,
        metrics,
        violations,
      ];
}

class StreamModeration extends Equatable {
  final bool isFeatured;
  final bool isPromoted;
  final bool isRestricted;
  final String? restrictionReason;
  final DateTime? restrictedAt;
  final String? restrictedBy;

  const StreamModeration({
    this.isFeatured = false,
    this.isPromoted = false,
    this.isRestricted = false,
    this.restrictionReason,
    this.restrictedAt,
    this.restrictedBy,
  });

  @override
  List<Object?> get props => [
        isFeatured,
        isPromoted,
        isRestricted,
        restrictionReason,
        restrictedAt,
        restrictedBy,
      ];
}

class StreamMetrics extends Equatable {
  final int peakConcurrentViewers;
  final int totalUniqueViewers;
  final int totalChatMessages;
  final int totalReactions;
  final double averageWatchTime;
  final List<String> topCountries;

  const StreamMetrics({
    this.peakConcurrentViewers = 0,
    this.totalUniqueViewers = 0,
    this.totalChatMessages = 0,
    this.totalReactions = 0,
    this.averageWatchTime = 0,
    this.topCountries = const [],
  });

  @override
  List<Object> get props => [
        peakConcurrentViewers,
        totalUniqueViewers,
        totalChatMessages,
        totalReactions,
        averageWatchTime,
        topCountries,
      ];
}

class StreamViolation extends Equatable {
  final String id;
  final ViolationType type;
  final String reason;
  final DateTime timestamp;
  final String? reporterId;
  final bool isResolved;

  const StreamViolation({
    required this.id,
    required this.type,
    required this.reason,
    required this.timestamp,
    this.reporterId,
    this.isResolved = false,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        reason,
        timestamp,
        reporterId,
        isResolved,
      ];
}

enum ViolationType {
  copyright,
  inappropriateContent,
  harassment,
  spam,
  hateSpeech,
  violence,
  other,
}

extension ViolationTypeExtension on ViolationType {
  String get displayName {
    switch (this) {
      case ViolationType.copyright:
        return 'Copyright Infringement';
      case ViolationType.inappropriateContent:
        return 'Inappropriate Content';
      case ViolationType.harassment:
        return 'Harassment';
      case ViolationType.spam:
        return 'Spam';
      case ViolationType.hateSpeech:
        return 'Hate Speech';
      case ViolationType.violence:
        return 'Violent Content';
      case ViolationType.other:
        return 'Other Violation';
    }
  }

  String get description {
    switch (this) {
      case ViolationType.copyright:
        return 'Unauthorized use of copyrighted material';
      case ViolationType.inappropriateContent:
        return 'Content that violates community guidelines';
      case ViolationType.harassment:
        return 'Targeting and harassing other users';
      case ViolationType.spam:
        return 'Excessive or irrelevant content';
      case ViolationType.hateSpeech:
        return 'Discriminatory or hateful language';
      case ViolationType.violence:
        return 'Graphic violent content';
      case ViolationType.other:
        return 'Other policy violation';
    }
  }
}