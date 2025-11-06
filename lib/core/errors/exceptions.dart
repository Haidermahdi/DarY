/// 💥 Exception Classes
/// Represents different types of exceptions

class AppException implements Exception {
  final String message;
  final String? code;
  
  AppException(this.message, [this.code]);
  
  @override
  String toString() => code != null ? '[$code] $message' : message;
}

// Authentication Exceptions
class AuthException extends AppException {
  AuthException(String message, [String? code]) : super(message, code);
}

// Network Exceptions
class NetworkException extends AppException {
  NetworkException(String message) : super(message);
}

class ServerException extends AppException {
  ServerException(String message, [String? code]) : super(message, code);
}

// Cache Exceptions
class CacheException extends AppException {
  CacheException(String message) : super(message);
}

// Firestore Exceptions
class FirestoreException extends AppException {
  FirestoreException(String message, [String? code]) : super(message, code);
}

// Storage Exceptions
class StorageException extends AppException {
  StorageException(String message, [String? code]) : super(message, code);
}

// Validation Exceptions
class ValidationException extends AppException {
  ValidationException(String message) : super(message);
}

