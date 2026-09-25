// // lib/data/models/product_model_adapter.dart
// import 'package:hive/hive.dart';
// import 'product_model.dart';

// class ProductModelAdapter extends TypeAdapter<ProductModel> {
//   @override
//   final int typeId = 0;

//   @override
//   ProductModel read(BinaryReader reader) {
//     return ProductModel(
//       id:          reader.readString(),
//       name:        reader.readString(),
//       nameUr:        reader.readString(),
//       price:       reader.readDouble(),
//       imageId:     reader.readString(),
//       categoryId:  reader.readString(),
//       description: reader.readString(),
//       descriptionUr: reader.readString(),
//       unit:        reader.readString(),
//       isAvailable: reader.readBool(),
//       isFeatured:  reader.readBool(),
//       stock:       reader.readInt(),
//       brand:      reader.readString(),
//       brandUr:    reader.readString(),
//     );
//   }

//   @override
//   void write(BinaryWriter writer, ProductModel obj) {
//     writer.writeString(obj.id);
//     writer.writeString(obj.name);
//     writer.writeString(obj.nameUr);
//     writer.writeDouble(obj.price);
//     writer.writeString(obj.imageId);
//     writer.writeString(obj.categoryId);
//     writer.writeString(obj.description);
//     writer.writeString(obj.descriptionUr);
//     writer.writeString(obj.unit);
//     writer.writeBool(obj.isAvailable);
//     writer.writeBool(obj.isFeatured);
//     writer.writeInt(obj.stock);
//     writer.writeString(obj.brand);
//     writer.writeString(obj.brandUr);
//   }
// }


// lib/data/models/product_model_adapter.dart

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

    // 3. Read in the SAME order as write()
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
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer
      // ✅ field count = 14
      ..writeByte(14)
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
      ..writeByte(13)..write(obj.brandUr);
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