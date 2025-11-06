import 'package:equatable/equatable.dart';

/// ⚠️ Failure Classes
/// Represents different types of failures in the app

abstract class Failure extends Equatable {
  final String message;
  
  const Failure(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Authentication Failures
class AuthFailure extends Failure {
  const AuthFailure([String message = 'خطأ في المصادقة'])
      : super(message);
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
      : super('البريد الإلكتروني أو كلمة المرور غير صحيحة');
}

class UserNotFoundFailure extends AuthFailure {
  const UserNotFoundFailure()
      : super('المستخدم غير موجود');
}

class EmailAlreadyInUseFailure extends AuthFailure {
  const EmailAlreadyInUseFailure()
      : super('البريد الإلكتروني مستخدم بالفعل');
}

class WeakPasswordFailure extends AuthFailure {
  const WeakPasswordFailure()
      : super('كلمة المرور ضعيفة جداً');
}

// Network Failures
class NetworkFailure extends Failure {
  const NetworkFailure([String message = 'خطأ في الاتصال بالإنترنت'])
      : super(message);
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'خطأ في الخادم'])
      : super(message);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super('انتهت مهلة الاتصال');
}

// Data Failures
class CacheFailure extends Failure {
  const CacheFailure([String message = 'خطأ في قراءة البيانات المحفوظة'])
      : super(message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([String message = 'البيانات غير موجودة'])
      : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure([String message = 'خطأ في التحقق من البيانات'])
      : super(message);
}

// Permission Failures
class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure([String message = 'تم رفض الإذن'])
      : super(message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure()
      : super('غير مصرح لك بهذا الإجراء');
}

// Storage Failures
class StorageFailure extends Failure {
  const StorageFailure([String message = 'خطأ في التخزين'])
      : super(message);
}

class UploadFailure extends StorageFailure {
  const UploadFailure()
      : super('فشل رفع الملف');
}

class DownloadFailure extends StorageFailure {
  const DownloadFailure()
      : super('فشل تحميل الملف');
}

// Unknown Failure
class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'حدث خطأ غير متوقع'])
      : super(message);
}

