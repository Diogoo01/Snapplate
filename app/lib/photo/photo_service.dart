import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

abstract interface class PhotoService {
  /// The photo already shrunk for upload, or null if the user cancels.
  Future<Uint8List?> pick(PhotoSource source);

  /// A photo taken just before Android closed the app to free memory, if any.
  /// Throws if there was one but it could not be recovered.
  Future<Uint8List?> recoverLost();
}

/// Gallery and system camera, 1024 px and JPEG q85 (ADR-017).
class ImagePickerPhotoService implements PhotoService {
  ImagePickerPhotoService([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    return file?.readAsBytes();
  }

  @override
  Future<Uint8List?> recoverLost() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    final lost = await _picker.retrieveLostData();
    if (lost.exception case final error?) throw error;
    return lost.file?.readAsBytes();
  }
}
