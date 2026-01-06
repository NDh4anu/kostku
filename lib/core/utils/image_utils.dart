import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageUtils {
  static final ImagePicker _picker = ImagePicker();

  /// Quick pick image with dialog (gallery or camera)
  static Future<String?> pickImage() async {
    // For now, just use gallery. Can be enhanced with dialog later
    return await pickImageFromGallery();
  }

  static Future<String?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image == null) return null;
      
      // For web, just return the image path directly (it's a blob URL)
      if (kIsWeb) {
        return image.path;
      }
      
      return await _saveImagePermanently(image.path);
    } catch (e) {
      debugPrint('Error picking image from gallery: $e');
      return null;
    }
  }

  static Future<String?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image == null) return null;
      
      // For web, just return the image path directly (it's a blob URL)
      if (kIsWeb) {
        return image.path;
      }
      
      return await _saveImagePermanently(image.path);
    } catch (e) {
      debugPrint('Error picking image from camera: $e');
      return null;
    }
  }

  static Future<String?> _saveImagePermanently(String imagePath) async {
    // Skip for web platform
    if (kIsWeb) {
      return imagePath;
    }
    
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(imagePath)}';
      final savedImage = File('${directory.path}/$fileName');
      
      await File(imagePath).copy(savedImage.path);
      return savedImage.path;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }

  static Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;
    
    // Skip for web - blob URLs can't be deleted
    if (kIsWeb) return;
    
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }

  static Future<void> showImageSourceDialog(
    BuildContext context, {
    required Function(String?) onImageSelected,
  }) async {
    await showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pilih dari Galeri'),
                onTap: () async {
                  Navigator.pop(context);
                  final imagePath = await pickImageFromGallery();
                  onImageSelected(imagePath);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil Foto'),
                onTap: () async {
                  Navigator.pop(context);
                  final imagePath = await pickImageFromCamera();
                  onImageSelected(imagePath);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
