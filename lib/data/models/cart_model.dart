// import 'product_model.dart';

// class CartModel {

//   final ProductModel product;

//   int quantity;

//   CartModel({

//     required this.product,
//     required this.quantity,
//   });

//   double get totalPrice {

//     return product.price * quantity;
//   }
// }



// lib/data/models/cart_model.dart

import 'product_model.dart';

class CartModel {
  final ProductModel product;
  int quantity;

  // Service-specific data.
  // Null for normal grocery products.
  final CylinderServiceData? cylinderData;
  final PhotocopyServiceData? photocopyData;

  CartModel({
    required this.product,
    this.quantity = 1,
    this.cylinderData,
    this.photocopyData,
  });

  /// Existing functionality remains unchanged.
  double get totalPrice {
    return product.price * quantity;
  }

  /// True when this cart item represents a special service.
  bool get isService {
    return cylinderData != null || photocopyData != null;
  }

  /// Returns the service data that needs to be saved with the order.
  Map<String, dynamic> toServiceJson() {
    if (cylinderData != null) {
      return cylinderData!.toJson();
    }

    if (photocopyData != null) {
      return photocopyData!.toJson();
    }

    return {};
  }
}


/// =======================================================
/// CYLINDER SERVICE
/// =======================================================

class CylinderServiceData {
  final String size; // 8kg | 10kg | 12kg

  const CylinderServiceData({
    required this.size,
  });

  Map<String, dynamic> toJson() {
    return {
      'service': 'cylinder',
      'size': size,
    };
  }
}


/// =======================================================
/// PHOTOCOPY SERVICE
/// =======================================================

// class PhotocopyServiceData {
//   final String fileId;
//   final String fileName;
//   final String fileUrl;

//   /// color | bw
//   final String copyType;

//   /// true = complete document
//   /// false = specific page
//   final bool isFullDoc;

//   /// Required only when isFullDoc == false
//   final int? pageNumber;

//   /// Number of copies
//   final int copies;

//   const PhotocopyServiceData({
//     required this.fileId,
//     required this.fileName,
//     required this.fileUrl,
//     required this.copyType,
//     required this.isFullDoc,
//     this.pageNumber,
//     required this.copies,
//   });

//   String get copyTypeLabel {
//     return copyType == 'color'
//         ? 'Color'
//         : 'Black & White';
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'service': 'photocopy',
//       'fileId': fileId,
//       'fileName': fileName,
//       'fileUrl': fileUrl,
//       'copyType': copyType,
//       'isFullDoc': isFullDoc,
//       'pageNumber': pageNumber,
//       'copies': copies,
//     };
//   }
// }


class PhotocopyServiceData {
  final String fileId;
  final String fileName;
  final String fileUrl;

  /// bw / color
  final String copyType;

  /// single / duplex
  final String printSide;

  /// full / specific
  final String printScope;

  /// Example:
  /// "3"
  /// "1,3,5-7"
  final String? pageDetails;

  /// Number of copies/sets
  final int copies;

  PhotocopyServiceData({
    required this.fileId,
    required this.fileName,
    required this.fileUrl,
    required this.copyType,
    required this.printSide,
    required this.printScope,
    this.pageDetails,
    required this.copies,
  });

  Map<String, dynamic> toJson() {
    return {
      'fileId': fileId,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'copyType': copyType,
      'printSide': printSide,
      'printScope': printScope,
      'pageDetails': pageDetails,
      'copies': copies,
    };
  }

  factory PhotocopyServiceData.fromJson(Map<String, dynamic> json) {
    return PhotocopyServiceData(
      fileId: json['fileId']?.toString() ?? '',
      fileName: json['fileName']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString() ?? '',
      copyType: json['copyType']?.toString() ?? 'bw',
      printSide: json['printSide']?.toString() ?? 'single',
      printScope: json['printScope']?.toString() ?? 'full',
      pageDetails: json['pageDetails']?.toString(),
      copies: (json['copies'] as num?)?.toInt() ?? 1,
    );
  }
}