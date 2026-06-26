class AppwriteHelper {
  static const String endpoint = 'https://fra.cloud.appwrite.io/v1';
  static const String projectId = '6a14bcf800093850cd34';
  static const String bucketId = 'product_images';

  static String getImageUrl(String fileId) {
    return '$endpoint/storage/buckets/$bucketId/files/$fileId/view?project=$projectId';
  }

  
}