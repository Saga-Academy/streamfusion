import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class ServerFailure extends Failure {
  const ServerFailure(String message, {int? code}) : super(message, code: code);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}

class AuthenticationFailure extends Failure {
  const AuthenticationFailure(String message) : super(message);
}

class AuthorizationFailure extends Failure {
  const AuthorizationFailure(String message) : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

class OBSConnectionFailure extends Failure {
  const OBSConnectionFailure(String message) : super(message);
}

class OBSAuthenticationFailure extends Failure {
  const OBSAuthenticationFailure(String message) : super(message);
}

class StreamingFailure extends Failure {
  const StreamingFailure(String message) : super(message);
}

class CameraFailure extends Failure {
  const CameraFailure(String message) : super(message);
}

class MicrophoneFailure extends Failure {
  const MicrophoneFailure(String message) : super(message);
}

class StorageFailure extends Failure {
  const StorageFailure(String message) : super(message);
}

class UnknownFailure extends Failure {
  const UnknownFailure(String message) : super(message);
}