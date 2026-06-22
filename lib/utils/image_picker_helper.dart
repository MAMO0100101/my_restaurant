import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {
  ImagePickerHelper._();

  static final ImagePickerHelper instance = ImagePickerHelper._();
  static final ImagePicker _picker = ImagePicker();

  bool _busy = false;

  Future<XFile?> pickFromGallery() async {
    if (_busy) return null;

    _busy = true;
    try {
      return await _pickOnce();
    } on PlatformException catch (e) {
      if (e.code == 'already_active') {
        await Future<void>.delayed(const Duration(milliseconds: 400));
        return await _pickOnce();
      }
      rethrow;
    } finally {
      _busy = false;
    }
  }

  Future<XFile?> _pickOnce() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 2048,
      maxHeight: 2048,
    );
  }
}
