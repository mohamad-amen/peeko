import 'dart:developer';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

/// Handles media-related operations like picking videos
class MediaService {
  final ImagePicker _imagePicker;

  MediaService([ImagePicker? imagePicker]) : _imagePicker = imagePicker ?? ImagePicker();

  Future<File?> pickVideo({required bool fromGallery}) async {
    try {
      final videoFile = await _imagePicker.pickVideo(
        source: fromGallery ? ImageSource.gallery : ImageSource.camera,
      );

      if (videoFile == null) return null;
      return File(videoFile.path);
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }
}
