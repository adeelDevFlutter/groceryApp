import 'dart:typed_data';

import 'package:appwrite/appwrite.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';

class AppwriteHelper {
  static const String endpoint = 'https://fra.cloud.appwrite.io/v1';
  static const String projectId = '6a14bcf800093850cd34';
  static const String bucketId = 'product_images';

  static String getImageUrl(String fileId) {
      if (fileId.isEmpty) return '';

  if (fileId.startsWith('assets/')) {
    return fileId;
  }
    
    return '$endpoint/storage/buckets/$bucketId/files/$fileId/view?project=$projectId';
  }


 
  static const String _photocopyBucketId =
      'product_images';

  /// Upload photocopy document.
  ///
  /// Returns:
  /// {
  ///   'fileId': '...',
  ///   'fileUrl': '...'
  /// }
  static Future<Map<String, String>> uploadPhotocopyDoc({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final storage = Storage(AppwriteService.client);

    final fileId = ID.unique();

    final uploadedFile = await storage.createFile(
      bucketId: _photocopyBucketId,
      fileId: fileId,
      file: InputFile.fromBytes(
        bytes: bytes,
        filename: fileName,
      ),
    );

    final fileUrl =
        '${AppwriteService.endpoint}/storage/buckets/'
        '$_photocopyBucketId/files/'
        '${uploadedFile.$id}/view'
        '?project=${AppwriteService.projectId}';

    return {
      'fileId': uploadedFile.$id,
      'fileUrl': fileUrl,
    };
  }

  /// Get preview/view URL for an uploaded photocopy document.
  static String getPhotocopyDocUrl(String fileId) {
    return '${AppwriteService.endpoint}/storage/buckets/'
        '$_photocopyBucketId/files/'
        '$fileId/view'
        '?project=${AppwriteService.projectId}';
  }


  
}