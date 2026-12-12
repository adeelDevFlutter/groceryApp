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
  String _printSide = 'single';

  // ----------------------------------------------------------
  // PRINT SCOPE
  // ----------------------------------------------------------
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
    // 1
    // 1,3,5
    // 1-5
    // 1,3,5-7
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
        // CartModel calculates:
        // product.price * quantity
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