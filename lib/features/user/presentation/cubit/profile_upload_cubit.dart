import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nail_it/features/user/domain/repositories/user_media_repository.dart';

part 'profile_upload_state.dart';

class ProfileUploadCubit extends Cubit<ProfileUploadState> {
  ProfileUploadCubit({
    required UserMediaRepository userMediaRepository,
    ImagePicker? imagePicker,
  })  : _repo = userMediaRepository,
        _picker = imagePicker ?? ImagePicker(),
        super(const ProfileUploadInitial());

  final UserMediaRepository _repo;
  final ImagePicker _picker;

  Future<void> pickAndUploadAvatar(String userId) async {
    if (kIsWeb) {
      emit(const ProfileUploadFailure(
        'Photo upload from gallery is not supported on web in this build.',
      ));
      emit(const ProfileUploadInitial());
      return;
    }
    emit(const ProfileUploadLoading());
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );
    if (xfile == null) {
      emit(const ProfileUploadInitial());
      return;
    }

    final name = xfile.name.isNotEmpty ? xfile.name : 'avatar.jpg';
    final result = await _repo.uploadUserFile(
      userId: userId,
      localPath: xfile.path,
      filename: name,
    );

    result.fold(
      (f) => emit(ProfileUploadFailure(f.message)),
      (fileId) => emit(ProfileUploadSuccess(fileId)),
    );
  }

  void reset() => emit(const ProfileUploadInitial());
}
