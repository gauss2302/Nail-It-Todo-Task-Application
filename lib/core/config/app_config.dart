import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime configuration loaded from `.env` (see `.env.example`).
class AppConfig {
  AppConfig._();

  static String get appwriteEndpoint =>
      dotenv.env['APPWRITE_ENDPOINT']?.trim() ?? '';

  static String get appwriteProjectId =>
      dotenv.env['APPWRITE_PROJECT_ID']?.trim() ?? '';

  static String get appwriteDatabaseId =>
      dotenv.env['APPWRITE_DATABASE_ID']?.trim() ?? '';

  static String get collectionUsers =>
      dotenv.env['APPWRITE_COLLECTION_USERS']?.trim() ?? 'users';

  static String get collectionSubscriptions =>
      dotenv.env['APPWRITE_COLLECTION_SUBSCRIPTIONS']?.trim() ??
      'subscriptions';

  static String get collectionAnalyticsEvents =>
      dotenv.env['APPWRITE_COLLECTION_ANALYTICS_EVENTS']?.trim() ??
      'analytics_events';

  static String get storageBucketUserUploads =>
      dotenv.env['APPWRITE_BUCKET_USER_UPLOADS']?.trim() ?? 'user_uploads';

  static String get jwtDurationSeconds =>
      dotenv.env['APPWRITE_JWT_DURATION_SECONDS']?.trim() ?? '3600';

  static int get jwtDuration =>
      int.tryParse(jwtDurationSeconds) ?? 3600;

  static bool get isConfigured =>
      appwriteEndpoint.isNotEmpty && appwriteProjectId.isNotEmpty;
}
