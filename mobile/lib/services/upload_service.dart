import 'dart:io';
import 'package:dio/dio.dart';
import 'api_service.dart';

class UploadService {
  final ApiService _apiService = ApiService();

  /// Upload a single image
  Future<String> uploadImage(File imageFile) async {
    try {
      final fileName = imageFile.path.split('/').last;
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });

      final response = await _apiService.post('/upload/image', data: formData);
      
      // Assuming backend returns { url: 'uploaded-image-url' }
      return response.data['url'] as String;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Upload multiple images
  Future<List<String>> uploadMultipleImages(List<File> imageFiles) async {
    final List<String> uploadedUrls = [];

    for (final file in imageFiles) {
      try {
        final url = await uploadImage(file);
        uploadedUrls.add(url);
      } catch (e) {
        // Continue uploading other images even if one fails
        print('Failed to upload ${file.path}: $e');
      }
    }

    return uploadedUrls;
  }

  /// Upload a document/file
  Future<String> uploadDocument(File file) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'document': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
      });

      final response = await _apiService.post('/upload/document', data: formData);
      
      return response.data['url'] as String;
    } catch (e) {
      throw Exception('Failed to upload document: $e');
    }
  }
}
