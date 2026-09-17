// lib/data/models/product_model_adapter.dart
import 'package:hive/hive.dart';
import 'product_model.dart';

class ProductModelAdapter extends TypeAdapter<ProductModel> {
  @override
  final int typeId = 0;

  @override
  ProductModel read(BinaryReader reader) {
    return ProductModel(
      id:          reader.readString(),
      name:        reader.readString(),
      nameUr:        reader.readString(),
      price:       reader.readDouble(),
      imageId:     reader.readString(),
      categoryId:  reader.readString(),
      description: reader.readString(),
      descriptionUr: reader.readString(),
      unit:        reader.readString(),
      isAvailable: reader.readBool(),
      isFeatured:  reader.readBool(),
      stock:       reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.nameUr);
    writer.writeDouble(obj.price);
    writer.writeString(obj.imageId);
    writer.writeString(obj.categoryId);
    writer.writeString(obj.description);
    writer.writeString(obj.descriptionUr);
    writer.writeString(obj.unit);
    writer.writeBool(obj.isAvailable);
    writer.writeBool(obj.isFeatured);
    writer.writeInt(obj.stock);
  }
}