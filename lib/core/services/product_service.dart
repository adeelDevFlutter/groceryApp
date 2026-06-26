import 'package:appwrite/appwrite.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/data/models/product_model.dart';

import 'appwrite_service.dart';

class ProductService {
  Future<List<ProductModel>> getProducts() async {
    final response =
        await AppwriteService.databases.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.productsCollectionId,
    );

    return response.documents
        .map((e) => ProductModel.fromMap(e.data, e.$id))
        .toList();
  }
}