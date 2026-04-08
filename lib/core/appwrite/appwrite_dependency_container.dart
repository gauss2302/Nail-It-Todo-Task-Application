import 'package:appwrite/appwrite.dart';
import 'package:nail_it/core/config/app_config.dart';

/// Holds a single configured [Client] and derived Appwrite services.
///
/// Register as a lazy singleton in GetIt after [AppConfig] is loaded.
class AppwriteDependencyContainer {
  AppwriteDependencyContainer({
    required this.client,
    required this.account,
    required this.databases,
    required this.storage,
  });

  final Client client;
  final Account account;
  final Databases databases;
  final Storage storage;

  factory AppwriteDependencyContainer.fromConfig() {
    if (!AppConfig.isConfigured) {
      throw StateError(
        'Appwrite is not configured. Set APPWRITE_ENDPOINT and APPWRITE_PROJECT_ID in .env',
      );
    }
    final client = Client()
        .setEndpoint(AppConfig.appwriteEndpoint)
        .setProject(AppConfig.appwriteProjectId);
    return AppwriteDependencyContainer(
      client: client,
      account: Account(client),
      databases: Databases(client),
      storage: Storage(client),
    );
  }
}
