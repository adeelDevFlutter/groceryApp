import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/views/product_view.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';


class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with SingleTickerProviderStateMixin {
  final _searchCtrl  = TextEditingController();
  final _focusNode   = FocusNode();
  final _productCtrl = Get.find<ProductController>();

  List<ProductModel> _results      = [];
  List<String>       _recentSearches = [];
  bool               _hasSearched  = false;
  bool               _isSearching  = false;

  // Popular searches — static for now
  final List<String> _popular = [
    'Apple', 'Mango', 'Potato', 'Chicken', 'Banana', 'Cabbage',
  ];

  @override
  void initState() {
    super.initState();
    // Auto focus keyboard on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
    _loadRecent();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _loadRecent() {
    // In a real app load from SharedPreferences/Hive
    // For now just keep in memory during session
    setState(() => _recentSearches = []);
  }

  void _onSearch(String query) {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _results    = [];
        _hasSearched = false;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    // Search from local Hive cache — instant, works offline
    final lower   = q.toLowerCase();
    final results = _productCtrl.allProducts.where((p) {
      return p.name.toLowerCase().contains(lower) ||
          p.description.toLowerCase().contains(lower) ||
          p.unit.toLowerCase().contains(lower);
    }).toList();

    // Sort — exact name match first, then starts with, then contains
    results.sort((a, b) {
      final aName = a.name.toLowerCase();
      final bName = b.name.toLowerCase();
      if (aName == lower && bName != lower) return -1;
      if (bName == lower && aName != lower) return 1;
      if (aName.startsWith(lower) && !bName.startsWith(lower)) return -1;
      if (bName.startsWith(lower) && !aName.startsWith(lower)) return 1;
      return aName.compareTo(bName);
    });

    setState(() {
      _results     = results;
      _hasSearched = true;
      _isSearching = false;
    });
  }

  void _selectSuggestion(String text) {
    _searchCtrl.text = text;
    _searchCtrl.selection = TextSelection.fromPosition(
      TextPosition(offset: text.length),
    );
    _saveRecent(text);
    _onSearch(text);
  }

  void _saveRecent(String query) {
    if (query.trim().isEmpty) return;
    setState(() {
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 6) {
        _recentSearches = _recentSearches.take(6).toList();
      }
    });
  }

  void _clearRecent() => setState(() => _recentSearches = []);

  void _navigateToProduct(ProductModel p) async {
    _saveRecent(_searchCtrl.text.trim());
    final ok = await Get.find<ConnectivityService>()
        .checkAndAlert(message: 'Connect to internet to view product details');
    if (!ok) return;
    Get.to(() => ProductView(product: p));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(),
            Expanded(
              child: _isSearching
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF4CAF50)))
                  : _hasSearched
                      ? _buildResults()
                      : _buildSuggestions(),
            ),
          ],
        ),
      ),
    );
  }

  // ── SEARCH HEADER ─────────────────────────────────────
  Widget _buildSearchHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F5F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16, color: Color(0xFF1A1A2E)),
            ),
          ),
          const SizedBox(width: 10),

          // Search field
          Expanded(
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F5F0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller:  _searchCtrl,
                focusNode:   _focusNode,
                onChanged:   _onSearch,
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  _saveRecent(v.trim());
                  _onSearch(v);
                },
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF1A1A2E),
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search fresh products...',
                  hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 14,
                      fontWeight: FontWeight.w400),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: Colors.grey[400], size: 22),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            _onSearch('');
                            _focusNode.requestFocus();
                          },
                          child: Icon(Icons.close_rounded,
                              color: Colors.grey[400], size: 20),
                        )
                      : null,
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SUGGESTIONS (before search) ───────────────────────
  Widget _buildSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent searches
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Searches',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A2E))),
                GestureDetector(
                  onTap: _clearRecent,
                  child: const Text('Clear',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4CAF50))),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches
                  .map((r) => _ChipButton(
                        label: r,
                        icon: Icons.history_rounded,
                        onTap: () => _selectSuggestion(r),
                        onDelete: () => setState(
                            () => _recentSearches.remove(r)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 28),
          ],

          // Popular searches
          const Text('Popular Searches',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _popular
                .map((p) => _ChipButton(
                      label: p,
                      icon: Icons.trending_up_rounded,
                      iconColor: const Color(0xFF4CAF50),
                      onTap: () => _selectSuggestion(p),
                    ))
                .toList(),
          ),
          // const SizedBox(height: 28),

          // // Browse categories
          // const Text('Browse Categories',
          //     style: TextStyle(
          //         fontSize: 15,
          //         fontWeight: FontWeight.w800,
          //         color: Color(0xFF1A1A2E))),
          // const SizedBox(height: 14),
          // GridView.count(
          //   crossAxisCount: 2,
          //   shrinkWrap: true,
          //   physics: const NeverScrollableScrollPhysics(),
          //   crossAxisSpacing: 12,
          //   mainAxisSpacing: 12,
          //   childAspectRatio: 2.8,
          //   children: const [
          //     _CategoryCard(emoji: '🍎', name: 'Fruits',
          //         color: Color(0xFFFFEBEE), textColor: Color(0xFFC62828)),
          //     _CategoryCard(emoji: '🥦', name: 'Vegetables',
          //         color: Color(0xFFE8F5E9), textColor: Color(0xFF388E3C)),
          //     _CategoryCard(emoji: '🥩', name: 'Meat',
          //         color: Color(0xFFFFEBEE), textColor: Color(0xFFB71C1C)),
          //     _CategoryCard(emoji: '👶', name: 'Baby Items',
          //         color: Color(0xFFF3E5F5), textColor: Color(0xFF6A1B9A)),
          //   ],
          // ),
        ],
      ),
    );
  }

  // ── RESULTS ───────────────────────────────────────────
  Widget _buildResults() {
    if (_results.isEmpty) return _buildEmpty();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Result count bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 10),
          child: Row(
            children: [
              Text(
                '${_results.length} result${_results.length != 1 ? 's' : ''} for ',
                style: const TextStyle(
                    fontSize: 13, color: Colors.grey),
              ),
              Text(
                '"${_searchCtrl.text.trim()}"',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A2E)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 1),

        // Product list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            itemCount: _results.length,
            itemBuilder: (_, i) => _SearchResultTile(
              product: _results[i],
              query: _searchCtrl.text.trim(),
              onTap: () => _navigateToProduct(_results[i]),
            ),
          ),
        ),
      ],
    );
  }

  // ── EMPTY STATE ───────────────────────────────────────
  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F5F0),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🔍',
                    style: TextStyle(fontSize: 40)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('No products found',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            Text(
              'Try searching with different\nkeywords',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[500],
                  height: 1.5),
            ),
            const SizedBox(height: 24),
            // Show popular suggestions
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _popular
                  .take(4)
                  .map((p) => GestureDetector(
                        onTap: () => _selectSuggestion(p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(p,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E7D32))),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ── SEARCH RESULT TILE ────────────────────────────────
class _SearchResultTile extends StatelessWidget {
  final ProductModel product;
  final String query;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.product,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Product image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 70,
                height: 70,
                child: product.imageId.isNotEmpty
                    ? AppNetworkImage(
                        imageUrl: AppwriteHelper.getImageUrl(
                            product.imageId),
                        width: 70,
                        height: 70,
                      )
                    : Container(
                        color: const Color(0xFFE8F5E9),
                        child: const Center(
                            child: Text('🛒',
                                style: TextStyle(fontSize: 28))),
                      ),
              ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Highlighted name
                  _HighlightedText(
                    text: product.name,
                    query: query,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E)),
                    highlightStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4CAF50),
                        backgroundColor: Color(0xFFE8F5E9)),
                  ),
                  const SizedBox(height: 4),

                  // Unit + stock
                  Row(
                    children: [
                      if (product.unit.isNotEmpty)
                        Text(product.unit,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500])),
                      if (product.unit.isNotEmpty)
                        const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.stock > 0
                              ? const Color(0xFFE8F5E9)
                              : const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.stock > 0
                              ? 'In Stock (${product.stock})'
                              : 'Out of Stock',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: product.stock > 0
                                  ? const Color(0xFF2E7D32)
                                  : const Color(0xFFE53935)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Price + featured badge
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rs ${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF4CAF50)),
                      ),
                      if (product.isFeatured)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('⚡ Deal',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFE65100))),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Arrow
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: Color(0xFF4CAF50)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── HIGHLIGHTED TEXT ──────────────────────────────────
// Highlights matching part of text in green
class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle style;
  final TextStyle highlightStyle;

  const _HighlightedText({
    required this.text,
    required this.query,
    required this.style,
    required this.highlightStyle,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text, style: style);

    final lower      = text.toLowerCase();
    final queryLower = query.toLowerCase();
    final idx        = lower.indexOf(queryLower);

    if (idx == -1) return Text(text, style: style);

    return RichText(
      text: TextSpan(
        children: [
          if (idx > 0)
            TextSpan(
                text: text.substring(0, idx), style: style),
          TextSpan(
              text: text.substring(idx, idx + query.length),
              style: highlightStyle),
          if (idx + query.length < text.length)
            TextSpan(
                text: text.substring(idx + query.length),
                style: style),
        ],
      ),
    );
  }
}

// ── CHIP BUTTON ───────────────────────────────────────
class _ChipButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _ChipButton({
    required this.label,
    required this.icon,
    this.iconColor,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(
            10, 8, onDelete != null ? 4 : 12, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 14,
                color: iconColor ?? Colors.grey[400]),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E))),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onDelete,
                child: Icon(Icons.close_rounded,
                    size: 14, color: Colors.grey[400]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── CATEGORY CARD ─────────────────────────────────────
class _CategoryCard extends StatelessWidget {
  final String emoji;
  final String name;
  final Color color;
  final Color textColor;

  const _CategoryCard({
    required this.emoji,
    required this.name,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate back to home and filter by category
        Get.back();
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Text(name,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textColor)),
          ],
        ),
      ),
    );
  }
}