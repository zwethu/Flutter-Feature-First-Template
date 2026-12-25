// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FeatureModelAdapter extends TypeAdapter<FeatureModel> {
  @override
  final typeId = 0;

  @override
  FeatureModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    dynamic field0, field1, field2;
    for (var i = 0; i < numOfFields; i++) {
      switch (reader.readByte()) {
        case 0:
          field0 = reader.read();
        case 1:
          field1 = reader.read();
        case 2:
          field2 = reader.read();
        default:
          reader.read();
      }
    }
    return FeatureModel(
      id: field0 as String?,
      title: field1 as String?,
      createdAt: field2 as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FeatureModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeatureModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
