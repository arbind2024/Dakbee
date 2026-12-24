import 'package:image_picker/image_picker.dart';

class ProfilePhotoPickerHelper {
  static const allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  /// Picks up to [remaining] photos. Uses single picker when only 1 slot left
  /// because pickMultiImage requires limit >= 2.
  static Future<List<XFile>> pickImages({
    required ImagePicker picker,
    required int remaining,
    int imageQuality = 85,
  }) async {
    if (remaining <= 0) return [];

    if (remaining == 1) {
      final single = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: imageQuality,
      );
      return single != null ? [single] : [];
    }

    return picker.pickMultiImage(imageQuality: imageQuality, limit: remaining);
  }

  static bool isValidImagePath(String path) {
    final extension = path.split('.').last.toLowerCase();
    return allowedExtensions.contains(extension);
  }
}
