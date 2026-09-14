// // lib/modules/services/widgets/photocopy_order_sheet.dart

// import 'dart:typed_data';

// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/data/models/cart_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class PhotocopyOrderSheet extends StatefulWidget {
//   final ProductModel product;
//   const PhotocopyOrderSheet({super.key, required this.product});

//   @override
//   State<PhotocopyOrderSheet> createState() => _PhotocopyOrderSheetState();
// }

// class _PhotocopyOrderSheetState extends State<PhotocopyOrderSheet> {
//   String     _copyType   = 'bw';      // 'bw' | 'color'
//   bool       _isFullDoc  = true;
//   int        _pageNumber = 1;
//   int        _copies     = 1;
//   bool       _uploading  = false;
//   bool       _uploaded   = false;

//   Uint8List? _fileBytes;
//   String?    _fileName;
//   String?    _uploadedFileId;
//   String?    _uploadedFileUrl;

//   double get _pricePerCopy =>
//       _copyType == 'color'
//           ? widget.product.price * 1.5
//           : widget.product.price;

//   double get _totalPrice => _pricePerCopy * _copies;

//   Future<void> _pickAndUploadFile() async {
    
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
//       withData: true,
//     );

//     if (result == null || result.files.isEmpty) return;

//     final file = result.files.first;
//     if (file.bytes == null) return;

//     setState(() {
//       _fileBytes = file.bytes;
//       _fileName  = file.name;
//       _uploading = true;
//       _uploaded  = false;
//     });

//     try {
//       final uploaded = await AppwriteHelper.uploadPhotocopyDoc(
//         bytes:    file.bytes!,
//         fileName: file.name,
//       );
//       setState(() {
//         _uploadedFileId  = uploaded['fileId'];
//         _uploadedFileUrl = uploaded['fileUrl'];
//         _uploading       = false;
//         _uploaded        = true;
//       });
//     } catch (e) {
//       setState(() => _uploading = false);
//       Get.snackbar('Upload Failed', 'Could not upload document. Try again.',
//           backgroundColor: const Color(0xFFE53935),
//           colorText: Colors.white,
//           snackPosition: SnackPosition.BOTTOM);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
//       ),
//       padding: EdgeInsets.fromLTRB(
//           24, 16, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Handle
//             Center(
//               child: Container(
//                 width: 40, height: 4,
//                 decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(2)),
//               ),
//             ),
//             const SizedBox(height: 20),

//             // Title
//             Row(
//               children: [
//                 const Text('📄', style: TextStyle(fontSize: 32)),
//                 const SizedBox(width: 12),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Photocopy Service',
//                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
//                     Text('Upload → We print → Rider delivers',
//                         style: TextStyle(fontSize: 12, color: Colors.grey[500])),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // ── Document Upload ───────────────────────
//             const Text('1. Upload Your Document',
//                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),

//             GestureDetector(
//               onTap: _uploading ? null : _pickAndUploadFile,
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: _uploaded
//                       ? const Color(0xFFE8F5E9)
//                       : const Color(0xFFF8F8F8),
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(
//                     color: _uploaded
//                         ? const Color(0xFF4CAF50)
//                         : _uploading
//                             ? const Color(0xFFFF9800)
//                             : Colors.grey.shade300,
//                     width: _uploaded ? 2 : 1,
//                     style: _uploaded
//                         ? BorderStyle.solid
//                         : BorderStyle.solid,
//                   ),
//                 ),
//                 child: _uploading
//                     ? const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           SizedBox(
//                             width: 20, height: 20,
//                             child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Color(0xFFFF9800)),
//                           ),
//                           SizedBox(width: 10),
//                           Text('Uploading...',
//                               style: TextStyle(
//                                   color: Color(0xFFFF9800),
//                                   fontWeight: FontWeight.w600)),
//                         ],
//                       )
//                     : _uploaded
//                         ? Row(
//                             children: [
//                               const Icon(Icons.check_circle_rounded,
//                                   color: Color(0xFF4CAF50), size: 22),
//                               const SizedBox(width: 10),
//                               Expanded(
//                                 child: Text(
//                                   _fileName ?? '',
//                                   style: const TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w600,
//                                       color: Color(0xFF2E7D32)),
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ),
//                               GestureDetector(
//                                 onTap: () => setState(() {
//                                   _uploaded        = false;
//                                   _uploadedFileId  = null;
//                                   _uploadedFileUrl = null;
//                                   _fileName        = null;
//                                 }),
//                                 child: const Icon(Icons.close_rounded,
//                                     color: Colors.grey, size: 18),
//                               ),
//                             ],
//                           )
//                         : const Column(
//                             children: [
//                               Icon(Icons.upload_file_outlined,
//                                   color: Colors.grey, size: 36),
//                               SizedBox(height: 8),
//                               Text('Tap to upload PDF or Image',
//                                   style: TextStyle(
//                                       color: Colors.grey,
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w500)),
//                               SizedBox(height: 4),
//                               Text('Supported: PDF, JPG, PNG',
//                                   style: TextStyle(
//                                       color: Colors.grey, fontSize: 11)),
//                             ],
//                           ),
//               ),
//             ),
//             const SizedBox(height: 20),

//             // ── Copy Type ─────────────────────────────
//             const Text('2. Copy Type',
//                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 _typeChip('bw',    '⚫ Black & White',
//                     'Rs ${widget.product.price.toStringAsFixed(0)}/copy'),
//                 const SizedBox(width: 10),
//                 _typeChip('color', '🎨 Color',
//                     'Rs ${(widget.product.price * 1.5).toStringAsFixed(0)}/copy'),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // ── Pages ─────────────────────────────────
//             const Text('3. Pages to Copy',
//                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 _pageChip(true,  'All Pages (Full Doc)'),
//                 const SizedBox(width: 10),
//                 _pageChip(false, 'Specific Page'),
//               ],
//             ),
//             if (!_isFullDoc) ...[
//               const SizedBox(height: 12),
//               Row(
//                 children: [
//                   const Text('Page number:',
//                       style: TextStyle(fontSize: 13, color: Colors.grey)),
//                   const SizedBox(width: 12),
//                   _counterBtn(Icons.remove, () {
//                     if (_pageNumber > 1) setState(() => _pageNumber--);
//                   }),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     child: Text('$_pageNumber',
//                         style: const TextStyle(
//                             fontSize: 18, fontWeight: FontWeight.w700)),
//                   ),
//                   _counterBtn(Icons.add, () => setState(() => _pageNumber++)),
//                 ],
//               ),
//             ],
//             const SizedBox(height: 20),

//             // ── Number of Copies ──────────────────────
//             const Text('4. Number of Copies',
//                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 _counterBtn(Icons.remove, () {
//                   if (_copies > 1) setState(() => _copies--);
//                 }),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Text('$_copies',
//                       style: const TextStyle(
//                           fontSize: 22, fontWeight: FontWeight.w800)),
//                 ),
//                 _counterBtn(Icons.add, () => setState(() => _copies++)),
//                 const Spacer(),
//                 Text(
//                   '${_isFullDoc ? "Full doc" : "Page $_pageNumber"} × $_copies copies\n$_copyType',
//                   textAlign: TextAlign.right,
//                   style: TextStyle(fontSize: 11, color: Colors.grey[500]),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),

//             // ── Price + Submit ────────────────────────
//             Row(
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Total',
//                         style: TextStyle(fontSize: 12, color: Colors.grey)),
//                     Text('Rs ${_totalPrice.toStringAsFixed(0)}',
//                         style: const TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.w900,
//                             color: Color(0xFF4CAF50))),
//                   ],
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: _uploaded ? _addToCart : null,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF7C3AED),
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor: Colors.grey.shade300,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16)),
//                       elevation: 0,
//                     ),
//                     child: Text(
//                       _uploaded ? 'Add to Cart' : 'Upload doc first',
//                       style: const TextStyle(
//                           fontSize: 15, fontWeight: FontWeight.w700),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _typeChip(String type, String label, String price) {
//     final selected = _copyType == type;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _copyType = type),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//           decoration: BoxDecoration(
//             color: selected ? const Color(0xFFE8F5E9) : const Color(0xFFF8F8F8),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: selected ? const Color(0xFF4CAF50) : Colors.grey.shade200,
//               width: selected ? 2 : 1,
//             ),
//           ),
//           child: Column(
//             children: [
//               Text(label,
//                   style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w700,
//                       color: selected
//                           ? const Color(0xFF2E7D32)
//                           : const Color(0xFF1A1A2E))),
//               const SizedBox(height: 2),
//               Text(price,
//                   style: TextStyle(
//                       fontSize: 11,
//                       color: selected
//                           ? const Color(0xFF4CAF50)
//                           : Colors.grey[500])),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _pageChip(bool fullDoc, String label) {
//     final selected = _isFullDoc == fullDoc;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _isFullDoc = fullDoc),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             color: selected ? const Color(0xFFE8F5E9) : const Color(0xFFF8F8F8),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: selected ? const Color(0xFF4CAF50) : Colors.grey.shade200,
//               width: selected ? 2 : 1,
//             ),
//           ),
//           child: Center(
//             child: Text(label,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: selected
//                         ? const Color(0xFF2E7D32)
//                         : Colors.grey[600])),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _counterBtn(IconData icon, VoidCallback onTap) => GestureDetector(
//         onTap: onTap,
//         child: Container(
//           width: 36, height: 36,
//           decoration: BoxDecoration(
//             color: const Color(0xFFE8F5E9),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, color: const Color(0xFF4CAF50), size: 18),
//         ),
//       );

//   void _addToCart() {
//     final photocopyData = PhotocopyServiceData(
//       fileId:     _uploadedFileId!,
//       fileName:   _fileName!,
//       fileUrl:    _uploadedFileUrl!,
//       copyType:   _copyType,
//       isFullDoc:  _isFullDoc,
//       pageNumber: _isFullDoc ? null : _pageNumber,
//       copies:     _copies,
//     );

//     final serviceProduct = ProductModel(
//       id:          '${widget.product.id}_photocopy',
//       name:        'Photocopy - ${photocopyData.copyTypeLabel}'
//                    '${_isFullDoc ? " (Full Doc)" : " (Page $_pageNumber)"}',
//       price:       _totalPrice,
//       imageId:     widget.product.imageId,
//       categoryId:  widget.product.categoryId,
//       description: 'Photocopy service: $_copies copies, '
//                    '${photocopyData.copyTypeLabel}',
//       isAvailable: true,
//       stock:       999,
//       serviceType: ServiceType.photocopy,
//     );

//     Get.find<CartController>().addToCart(
//       product:     serviceProduct,
//       quantity:    1,
//       serviceData: photocopyData,
//     );

//     Get.back();
//     Get.snackbar(
//       '📄 Photocopy Added',
//       '$_copies ${photocopyData.copyTypeLabel} cop${_copies == 1 ? "y" : "ies"} added to cart',
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: const Color(0xFF7C3AED),
//       colorText: Colors.white,
//       borderRadius: 16,
//       margin: const EdgeInsets.all(16),
//     );
//   }
// }



// lib/core/services/photocopy_order_sheet.dart
// import 'dart:typed_data';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/language_controller.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:grocery_app/data/models/cart_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';

// class PhotocopyOrderSheet extends StatefulWidget {
//   final String categoryId;

//   // ── Prices — change here or make configurable via admin ──
//   final double bwPricePerCopy;
//   final double colorPricePerCopy;

//   const PhotocopyOrderSheet({
//     super.key,
//     required this.categoryId,
//     this.bwPricePerCopy = 10.0,
//     this.colorPricePerCopy = 20.0,
//   });

//   @override
//   State<PhotocopyOrderSheet> createState() => _PhotocopyOrderSheetState();
// }

// class _PhotocopyOrderSheetState extends State<PhotocopyOrderSheet> {
//   String _copyType = 'bw';
//   bool _isFullDoc = true;
//   int _pageNumber = 1;
//   int _copies = 1;

//   bool _uploading = false;
//   bool _uploaded = false;
//   String? _fileName;
//   String? _uploadedFileId;
//   String? _uploadedFileUrl;

//   double get _pricePerCopy =>
//       _copyType == 'color'
//           ? widget.colorPricePerCopy
//           : widget.bwPricePerCopy;

//   double get _totalPrice => _pricePerCopy * _copies;

//   Future<void> _pickAndUploadFile() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
//       withData: true,
//     );
//     if (result == null || result.files.isEmpty) return;

//     final file = result.files.first;
//     if (file.bytes == null) return;

//     setState(() {
//       _fileName = file.name;
//       _uploading = true;
//       _uploaded = false;
//     });

//     try {
//       final uploaded = await AppwriteHelper.uploadPhotocopyDoc(
//         bytes: file.bytes!,
//         fileName: file.name,
//       );
//       setState(() {
//         _uploadedFileId = uploaded['fileId'];
//         _uploadedFileUrl = uploaded['fileUrl'];
//         _uploading = false;
//         _uploaded = true;
//       });
//     } catch (e) {
//       setState(() => _uploading = false);
//       if (mounted) {
//         Get.snackbar(
//           'photocopy_upload_failed_title'.tr,
//           'photocopy_upload_failed_message'.tr,
//           backgroundColor: AppColors.error,
//           colorText: Colors.white,
//           snackPosition: SnackPosition.BOTTOM,
//           margin: const EdgeInsets.all(16),
//           borderRadius: 12,
//         );
//       }
//     }
//   }

//   void _addToCart() {
//     if (!_uploaded) return;

//     final isUrdu = Get.find<LanguageController>().isUrdu.value;
//     final copyTypeLabel = _copyType == 'color' 
//         ? (isUrdu ? 'رنگین' : 'Color') 
//         : (isUrdu ? 'سیاہ و سفید' : 'Black & White');

//     final data = PhotocopyServiceData(
//       fileId: _uploadedFileId!,
//       fileName: _fileName!,
//       fileUrl: _uploadedFileUrl!,
//       copyType: _copyType,
//       isFullDoc: _isFullDoc,
//       pageNumber: _isFullDoc ? null : _pageNumber,
//       copies: _copies,
//     );

//     // Synthetic product — no Appwrite fetch needed
//     final product = ProductModel(
//       id: 'photocopy_${DateTime.now().millisecondsSinceEpoch}',
//       name: isUrdu 
//           ? 'فوٹو کاپی — $copyTypeLabel${_isFullDoc ? " (مکمل دستاویز)" : " (صفحہ $_pageNumber)"}'
//           : 'Photocopy — $copyTypeLabel${_isFullDoc ? " (Full Doc)" : " (Page $_pageNumber)"}',
//       nameUr: 'فوٹو کاپی — $copyTypeLabel',
//       price: _totalPrice,
//       imageId: 'assets/images/photocopy.webp',
//       categoryId: widget.categoryId,
//       description: isUrdu 
//           ? '$_copies × $copyTypeLabel کاپی' 
//           : '$_copies × $copyTypeLabel cop${_copies == 1 ? "y" : "ies"}',
//       unit: 'copies',
//       isAvailable: true,
//       stock: 999,
//       serviceType: ServiceType.photocopy,
//     );

//     Get.find<CartController>().addToCart(
//       product: product,
//       quantity: 1,
//       serviceData: data,
//     );

//     Navigator.pop(context);

//     Get.snackbar(
//       '📄 ${'photocopy_added_title'.tr}!',
//       '${_copies} × $copyTypeLabel ${'photocopy_added_message'.tr}',
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: const Color(0xFF7C3AED),
//       colorText: Colors.white,
//       borderRadius: 16,
//       margin: const EdgeInsets.all(16),
//       duration: const Duration(seconds: 2),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isUrdu = Get.find<LanguageController>().isUrdu.value;

//     return SafeArea(
//       child: Container(
//         decoration: BoxDecoration(
//           color: theme.cardColor,
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
//         ),
//         padding: EdgeInsets.fromLTRB(
//             24, 16, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
//         child: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Handle
//               Center(
//                 child: Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: Colors.grey[300],
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
      
//               // Header
//               Row(
//                 children: [
//                   Container(
//                     width: 52,
//                     height: 52,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: const Center(
//                       child: Text('📄', style: TextStyle(fontSize: 28)),
//                     ),
//                   ),
//                   const SizedBox(width: 14),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       AppText(
//                         'photocopy_title'.tr,
//                         isHeading: true,
//                         color: theme.colorScheme.onSurface,
//                       ),
//                       AppText(
//                         'photocopy_subtitle'.tr,
//                         isCaption: true,
//                         color: Colors.grey.shade500,
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
      
//               // ── STEP 1: Upload ────────────────────────
//               _stepLabel(context, '1', 'photocopy_step_upload'.tr),
//               const SizedBox(height: 10),
      
//               GestureDetector(
//                 onTap: _uploading ? null : _pickAndUploadFile,
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 200),
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: _uploaded
//                         ? AppColors.success.withValues(alpha: 0.08)
//                         : theme.scaffoldBackgroundColor,
//                     borderRadius: BorderRadius.circular(14),
//                     border: Border.all(
//                       color: _uploaded
//                           ? AppColors.success
//                           : _uploading
//                               ? AppColors.warning
//                               : Colors.grey.shade300,
//                       width: _uploaded ? 2 : 1,
//                     ),
//                   ),
//                   child: _uploading
//                       ? Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: AppColors.warning,
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             AppText(
//                               'uploading'.tr,
//                               isCaption: true,
//                               color: AppColors.warning,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ],
//                         )
//                       : _uploaded
//                           ? Row(
//                               children: [
//                                 const Icon(
//                                   Icons.check_circle_rounded,
//                                   color: AppColors.success,
//                                   size: 22,
//                                 ),
//                                 const SizedBox(width: 10),
//                                 Expanded(
//                                   child: AppText(
//                                     _fileName ?? '',
//                                     isCaption: true,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.success,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                                 GestureDetector(
//                                   onTap: () => setState(() {
//                                     _uploaded = false;
//                                     _uploadedFileId = null;
//                                     _uploadedFileUrl = null;
//                                     _fileName = null;
//                                   }),
//                                   child: const Icon(
//                                     Icons.close_rounded,
//                                     color: Colors.grey,
//                                     size: 18,
//                                   ),
//                                 ),
//                               ],
//                             )
//                           : Column(
//                               children: [
//                                 const Icon(
//                                   Icons.upload_file_outlined,
//                                   color: Colors.grey,
//                                   size: 40,
//                                 ),
//                                 const SizedBox(height: 8),
//                                 AppText(
//                                   'photocopy_tap_to_upload'.tr,
//                                   isCaption: true,
//                                   color: Colors.grey,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                                 const SizedBox(height: 2),
//                                 AppText(
//                                   'photocopy_supported_formats'.tr,
//                                   isCaption: true,
//                                   color: Colors.grey,
//                                 ),
//                               ],
//                             ),
//                 ),
//               ),
//               const SizedBox(height: 20),
      
//               // ── STEP 2: Copy Type ─────────────────────
//               _stepLabel(context, '2', 'photocopy_copy_type'.tr),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   _typeChip(
//                     context,
//                     'bw',
//                     isUrdu ? '⚫ سیاہ و سفید' : '⚫ Black & White',
//                     'Rs ${widget.bwPricePerCopy.toStringAsFixed(0)}/${'photocopy_copy'.tr}',
//                   ),
//                   const SizedBox(width: 10),
//                   _typeChip(
//                     context,
//                     'color',
//                     isUrdu ? '🎨 رنگین' : '🎨 Color',
//                     'Rs ${widget.colorPricePerCopy.toStringAsFixed(0)}/${'photocopy_copy'.tr}',
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 20),
      
//               // ── STEP 3: Pages ─────────────────────────
//               _stepLabel(context, '3', 'photocopy_pages'.tr),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   _pageChip(context, true, isUrdu ? 'تمام صفحات\n(مکمل دستاویز)' : 'All Pages\n(Full Document)'),
//                   const SizedBox(width: 10),
//                   _pageChip(context, false, isUrdu ? 'مخصوص\nصفحہ' : 'Specific\nPage Only'),
//                 ],
//               ),
//               if (!_isFullDoc) ...[
//                 const SizedBox(height: 12),
//                 Row(
//                   children: [
//                     AppText(
//                       'photocopy_page_number'.tr,
//                       isCaption: true,
//                       color: Colors.grey.shade600,
//                     ),
//                     const SizedBox(width: 12),
//                     _counterBtn(Icons.remove, () {
//                       if (_pageNumber > 1) setState(() => _pageNumber--);
//                     }),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 16),
//                       child: AppText(
//                         '$_pageNumber',
//                         isHeading: true,
//                         color: theme.colorScheme.onSurface,
//                       ),
//                     ),
//                     _counterBtn(
//                       Icons.add,
//                       () => setState(() => _pageNumber++),
//                     ),
//                   ],
//                 ),
//               ],
//               const SizedBox(height: 20),
      
//               // ── STEP 4: Number of Copies ──────────────
//               _stepLabel(context, '4', 'photocopy_copies'.tr),
//               const SizedBox(height: 10),
//               Row(
//                 children: [
//                   _counterBtn(Icons.remove, () {
//                     if (_copies > 1) setState(() => _copies--);
//                   }),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: AppText(
//                       '$_copies',
//                       isHeading: true,
//                       color: theme.colorScheme.onSurface,
//                     ),
//                   ),
//                   _counterBtn(
//                     Icons.add,
//                     () => setState(() => _copies++),
//                   ),
//                   const Spacer(),
//                   AppText(
//                     'Rs ${_pricePerCopy.toStringAsFixed(0)} × $_copies',
//                     isCaption: true,
//                     color: Colors.grey.shade500,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
      
//               // ── Price + Submit ────────────────────────
//               Row(
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       AppText(
//                         'total'.tr,
//                         isCaption: true,
//                         color: Colors.grey,
//                       ),
//                       AppText(
//                         'Rs ${_totalPrice.toStringAsFixed(0)}',
//                         isHeading: true,
//                         color: const Color(0xFF7C3AED),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: _uploaded ? _addToCart : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF7C3AED),
//                         foregroundColor: Colors.white,
//                         disabledBackgroundColor: Colors.grey.shade300,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: AppText(
//                         _uploaded ? 'add_to_cart'.tr : 'photocopy_upload_first'.tr,
//                         isButton: true,
//                         color: _uploaded ? Colors.white : Colors.grey.shade600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Widgets ───────────────────────────────────────────

//   Widget _stepLabel(BuildContext context, String step, String label) {
//     final theme = Theme.of(context);
//     return Row(
//       children: [
//         Container(
//           width: 24,
//           height: 24,
//           decoration: const BoxDecoration(
//             color: Color(0xFF7C3AED),
//             shape: BoxShape.circle,
//           ),
//           child: Center(
//             child: AppText(
//               step,
//               isCaption: true,
//               color: Colors.white,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         AppText(
//           label,
//           isBody: true,
//           fontWeight: FontWeight.w700,
//           color: theme.colorScheme.onSurface,
//         ),
//       ],
//     );
//   }

//   Widget _typeChip(
//     BuildContext context,
//     String type,
//     String label,
//     String priceLabel,
//   ) {
//     final theme = Theme.of(context);
//     final selected = _copyType == type;

//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _copyType = type),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 180),
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//           decoration: BoxDecoration(
//             color: selected
//                 ? const Color(0xFFEDE7F6)
//                 : theme.scaffoldBackgroundColor,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: selected
//                   ? const Color(0xFF7C3AED)
//                   : Colors.grey.shade200,
//               width: selected ? 2 : 1,
//             ),
//           ),
//           child: Column(
//             children: [
//               AppText(
//                 label,
//                 textAlign: TextAlign.center,
//                 isCaption: true,
//                 fontWeight: FontWeight.w700,
//                 color: selected
//                     ? const Color(0xFF4527A0)
//                     : theme.colorScheme.onSurface,
//               ),
//               const SizedBox(height: 3),
//               AppText(
//                 priceLabel,
//                 isCaption: true,
//                 color: selected
//                     ? const Color(0xFF7C3AED)
//                     : Colors.grey.shade500,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _pageChip(BuildContext context, bool fullDoc, String label) {
//     final theme = Theme.of(context);
//     final selected = _isFullDoc == fullDoc;

//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _isFullDoc = fullDoc),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 180),
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: selected
//                 ? const Color(0xFFEDE7F6)
//                 : theme.scaffoldBackgroundColor,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: selected
//                   ? const Color(0xFF7C3AED)
//                   : Colors.grey.shade200,
//               width: selected ? 2 : 1,
//             ),
//           ),
//           child: Center(
//             child: AppText(
//               label,
//               textAlign: TextAlign.center,
//               isCaption: true,
//               fontWeight: FontWeight.w600,
//               height: 1.4,
//               color: selected
//                   ? const Color(0xFF4527A0)
//                   : Colors.grey.shade600,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _counterBtn(IconData icon, VoidCallback onTap) => GestureDetector(
//         onTap: onTap,
//         child: Container(
//           width: 36,
//           height: 36,
//           decoration: BoxDecoration(
//             color: const Color(0xFFEDE7F6),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, color: const Color(0xFF7C3AED), size: 18),
//         ),
//       );
// }





import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';

import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';

import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/product_model.dart';


class PhotocopyOrderSheet extends StatefulWidget {
  final String categoryId;

  const PhotocopyOrderSheet({
    super.key,
    required this.categoryId,
  });

  @override
  State<PhotocopyOrderSheet> createState() =>
      _PhotocopyOrderSheetState();
}

class _PhotocopyOrderSheetState
    extends State<PhotocopyOrderSheet> {

  // ----------------------------------------------------------
  // COPY TYPE
  // ----------------------------------------------------------

  String _copyType = 'bw';

  // ----------------------------------------------------------
  // PRINT SIDE
  // ----------------------------------------------------------
  //
  // single  = Front Only = Rs.10
  // duplex  = Front + Back = Rs.20
  //

  String _printSide = 'single';

  // ----------------------------------------------------------
  // PRINT SCOPE
  // ----------------------------------------------------------
  //
  // full     = entire file
  // specific = selected page(s)
  //

  String _printScope = 'full';

  // ----------------------------------------------------------
  // PAGE DETAILS
  // ----------------------------------------------------------

  final TextEditingController _pageDetailsController =
      TextEditingController();

  // ----------------------------------------------------------
  // COPIES
  // ----------------------------------------------------------

  int _copies = 1;

  // ----------------------------------------------------------
  // UPLOAD
  // ----------------------------------------------------------

  bool _uploading = false;
  bool _uploaded = false;

  String _fileName = '';

  String? _uploadedFileId;
  String? _uploadedFileUrl;

  // ----------------------------------------------------------
  // PRICING
  // ----------------------------------------------------------

  double get _pricePerCopy {
    if (_printSide == 'duplex') {
      return 20.0;
    }

    return 10.0;
  }

  double get _totalPrice {
    return _pricePerCopy * _copies;
  }

  // ----------------------------------------------------------
  // LIFECYCLE
  // ----------------------------------------------------------

  @override
  void dispose() {
    _pageDetailsController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // UPLOAD DOCUMENT
  // ----------------------------------------------------------

  Future<void> _pickAndUploadFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'jpg',
          'jpeg',
          'png',
        ],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final pickedFile = result.files.first;

      final Uint8List? bytes = pickedFile.bytes;

      if (bytes == null || bytes.isEmpty) {
        _showError(
          'Unable to read the selected file.',
        );
        return;
      }

      setState(() {
        _uploading = true;
      });

      final response = await AppwriteHelper.uploadPhotocopyDoc(
        bytes: bytes,
        fileName: pickedFile.name,
      );

      if (!mounted) return;

      setState(() {
        _uploaded = true;
        _uploading = false;

        _fileName = pickedFile.name;

        _uploadedFileId = response['fileId'];
        _uploadedFileUrl = response['fileUrl'];
      });

      Get.snackbar(
        'Uploaded',
        'Document uploaded successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _uploading = false;
      });

      _showError(
        'Failed to upload document. Please try again.',
      );
    }
  }

  // ----------------------------------------------------------
  // VALIDATE PAGE DETAILS
  // ----------------------------------------------------------

  bool _validatePageDetails() {
    if (_printScope == 'full') {
      return true;
    }

    final value = _pageDetailsController.text.trim();

    if (value.isEmpty) {
      _showError(
        'Please enter the page number(s).',
      );

      return false;
    }

    // Supports:
    //
    // 1
    // 1,3,5
    // 1-5
    // 1,3,5-7
    //
    final validPattern = RegExp(
      r'^\s*\d+(\s*-\s*\d+)?'
      r'(\s*,\s*\d+(\s*-\s*\d+)?)*\s*$',
    );

    if (!validPattern.hasMatch(value)) {
      _showError(
        'Enter pages like 3 or 1,3,5-7.',
      );

      return false;
    }

    return true;
  }

  // ----------------------------------------------------------
  // ADD TO CART
  // ----------------------------------------------------------

  Future<void> _addToCart() async {
    if (!_uploaded ||
        _uploadedFileId == null ||
        _uploadedFileUrl == null) {
      _showError(
        'Please upload your document first.',
      );

      return;
    }

    if (!_validatePageDetails()) {
      return;
    }

    if (_copies < 1) {
      _showError(
        'Number of copies must be at least 1.',
      );

      return;
    }

    try {
      final languageController =
          Get.find<LanguageController>();

      final bool isUrdu =
          languageController.isUrdu.value;

      final String pageDetails =
          _pageDetailsController.text.trim();

      final String scopeText =
          _printScope == 'full'
              ? 'Entire File'
              : 'Pages: $pageDetails';

      final String sideText =
          _printSide == 'single'
              ? 'Front Only'
              : 'Front & Back';

      final String typeText =
          _copyType == 'bw'
              ? 'Black & White'
              : 'Color';

      // ------------------------------------------------------
      // SERVICE DATA
      // ------------------------------------------------------

      final serviceData = PhotocopyServiceData(
        fileId: _uploadedFileId!,
        fileName: _fileName,
        fileUrl: _uploadedFileUrl!,
        copyType: _copyType,
        printSide: _printSide,
        printScope: _printScope,
        pageDetails: _printScope == 'specific'
            ? pageDetails
            : null,
        copies: _copies,
      );

      // ------------------------------------------------------
      // SERVICE PRODUCT
      // ------------------------------------------------------

      final product = ProductModel(
        id: 'photocopy_${DateTime.now().millisecondsSinceEpoch}',

        name: 'Photocopy Service',

        nameUr: 'فوٹو کاپی سروس',

        // IMPORTANT:
        //
        // CartModel calculates:
        //
        // product.price * quantity
        //
        // quantity = 1
        //
        // Therefore product.price is the FINAL TOTAL.
        price: _totalPrice,

        imageId: 'assets/images/photocopy.webp',

        categoryId: widget.categoryId,

        description:
            '$typeText • $sideText • $scopeText • '
            '$_copies ${_copies == 1 ? 'copy' : 'copies'}',

        descriptionUr:
            'فوٹو کاپی سروس • $sideText • $scopeText',

        unit: 'copies',

        isAvailable: true,

        isFeatured: false,

        stock: 999,

        serviceType: ServiceType.photocopy,
      );

      // ------------------------------------------------------
      // ADD TO CART
      // ------------------------------------------------------

      Get.find<CartController>().addToCart(
        product: product,
        quantity: 1,
        serviceData: serviceData,
      );

      if (!mounted) return;

      Navigator.of(context).pop();

      Get.snackbar(
        isUrdu ? 'کارٹ میں شامل' : 'Added to Cart',
        isUrdu
            ? 'فوٹو کاپی سروس کارٹ میں شامل کر دی گئی ہے۔'
            : 'Photocopy service has been added to your cart.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      _showError(
        'Unable to add photocopy service to cart.',
      );
    }
  }

  // ----------------------------------------------------------
  // ERROR
  // ----------------------------------------------------------

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // ----------------------------------------------------------
  // UI
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  24,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _buildUploadSection(),

                    const SizedBox(height: 22),

                    _buildCopyTypeSection(),

                    const SizedBox(height: 22),

                    _buildPrintSideSection(),

                    const SizedBox(height: 22),

                    _buildPagesSection(),

                    const SizedBox(height: 22),

                    _buildCopiesSection(),

                    const SizedBox(height: 24),

                    _buildPriceSummary(),

                    const SizedBox(height: 16),

                    _buildAddButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // HEADER
  // ----------------------------------------------------------

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        18,
        12,
        10,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Photocopy Service',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),

          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // UPLOAD SECTION
  // ----------------------------------------------------------

  Widget _buildUploadSection() {
    return _sectionCard(
      title: '1. Upload Document',
      icon: Icons.upload_file_rounded,
      child: Column(
        children: [
          InkWell(
            onTap: _uploading
                ? null
                : _pickAndUploadFile,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                border: Border.all(
                  color: _uploaded
                      ? AppColors.primary
                      : Colors.grey.shade300,
                ),
                borderRadius:
                    BorderRadius.circular(14),
              ),
              child: _uploading
                  ? const Column(
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child:
                              CircularProgressIndicator(),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Uploading document...',
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Icon(
                          _uploaded
                              ? Icons
                                  .check_circle_rounded
                              : Icons
                                  .cloud_upload_rounded,
                          size: 38,
                          color: _uploaded
                              ? AppColors.primary
                              : AppColors.primary,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          _uploaded
                              ? _fileName
                              : 'Select Document',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          _uploaded
                              ? 'Tap to replace document'
                              : 'PDF, JPG, JPEG or PNG',
                          style: TextStyle(
                            color:
                                Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // COPY TYPE
  // ----------------------------------------------------------

  Widget _buildCopyTypeSection() {
    return _sectionCard(
      title: '2. Copy Type',
      icon: Icons.print_rounded,
      child: Row(
        children: [
          Expanded(
            child: _optionCard(
              title: 'Black & White',
              subtitle: 'B&W',
              icon: Icons
                  .filter_b_and_w_rounded,
              selected: _copyType == 'bw',
              onTap: () {
                setState(() {
                  _copyType = 'bw';
                });
              },
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: _optionCard(
              title: 'Color',
              subtitle: 'Color',
              icon: Icons
                  .palette_outlined,
              selected: _copyType == 'color',
              onTap: () {
                setState(() {
                  _copyType = 'color';
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // PRINT SIDE
  // ----------------------------------------------------------

  Widget _buildPrintSideSection() {
    return _sectionCard(
      title: '3. Printing Side',
      icon: Icons
          .flip_to_back_rounded,
      child: Column(
        children: [
          _sideOption(
            value: 'single',
            title: 'Front Only',
            subtitle: 'Single-sided • Rs. 10',
            icon: Icons
                .insert_drive_file_outlined,
          ),

          const SizedBox(height: 10),

          _sideOption(
            value: 'duplex',
            title: 'Front & Back',
            subtitle: 'Double-sided • Rs. 20',
            icon: Icons
                .flip_to_back_rounded,
          ),
        ],
      ),
    );
  }

  Widget _sideOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool selected =
        _printSide == value;

    return InkWell(
      onTap: () {
        setState(() {
          _printSide = value;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
          color: selected
              ? AppColors.primary
                  .withOpacity(0.06)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? AppColors.primary
                  : Colors.grey.shade700,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            Radio<String>(
              value: value,
              groupValue: _printSide,
              activeColor:
                  AppColors.primary,
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _printSide = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // PAGES
  // ----------------------------------------------------------

  Widget _buildPagesSection() {
    final bool specific =
        _printScope == 'specific';

    return _sectionCard(
      title: '4. Pages',
      icon: Icons
          .description_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _scopeOption(
                  value: 'full',
                  title: 'Entire File',
                  icon: Icons
                      .description_rounded,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _scopeOption(
                  value: 'specific',
                  title: 'Specific Pages',
                  icon: Icons
                      .format_list_numbered_rounded,
                ),
              ),
            ],
          ),

          if (specific) ...[
            const SizedBox(height: 14),

            TextField(
              controller:
                  _pageDetailsController,
              keyboardType:
                  TextInputType.text,
              textInputAction:
                  TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Page number(s)',
                hintText:
                    'Example: 1,3,5-7',
                helperText:
                    'For one page enter 3. '
                    'For multiple pages enter 1,3,5-7.',
                prefixIcon: const Icon(
                  Icons.numbers_rounded,
                ),
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _scopeOption({
    required String value,
    required String title,
    required IconData icon,
  }) {
    final bool selected =
        _printScope == value;

    return InkWell(
      onTap: () {
        setState(() {
          _printScope = value;

          if (value == 'full') {
            _pageDetailsController.clear();
          }
        });
      },
      borderRadius:
          BorderRadius.circular(12),
      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.shade300,
          ),
          color: selected
              ? AppColors.primary
                  .withOpacity(0.06)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: selected
                  ? AppColors.primary
                  : Colors.grey.shade700,
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),

            Radio<String>(
              value: value,
              groupValue: _printScope,
              activeColor:
                  AppColors.primary,
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _printScope = value;

                  if (value == 'full') {
                    _pageDetailsController
                        .clear();
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // COPIES
  // ----------------------------------------------------------

  Widget _buildCopiesSection() {
    return _sectionCard(
      title: '5. Number of Copies',
      icon: Icons
          .content_copy_rounded,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _printScope == 'full'
                  ? 'Copies of entire file'
                  : 'Copies of selected page(s)',
              style: const TextStyle(
                fontWeight:
                    FontWeight.w500,
              ),
            ),
          ),

          _counterButton(
            icon: Icons.remove,
            onTap: _copies > 1
                ? () {
                    setState(() {
                      _copies--;
                    });
                  }
                : null,
          ),

          SizedBox(
            width: 45,
            child: Center(
              child: Text(
                '$_copies',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ),
          ),

          _counterButton(
            icon: Icons.add,
            onTap: () {
              setState(() {
                _copies++;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _counterButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: onTap == null
          ? Colors.grey.shade200
          : AppColors.primary
              .withOpacity(0.10),
      borderRadius:
          BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(10),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: onTap == null
                ? Colors.grey
                : AppColors.primary,
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // PRICE SUMMARY
  // ----------------------------------------------------------

  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(16),
        color: AppColors.primary
            .withOpacity(0.07),
      ),
      child: Column(
        children: [
          _priceRow(
            'Printing',
            _printSide == 'single'
                ? 'Front Only'
                : 'Front & Back',
          ),

          const SizedBox(height: 8),

          _priceRow(
            'Price per copy',
            'Rs. ${_pricePerCopy.toStringAsFixed(0)}',
          ),

          const SizedBox(height: 8),

          _priceRow(
            'Copies',
            '$_copies',
          ),

          const Divider(height: 22),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),

              Text(
                'Rs. ${_totalPrice.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
    String title,
    String value,
  ) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade700,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight:
                FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------
  // ADD BUTTON
  // ----------------------------------------------------------

  Widget _buildAddButton() {
    final bool enabled =
        _uploaded && !_uploading;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed:
            enabled ? _addToCart : null,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              AppColors.primary,
          disabledBackgroundColor:
              Colors.grey.shade300,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
        ),
        child: Text(
          'Add to Cart • Rs. ${_totalPrice.toStringAsFixed(0)}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight:
                FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // COMMON SECTION CARD
  // ----------------------------------------------------------

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 21,
                color:
                    AppColors.primary,
              ),

              const SizedBox(width: 9),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          child,
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // COMMON OPTION CARD
  // ----------------------------------------------------------

  Widget _optionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(14),
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.shade300,
            width:
                selected ? 1.5 : 1,
          ),
          color: selected
              ? AppColors.primary
                  .withOpacity(0.06)
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected
                  ? AppColors.primary
                  : Colors.grey.shade700,
              size: 27,
            ),

            const SizedBox(height: 8),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight:
                    FontWeight.w600,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              subtitle,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}