import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String username;
  final String email;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Appwrite Storage file id in the user uploads bucket (profile photo).
  final String? avatarFileId;

  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.avatarFileId,
  });

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        name,
        createdAt,
        updatedAt,
        avatarFileId,
      ];
}
