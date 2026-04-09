import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:nail_it/core/config/app_config.dart';
import 'package:nail_it/core/di/injection_container.dart';
import 'package:nail_it/core/services/storage_service.dart';
import 'package:nail_it/core/theme/app_colors.dart';

/// Displays initials or loads avatar from Appwrite Storage when [avatarFileId] is set.
class ProfileAvatar extends StatefulWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    required this.username,
    this.avatarFileId,
    this.radius = 40,
  });

  final String name;
  final String username;
  final String? avatarFileId;
  final double radius;

  @override
  State<ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<ProfileAvatar> {
  Future<Uint8List?>? _load;

  @override
  void didUpdateWidget(covariant ProfileAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.avatarFileId != widget.avatarFileId) {
      _load = _fetch();
    }
  }

  @override
  void initState() {
    super.initState();
    _load = _fetch();
  }

  Future<Uint8List?> _fetch() async {
    final id = widget.avatarFileId;
    if (id == null || id.isEmpty) return null;
    try {
      final storage = sl<StorageService>();
      return storage.getFilePreview(
        bucketId: AppConfig.storageBucketUserUploads,
        fileId: id,
        width: (widget.radius * 4).round(),
        height: (widget.radius * 4).round(),
      );
    } catch (_) {
      return null;
    }
  }

  String get _initial {
    final n = widget.name.trim();
    if (n.isNotEmpty) return n[0].toUpperCase();
    final u = widget.username.trim();
    if (u.isNotEmpty) return u[0].toUpperCase();
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _load,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        return CircleAvatar(
          radius: widget.radius,
          backgroundColor: AppColors.teal.withOpacity(0.2),
          foregroundImage:
              bytes != null && bytes.isNotEmpty ? MemoryImage(bytes) : null,
          child: bytes == null || bytes.isEmpty
              ? Text(
                  _initial,
                  style: TextStyle(
                    fontSize: widget.radius * 0.75,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                )
              : null,
        );
      },
    );
  }
}
