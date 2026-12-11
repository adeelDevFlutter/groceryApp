import 'package:grocery_app/data/models/product_model.dart';

/// Derives a filter "type" for a product from its name only.
///
/// No schema change: [ProductModel], the Appwrite collection and the
/// admin panel stay exactly as they are. The type exists only so the
/// category page can filter one brand's products by type
/// (Soap / Handwash / Antiseptic / ...).
///
/// Matching rules:
/// * English + Urdu keywords, plus a few Roman Urdu spellings that
///   appear in product names (chai, chawal, daal, ...).
/// * The keywords of the product's own category are checked first,
///   then a global fallback list.
/// * Inside each phase the longest keyword wins, so "flavoured milk"
///   beats "milk" and "toilet cleaner" beats "cleaner".
/// * Single-word English keywords match on word boundaries, so
///   "oil" does not match "boil" and "tea" does not match "steak".
/// * Nothing matches -> 'other'. 'other' is never a filter chip
///   (see [deriveTypes]).
class ProductType {
  // ============================================================
  // TYPE KEYS
  // ============================================================
  static const String other = 'other';

  // ============================================================
  // KEYWORDS PER TYPE
  // ============================================================
  // First English keyword = the server-search keyword
  // (see [englishKeyword]). First Urdu keyword = [urduKeyword].
  static const Map<String, _TypeKeywords> _keywords = {
    'soap': _TypeKeywords(
      en: ['soap', 'beauty soap', 'bathing soap', 'bar soap', 'sabon'],
      ur: ['صابن', 'سابن'],
    ),
    'handwash': _TypeKeywords(
      en: ['handwash', 'liquid hand wash', 'hand wash', 'hand-wash'],
      ur: ['ہینڈ واش'],
    ),
    'antiseptic': _TypeKeywords(
      en: ['antiseptic', 'antiseptic liquid'],
      ur: ['اینٹی سیپٹک'],
    ),
    'cleaner': _TypeKeywords(
      en: [
        'cleaner',
        'toilet cleaner',
        'floor cleaner',
        'glass cleaner',
        'dish wash',
        'dishwash',
        'phenyl',
      ],
      ur: ['کلینر', 'فینائل'],
    ),
    'detergent': _TypeKeywords(
      en: ['detergent', 'washing powder'],
      ur: ['ڈٹرجنٹ', 'واشنگ پاؤڈر'],
    ),
    'bleach': _TypeKeywords(
      en: ['bleach'],
      ur: ['بلیچ'],
    ),
    'shampoo': _TypeKeywords(
      en: ['shampoo'],
      ur: ['شیمپو'],
    ),
    'conditioner': _TypeKeywords(
      en: ['conditioner'],
      ur: ['کنڈیشنر'],
    ),
    'cream': _TypeKeywords(
      en: ['cream', 'cold cream', 'fairness cream'],
      ur: ['کریم'],
    ),
    'lotion': _TypeKeywords(
      en: ['lotion', 'body lotion'],
      ur: ['لوشن'],
    ),
    'facewash': _TypeKeywords(
      en: ['facewash', 'face wash'],
      ur: ['فیس واش'],
    ),
    'toothpaste': _TypeKeywords(
      en: ['toothpaste'],
      ur: ['ٹوتھ پیسٹ'],
    ),
    'toothbrush': _TypeKeywords(
      en: ['toothbrush'],
      ur: ['ٹوتھ برش'],
    ),
    'tea': _TypeKeywords(
      en: ['tea', 'green tea', 'black tea', 'chai'],
      ur: ['چائے'],
    ),
    'coffee': _TypeKeywords(
      en: ['coffee'],
      ur: ['کافی'],
    ),
    'rice': _TypeKeywords(
      en: ['rice', 'basmati rice', 'chawal'],
      ur: ['چاول'],
    ),
    'oil': _TypeKeywords(
      en: ['oil', 'cooking oil', 'mustard oil'],
      ur: ['تیل'],
    ),
    'ghee': _TypeKeywords(
      en: ['ghee', 'desi ghee', 'banaspati'],
      ur: ['گھی'],
    ),
    'sugar': _TypeKeywords(
      en: ['sugar', 'cheeni'],
      ur: ['چینی'],
    ),
    'atta': _TypeKeywords(
      en: ['atta', 'whole wheat atta'],
      ur: ['آٹا'],
    ),
    'flour': _TypeKeywords(
      en: ['flour', 'gram flour', 'maida', 'besan'],
      ur: ['میدہ', 'بیسن'],
    ),
    'spices': _TypeKeywords(
      en: [
        'spices',
        'garam masala',
        'red chilli',
        'turmeric',
        'coriander',
        'spice',
        'masala',
        'haldi',
        'chilli',
        'cumin',
        'zeera',
        'dhania',
      ],
      ur: ['مصالحہ', 'مصالحے', 'ہلدی', 'مرچ', 'زیرہ', 'دھنیا'],
    ),
    'pulses': _TypeKeywords(
      en: [
        'pulses',
        'lentil',
        'chickpea',
        'daal',
        'dal',
        'chana',
        'moong',
        'masoor',
      ],
      ur: ['دال', 'چنا', 'مونگ', 'مسور'],
    ),
    'juice': _TypeKeywords(
      en: ['juice'],
      ur: ['جوس'],
    ),
    'water': _TypeKeywords(
      en: ['water', 'mineral water', 'drinking water', 'pani'],
      ur: ['پانی'],
    ),
    'cold_drink': _TypeKeywords(
      // Bare 'soda' is deliberately NOT a keyword: "Baking Soda"
      // is a grocery item, not a cold drink. "Soda Water" still
      // matches through the phrase below.
      en: ['cold drink', 'soft drink', 'soda water'],
      ur: ['کولڈ ڈرنک', 'سافٹ ڈرنک'],
    ),
    'milk': _TypeKeywords(
      en: ['milk', 'full cream milk', 'fresh milk', 'doodh'],
      ur: ['دودھ'],
    ),
    'flavoured_milk': _TypeKeywords(
      en: ['flavoured milk', 'flavored milk', 'chocolate milk'],
      ur: ['فلیورڈ ملک'],
    ),
    'lassi': _TypeKeywords(
      en: ['lassi', 'sweet lassi'],
      ur: ['لسی'],
    ),
    'pads': _TypeKeywords(
      en: ['pads', 'sanitary napkin', 'sanitary pad', 'pad', 'maxi'],
      ur: ['سینیٹری پیڈ', 'پیڈز', 'پیڈ'],
    ),
    'liners': _TypeKeywords(
      en: ['liners', 'panty liner', 'liner'],
      ur: ['لائنر'],
    ),
    'diaper': _TypeKeywords(
      en: ['diaper', 'diapers', 'nappy'],
      ur: ['ڈائپر'],
    ),
    'cereal': _TypeKeywords(
      en: ['cereal', 'baby cereal', 'porridge', 'cerelac'],
      ur: ['سیریل'],
    ),
    'bread': _TypeKeywords(
      en: ['bread'],
      ur: ['بریڈ'],
    ),
    'cake': _TypeKeywords(
      en: ['cake'],
      ur: ['کیک'],
    ),
    'rusk': _TypeKeywords(
      en: ['rusk'],
      ur: ['رسک'],
    ),
    'biscuit': _TypeKeywords(
      en: ['biscuit', 'biscuits', 'cookies', 'cookie'],
      ur: ['بسکٹ'],
    ),
    'chips': _TypeKeywords(
      en: ['chips', 'crisps'],
      ur: ['چپس'],
    ),
    'namkeen': _TypeKeywords(
      en: ['namkeen', 'nimko', 'sev'],
      ur: ['نمکین', 'نمکو'],
    ),
    'chicken': _TypeKeywords(
      en: ['chicken'],
      ur: ['چکن', 'مرغی'],
    ),
    'beef': _TypeKeywords(
      en: ['beef'],
      ur: ['بیف', 'گائے کا گوشت'],
    ),
    'mutton': _TypeKeywords(
      en: ['mutton', 'goat meat'],
      ur: ['مٹن', 'بکرے کا گوشت'],
    ),
    'fish': _TypeKeywords(
      en: ['fish'],
      ur: ['مچھلی'],
    ),
    'tissue': _TypeKeywords(
      en: ['tissue', 'tissue paper', 'toilet paper', 'toilet roll', 'tissues'],
      ur: ['ٹشو پیپر', 'ٹشو'],
    ),
  };

  // ============================================================
  // LABELS (EN + UR) FOR EVERY TYPE KEY
  // ============================================================
  static const Map<String, _TypeLabels> _labels = {
    'soap': _TypeLabels('Soap', 'صابن'),
    'handwash': _TypeLabels('Handwash', 'ہینڈ واش'),
    'antiseptic': _TypeLabels('Antiseptic', 'اینٹی سیپٹک'),
    'cleaner': _TypeLabels('Cleaner', 'کلینر'),
    'detergent': _TypeLabels('Detergent', 'ڈٹرجنٹ'),
    'bleach': _TypeLabels('Bleach', 'بلیچ'),
    'shampoo': _TypeLabels('Shampoo', 'شیمپو'),
    'conditioner': _TypeLabels('Conditioner', 'کنڈیشنر'),
    'cream': _TypeLabels('Cream', 'کریم'),
    'lotion': _TypeLabels('Lotion', 'لوشن'),
    'facewash': _TypeLabels('Facewash', 'فیس واش'),
    'toothpaste': _TypeLabels('Toothpaste', 'ٹوتھ پیسٹ'),
    'toothbrush': _TypeLabels('Toothbrush', 'ٹوتھ برش'),
    'tea': _TypeLabels('Tea', 'چائے'),
    'coffee': _TypeLabels('Coffee', 'کافی'),
    'rice': _TypeLabels('Rice', 'چاول'),
    'oil': _TypeLabels('Oil', 'تیل'),
    'ghee': _TypeLabels('Ghee', 'گھی'),
    'sugar': _TypeLabels('Sugar', 'چینی'),
    'atta': _TypeLabels('Atta', 'آٹا'),
    'flour': _TypeLabels('Flour', 'میدہ'),
    'spices': _TypeLabels('Spices', 'مصالحے'),
    'pulses': _TypeLabels('Pulses', 'دال'),
    'juice': _TypeLabels('Juice', 'جوس'),
    'water': _TypeLabels('Water', 'پانی'),
    'cold_drink': _TypeLabels('Cold Drink', 'کولڈ ڈرنک'),
    'milk': _TypeLabels('Milk', 'دودھ'),
    'flavoured_milk': _TypeLabels('Flavoured Milk', 'فلیورڈ دودھ'),
    'lassi': _TypeLabels('Lassi', 'لسی'),
    'pads': _TypeLabels('Pads', 'پیڈز'),
    'liners': _TypeLabels('Liners', 'لائنر'),
    'diaper': _TypeLabels('Diapers', 'ڈائپر'),
    'cereal': _TypeLabels('Cereal', 'سیریل'),
    'bread': _TypeLabels('Bread', 'بریڈ'),
    'cake': _TypeLabels('Cake', 'کیک'),
    'rusk': _TypeLabels('Rusk', 'رسک'),
    'biscuit': _TypeLabels('Biscuit', 'بسکٹ'),
    'chips': _TypeLabels('Chips', 'چپس'),
    'namkeen': _TypeLabels('Namkeen', 'نمکین'),
    'chicken': _TypeLabels('Chicken', 'چکن'),
    'beef': _TypeLabels('Beef', 'بیف'),
    'mutton': _TypeLabels('Mutton', 'مٹن'),
    'fish': _TypeLabels('Fish', 'مچھلی'),
    'tissue': _TypeLabels('Tissue', 'ٹشو'),
    'other': _TypeLabels('Other', 'دیگر'),
  };

  // ============================================================
  // CATEGORY -> TYPE CHECK ORDER
  // ============================================================
  // Category ids are the same as in category_localization.dart.
  // Categories with no type keys of their own (Fruits, Vegetables,
  // Pet Essentials, Cylinder) are intentionally absent: their
  // products fall through to the global list and mostly derive
  // 'other', which is correct — fresh produce has no filter type.
  static const Map<String, List<String>> _categoryTypeOrder = {
    // Home Care
    '6a6bb9a60035a9de6e46': [
      'soap',
      'handwash',
      'antiseptic',
      'cleaner',
      'detergent',
      'bleach',
      'shampoo',
      'conditioner',
      'toothpaste',
      'toothbrush',
      'tissue',
      'cream',
      'lotion',
      'facewash',
    ],
    // Cosmetics
    '6a80a0c000230baa25dc': [
      'shampoo',
      'conditioner',
      'cream',
      'lotion',
      'facewash',
      'soap',
      'toothpaste',
      'toothbrush',
      'antiseptic',
      'cleaner',
      'tissue',
    ],
    // Edible Grocery
    '6a6bb58d003d3ffd0df7': [
      'tea',
      'coffee',
      'rice',
      'oil',
      'ghee',
      'sugar',
      'atta',
      'flour',
      'spices',
      'pulses',
      'cereal',
      'biscuit',
      'chips',
      'namkeen',
      'tissue',
    ],
    // Drinks — flavoured milk / lassi before plain milk, so
    // "Olper's Flavoured Milk" is not typed as plain milk.
    '6a14ce35002852b7206a': [
      'flavoured_milk',
      'lassi',
      'juice',
      'cold_drink',
      'water',
      'milk',
      'tea',
      'coffee',
    ],
    // Feminine Care
    '6adcb29f0008a56a6eed': ['pads', 'liners', 'tissue'],
    // Babies Item
    '6a24b65000356aa86ebf': [
      'diaper',
      'cereal',
      'milk',
      'tissue',
      'soap',
      'shampoo',
      'lotion',
      'cream',
    ],
    // Dairy
    '6a14ce57001012b1d90c': ['flavoured_milk', 'lassi', 'milk'],
    // Bakery
    '6a14ce4700166882c3ae': ['bread', 'cake', 'rusk', 'biscuit'],
    // Snacks
    '6a14ce6a00101d12a16a': ['chips', 'biscuit', 'namkeen', 'cake', 'rusk'],
    // Meat
    '6a14ce76000e5c46eae4': ['chicken', 'beef', 'mutton', 'fish'],
    // Fresh
    '6a14cde30026a8596957': [
      'chicken',
      'beef',
      'mutton',
      'fish',
      'milk',
      'bread',
    ],
    // Frozen
    '6a6bb9bb00044071913f': ['chicken', 'beef', 'mutton', 'fish'],
  };

  /// Global fallback order, used when the product's category has
  /// no matching keyword. More specific types first, so that a
  /// phrase keyword of one type is not shadowed by a short
  /// keyword of another (the length sort inside [_matchTypes]
  /// does most of this work; the order only breaks ties).
  static const List<String> _globalTypeOrder = [
    'flavoured_milk',
    'handwash',
    'antiseptic',
    'facewash',
    'toothpaste',
    'toothbrush',
    'detergent',
    'cleaner',
    'bleach',
    'shampoo',
    'conditioner',
    'cream',
    'lotion',
    'soap',
    'tissue',
    'tea',
    'coffee',
    'rice',
    'oil',
    'ghee',
    'sugar',
    'atta',
    'flour',
    'spices',
    'pulses',
    'cereal',
    'juice',
    'cold_drink',
    'water',
    'lassi',
    'milk',
    'pads',
    'liners',
    'diaper',
    'bread',
    'cake',
    'rusk',
    'biscuit',
    'chips',
    'namkeen',
    'chicken',
    'beef',
    'mutton',
    'fish',
  ];

  // ============================================================
  // PUBLIC API
  // ============================================================
  /// Derives the type key for [product] from its English + Urdu
  /// name. Returns 'other' when no keyword matches.
  static String deriveType(ProductModel product) {
    final haystack =
        '${product.name} ${product.nameUr}'.toLowerCase();

    // 1. This category's own keywords first.
    final categoryTypes = _categoryTypeOrder[product.categoryId];
    if (categoryTypes != null) {
      final match = _matchTypes(haystack, categoryTypes);
      if (match != null) return match;
    }

    // 2. Global fallback.
    return _matchTypes(haystack, _globalTypeOrder) ?? other;
  }

  /// Distinct derived types of [products], in first-seen order.
  /// 'other' is left out — it never becomes a filter chip.
  static List<String> deriveTypes(List<ProductModel> products) {
    final seen = <String>{};
    final result = <String>[];

    for (final product in products) {
      final type = deriveType(product);
      if (type == other) continue;
      if (seen.add(type)) result.add(type);
    }

    return result;
  }

  /// Display label for a type key, English or Urdu.
  /// Unknown keys fall back to the key itself ('other' -> Other).
  static String label(String typeKey, bool isUrdu) {
    final labels = _labels[typeKey];
    if (labels == null) return typeKey;
    return isUrdu ? labels.ur : labels.en;
  }

  /// First English keyword of the type, for server search.
  /// Unknown keys return the key itself.
  static String englishKeyword(String typeKey) {
    final keywords = _keywords[typeKey];
    if (keywords == null || keywords.en.isEmpty) return typeKey;
    return keywords.en.first;
  }

  /// First Urdu keyword of the type, or null when the type has
  /// no Urdu keyword.
  static String? urduKeyword(String typeKey) {
    final keywords = _keywords[typeKey];
    if (keywords == null || keywords.ur.isEmpty) return null;
    return keywords.ur.first;
  }

  /// All single-word normalized keywords of the type (English +
  /// Urdu). Multi-word phrases are split into words, so the voice
  /// agent can match a spoken word against them.
  static List<String> keywordsForType(String typeKey) {
    final keywords = _keywords[typeKey];
    if (keywords == null) return [];

    final seen = <String>{};
    final result = <String>[];

    for (final keyword in [...keywords.en, ...keywords.ur]) {
      for (final word in keyword.split(' ')) {
        final normalized = word.trim().toLowerCase();
        if (normalized.isEmpty) continue;
        if (seen.add(normalized)) result.add(normalized);
      }
    }

    return result;
  }

  // ============================================================
  // MATCHING
  // ============================================================
  /// Returns the first type whose keyword matches [haystack],
  /// checking the longest keywords first. Null when nothing
  /// matches.
  static String? _matchTypes(
    String haystack,
    List<String> typeKeys,
  ) {
    // Collect every (keyword, type) pair, longest keyword first.
    // The sort is stable, so equal-length keywords keep the
    // category/global order above.
    final entries = <_KeywordEntry>[];

    for (final typeKey in typeKeys) {
      final keywords = _keywords[typeKey];
      if (keywords == null) continue;
      for (final keyword in [...keywords.en, ...keywords.ur]) {
        entries.add(_KeywordEntry(keyword.toLowerCase(), typeKey));
      }
    }

    entries.sort(
      (a, b) => b.keyword.length.compareTo(a.keyword.length),
    );

    for (final entry in entries) {
      if (_isExcluded(haystack, entry.keyword)) continue;
      if (_matches(haystack, entry.keyword)) return entry.typeKey;
    }

    return null;
  }

  /// A keyword that is part of a different product must not match:
  /// "ice cream" is not cosmetic cream, and "rose water" /
  /// "kewra water" are flavouring essences, not drinking water.
  /// (There is no ice-cream or essence type key, so those products
  /// correctly fall through to 'other'.)
  static bool _isExcluded(String haystack, String keyword) {
    if (keyword == 'cream') return haystack.contains('ice cream');
    if (keyword == 'water') {
      return haystack.contains('rose water') ||
          haystack.contains('kewra water');
    }
    return false;
  }

  /// Single keyword match. ASCII keywords match on word
  /// boundaries; Urdu keywords use plain contains (Urdu has no
  /// case and its word boundaries do not work with \b).
  static bool _matches(String haystack, String keyword) {
    if (keyword.isEmpty) return false;

    final isAscii =
        keyword.runes.every((rune) => rune < 128);

    if (!isAscii) return haystack.contains(keyword);

    return RegExp(
      '\\b${RegExp.escape(keyword)}\\b',
    ).hasMatch(haystack);
  }
}

class _TypeKeywords {
  final List<String> en;
  final List<String> ur;

  const _TypeKeywords({required this.en, required this.ur});
}

class _TypeLabels {
  final String en;
  final String ur;

  const _TypeLabels(this.en, this.ur);
}

class _KeywordEntry {
  final String keyword;
  final String typeKey;

  const _KeywordEntry(this.keyword, this.typeKey);
}
