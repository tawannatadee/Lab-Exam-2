abstract class Failure {
  final String message;
  final String code;

  const Failure(this.message, this.code);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => message.hashCode ^ code.hashCode;

  @override
  String toString() => 'Failure: $message (Code: $code)';
}

class ServerFailure extends Failure {
  const ServerFailure(String message, [String code = 'SERVER_FAILURE'])
    : super(message, code);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(String message, [String code = 'DATABASE_FAILURE'])
    : super(message, code);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message, [String code = 'NETWORK_FAILURE'])
    : super(message, code);
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message, [String code = 'VALIDATION_FAILURE'])
    : super(message, code);
}

class CacheFailure extends Failure {
  const CacheFailure(String message, [String code = 'CACHE_FAILURE'])
    : super(message, code);
}

class MLKitFailure extends Failure {
  const MLKitFailure(String message, [String code = 'MLKIT_FAILURE'])
    : super(message, code);
}

class UnknownFailure extends Failure {
  const UnknownFailure(String message, [String code = 'UNKNOWN_FAILURE'])
    : super(message, code);
}
