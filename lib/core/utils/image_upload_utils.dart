import 'dart:io';

/// Formats image acceptés à l'upload (`POST /api/media`).
abstract final class ImageUploadUtils {
  ImageUploadUtils._();

  static const allowedExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'heic',
    'heif',
  };

  static const formatsLabel = 'JPEG, PNG, WebP, GIF, HEIC';

  static String? extensionOf(File file) {
    final name = file.path.split(Platform.pathSeparator).last.toLowerCase();
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return null;
    return name.substring(dot + 1);
  }

  static bool isAllowed(File file) {
    final ext = extensionOf(file);
    return ext != null && allowedExtensions.contains(ext);
  }

  static String mimeTypeFor(File file) {
    switch (extensionOf(file)) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'heic':
        return 'image/heic';
      case 'heif':
        return 'image/heif';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      default:
        return 'image/jpeg';
    }
  }
}
