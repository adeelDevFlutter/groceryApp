import 'package:hive/hive.dart';
import 'product_model.dart';

class ProductModelAdapter extends TypeAdapter<ProductModel> {
  @override
  final int typeId = 0;   // keep 0 unless another adapter uses it

  @override
  ProductModel read(BinaryReader reader) {
    // 1. Read field count (Hive writes this automatically)
    final numOfFields = reader.readByte();

    // 2. Read all fields into a map keyed by field index
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++)
        reader.readByte(): reader.read(),
    };

    return ProductModel(
      id:            _asString(fields[0]),
      name:          _asString(fields[1]),
      nameUr:        _asString(fields[2]),
      price:         _asDouble(fields[3]),
      imageId:       _asString(fields[4]),
      categoryId:    _asString(fields[5]),
      description:   _asString(fields[6]),
      descriptionUr: _asString(fields[7]),
      unit:          _asString(fields[8]),
      isAvailable:   _asBool(fields[9]),
      isFeatured:    _asBool(fields[10]),
      stock:         _asInt(fields[11]),
      brand:         _asString(fields[12]),
      brandUr:       _asString(fields[13]),
      // DISCOUNT (muse branch): field 14. Purane cache entries
      // mein ye field nahi hoti — missing = 0 (default), is
      // liye purana cache bhi theek parhta hai.
      discountPercent: _asInt(fields[14]),
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer
      // ✅ field count = 15
      ..writeByte(15)
      // ✅ then index-value pairs
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.nameUr)
      ..writeByte(3)..write(obj.price)
      ..writeByte(4)..write(obj.imageId)
      ..writeByte(5)..write(obj.categoryId)
      ..writeByte(6)..write(obj.description)
      ..writeByte(7)..write(obj.descriptionUr)
      ..writeByte(8)..write(obj.unit)
      ..writeByte(9)..write(obj.isAvailable)
      ..writeByte(10)..write(obj.isFeatured)
      ..writeByte(11)..write(obj.stock)
      ..writeByte(12)..write(obj.brand)
      ..writeByte(13)..write(obj.brandUr)
      ..writeByte(14)..write(obj.discountPercent);
  }

  // ── Safe coercion helpers ─────────────────────────────
  static String _asString(dynamic v) => v?.toString() ?? '';

  static double _asDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static bool _asBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v != 0;
    return v.toString().toLowerCase() == 'true';
  }
}