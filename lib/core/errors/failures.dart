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
  const AuthFailure([super.message = 'خطأ في المصادقة']);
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
  const NetworkFailure([super.message = 'خطأ في الاتصال بالإنترنت']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'خطأ في الخادم']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super('انتهت مهلة الاتصال');
}

// Data Failures
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'خطأ في قراءة البيانات المحفوظة']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'البيانات غير موجودة']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'خطأ في التحقق من البيانات']);
}

// Permission Failures
class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure([super.message = 'تم رفض الإذن']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure()
      : super('غير مصرح لك بهذا الإجراء');
}

// Storage Failures
class StorageFailure extends Failure {
  const StorageFailure([super.message = 'خطأ في التخزين']);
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
  const UnknownFailure([super.message = 'حدث خطأ غير متوقع']);
}

