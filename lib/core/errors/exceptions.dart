/// 💥 Exception Classes
/// Represents different types of exceptions
library;

class AppException implements Exception {
  final String message;
  final String? code;
  
  AppException(this.message, [this.code]);
  
  @override
  String toString() => code != null ? '[$code] $message' : message;
}

// Authentication Exceptions
class AuthException extends AppException {
  AuthException(super.message, [super.code]);
}

// Network Exceptions
class NetworkException extends AppException {
  NetworkException(super.message);
}

class ServerException extends AppException {
  ServerException(super.message, [super.code]);
}

// Cache Exceptions
class CacheException extends AppException {
  CacheException(super.message);
}

// Firestore Exceptions
class FirestoreException extends AppException {
  FirestoreException(super.message, [super.code]);
}

// Storage Exceptions
class StorageException extends AppException {
  StorageException(super.message, [super.code]);
}

// Validation Exceptions
class ValidationException extends AppException {
  ValidationException(super.message);
}

