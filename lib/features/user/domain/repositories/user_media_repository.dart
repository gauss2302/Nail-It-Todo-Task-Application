import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/error/failure.dart';

/// User-owned files in Appwrite Storage (e.g. profile photo).
abstract class UserMediaRepository {
  /// Uploads a file to the user uploads bucket with user-scoped permissions.
  Future<Either<Failure, String>> uploadUserFile({
    required String userId,
    required String localPath,
    required String filename,
  });
}
