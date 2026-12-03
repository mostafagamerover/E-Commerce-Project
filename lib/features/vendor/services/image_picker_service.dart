import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Supported image acquisition sources for show covers.
enum ShowImageSource { gallery, camera }

/// Abstraction for picking show cover images from gallery or camera.
abstract class ImagePickerService {
  Future<String?> pickImage(ShowImageSource source);
}

/// Default [ImagePickerService] backed by the `image_picker` plugin.
class DeviceImagePickerService implements ImagePickerService {
  DeviceImagePickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(ShowImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source == ShowImageSource.gallery
            ? ImageSource.gallery
            : ImageSource.camera,
        maxWidth: 1600,
        maxHeight: 1200,
        imageQuality: 85,
      );
      return pickedFile?.path;
    } on PlatformException catch (error) {
      throw ImageSelectionException(
        error.message ?? 'Unable to access ${source.name}.',
      );
    }
  }
}

class ImageSelectionException implements Exception {
  const ImageSelectionException(this.message);

  final String message;

  @override
  String toString() => message;
}
