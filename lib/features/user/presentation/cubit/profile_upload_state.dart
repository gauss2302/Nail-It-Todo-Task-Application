part of 'profile_upload_cubit.dart';

sealed class ProfileUploadState extends Equatable {
  const ProfileUploadState();

  @override
  List<Object?> get props => [];
}

class ProfileUploadInitial extends ProfileUploadState {
  const ProfileUploadInitial();
}

class ProfileUploadLoading extends ProfileUploadState {
  const ProfileUploadLoading();
}

class ProfileUploadSuccess extends ProfileUploadState {
  const ProfileUploadSuccess(this.fileId);

  final String fileId;

  @override
  List<Object?> get props => [fileId];
}

class ProfileUploadFailure extends ProfileUploadState {
  const ProfileUploadFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
