abstract class AppException implements Exception {
  final String message;
  final String code;
  
  const AppException(this.message, this.code);
  
  @override
  String toString() => 'AppException: $message (Code: $code)';
}

class ServerException extends AppException {
  const ServerException(String message, [String code = 'SERVER_ERROR'])
      : super(message, code);
}

class DatabaseException extends AppException {
  const DatabaseException(String message, [String code = 'DATABASE_ERROR'])
      : super(message, code);
}

class NetworkException extends AppException {
  const NetworkException(String message, [String code = 'NETWORK_ERROR'])
      : super(message, code);
}

class ValidationException extends AppException {
  const ValidationException(String message, [String code = 'VALIDATION_ERROR'])
      : super(message, code);
}

class CacheException extends AppException {
  const CacheException(String message, [String code = 'CACHE_ERROR'])
      : super(message, code);
}

class MLKitException extends AppException {
  const MLKitException(String message, [String code = 'MLKIT_ERROR'])
      : super(message, code);
}
