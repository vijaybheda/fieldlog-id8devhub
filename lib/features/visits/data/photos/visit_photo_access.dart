import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum PhotoAccessStatus { granted, denied, blocked }

sealed class PhotoPickResult {
  const PhotoPickResult();
}

final class PhotoPicked extends PhotoPickResult {
  const PhotoPicked(this.path);

  final String path;
}

final class PhotoPickCancelled extends PhotoPickResult {
  const PhotoPickCancelled();
}

final class PhotoPickDenied extends PhotoPickResult {
  const PhotoPickDenied({required this.blocked});

  final bool blocked;
}

final class PhotoPickFailed extends PhotoPickResult {
  const PhotoPickFailed();
}

class VisitPhotoAccess {
  VisitPhotoAccess({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PhotoAccessStatus> requestCamera() async {
    final current = await Permission.camera.status;
    if (current.isGranted) {
      return PhotoAccessStatus.granted;
    }
    if (current.isPermanentlyDenied || current.isRestricted) {
      return PhotoAccessStatus.blocked;
    }
    return _mapStatus(await Permission.camera.request());
  }

  Future<PhotoPickResult> pick(ImageSource source) async {
    if (source == ImageSource.camera) {
      final access = await requestCamera();
      if (access == PhotoAccessStatus.denied) {
        return const PhotoPickDenied(blocked: false);
      }
      if (access == PhotoAccessStatus.blocked) {
        return const PhotoPickDenied(blocked: true);
      }
    }

    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1280,
        requestFullMetadata: false,
      );
      if (file == null) {
        return const PhotoPickCancelled();
      }
      return PhotoPicked(file.path);
    } on PlatformException catch (error) {
      if (error.code == 'camera_access_denied' ||
          error.code == 'photo_access_denied') {
        return const PhotoPickDenied(blocked: true);
      }
      return const PhotoPickFailed();
    }
  }

  Future<PhotoPickResult> retrieveLost() async {
    try {
      final lost = await _picker.retrieveLostData();
      if (lost.isEmpty) {
        return const PhotoPickCancelled();
      }
      final file = lost.file;
      if (file != null) {
        return PhotoPicked(file.path);
      }
      if (lost.exception != null) {
        return const PhotoPickFailed();
      }
      return const PhotoPickCancelled();
    } on Object {
      // iOS image_picker does not implement lost-data recovery.
      return const PhotoPickCancelled();
    }
  }

  PhotoAccessStatus _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return PhotoAccessStatus.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return PhotoAccessStatus.blocked;
    }
    return PhotoAccessStatus.denied;
  }
}
