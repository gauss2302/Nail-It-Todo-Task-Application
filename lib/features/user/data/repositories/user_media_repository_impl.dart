import 'package:appwrite/appwrite.dart';
import 'package:appwrite/id.dart';
import 'package:appwrite/models.dart' as models;
import 'package:appwrite/permission.dart';
import 'package:appwrite/role.dart';
import 'package:fpdart/fpdart.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/error/exception.dart';
import 'package:nail_it/core/error/failure.dart';
import 'package:nail_it/core/services/storage_service.dart';
import 'package:nail_it/features/user/domain/repositories/user_media_repository.dart';

class UserMediaRepositoryImpl implements UserMediaRepository {
  UserMediaRepositoryImpl({required StorageService storage}) : _storage = storage;

  final StorageService _storage;

  @override
  Future<Either<Failure, String>> uploadUserFile({
    required String userId,
    required String localPath,
    required String filename,
  }) async {
    try {
      final fileId = ID.unique();
      final models.File file = await _storage.createFile(
        bucketId: AppConfig.storageBucketUserUploads,
        fileId: fileId,
        file: InputFile(path: localPath, filename: filename),
        permissions: [
          Permission.read(Role.user(userId)),
          Permission.update(Role.user(userId)),
        ],
      );
      return Right(file.$id);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
