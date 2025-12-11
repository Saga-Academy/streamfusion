import 'package:equatable/equatable.dart';
import 'package:streaming_app/src/features/auth/domain/entities/user.dart';

class AdminUser extends Equatable {
  final User user;
  final AdminStats stats;
  final List<AdminAction> recentActions;
  final bool isOnline;
  final DateTime? lastSeenAt;

  const AdminUser({
    required this.user,
    this.stats = const AdminStats(),
    this.recentActions = const [],
    this.isOnline = false,
    this.lastSeenAt,
  });

  @override
  List<Object?> get props => [
        user,
        stats,
        recentActions,
        isOnline,
        lastSeenAt,
      ];
}

class AdminStats extends Equatable {
  final int totalStreams;
  final int totalStreamTime;
  final int totalViewers;
  final int totalRevenue;
  final DateTime lastStreamAt;

  const AdminStats({
    this.totalStreams = 0,
    this.totalStreamTime = 0,
    this.totalViewers = 0,
    this.totalRevenue = 0,
    required this.lastStreamAt,
  });

  @override
  List<Object> get props => [
        totalStreams,
        totalStreamTime,
        totalViewers,
        totalRevenue,
        lastStreamAt,
      ];
}

class AdminAction extends Equatable {
  final String id;
  final String action;
  final DateTime timestamp;
  final String? target;
  final String? details;

  const AdminAction({
    required this.id,
    required this.action,
    required this.timestamp,
    this.target,
    this.details,
  });

  @override
  List<Object?> get props => [
        id,
        action,
        timestamp,
        target,
        details,
      ];
}