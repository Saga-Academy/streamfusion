import 'package:dartz/dartz.dart';
import 'package:streaming_app/src/core/errors/failure.dart';
import 'package:streaming_app/src/features/admin_dashboard/domain/entities/admin_stream.dart';
import 'package:streaming_app/src/features/admin_dashboard/domain/entities/admin_user.dart';

abstract class AdminRepository {
  // User management
  Future<Either<Failure, List<AdminUser>>> getAllUsers({
    int limit = 20,
    int offset = 0,
    String? searchQuery,
    UserRole? role,
  });

  Future<Either<Failure, AdminUser>> getUser(String userId);

  Future<Either<Failure, void>> updateUserRole(String userId, UserRole role);

  Future<Either<Failure, void>> suspendUser(String userId, String reason);

  Future<Either<Failure, void>> unsuspendUser(String userId);

  Future<Either<Failure, void>> deleteUser(String userId);

  // Stream management
  Future<Either<Failure, List<AdminStream>>> getAllStreams({
    int limit = 20,
    int offset = 0,
    StreamStatus? status,
    bool? isLive,
  });

  Future<Either<Failure, AdminStream>> getStream(String streamId);

  Future<Either<Failure, void>> forceStopStream(String streamId);

  Future<Either<Failure, void>> featureStream(String streamId);

  Future<Either<Failure, void>> unfeatureStream(String streamId);

  Future<Either<Failure, void>> restrictStream(String streamId, String reason);

  Future<Either<Failure, void>> unrestrictStream(String streamId);

  // Moderation
  Future<Either<Failure, void>> reportStreamViolation({
    required String streamId,
    required ViolationType type,
    required String reason,
    String? reporterId,
  });

  Future<Either<Failure, List<StreamViolation>>> getStreamViolations(String streamId);

  Future<Either<Failure, void>> resolveViolation(String violationId);

  // Analytics
  Future<Either<Failure, AdminDashboardStats>> getDashboardStats();

  Future<Either<Failure, List<StreamMetrics>>> getTopStreams({
    DateTime? from,
    DateTime? to,
    int limit = 10,
  });

  Future<Either<Failure, List<UserGrowthData>>> getUserGrowthData({
    DateTime? from,
    DateTime? to,
  });

  // System management
  Future<Either<Failure, SystemHealth>> getSystemHealth();

  Future<Either<Failure, void>> broadcastSystemMessage(String message);
}

class AdminDashboardStats extends Equatable {
  final int totalUsers;
  final int activeUsers;
  final int totalStreams;
  final int liveStreams;
  final int totalStreamTime;
  final double totalRevenue;
  final int reportedViolations;
  final double systemUptime;

  const AdminDashboardStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalStreams,
    required this.liveStreams,
    required this.totalStreamTime,
    required this.totalRevenue,
    required this.reportedViolations,
    required this.systemUptime,
  });

  @override
  List<Object> get props => [
        totalUsers,
        activeUsers,
        totalStreams,
        liveStreams,
        totalStreamTime,
        totalRevenue,
        reportedViolations,
        systemUptime,
      ];
}

class UserGrowthData extends Equatable {
  final DateTime date;
  final int newUsers;
  final int activeUsers;
  final int totalUsers;

  const UserGrowthData({
    required this.date,
    required this.newUsers,
    required this.activeUsers,
    required this.totalUsers,
  });

  @override
  List<Object> get props => [date, newUsers, activeUsers, totalUsers];
}

class SystemHealth extends Equatable {
  final double cpuUsage;
  final double memoryUsage;
  final double diskUsage;
  final int activeConnections;
  final double averageResponseTime;
  final List<String> warnings;

  const SystemHealth({
    required this.cpuUsage,
    required this.memoryUsage,
    required this.diskUsage,
    required this.activeConnections,
    required this.averageResponseTime,
    this.warnings = const [],
  });

  @override
  List<Object> get props => [
        cpuUsage,
        memoryUsage,
        diskUsage,
        activeConnections,
        averageResponseTime,
        warnings,
      ];
}