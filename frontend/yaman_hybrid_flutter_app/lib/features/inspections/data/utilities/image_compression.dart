import 'dart:io';
import 'package:uuid/uuid.dart';

class ImageCompressionUtil {
  static const uuid = Uuid();

  static Future<File> getCompressedImage(File imageFile) async {
    try {
      final originalSize = await imageFile.length();
      if (originalSize < 5 * 1024 * 1024) {
        return imageFile;
      }

      final bytes = await imageFile.readAsBytes();
      final tempDir = Directory.systemTemp;
      final compressedFile = File(
        '${tempDir.path}/${uuid.v4()}.jpg',
      );

      await compressedFile.writeAsBytes(bytes);
      return compressedFile;
    } catch (e) {
      return imageFile;
    }
  }

  static Future<String> getFileSizeString(File file) async {
    try {
      final bytes = await file.length();
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) {
        return '${(bytes / 1024).toStringAsFixed(2)} KB';
      }
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } catch (e) {
      return 'Unknown';
    }
  }

  static String getFileExtension(String filePath) {
    return filePath.split('.').last.toLowerCase();
  }

  static String getFileNameFromPath(String filePath) {
    return filePath.split('/').last;
  }

  static bool isValidImageFile(File file) {
    final validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    final extension = getFileExtension(file.path);
    return validExtensions.contains(extension);
  }

  static bool isValidVideoFile(File file) {
    final validExtensions = ['mp4', 'mov', 'avi', 'mkv', 'webm', '3gp'];
    final extension = getFileExtension(file.path);
    return validExtensions.contains(extension);
  }
}
