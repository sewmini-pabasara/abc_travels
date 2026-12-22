import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/utils.dart';
import '../repositories/profile_repository.dart';
import 'user_scoped_view_model.dart';

/// Outcome of trying to set a new profile photo.
class PhotoResult {
  final bool success;
  final bool cancelled;
  final String message;

  const PhotoResult.success(this.message)
      : success = true,
        cancelled = false;
  const PhotoResult.failed(this.message)
      : success = false,
        cancelled = false;
  const PhotoResult.cancelled()
      : success = false,
        cancelled = true,
        message = '';
}

/// Profile photo state: pick an image from the camera or gallery and save it.
class ProfileViewModel extends UserScopedViewModel {
  final ImagePicker _picker;

  ProfileRepository? _repo;
  StreamSubscription<String?>? _sub;

  /// Current profile photo bytes (null = show the initial letter).
  Uint8List? photo;

  /// True while a photo is being saved.
  bool busy = false;
  String busyMessage = '';

  /// Largest photo we store (bytes, before base64). The picker resizes the
  /// image, so a normal photo is far smaller than this.
  static const int maxPhotoBytes = 600 * 1024;

  ProfileViewModel(super.authState, {ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  @override
  void onUserChanged(String? uid) {
    _sub?.cancel();
    _repo = null;
    photo = null;
    notifyListeners();
    if (uid == null) return;

    _repo = ProfileRepository(uid);
    _sub = _repo!.watchPhoto().listen((b64) {
      photo = _decode(b64);
      notifyListeners();
    }, onError: (_) {
      // Keep the current photo; the profile page still works without it.
    });
  }

  Uint8List? _decode(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    try {
      return base64Decode(b64);
    } on FormatException {
      return null; // corrupted value: fall back to the initial letter
    }
  }

  void _setBusy(bool value, [String message = '']) {
    busy = value;
    busyMessage = message;
    notifyListeners();
  }

  /// Picks a photo from the camera or gallery, resizes it and saves it.
  Future<PhotoResult> pickPhoto(ImageSource source) async {
    final repo = _repo;
    if (repo == null) return const PhotoResult.failed('Please log in again.');

    XFile? file;
    try {
      file = await _picker.pickImage(
        source: source,
        maxWidth: 512, // resize: small enough for Firestore, sharp enough
        maxHeight: 512,
        imageQuality: 75,
        preferredCameraDevice: CameraDevice.front,
      );
    } on PlatformException {
      return PhotoResult.failed(source == ImageSource.camera
          ? 'Could not open the camera.'
          : 'Could not open your gallery.');
    }
    if (file == null) return const PhotoResult.cancelled();

    _setBusy(true, 'Saving your photo...');
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length > maxPhotoBytes) {
        return const PhotoResult.failed(
            'This image is too large. Please choose a smaller photo.');
      }

      photo = bytes; // show it straight away (optimistic update)
      await queued(repo.savePhoto(base64Encode(bytes)));
      return const PhotoResult.success('Profile photo updated');
    } catch (_) {
      return const PhotoResult.failed(
          'Could not save the photo. Please try again.');
    } finally {
      _setBusy(false);
    }
  }

  Future<PhotoResult> removePhoto() async {
    final repo = _repo;
    if (repo == null) return const PhotoResult.failed('Please log in again.');
    try {
      photo = null;
      notifyListeners();
      await queued(repo.removePhoto());
      return const PhotoResult.success('Profile photo removed');
    } catch (_) {
      return const PhotoResult.failed('Could not remove the photo.');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}