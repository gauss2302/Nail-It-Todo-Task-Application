import 'package:appwrite/appwrite.dart';
import 'package:nail_it/core/error/exception.dart';

/// Maps [AppwriteException] (and generic errors) to domain-friendly [Exception]s.
Exception mapAppwriteException(Object error, [StackTrace? stackTrace]) {
  if (error is AppwriteException) {
    final code = error.code;
    final message = error.message ?? 'Request failed';
    switch (code) {
      case 401:
        return UnauthorizedException(message: message);
      case 403:
        return ForbiddenException(message: message);
      case 404:
        return NotFoundException(message: message);
      case 409:
        return ConflictException(message: message);
      case 400:
        return BadRequestException(message: message);
      default:
        if (code != null && code >= 500) {
          return ServerException(message: message);
        }
        return ServerException(message: message);
    }
  }
  return ServerException(message: error.toString());
}
