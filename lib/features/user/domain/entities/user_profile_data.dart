import 'package:equatable/equatable.dart';

/// Fields stored in Appwrite `users` collection (beyond auth account).
class UserProfileData extends Equatable {
  const UserProfileData({
    this.avatarFileId,
    this.displayName,
  });

  final String? avatarFileId;
  final String? displayName;

  @override
  List<Object?> get props => [avatarFileId, displayName];
}
